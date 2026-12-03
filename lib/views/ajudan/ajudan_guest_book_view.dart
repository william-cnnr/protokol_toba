import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/guest_model.dart';
import '../widgets/app_sidebar.dart';
import '../admin/guest_detail_view.dart';

class AjudanGuestBookView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const AjudanGuestBookView({
    super.key,
    this.currentRole = 'Ajudan',
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  State<AjudanGuestBookView> createState() => _AjudanGuestBookViewState();
}

class _AjudanGuestBookViewState extends State<AjudanGuestBookView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _showAddGuestDialog() {
    final guestNameController = TextEditingController();
    final representationController = TextEditingController();
    final purposeController = TextEditingController();
    final targetLeaderController = TextEditingController(text: widget.leaderName ?? 'Bupati Toba');
    final dateController = TextEditingController(text: '7 September 2026');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah Buku Tamu Pimpinan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: guestNameController, decoration: const InputDecoration(labelText: 'Nama Tamu *')),
              TextField(controller: representationController, decoration: const InputDecoration(labelText: 'Representasi / Instansi *')),
              TextField(controller: purposeController, decoration: const InputDecoration(labelText: 'Keperluan Kunjungan *')),
              TextField(controller: targetLeaderController, decoration: const InputDecoration(labelText: 'Pimpinan yang Ditemui')),
              TextField(controller: dateController, decoration: const InputDecoration(labelText: 'Tanggal Kunjungan')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
            onPressed: () async {
              if (guestNameController.text.trim().isEmpty || purposeController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama tamu dan keperluan wajib diisi!')),
                );
                return;
              }

              try {
                await _firestore.collection('guests').add({
                  'guestName': guestNameController.text.trim(),
                  'representation': representationController.text.trim().isEmpty ? '-' : representationController.text.trim(),
                  'agendaPurpose': purposeController.text.trim(),
                  'targetLeader': targetLeaderController.text.trim(),
                  'visitDate': dateController.text.trim(),
                  'status': 'Belum Dikonfirmasi',
                  'createdAt': FieldValue.serverTimestamp(),
                });

                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Buku tamu berhasil ditambahkan!')),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan buku tamu: $e')),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _updateGuestStatus(String guestId, String newStatus) async {
    try {
      await _firestore.collection('guests').doc(guestId).update({
        'status': newStatus,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status tamu berhasil diubah menjadi: $newStatus')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'dikonfirmasi':
        return Colors.green;
      case 'selesai':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Tamu Pimpinan'),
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
                    'Daftar Buku Tamu Pimpinan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
                  onPressed: _showAddGuestDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah Tamu'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('guests').orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('Belum ada data buku tamu.'));
                  }

                  final guests = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return GuestModel(
                      id: doc.id,
                      guestName: data['guestName'] ?? '',
                      representation: data['representation'] ?? '',
                      agendaPurpose: data['agendaPurpose'] ?? '',
                      targetLeader: data['targetLeader'] ?? '',
                      visitDate: data['visitDate'] ?? '',
                      status: data['status'] ?? 'Belum Dikonfirmasi',
                    );
                  }).toList();

                  return ListView.builder(
                    itemCount: guests.length,
                    itemBuilder: (context, index) {
                      final g = guests[index];
                      final currentStatus = g.status.isNotEmpty ? g.status : 'Belum Dikonfirmasi';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: const CircleAvatar(
                            backgroundColor: AppConstants.primaryColor,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  g.guestName,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(currentStatus).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: _getStatusColor(currentStatus)),
                                ),
                                child: Text(
                                  currentStatus,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusColor(currentStatus),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Text(
                              'Instansi: ${g.representation}\nKeperluan: ${g.agendaPurpose}\nTgl: ${g.visitDate}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              if (value == 'detail') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => GuestDetailView(guest: g),
                                  ),
                                );
                              } else {
                                _updateGuestStatus(g.id, value);
                              }
                            },
                            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'Belum Dikonfirmasi',
                                child: Text('Ubah: Belum Dikonfirmasi'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Dikonfirmasi',
                                child: Text('Ubah: Dikonfirmasi'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Selesai',
                                child: Text('Ubah: Selesai'),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem<String>(
                                value: 'detail',
                                child: Text('Lihat Detail Lengkap'),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GuestDetailView(guest: g),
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