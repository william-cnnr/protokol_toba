import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/constants.dart';

class AddAgendaView extends StatefulWidget {
  const AddAgendaView({super.key});

  @override
  State<AddAgendaView> createState() => _AddAgendaViewState();
}

class _AddAgendaViewState extends State<AddAgendaView> {
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _locationController = TextEditingController();
  final _speechController = TextEditingController();
  final _companionController = TextEditingController();
  String _selectedLeader = 'BUPATI';
  bool isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _locationController.dispose();
    _speechController.dispose();
    _companionController.dispose();
    super.dispose();
  }

  void _saveAgenda() async {
    if (_titleController.text.isEmpty || _dateController.text.isEmpty || _timeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul, Tanggal, dan Waktu wajib diisi!')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final currentUid = FirebaseAuth.instance.currentUser?.uid;

      await FirebaseFirestore.instance.collection('agendas').add({
        'title': _titleController.text.trim(),
        'date': _dateController.text.trim(),
        'time': _timeController.text.trim(),
        'location': _locationController.text.trim(),
        'leader': _selectedLeader,
        'status': 'Terjadwal',
        'speechText': _speechController.text.trim().isEmpty ? '-' : _speechController.text.trim(),
        'companion': _companionController.text.trim().isEmpty ? '-' : _companionController.text.trim(),
        'created_by_uid': currentUid, // Menyimpan ID pembuat untuk filter privasi ketat
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agenda berhasil disimpan ke Firebase!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan agenda: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Agenda Pimpinan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul / Nama Kegiatan', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedLeader,
              decoration: const InputDecoration(labelText: 'Pimpinan', border: OutlineInputBorder()),
              items: ['BUPATI', 'WAKIL BUPATI', 'SEKDA', 'KETUA DPRD'].map((String leader) {
                return DropdownMenuItem(value: leader, child: Text(leader));
              }).toList(),
              onChanged: (val) => setState(() => _selectedLeader = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(labelText: 'Tanggal (Contoh: 10 Okt 2026)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _timeController,
              decoration: const InputDecoration(labelText: 'Waktu (Contoh: 09:00 WIB)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Lokasi', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companionController,
              decoration: const InputDecoration(labelText: 'Ajudan / Protokol Pendamping', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _speechController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Teks Sambutan / Arahan', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: isLoading ? null : _saveAgenda,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('SIMPAN AGENDA', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}