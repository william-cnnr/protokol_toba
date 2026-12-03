import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../auth/login_view.dart';
import '../ajudan/ajudan_dashboard_view.dart';
import '../ajudan/ajudan_facility_view.dart';
import '../ajudan/ajudan_disposition_view.dart';
import '../ajudan/ajudan_guest_book_view.dart';
import '../ajudan/ajudan_recap_view.dart';
import '../admin/agenda_manage_view.dart';
import '../admin/member_list_view.dart';

class AppSidebar extends StatelessWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;    
  final String? username;    
  final String? userId;      

  const AppSidebar({
    super.key, 
    required this.currentRole, 
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  void _showCreateAnnouncementDialog(BuildContext context) {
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
                '* Pengumuman akan menimpa pengumuman sebelumnya dan hilang otomatis dalam 1 hari.',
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
                final firestore = FirebaseFirestore.instance;

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);

                final existingDocs = await firestore.collection('announcements').get();
                for (var doc in existingDocs.docs) {
                  await doc.reference.delete();
                }

                final now = DateTime.now();
                final expiryDate = now.add(const Duration(days: 1));

                await firestore.collection('announcements').add({
                  'title': titleController.text.trim(),
                  'content': contentController.text.trim(),
                  'senderName': leaderName ?? userName ?? 'Pimpinan',
                  'createdAt': Timestamp.fromDate(now),
                  'expiresAt': Timestamp.fromDate(expiryDate),
                });

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengumuman berhasil disiarkan!')),
                );
              } catch (e) {
                if (!context.mounted) return;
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
    final role = currentRole.trim().toLowerCase();
    final bool isUmumRole = role == 'bagian umum' || role == 'admin';
    final bool isLeaderRole = role == 'pimpinan' || role == 'bupati';

    final displayName = (userName != null && userName!.isNotEmpty) ? userName! : 'Pengguna OPD';
    final displayUsername = (username != null && username!.isNotEmpty) ? username! : '-';
    final displayId = (userId != null && userId!.isNotEmpty) ? userId! : '-';
    final displayRole = currentRole.toUpperCase();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppConstants.primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.account_circle, size: 40, color: Colors.white),
                const SizedBox(height: 6),
                Text(
                  displayName,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Username: $displayUsername (ID: $displayId)',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  'Jabatan: $displayRole',
                  style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          
          if (!isUmumRole) ...[
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Dashboard Utama'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AjudanDashboardView(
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
            
            if (isLeaderRole)
              ListTile(
                leading: const Icon(Icons.campaign, color: Colors.orange),
                title: const Text('Buat Pengumuman', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  _showCreateAnnouncementDialog(context);
                },
              ),

            ListTile(
              leading: const Icon(Icons.event_note),
              title: const Text('Agenda Resmi Pimpinan'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AgendaManageView(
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
            ListTile(
              leading: const Icon(Icons.meeting_room),
              title: const Text('Daftar Fasilitas & Ruangan'),
              onTap: () {
                Navigator.pushReplacement(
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
            ListTile(
              leading: const Icon(Icons.mail),
              title: const Text('Disposisi Surat Masuk'),
              onTap: () {
                Navigator.pushReplacement(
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
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('Buku Tamu Pimpinan'),
              onTap: () {
                Navigator.pushReplacement(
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
            ListTile(
              leading: const Icon(Icons.assessment),
              title: const Text('Rekapitulasi Laporan'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AjudanRecapView(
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
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Daftar Anggota & Jabatan'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MemberListView(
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

          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar (Logout)', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginView()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}