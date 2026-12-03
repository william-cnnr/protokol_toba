import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/facility_model.dart';
import '../../data/models/facility_booking_model.dart';
import '../widgets/app_sidebar.dart';

class FacilityManageView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;

  const FacilityManageView({super.key, this.currentRole = 'Bagian Umum', this.leaderName});

  @override
  State<FacilityManageView> createState() => _FacilityManageViewState();
}

class _FacilityManageViewState extends State<FacilityManageView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _showInstantBookingDialog(FacilityModel facility) {
    final borrowerController = TextEditingController();
    final deptController = TextEditingController(text: widget.currentRole);
    final dateController = TextEditingController();
    final startTimeController = TextEditingController();
    final endTimeController = TextEditingController();
    final purposeController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Booking Instant: ${facility.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: TextEditingController(text: facility.name),
                enabled: false,
                decoration: const InputDecoration(labelText: 'Fasilitas / Ruangan'),
              ),
              TextField(controller: borrowerController, decoration: const InputDecoration(labelText: 'Nama Peminjam / Penanggung Jawab *')),
              TextField(controller: deptController, decoration: const InputDecoration(labelText: 'Bagian / Instansi')),
              TextField(controller: dateController, decoration: const InputDecoration(labelText: 'Tanggal (Cth: 10 Okt 2026) *')),
              Row(
                children: [
                  Expanded(
                    child: TextField(controller: startTimeController, decoration: const InputDecoration(labelText: 'Jam Mulai (08:00) *')),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(controller: endTimeController, decoration: const InputDecoration(labelText: 'Jam Selesai (10:00) *')),
                  ),
                ],
              ),
              TextField(controller: purposeController, decoration: const InputDecoration(labelText: 'Keperluan / Kegiatan'), maxLines: 2),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
            onPressed: () async {
              if (borrowerController.text.trim().isEmpty || 
                  dateController.text.trim().isEmpty || 
                  startTimeController.text.trim().isEmpty || 
                  endTimeController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Semua field tanggal, jam, dan peminjam wajib diisi!')),
                );
                return;
              }

