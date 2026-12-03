import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../widgets/pimpinan_sidebar.dart';
import 'pimpinan_agenda_view.dart';
import 'pimpinan_disposition_view.dart';
import 'pimpinan_guest_view.dart';
import 'pimpinan_facility_view.dart';

class PimpinanRecapView extends StatelessWidget {
  final String leaderName;

  const PimpinanRecapView({super.key, required this.leaderName});

  @override
  Widget build(BuildContext context) {
    final currentLeader = leaderName.trim().toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text('Rekapitulasi Laporan — $leaderName'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: PimpinanSidebar(leaderName: leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('agendas').snapshots(),
        builder: (context, agendaSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('dispositions').snapshots(),
            builder: (context, dispSnap) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('guests').snapshots(),
                builder: (context, guestSnap) {
                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('facilities').snapshots(),
                    builder: (context, facilitySnap) {
                      
                      // Hitung total agenda berdasarkan filter pimpinan
                      int totalAgendas = 0;
                      if (agendaSnap.hasData) {
                        for (var doc in agendaSnap.data!.docs) {
                          final data = doc.data() as Map<String, dynamic>;
                          final target = (data['leader'] ?? '').toString().trim().toUpperCase();
                          if (target.contains(currentLeader) || currentLeader.contains(target)) {
                            totalAgendas++;
                          }
                        }
                      }

                      // Hitung total disposisi berdasarkan filter pimpinan
                      int totalDispositions = 0;
                      if (dispSnap.hasData) {
                        for (var doc in dispSnap.data!.docs) {
                          final data = doc.data() as Map<String, dynamic>;
                          final target = (data['target_leader'] ?? '').toString().trim().toUpperCase();
                          if (target.contains(currentLeader) || currentLeader.contains(target)) {
                            totalDispositions++;
                          }
                        }
                      }

                      // Hitung total tamu/audiensi berdasarkan filter pimpinan
                      int totalGuests = 0;
                      if (guestSnap.hasData) {
                        for (var doc in guestSnap.data!.docs) {
                          final data = doc.data() as Map<String, dynamic>;
                          final target = (data['target_leader'] ?? '').toString().trim().toUpperCase();
                          if (target.contains(currentLeader) || currentLeader.contains(target) || target.isEmpty) {
                            totalGuests++;
                          }
                        }
                      }

                      // Total fasilitas keseluruhan
                      int totalFacilities = facilitySnap.hasData ? facilitySnap.data!.docs.length : 0;

                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ListView(
                          children: [
                            _buildStatCard(
                              'Agenda Saya',
                              '$totalAgendas Kegiatan',
                              Icons.event,
                              Colors.blue,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PimpinanAgendaView(leaderName: leaderName),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildStatCard(
                              'Disposisi Surat Masuk',
                              '$totalDispositions Surat',
                              Icons.mail,
                              Colors.orange,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PimpinanDispositionView(leaderName: leaderName),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildStatCard(
                              'Buku Tamu / Audiensi',
                              '$totalGuests Tamu',
                              Icons.book,
                              Colors.green,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PimpinanGuestView(leaderName: leaderName),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildStatCard(
                              'Fasilitas & Ruang',
                              '$totalFacilities Fasilitas',
                              Icons.meeting_room,
                              Colors.purple,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PimpinanFacilityView(leaderName: leaderName),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    const SizedBox(height: 5),
                    Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}