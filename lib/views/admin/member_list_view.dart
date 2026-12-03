import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../widgets/app_sidebar.dart';

class MemberListView extends StatelessWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const MemberListView({
    super.key,
    required this.currentRole,
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Anggota & Jabatan'),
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
        stream: FirebaseFirestore.instance.collection('users').orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada data anggota terdaftar.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          final members = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            itemBuilder: (context, index) {
              final data = members[index].data() as Map<String, dynamic>;
              final name = data['name'] ?? data['username'] ?? 'Tanpa Nama';
              final role = data['role'] ?? 'Anggota';
              final leader = data['leaderName'] ?? data['leader'] ?? '-';
              final usr = data['username'] ?? '-';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                    child: const Icon(Icons.person, color: AppConstants.primaryColor),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Username: $usr', style: const TextStyle(fontSize: 12)),
                      Text('Penanggung Jawab / Pimpinan: $leader', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: Chip(
                    label: Text(
                      role.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: AppConstants.primaryColor,
                    visualDensity: VisualDensity.compact,
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}