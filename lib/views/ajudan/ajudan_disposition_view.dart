import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/constants.dart';
import '../../core/leader_constants.dart';
import '../../data/models/disposition_model.dart';
import '../widgets/app_sidebar.dart';
import '../admin/disposition_detail_view.dart';

class AjudanDispositionView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const AjudanDispositionView({
    super.key,
    this.currentRole = 'Ajudan',
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  State<AjudanDispositionView> createState() => _AjudanDispositionViewState();
}

class _AjudanDispositionViewState extends State<AjudanDispositionView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _showAddDispositionDialog() {
    final senderController = TextEditingController();
    final subjectController = TextEditingController();
    final noteController = TextEditingController();
    
    String selectedDate = DateTime.now().toString().split(' ')[0];
    String selectedTargetLeader = LeaderConstants.list.isNotEmpty ? LeaderConstants.list[0] : 'BUPATI';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Buat Disposisi Surat Masuk'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: senderController,
                    decoration: const InputDecoration(labelText: 'Pengirim Surat *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(labelText: 'Perihal / Subjek *'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Tanggal Diterima: $selectedDate',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.calendar_today),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2023),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = picked.toString().split(' ')[0];
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Tujuan Pimpinan',
                      border: OutlineInputBorder(),
                    ),
                    value: selectedTargetLeader,
                    items: LeaderConstants.list.map((leader) {
                      return DropdownMenuItem(
                        value: leader,
                        child: Text(leader),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          selectedTargetLeader = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(labelText: 'Catatan Disposisi'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
                onPressed: () async {
                  if (senderController.text.trim().isEmpty || subjectController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pengirim dan Perihal wajib diisi!')),
                    );
                    return;
                  }

                  try {
                    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? widget.userId;

                    await _firestore.collection('dispositions').add({
                      'sender': senderController.text.trim(),
                      'subject': subjectController.text.trim(),
                      'dateReceived': selectedDate,
                      'targetLeader': selectedTargetLeader,
                      'note': noteController.text.trim().isEmpty ? '-' : noteController.text.trim(),
                      'created_by_uid': currentUid,
                      'createdAt': FieldValue.serverTimestamp(),
                    });

                    if (!mounted) return;
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Disposisi surat berhasil dibuat!')),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal menyimpan disposisi: $e')),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disposisi Surat Masuk'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppSidebar(
        currentRole: widget.currentRole,
        leaderName: widget.leaderName,
        userName: widget.userName,
        username: widget.username,
        userId: widget.userId,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Daftar Surat Disposisi Masuk',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
                  onPressed: _showAddDispositionDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Buat Surat'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('dispositions').orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('Belum ada data disposisi surat.'));
                  }

                  final currentRoleUpper = widget.currentRole.trim().toUpperCase();
                  final currentLeaderName = (widget.leaderName ?? '').trim().toUpperCase();
                  final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? widget.userId;

                  final dispositions = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return {
                      'id': doc.id,
                      ...data,
                    };
                  }).where((data) {
                    final targetLeader = (data['targetLeader'] ?? '').toString().trim().toUpperCase();
                    final createdByUid = data['created_by_uid']?.toString();

                    // 1. Jika admin / bagian umum, izinkan melihat semua
                    bool isAdminOrUmum = currentRoleUpper.contains('ADMIN') || currentRoleUpper.contains('BAGIAN UMUM');
                    if (isAdminOrUmum) return true;

                    // 2. Jika pembuat surat (misal ajudan), izinkan melihat surat buatannya sendiri
                    bool isMyCreation = (createdByUid != null && currentUserId != null && createdByUid == currentUserId);
                    if (isMyCreation) return true;

                    // 3. Cek apakah jabatan/peran yang login cocok dengan target surat (misal: BUPATI, SEKDA, dll)
                    bool matchesRole = currentRoleUpper.contains(targetLeader) || targetLeader.contains(currentRoleUpper);
                    bool matchesLeaderName = currentLeaderName.isNotEmpty && (targetLeader.contains(currentLeaderName) || currentLeaderName.contains(targetLeader));

                    return matchesRole || matchesLeaderName;
                  }).map((data) {
                    return DispositionModel(
                      id: data['id'],
                      sender: data['sender'] ?? '',
                      subject: data['subject'] ?? '',
                      dateReceived: data['dateReceived'] ?? '',
                      targetLeader: data['targetLeader'] ?? '',
                      note: data['note'],
                    );
                  }).toList();

                  if (dispositions.isEmpty) {
                    return const Center(child: Text('Belum ada data disposisi surat untuk jabatan Anda.'));
                  }

                  return ListView.builder(
                    itemCount: dispositions.length,
                    itemBuilder: (context, index) {
                      final d = dispositions[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.mail, color: AppConstants.primaryColor),
                          title: Text(d.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Pengirim: ${d.sender}\nTujuan: ${d.targetLeader}\nTanggal: ${d.dateReceived}'),
                          isThreeLine: true,
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DispositionDetailView(disposition: d),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}