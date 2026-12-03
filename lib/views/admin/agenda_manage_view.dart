import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/agenda_model.dart';
import '../widgets/app_sidebar.dart';
import '../ajudan/add_agenda_view.dart';
import '../ajudan/edit_agenda_view.dart';
import '../pimpinan/agenda_detail_view.dart';

class AgendaManageView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const AgendaManageView({
    super.key, 
    this.currentRole = 'Bagian Umum', 
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  State<AgendaManageView> createState() => _AgendaManageViewState();
}

class _AgendaManageViewState extends State<AgendaManageView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String searchQuery = '';
  String selectedFilterLeader = 'Semua';

  void _deleteAgenda(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Agenda'),
        content: const Text('Apakah Anda yakin ingin menghapus agenda pimpinan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('agendas').doc(id).delete();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Agenda berhasil dihapus')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus agenda: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Agenda Pimpinan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppSidebar(
        currentRole: widget.currentRole, 
        leaderName: widget.leaderName,
        userName: widget.userName,
        username: widget.username,
        userId: widget.userId,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari Judul atau Lokasi Kegiatan',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    setState(() {
                      searchQuery = val.toLowerCase();
                    });
                  },
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'BUPATI', 'WAKIL BUPATI', 'SEKDA', 'KETUA DPRD'].map((leader) {
                      final isSelected = selectedFilterLeader == leader;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(leader),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedFilterLeader = leader;
                            });
                          },
                          selectedColor: AppConstants.primaryColor,
                          labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('agendas').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Belum ada data agenda pimpinan.'));
                }

                final agendas = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return AgendaModel(
                    id: doc.id,
                    title: data['title'] ?? '',
                    date: data['date'] ?? '',
                    time: data['time'] ?? '',
                    location: data['location'] ?? '',
                    leader: data['leader'] ?? '',
                    status: data['status'] ?? 'Terjadwal',
                    companion: data['companion'] ?? '-',
                    speechText: data['speechText'] ?? '-',
                  );
                }).toList();

                final filteredAgendas = agendas.where((agenda) {
                  final matchesSearch = agenda.title.toLowerCase().contains(searchQuery) ||
                      agenda.location.toLowerCase().contains(searchQuery);
                  final matchesLeader = selectedFilterLeader == 'Semua' ||
                      agenda.leader.toUpperCase() == selectedFilterLeader.toUpperCase();
                  return matchesSearch && matchesLeader;
                }).toList();

                if (filteredAgendas.isEmpty) {
                  return const Center(child: Text('Agenda yang dicari tidak ditemukan.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredAgendas.length,
                  itemBuilder: (context, index) {
                    final agenda = filteredAgendas[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(agenda.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Pimpinan: ${agenda.leader}'),
                              Text('Tanggal: ${agenda.date} | ${agenda.time}'),
                              Text('Lokasi: ${agenda.location}'),
                              const SizedBox(height: 6),
                              Chip(
                                label: Text(agenda.status, style: const TextStyle(color: Colors.white, fontSize: 10)),
                                backgroundColor: agenda.status == 'Selesai' ? Colors.green : Colors.blue,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => EditAgendaView(agenda: agenda)),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteAgenda(agenda.id),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => AgendaDetailView(agenda: agenda)),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddAgendaView()),
          );
        },
      ),
    );
  }
}