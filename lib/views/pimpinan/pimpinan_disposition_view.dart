import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../core/leader_constants.dart';
import '../../data/models/disposition_model.dart';
import '../widgets/pimpinan_sidebar.dart';
import 'pimpinan_disposition_detail_view.dart';

class PimpinanDispositionView extends StatelessWidget {
  final String leaderName;

  const PimpinanDispositionView({super.key, required this.leaderName});

  // Fungsi untuk menampilkan Bottom Sheet form kirim surat/disposisi
  void _showSendDispositionBottomSheet(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _subjectController = TextEditingController();
    final _senderController = TextEditingController();
    final _noteController = TextEditingController();
    String? selectedTarget;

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
                        'Kirim / Teruskan Disposisi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text('Pengirim: $leaderName', style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Tujuan Pimpinan Lain',
                          border: OutlineInputBorder(),
                        ),
                        value: selectedTarget,
                        items: LeaderConstants.list.map((leader) {
                          return DropdownMenuItem(
                            value: leader,
                            child: Text(leader),
                          );
                        }).toList(),
                        onChanged: (val) => setModalState(() => selectedTarget = val),
                        validator: (val) => val == null ? 'Pilih tujuan pimpinan' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subjectController,
                        decoration: const InputDecoration(
                          labelText: 'Perihal / Subjek Surat',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? 'Perihal wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _senderController,
                        decoration: const InputDecoration(
                          labelText: 'Asal Instansi / Pengirim Asli',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? 'Pengirim asal wajib diisi' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Catatan / Instruksi Disposisi',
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
                            if (selectedTarget == null) return;

                            try {
                              await FirebaseFirestore.instance.collection('dispositions').add({
                                'subject': _subjectController.text.trim(),
                                'sender': _senderController.text.trim(),
                                'target_leader': selectedTarget,
                                'sender_leader': leaderName,
                                'date_received': DateTime.now().toString().split(' ')[0],
                                'note': _noteController.text.trim(),
                                'status': 'Diproses',
                                'createdAt': FieldValue.serverTimestamp(),
                              });

                              if (!context.mounted) return;
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Disposisi berhasil dikirim!')),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Gagal mengirim: $e')),
                              );
                            }
                          },
                          child: const Text('Kirim Disposisi'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Disposisi Surat — $leaderName'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: PimpinanSidebar(leaderName: leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('dispositions')
            .where('target_leader', isEqualTo: leaderName)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada disposisi surat masuk untuk pimpinan ini.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final dispositions = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return DispositionModel.fromMap({
              'id': doc.id,
              ...data,
            });
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dispositions.length,
            itemBuilder: (context, index) {
              final d = dispositions[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.mail, color: AppConstants.primaryColor),
                  title: Text(d.subject, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Pengirim: ${d.sender}\n'
                    'Tanggal: ${d.dateReceived}\n'
                    'Catatan: ${d.note ?? "-"}',
                  ),
                  isThreeLine: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PimpinanDispositionDetailView(disposition: d),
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
        child: const Icon(Icons.send),
        onPressed: () => _showSendDispositionBottomSheet(context),
      ),
    );
  }
}