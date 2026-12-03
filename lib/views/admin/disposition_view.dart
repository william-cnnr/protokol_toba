import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/disposition_model.dart';
import '../widgets/app_sidebar.dart';
import 'disposition_detail_view.dart';

class DispositionView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;

  const DispositionView({
    super.key, 
    this.currentRole = 'Bagian Umum', 
    this.leaderName,
  });

  @override
  State<DispositionView> createState() => _DispositionViewState();
}

class _DispositionViewState extends State<DispositionView> {
  final _senderController = TextEditingController();
  final _subjectController = TextEditingController();
  final _dateController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedLeader = 'BUPATI';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _senderController.dispose();
    _subjectController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _saveDisposition() async {
    if (_senderController.text.isEmpty || _subjectController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengirim dan Perihal Surat wajib diisi!')),
      );
      return;
    }

    try {
      await _firestore.collection('dispositions').add({
        'sender': _senderController.text.trim(),
        'subject': _subjectController.text.trim(),
        'dateReceived': _dateController.text.trim().isEmpty ? 'Hari Ini' : _dateController.text.trim(),
        'targetLeader': _selectedLeader,
        'note': _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _senderController.clear();
      _subjectController.clear();
      _dateController.clear();
      _noteController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Disposisi surat berhasil disimpan!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan disposisi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAjudan = widget.currentRole.trim().toLowerCase() == 'ajudan';

    return Scaffold(
      appBar: AppBar(
        title: Text(isAjudan ? 'Disposisi Surat Masuk (Ajudan)' : 'Disposisi Surat Masuk — PROKIMPA TOBA'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppSidebar(currentRole: widget.currentRole, leaderName: widget.leaderName),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isAjudan) ...[
              const Text(
                'Buat Disposisi Surat Pimpinan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _senderController,
                decoration: const InputDecoration(labelText: 'Instansi / Pengirim Surat', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: 'Perihal Surat', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedLeader,
                decoration: const InputDecoration(labelText: 'Tujuan Pimpinan', border: OutlineInputBorder()),
                items: ['BUPATI', 'WAKIL BUPATI', 'SEKDA', 'KETUA DPRD'].map((String leader) {
                  return DropdownMenuItem(value: leader, child: Text(leader));
                }).toList(),
                onChanged: (val) => setState(() => _selectedLeader = val!),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _dateController,
                decoration: const InputDecoration(labelText: 'Tanggal Diterima (Contoh: 12 Okt 2026)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Catatan / Instruksi Disposisi', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _saveDisposition,
                  child: const Text('SIMPAN DISPOSISI', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const Divider(height: 30),
            ],

            const Text(
              'Daftar Surat Disposisi Masuk',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
            ),
            const SizedBox(height: 10),
            
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('dispositions').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator()));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(child: Text('Belum ada data disposisi surat.')),
                  );
                }

                final dispositions = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return DispositionModel(
                    id: doc.id,
                    sender: data['sender'] ?? '',
                    subject: data['subject'] ?? '',
                    dateReceived: data['dateReceived'] ?? '',
                    targetLeader: data['targetLeader'] ?? '',
                    note: data['note'],
                  );
                }).toList();

                return ListView.builder(
                  itemCount: dispositions.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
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
          ],
        ),
      ),
    );
  }
}