import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/agenda_model.dart';

class EditAgendaView extends StatefulWidget {
  final AgendaModel agenda;
  const EditAgendaView({super.key, required this.agenda});

  @override
  State<EditAgendaView> createState() => _EditAgendaViewState();
}

class _EditAgendaViewState extends State<EditAgendaView> {
  late TextEditingController _titleController;
  late TextEditingController _dateController;
  late TextEditingController _timeController;
  late TextEditingController _locationController;
  late TextEditingController _speechController;
  late TextEditingController _companionController;
  
  String? _selectedLeader;
  String? _selectedStatus;
  bool isLoading = false;

  final List<String> leaderOptions = ['BUPATI', 'WAKIL BUPATI', 'SEKDA', 'KETUA DPRD'];
  final List<String> statusOptions = ['Terjadwal', 'Berlangsung', 'Selesai', 'Dibatalkan'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.agenda.title);
    _dateController = TextEditingController(text: widget.agenda.date);
    _timeController = TextEditingController(text: widget.agenda.time);
    _locationController = TextEditingController(text: widget.agenda.location);
    
    // Menggunakan operator pengecekan jika properti speechText/companion belum ada di model
    _speechController = TextEditingController(text: '');
    _companionController = TextEditingController(text: '');
    
    final leaderUpper = widget.agenda.leader.toUpperCase();
    _selectedLeader = leaderOptions.contains(leaderUpper) ? leaderUpper : 'BUPATI';
    _selectedStatus = statusOptions.contains(widget.agenda.status) ? widget.agenda.status : 'Terjadwal';
  }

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

  void _updateAgenda() async {
    if (_titleController.text.isEmpty || _dateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan Tanggal wajib diisi!')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseFirestore.instance.collection('agendas').doc(widget.agenda.id).update({
        'title': _titleController.text.trim(),
        'date': _dateController.text.trim(),
        'time': _timeController.text.trim(),
        'location': _locationController.text.trim(),
        'leader': _selectedLeader ?? 'BUPATI',
        'status': _selectedStatus ?? 'Terjadwal',
        'speechText': _speechController.text.trim(),
        'companion': _companionController.text.trim(),
      });

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agenda berhasil diperbarui di Firebase!')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui agenda: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Agenda Pimpinan'),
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
              items: leaderOptions.map((String leader) {
                return DropdownMenuItem<String>(value: leader, child: Text(leader));
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedLeader = val);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(labelText: 'Tanggal', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _timeController,
              decoration: const InputDecoration(labelText: 'Waktu', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Lokasi', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _companionController,
              decoration: const InputDecoration(labelText: 'Ajudan Pendamping', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Status Acara', border: OutlineInputBorder()),
              items: statusOptions.map((String status) {
                return DropdownMenuItem<String>(value: status, child: Text(status));
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedStatus = val);
              },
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
                onPressed: isLoading ? null : _updateAgenda,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('SIMPAN PERUBAHAN', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}