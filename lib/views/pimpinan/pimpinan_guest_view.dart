import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/guest_model.dart';
import '../widgets/pimpinan_sidebar.dart';
import 'pimpinan_guest_detail_view.dart';

class PimpinanGuestView extends StatelessWidget {
  final String leaderName;

  const PimpinanGuestView({super.key, required this.leaderName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Tamu — $leaderName'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: PimpinanSidebar(leaderName: leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('guests')
            .where('target_leader', isEqualTo: leaderName)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada tamu atau audiensi untuk pimpinan ini.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // Mapping dokumen Firestore ke GuestModel
          final guests = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return GuestModel.fromMap({
              'id': doc.id,
              ...data,
            });
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: guests.length,
            itemBuilder: (context, index) {
              final g = guests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.book, color: AppConstants.primaryColor),
                  title: Text(g.guestName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Asal Instansi: ${g.representation}\n'
                    'Maksud: ${g.agendaPurpose}\n'
                    'Tanggal: ${g.visitDate}',
                  ),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(g.status, style: const TextStyle(fontSize: 10, color: Colors.white)),
                    backgroundColor: Colors.orange.shade700,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PimpinanGuestDetailView(guest: g),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}