import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../widgets/app_sidebar.dart';
import 'agenda_manage_view.dart';
import 'disposition_view.dart';
import 'guest_book_view.dart';
import 'facility_manage_view.dart';

class RecapView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;

  const RecapView({super.key, this.currentRole = 'Bagian Umum', this.leaderName});

  @override
  State<RecapView> createState() => _RecapViewState();
}

class _RecapViewState extends State<RecapView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekapitulasi Laporan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppSidebar(currentRole: widget.currentRole, leaderName: widget.leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('agendas').snapshots(),
        builder: (context, agendaSnapshot) {
          final totalAgendas = agendaSnapshot.hasData ? agendaSnapshot.data!.docs.length : 0;

          return StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('dispositions').snapshots(),
            builder: (context, dispositionSnapshot) {
              final totalDispositions = dispositionSnapshot.hasData ? dispositionSnapshot.data!.docs.length : 0;

              return StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('guests').snapshots(),
                builder: (context, guestSnapshot) {
                  final totalGuests = guestSnapshot.hasData ? guestSnapshot.data!.docs.length : 0;

                  return StreamBuilder<QuerySnapshot>(
                    stream: _firestore.collection('facilities').snapshots(),
                    builder: (context, facilitySnapshot) {
                      final totalFacilities = facilitySnapshot.hasData ? facilitySnapshot.data!.docs.length : 0;

                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ListView(
                          children: [
                            _buildStatCard(
                              'Total Agenda Pimpinan',
                              '$totalAgendas Kegiatan',
                              Icons.event,
                              Colors.blue,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const AgendaManageView()),
                                );
                              },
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
                                  MaterialPageRoute(builder: (context) => const DispositionView()),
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
                                  MaterialPageRoute(builder: (context) => const GuestBookView()),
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
                                  MaterialPageRoute(builder: (context) => const FacilityManageView()),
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