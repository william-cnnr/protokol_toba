import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../widgets/app_sidebar.dart';
import 'ajudan_guest_book_view.dart';
import 'ajudan_disposition_view.dart';
import 'ajudan_facility_view.dart';

class AjudanRecapView extends StatelessWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const AjudanRecapView({
    super.key, 
    this.currentRole = 'Ajudan', 
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekapitulasi Laporan (Ajudan)'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppSidebar(
        currentRole: currentRole,
        leaderName: leaderName,
        userName: userName,
        username: username,
        userId: userId,
      ),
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
                      
                      int totalAgendas = agendaSnap.hasData ? agendaSnap.data!.docs.length : 0;
                      int totalDispositions = dispSnap.hasData ? dispSnap.data!.docs.length : 0;
                      int totalGuests = guestSnap.hasData ? guestSnap.data!.docs.length : 0;
                      int totalFacilities = facilitySnap.hasData ? facilitySnap.data!.docs.length : 0;

                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ListView(
                          children: [
                            _buildStatCard(
                              'Total Agenda Pimpinan',
                              '$totalAgendas Kegiatan',
                              Icons.event,
                              Colors.blue,
                              () {},
                            ),
                            const SizedBox(height: 12),
                            _buildStatCard(
                              'Total Disposisi Surat',
                              '$totalDispositions Surat',
                              Icons.mail,
                              Colors.orange,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AjudanDispositionView(
                                      currentRole: currentRole,
                                      leaderName: leaderName,
                                      userName: userName,
                                      username: username,
                                      userId: userId,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildStatCard(
                              'Total Buku Tamu',
                              '$totalGuests Tamu',
                              Icons.book,
                              Colors.green,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AjudanGuestBookView(
                                      currentRole: currentRole,
                                      leaderName: leaderName,
                                      userName: userName,
                                      username: username,
                                      userId: userId,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildStatCard(
                              'Total Fasilitas & Ruang',
                              '$totalFacilities Fasilitas',
                              Icons.meeting_room,
                              Colors.purple,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AjudanFacilityView(
                                      currentRole: currentRole,
                                      leaderName: leaderName,
                                      userName: userName,
                                      username: username,
                                      userId: userId,
                                    ),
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