              try {
                await _firestore.collection('facility_bookings').add({
                  'facilityName': facility.name,
                  'borrowerName': borrowerController.text.trim(),
                  'department': deptController.text.trim().isEmpty ? '-' : deptController.text.trim(),
                  'startDate': dateController.text.trim(),
                  'startTime': startTimeController.text.trim(),
                  'endTime': endTimeController.text.trim(),
                  'purpose': purposeController.text.trim().isEmpty ? '-' : purposeController.text.trim(),
                  'status': 'Disetujui',
                  'createdAt': FieldValue.serverTimestamp(),
                });

                await _firestore.collection('facilities').doc(facility.id).update({
                  'status': 'Digunakan',
                });

                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ruangan berhasil dibooking secara realtime!')),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal melakukan booking: $e')),
                );
              }
            },
            child: const Text('Konfirmasi Booking'),
          ),
        ],
      ),
    );
  }

  void _releaseFacility(FacilityModel facility, String bookingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan / Batalkan Pemakaian'),
        content: const Text('Apakah pemakaian ruangan sudah selesai dan ingin dikembalikan menjadi tersedia?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya, Selesai', style: TextStyle(color: Colors.green))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('facility_bookings').doc(bookingId).update({'status': 'Selesai'});
        await _firestore.collection('facilities').doc(facility.id).update({'status': 'Tersedia'});

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ruangan kini kembali tersedia')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal melepaskan ruangan: $e')),
        );
      }
    }
  }

  void _showFacilityForm({FacilityModel? facility}) {
    final nameController = TextEditingController(text: facility?.name ?? '');
    final descController = TextEditingController(text: facility?.description ?? '');
    String status = facility?.status ?? 'Tersedia';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(facility == null ? 'Tambah Fasilitas & Ruangan' : 'Edit Fasilitas & Ruangan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nama Fasilitas / Ruangan')),
                const SizedBox(height: 10),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Deskripsi / Lokasi'), maxLines: 2),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: ['Tersedia', 'Digunakan', 'Perbaikan'].map((s) {
                    return DropdownMenuItem(value: s, child: Text(s));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        status = val;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
              onPressed: () async {
                if (nameController.text.trim().isEmpty) return;

                try {
                  if (facility == null) {
                    await _firestore.collection('facilities').add({
                      'name': nameController.text.trim(),
                      'description': descController.text.trim(),
                      'status': status,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  } else {
                    await _firestore.collection('facilities').doc(facility.id).update({
                      'name': nameController.text.trim(),
                      'description': descController.text.trim(),
                      'status': status,
                    });
                  }

                  if (!mounted) return;
                  Navigator.pop(context);
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan fasilitas: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteFacility(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Fasilitas'),
        content: const Text('Apakah Anda yakin ingin menghapus fasilitas ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('facilities').doc(id).delete();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus fasilitas: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Fasilitas & Ruangan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: AppSidebar(currentRole: widget.currentRole, leaderName: widget.leaderName),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('facilities').snapshots(),
        builder: (context, facilitySnapshot) {
          if (facilitySnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!facilitySnapshot.hasData || facilitySnapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Belum ada data fasilitas atau ruangan.'));
          }

          final facilities = facilitySnapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return FacilityModel(
              id: doc.id,
              name: data['name'] ?? '',
              description: data['description'] ?? '',
              status: data['status'] ?? 'Tersedia',
            );
          }).toList();

          return StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('facility_bookings').where('status', isEqualTo: 'Disetujui').snapshots(),
            builder: (context, bookingSnapshot) {
              final bookings = bookingSnapshot.hasData
                  ? bookingSnapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return FacilityBookingModel(
                        id: doc.id,
                        facilityName: data['facilityName'] ?? '',
                        borrowerName: data['borrowerName'] ?? '',
                        department: data['department'] ?? '',
                        startDate: data['startDate'] ?? '',
                        startTime: data['startTime'] ?? '',
                        endTime: data['endTime'] ?? '',
                        purpose: data['purpose'] ?? '',
                        status: data['status'] ?? 'Pending',
                      );
                    }).toList()
                  : <FacilityBookingModel>[];

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: facilities.length,
                itemBuilder: (context, index) {
                  final fac = facilities[index];
                  
                  FacilityBookingModel? activeBooking;
                  try {
                    activeBooking = bookings.firstWhere((b) => b.facilityName == fac.name);
                  } catch (_) {
                    activeBooking = null;
                  }

                  final isBooked = activeBooking != null || fac.status == 'Digunakan';
                  Color statusColor = isBooked ? Colors.orange : Colors.green;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(fac.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                              Chip(
                                label: Text(isBooked ? 'Sedang Digunakan' : 'Tersedia', style: const TextStyle(color: Colors.white, fontSize: 10)),
                                backgroundColor: statusColor,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(fac.description.isEmpty ? 'Tidak ada deskripsi' : fac.description),
                          if (isBooked && activeBooking != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Dipakai oleh: ${activeBooking.borrowerName} (${activeBooking.department})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  Text('Waktu: ${activeBooking.startDate} (${activeBooking.startTime} - ${activeBooking.endTime})', style: const TextStyle(fontSize: 12)),
                                  Text('Keperluan: ${activeBooking.purpose}', style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!isBooked) ...[
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppConstants.primaryColor,
                                        foregroundColor: Colors.white,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: () => _showInstantBookingDialog(fac),
                                      icon: const Icon(Icons.bolt, size: 16),
                                      label: const Text('Booking'),
                                    ),
                                  ] else ...[
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side: const BorderSide(color: Colors.red),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onPressed: activeBooking != null ? () => _releaseFacility(fac, activeBooking!.id ?? '') : null,
                                      icon: const Icon(Icons.lock_open, size: 16),
                                      label: const Text('Lepas'),
                                    ),
                                  ],
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.orange, size: 20),
                                    onPressed: () => _showFacilityForm(facility: fac),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                    onPressed: () => _deleteFacility(fac.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () => _showFacilityForm(),
      ),
    );
  }
}