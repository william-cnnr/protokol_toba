import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/facility_model.dart';
import '../widgets/pimpinan_sidebar.dart';
import 'pimpinan_facility_detail_view.dart';

class PimpinanFacilityView extends StatelessWidget {
  final String leaderName;

  const PimpinanFacilityView({super.key, required this.leaderName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Fasilitas & Ruangan — $leaderName'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: PimpinanSidebar(leaderName: leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('facilities').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada data fasilitas atau ruangan yang disinkronkan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // Mapping dokumen Firestore ke FacilityModel
          final facilities = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return FacilityModel.fromMap({
              'id': doc.id,
              ...data,
            });
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: facilities.length,
            itemBuilder: (context, index) {
              final item = facilities[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 2,
                child: ListTile(
                  leading: const Icon(Icons.meeting_room, color: AppConstants.primaryColor),
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Keterangan: ${item.description}'),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(item.status, style: const TextStyle(fontSize: 10, color: Colors.white)),
                    backgroundColor: item.status == 'Tersedia' || item.status == 'Siap Operasional' ? Colors.green : Colors.orange,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PimpinanFacilityDetailView(
                          facility: {
                            'name': item.name,
                            'description': item.description,
                            'status': item.status,
                          },
                        ),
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