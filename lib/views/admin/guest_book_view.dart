import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/guest_model.dart';
import '../widgets/app_sidebar.dart';
import 'guest_detail_view.dart';

class GuestBookView extends StatefulWidget {
  const GuestBookView({super.key});

  @override
  State<GuestBookView> createState() => _GuestBookViewState();
}

class _GuestBookViewState extends State<GuestBookView> {
  final _nameController = TextEditingController();
  final _repController = TextEditingController();
  final _purposeController = TextEditingController();
  final _dateController = TextEditingController();
  String _selectedLeader = 'BUPATI';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _nameController.dispose();
    _repController.dispose();
    _purposeController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _saveGuest() async {
    if (_nameController.text.isEmpty || _purposeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama tamu dan keperluan wajib diisi!')),
      );
      return;
    }

    try {
      await _firestore.collection('guests').add({
        'guestName': _nameController.text.trim(),
        'representation': _repController.text.trim().isEmpty ? 'Pribadi' : _repController.text.trim(),
        'agendaPurpose': _purposeController.text.trim(),
        'targetLeader': _selectedLeader,
        'visitDate': _dateController.text.trim().isEmpty ? 'Hari Ini' : _dateController.text.trim(),
        'status': 'Menunggu Konfirmasi',
        'createdAt': FieldValue.serverTimestamp(),
      });

      _nameController.clear();
      _repController.clear();
      _purposeController.clear();
      _dateController.clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal tamu berhasil diajukan!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan tamu: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Tamu Pimpinan — PROKIMPA TOBA'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: const AppSidebar(currentRole: 'Bagian Umum'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Catat Audiensi / Tamu Masuk',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Tamu / Perwakilan', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _repController,
              decoration: const InputDecoration(labelText: 'Instansi / Organisasi Asal', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _purposeController,
              decoration: const InputDecoration(labelText: 'Maksud & Tujuan Audiensi', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _selectedLeader,
              decoration: const InputDecoration(labelText: 'Tujuan Pimpinan yang Ditemui', border: OutlineInputBorder()),
              items: ['BUPATI', 'WAKIL BUPATI', 'SEKDA', 'KETUA DPRD'].map((String leader) {
                return DropdownMenuItem(value: leader, child: Text(leader));
              }).toList(),
              onChanged: (val) => setState(() => _selectedLeader = val!),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(labelText: 'Tanggal Rencana (Contoh: 12 Okt 2026)', border: OutlineInputBorder()),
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
                onPressed: _saveGuest,
                child: const Text('SIMPAN BUKU TAMU', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const Divider(height: 30),
            const Text(
              'Daftar Antrean Tamu / Audiensi Pimpinan (Tekan untuk Detail)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
            ),
            const SizedBox(height: 10),
            
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('guests').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Padding(padding: EdgeInsets.all(20.0), child: CircularProgressIndicator()));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(child: Text('Belum ada data buku tamu.')),
                  );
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
                    status: data['status'] ?? 'Menunggu Konfirmasi',
                  );
                }).toList();

                return ListView.builder(
                  itemCount: guests.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final g = guests[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.person_add_alt_1, color: AppConstants.primaryColor),
                        title: Text(g.guestName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Instansi: ${g.representation}\nTujuan: ${g.targetLeader}\nTanggal: ${g.visitDate}'),
                        isThreeLine: true,
                        trailing: Chip(
                          label: Text(g.status, style: const TextStyle(fontSize: 10, color: Colors.white)),
                          backgroundColor: Colors.orange.shade700,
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
          ],
        ),
      ),
    );
  }
}