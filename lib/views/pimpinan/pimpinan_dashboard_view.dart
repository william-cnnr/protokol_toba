import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/agenda_model.dart';
import '../../data/models/guest_model.dart';
import '../../data/models/disposition_model.dart';
import '../../data/models/facility_model.dart';
import '../widgets/pimpinan_sidebar.dart';
import 'pimpinan_agenda_view.dart';
import 'pimpinan_guest_view.dart';
import 'pimpinan_disposition_view.dart';
import 'pimpinan_facility_view.dart';

class PimpinanDashboardView extends StatefulWidget {
  final String leaderName;

  const PimpinanDashboardView({super.key, required this.leaderName});

  @override
  State<PimpinanDashboardView> createState() => _PimpinanDashboardViewState();
}

class _PimpinanDashboardViewState extends State<PimpinanDashboardView> {
  // Fungsi dialog untuk membuat pengumuman (aktif 24 jam dan otomatis hilang)
  void _showCreateAnnouncementDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buat Pengumuman Pimpinan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengumuman *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Isi Pengumuman *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '* Pengumuman ini akan otomatis hilang setelah 1 hari.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (titleController.text.trim().isEmpty || contentController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Judul dan Isi wajib diisi!')),
                );
                return;
              }

              try {
                final now = DateTime.now();
                final expiryDate = now.add(const Duration(days: 1)); // Kedaluwarsa dalam 1 hari

                await FirebaseFirestore.instance.collection('announcements').add({
                  'title': titleController.text.trim(),
                  'content': contentController.text.trim(),
                  'senderName': widget.leaderName,
                  'createdAt': Timestamp.fromDate(now),
                  'expiresAt': Timestamp.fromDate(expiryDate),
                });

                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengumuman berhasil disiarkan!')),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal membuat pengumuman: $e')),
                );
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLeader = widget.leaderName.trim().toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard ${widget.leaderName}'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        // Tombol Buat Pengumuman ditaruh di pojok kanan atas AppBar
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign_outlined),
            tooltip: 'Buat Pengumuman',
            onPressed: _showCreateAnnouncementDialog,
          ),
        ],
      ),
      drawer: PimpinanSidebar(leaderName: widget.leaderName),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppConstants.primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_pin, size: 40, color: AppConstants.primaryColor),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat Datang, ${widget.leaderName}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Portal Eksekutif Protokol Pimpinan',
                          style: TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Ringkasan Statistik Pimpinan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('agendas').snapshots(),
              builder: (context, agendaSnap) {
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('guests').snapshots(),
                  builder: (context, guestSnap) {
                    return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('dispositions').snapshots(),
                      builder: (context, dispSnap) {
                        return StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance.collection('facilities').snapshots(),
                          builder: (context, facilitySnap) {
                            
                            int agendaCount = 0;
                            List<AgendaModel> leaderAgendas = [];
                            if (agendaSnap.hasData) {
                              for (var doc in agendaSnap.data!.docs) {
                                final data = doc.data() as Map<String, dynamic>;
                                final target = (data['leader'] ?? '').toString().trim().toUpperCase();
                                if (target.contains(currentLeader) || currentLeader.contains(target)) {
                                  agendaCount++;
                                  leaderAgendas.add(AgendaModel(
                                    id: doc.id,
                                    title: data['title'] ?? '',
                                    date: data['date'] ?? '',
                                    time: data['time'] ?? '',
                                    location: data['location'] ?? '',
                                    leader: data['leader'] ?? '',
                                    status: data['status'] ?? 'Terjadwal',
                                    companion: data['companion'] ?? '-',
                                    speechText: data['speechText'] ?? '-',
                                  ));
                                }
                              }
                            }

                            int guestCount = 0;
                            if (guestSnap.hasData) {
                              for (var doc in guestSnap.data!.docs) {
                                final data = doc.data() as Map<String, dynamic>;
                                final target = (data['target_leader'] ?? '').toString().trim().toUpperCase();
                                if (target.contains(currentLeader) || currentLeader.contains(target)) {
                                  guestCount++;
                                }
                              }
                            }

                            int dispCount = 0;
                            if (dispSnap.hasData) {
                              for (var doc in dispSnap.data!.docs) {
                                final data = doc.data() as Map<String, dynamic>;
                                final target = (data['target_leader'] ?? '').toString().trim().toUpperCase();
                                if (target.contains(currentLeader) || currentLeader.contains(target)) {
                                  dispCount++;
                                }
                              }
                            }

                            int facilityCount = facilitySnap.hasData ? facilitySnap.data!.docs.length : 0;

                            return Column(
                              children: [
                                Row(
                                  children: [
                                    _buildStatCard(
                                      'Total Agenda', 
                                      agendaCount.toString(), 
                                      Icons.event, 
                                      Colors.blue,
                                      () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (context) => PimpinanAgendaView(leaderName: widget.leaderName)),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 12),
                                    _buildStatCard(
                                      'Buku Tamu', 
                                      guestCount.toString(), 
                                      Icons.book, 
                                      Colors.green,
                                      () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (context) => PimpinanGuestView(leaderName: widget.leaderName)),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _buildStatCard(
                                      'Disposisi Surat', 
                                      dispCount.toString(), 
                                      Icons.mail, 
                                      Colors.orange,
                                      () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (context) => PimpinanDispositionView(leaderName: widget.leaderName)),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 12),
                                    _buildStatCard(
                                      'Fasilitas & Ruang', 
                                      facilityCount.toString(), 
                                      Icons.meeting_room, 
                                      Colors.purple,
                                      () {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (context) => PimpinanFacilityView(leaderName: widget.leaderName)),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                const Divider(height: 30),
                                const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Agenda Terbaru',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                leaderAgendas.isEmpty
                                    ? const Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: Center(child: Text('Belum ada agenda terjadwal.')),
                                      )
                                    : ListView.builder(
                                        itemCount: leaderAgendas.length > 3 ? 3 : leaderAgendas.length,
                                        shrinkWrap: true,
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemBuilder: (context, index) {
                                          final agenda = leaderAgendas[index];
                                          return Card(
                                            margin: const EdgeInsets.only(bottom: 8),
                                            child: ListTile(
                                              leading: const Icon(Icons.event, color: AppConstants.primaryColor),
                                              title: Text(agenda.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                              subtitle: Text('Lokasi: ${agenda.location}\nWaktu: ${agenda.date} | ${agenda.time}'),
                                              isThreeLine: true,
                                            ),
                                          );
                                        },
                                      ),
                              ],
                            );
                          },
                        );
                      },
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 12),
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}