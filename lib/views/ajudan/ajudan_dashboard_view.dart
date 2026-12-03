import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../widgets/app_sidebar.dart';
import 'add_agenda_view.dart';
import 'ajudan_disposition_view.dart';
import 'ajudan_facility_view.dart';
import 'ajudan_guest_book_view.dart';

class AjudanDashboardView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const AjudanDashboardView({
    super.key,
    this.currentRole = 'Ajudan',
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  State<AjudanDashboardView> createState() => _AjudanDashboardViewState();
}

class _AjudanDashboardViewState extends State<AjudanDashboardView> {
  // Fungsi dialog untuk membuat pengumuman khusus petinggi (menimpa yang lama, aktif 24 jam, langsung close)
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

                // 1. Langsung tutup dialog form secara otomatis
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);

                // 2. Hapus pengumuman lama agar hanya ada 1 pengumuman aktif (menimpa)
                final existingDocs = await firestore.collection('announcements').get();
                for (var doc in existingDocs.docs) {
                  await doc.reference.delete();
                }

                // 3. Simpan pengumuman baru ke Firestore
                final now = DateTime.now();
                final expiryDate = now.add(const Duration(days: 1)); // Kedaluwarsa dalam 1 hari

                await firestore.collection('announcements').add({
                  'title': titleController.text.trim(),
                  'content': contentController.text.trim(),
                  'senderName': widget.leaderName ?? widget.userName ?? 'Pimpinan',
                  'createdAt': Timestamp.fromDate(now),
                  'expiresAt': Timestamp.fromDate(expiryDate),
                });

                if (!mounted) return;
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
    final role = widget.currentRole.trim().toLowerCase();
    // Cek apakah user yang login merupakan role petinggi (pimpinan atau bupati)
    final bool isLeaderRole = role.contains('pimpinan') || role.contains('bupati');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Tombol buat pengumuman khusus petinggi di AppBar
          if (isLeaderRole)
            IconButton(
              icon: const Icon(Icons.campaign_outlined),
              tooltip: 'Buat Pengumuman',
              onPressed: _showCreateAnnouncementDialog,
            ),
        ],
      ),
      drawer: AppSidebar(
        currentRole: widget.currentRole,
        leaderName: widget.leaderName,
        userName: widget.userName,
        username: widget.username,
        userId: widget.userId,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Sambutan Ajudan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${widget.userName ?? "Ajudan"}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kelola agenda dan disposisi pimpinan dengan mudah di sini.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // SEKSI PENGUMUMAN AKTIF (Diperbaiki query-nya agar tampil meskipun jam/timestamp berbeda)
            const Text(
              'Pengumuman Pimpinan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('announcements')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: LinearProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Text(
                      'Tidak ada pengumuman aktif saat ini.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                // Filter secara lokal untuk memastikan pengumuman yang kedaluwarsa (expiresAt < now) tidak ditampilkan
                final now = DateTime.now();
                final announcements = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final expiresAtTimestamp = data['expiresAt'] as Timestamp?;
                  if (expiresAtTimestamp == null) return true;
                  return expiresAtTimestamp.toDate().isAfter(now);
                }).toList();

                if (announcements.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Text(
                      'Tidak ada pengumuman aktif saat ini.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: announcements.length,
                  itemBuilder: (context, index) {
                    final data = announcements[index].data() as Map<String, dynamic>;
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.campaign, color: Colors.orange, size: 32),
                        title: Text(
                          data['title'] ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(data['content'] ?? '-'),
                            const SizedBox(height: 6),
                            Text(
                              'Dari: ${data['senderName'] ?? "Pimpinan"}',
                              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            // Menu Utama Ajudan
            const Text(
              'Menu Ajudan & Protokol',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildMenuCard(
                  context,
                  'Tambah Agenda',
                  Icons.add_task,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddAgendaView(),
                    ),
                  ),
                ),
                _buildMenuCard(
                  context,
                  'Disposisi Surat',
                  Icons.mail_outline,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AjudanDispositionView(
                        currentRole: widget.currentRole,
                        leaderName: widget.leaderName,
                        userName: widget.userName,
                        username: widget.username,
                        userId: widget.userId,
                      ),
                    ),
                  ),
                ),
                _buildMenuCard(
                  context,
                  'Booking Fasilitas',
                  Icons.meeting_room_outlined,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AjudanFacilityView(
                        currentRole: widget.currentRole,
                        leaderName: widget.leaderName,
                        userName: widget.userName,
                        username: widget.username,
                        userId: widget.userId,
                      ),
                    ),
                  ),
                ),
                _buildMenuCard(
                  context,
                  'Buku Tamu',
                  Icons.book_online,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AjudanGuestBookView(
                        currentRole: widget.currentRole,
                        leaderName: widget.leaderName,
                        userName: widget.userName,
                        username: widget.username,
                        userId: widget.userId,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
      BuildContext context, String title, IconData icon, VoidCallback onTap) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: AppConstants.primaryColor),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}