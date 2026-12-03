import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/agenda_model.dart';
import '../widgets/pimpinan_sidebar.dart';
import 'agenda_detail_view.dart';

class PimpinanAgendaView extends StatelessWidget {
  final String leaderName;

  const PimpinanAgendaView({super.key, required this.leaderName});

  // Fungsi untuk menampilkan dialog ubah status agenda
  void _showChangeStatusDialog(BuildContext context, AgendaModel agenda) {
    final List<String> statusOptions = [
      'Belum Dikonfirmasi',
      'Dikonfirmasi',
      'Tidak Dikonfirmasi',
      'Selesai',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Status Agenda'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: statusOptions.map((status) {
              return ListTile(
                title: Text(status),
                leading: Radio<String>(
                  value: status,
                  groupValue: agenda.status,
                  activeColor: AppConstants.primaryColor,
                  onChanged: (val) async {
                    if (val != null) {
                      Navigator.pop(context);
                      await _updateAgendaStatus(context, agenda.id, val);
                    }
                  },
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await _updateAgendaStatus(context, agenda.id, status);
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    );
  }

  // Fungsi memperbarui status ke Firestore
  Future<void> _updateAgendaStatus(BuildContext context, String agendaId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('agendas').doc(agendaId).update({
        'status': newStatus,
      });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status agenda berhasil diubah menjadi: $newStatus')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    }
  }

  // Fungsi untuk menampilkan Bottom Sheet form tambah agenda oleh Pimpinan
  void _showAddAgendaBottomSheet(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _titleController = TextEditingController();
    final _locationController = TextEditingController();
    final _companionController = TextEditingController();
    final _speechController = TextEditingController();
    
    String selectedDate = DateTime.now().toString().split(' ')[0];
    String selectedTime = '08:00';
    String selectedStatus = 'Belum Dikonfirmasi';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Buat Agenda Baru',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text('Pimpinan: $leaderName', style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Judul / Nama Kegiatan',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? 'Judul wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi Kegiatan',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? 'Lokasi wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: 'Tanggal: $selectedDate',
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
                                  setModalState(() {
                                    selectedDate = picked.toString().split(' ')[0];
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              decoration: InputDecoration(
                                labelText: 'Waktu: $selectedTime',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.access_time),
                              ),
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setModalState(() {
                                    selectedTime = picked.format(context);
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _companionController,
                        decoration: const InputDecoration(
                          labelText: 'Pendamping (Opsional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _speechController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Teks Sambutan / Catatan (Opsional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;

                            try {
                              await FirebaseFirestore.instance.collection('agendas').add({
                                'title': _titleController.text.trim(),
                                'location': _locationController.text.trim(),
                                'date': selectedDate,
                                'time': selectedTime,
                                'leader': leaderName,
                                'companion': _companionController.text.trim().isEmpty ? '-' : _companionController.text.trim(),
                                'speechText': _speechController.text.trim().isEmpty ? '-' : _speechController.text.trim(),
                                'status': selectedStatus,
                                'createdAt': FieldValue.serverTimestamp(),
                              });

                              if (!context.mounted) return;
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Agenda berhasil dibuat!')),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Gagal membuat agenda: $e')),
                              );
                            }
                          },
                          child: const Text('Simpan Agenda'),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Menentukan warna chip berdasarkan status agenda
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'dikonfirmasi':
        return Colors.blue;
      case 'selesai':
        return Colors.green;
      case 'tidak dikonfirmasi':
        return Colors.red;
      default:
        return Colors.orange; // 'Belum Dikonfirmasi'
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agenda — $leaderName'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: PimpinanSidebar(leaderName: leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('agendas')
            .where('leader', isEqualTo: leaderName)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada agenda kegiatan untuk pimpinan ini.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final agendas = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return AgendaModel(
              id: doc.id,
              title: data['title'] ?? '',
              date: data['date'] ?? '',
              time: data['time'] ?? '',
              location: data['location'] ?? '',
              leader: data['leader'] ?? '',
              status: data['status'] ?? 'Belum Dikonfirmasi',
              companion: data['companion'] ?? '-',
              speechText: data['speechText'] ?? '-',
            );
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: agendas.length,
            itemBuilder: (context, index) {
              final agenda = agendas[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(agenda.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tanggal: ${agenda.date} | ${agenda.time}'),
                        Text('Lokasi: ${agenda.location}'),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _showChangeStatusDialog(context, agenda),
                          child: Chip(
                            label: Text('${agenda.status} (Ubah)', style: const TextStyle(color: Colors.white, fontSize: 10)),
                            backgroundColor: _getStatusColor(agenda.status),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_note, color: AppConstants.primaryColor),
                    tooltip: 'Ubah Status',
                    onPressed: () => _showChangeStatusDialog(context, agenda),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgendaDetailView(agenda: agenda),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () => _showAddAgendaBottomSheet(context),
      ),
    );
  }
}