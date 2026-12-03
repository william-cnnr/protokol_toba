import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../data/models/facility_model.dart';
import '../../data/models/facility_booking_model.dart';
import '../widgets/app_sidebar.dart';

class AjudanFacilityView extends StatefulWidget {
  final String currentRole;
  final String? leaderName;
  final String? userName;
  final String? username;
  final String? userId;

  const AjudanFacilityView({
    super.key, 
    this.currentRole = 'Ajudan',
    this.leaderName,
    this.userName,
    this.username,
    this.userId,
  });

  @override
  State<AjudanFacilityView> createState() => _AjudanFacilityViewState();
}

class _AjudanFacilityViewState extends State<AjudanFacilityView> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fungsi Dialog Tambah / Edit Fasilitas (CRUD)
  void _showFacilityFormDialog({FacilityModel? facility}) {
    final isEditing = facility != null;
    final nameController = TextEditingController(text: isEditing ? facility.name : '');
    final descController = TextEditingController(text: isEditing ? facility.description : '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isEditing ? 'Edit Fasilitas / Ruangan' : 'Tambah Fasilitas / Ruangan Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Fasilitas / Ruangan *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Deskripsi / Lokasi', border: OutlineInputBorder()),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
            onPressed: () async {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama fasilitas wajib diisi!')),
                );
                return;
              }

              try {
                if (isEditing) {
                  await _firestore.collection('facilities').doc(facility.id).update({
                    'name': nameController.text.trim(),
                    'description': descController.text.trim(),
                  });
                } else {
                  await _firestore.collection('facilities').add({
                    'name': nameController.text.trim(),
                    'description': descController.text.trim(),
                    'status': 'Tersedia',
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                }

                if (!mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isEditing ? 'Fasilitas berhasil diperbarui!' : 'Fasilitas baru berhasil ditambahkan!')),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal menyimpan fasilitas: $e')),
                );
              }
            },
            child: Text(isEditing ? 'Simpan Perubahan' : 'Tambah'),
          ),
        ],
      ),
    );
  }

  // Fungsi Hapus Fasilitas
  void _deleteFacility(String facilityId, String facilityName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Fasilitas'),
        content: Text('Apakah Anda yakin ingin menghapus "$facilityName"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('facilities').doc(facilityId).delete();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fasilitas berhasil dihapus')),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus fasilitas: $e')),
        );
      }
    }
  }

  void _showInstantBookingDialog(FacilityModel facility) {
    final borrowerController = TextEditingController(text: widget.userName ?? '');
    final deptController = TextEditingController(text: widget.currentRole);
    final purposeController = TextEditingController();

    String selectedDate = '7 September 2026';
    final dateController = TextEditingController(text: selectedDate);

    final List<String> hoursList = List.generate(24, (index) {
      final hourStr = index.toString().padLeft(2, '0');
      return '$hourStr:00';
    });

    String selectedStartTime = '08:00';
    String selectedEndTime = '10:00';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Booking: ${facility.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: TextEditingController(text: facility.name),
                  enabled: false,
                  decoration: const InputDecoration(labelText: 'Fasilitas / Ruangan'),
                ),
                TextField(controller: borrowerController, decoration: const InputDecoration(labelText: 'Nama Peminjam / Penanggung Jawab *')),
                TextField(controller: deptController, decoration: const InputDecoration(labelText: 'Bagian / Instansi')),
                
                const SizedBox(height: 12),
                const Text('Tanggal Pemakaian:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  onTap: () async {
                    final DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2026, 9, 7),
                      firstDate: DateTime(2025, 1, 1),
                      lastDate: DateTime(2030, 12, 31),
                    );
                    if (pickedDate != null) {
                      final months = [
                        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
                        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
                      ];
                      final formattedDate = '${pickedDate.day} ${months[pickedDate.month - 1]} ${pickedDate.year}';
                      setDialogState(() {
                        dateController.text = formattedDate;
                      });
                    }
                  },
                ),

                const SizedBox(height: 12),
                const Text('Jam Mulai:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: selectedStartTime,
                  decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                  items: hoursList.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedStartTime = val);
                  },
                ),

                const SizedBox(height: 12),
                const Text('Jam Selesai:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  value: selectedEndTime,
                  decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                  items: hoursList.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedEndTime = val);
                  },
                ),

                const SizedBox(height: 12),
                TextField(controller: purposeController, decoration: const InputDecoration(labelText: 'Keperluan / Kegiatan'), maxLines: 2),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryColor, foregroundColor: Colors.white),
              onPressed: () async {
                if (borrowerController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama peminjam wajib diisi!')),
                  );
                  return;
                }

                try {
                  await _firestore.collection('facility_bookings').add({
                    'facilityName': facility.name,
                    'borrowerName': borrowerController.text.trim(),
                    'department': deptController.text.trim().isEmpty ? '-' : deptController.text.trim(),
                    'startDate': dateController.text,
                    'startTime': selectedStartTime,
                    'endTime': selectedEndTime,
                    'purpose': purposeController.text.trim().isEmpty ? 'Kegiatan Pimpinan' : purposeController.text.trim(),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Fasilitas & Ruangan'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Tombol tambah fasilitas baru (CRUD) untuk semua user
          IconButton(
            icon: const Icon(Icons.add_business),
            tooltip: 'Tambah Fasilitas',
            onPressed: () => _showFacilityFormDialog(),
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
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('facilities').snapshots(),
        builder: (context, facilitySnapshot) {
          if (facilitySnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!facilitySnapshot.hasData || facilitySnapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Belum ada data fasilitas atau ruangan.'),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => _showFacilityFormDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Fasilitas Baru'),
                  ),
                ],
              ),
            );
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
                              Row(
                                children: [
                                  Chip(
                                    label: Text(isBooked ? 'Sedang Digunakan' : 'Tersedia', style: const TextStyle(color: Colors.white, fontSize: 10)),
                                    backgroundColor: statusColor,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const SizedBox(width: 4),
                                  // Tombol Edit Fasilitas
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18, color: Colors.blue),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(4),
                                    onPressed: () => _showFacilityFormDialog(facility: fac),
                                    tooltip: 'Edit Fasilitas',
                                  ),
                                  // Tombol Hapus Fasilitas
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(4),
                                    onPressed: () => _deleteFacility(fac.id, fac.name),
                                    tooltip: 'Hapus Fasilitas',
                                  ),
                                ],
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
                                  Text('Waktu: ${activeBooking.startDate} | Jam: ${activeBooking.startTime} - ${activeBooking.endTime}', style: const TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  label: const Text('Booking Sekarang'),
                                ),
                                const Text('Realtime Ready', style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w500)),
                              ] else ...[
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  onPressed: activeBooking != null ? () => _releaseFacility(fac, activeBooking!.id ?? '') : null,
                                  icon: const Icon(Icons.lock_open, size: 16),
                                  label: const Text('Selesaikan / Lepas'),
                                ),
                                const Text('Sedang Dibooking', style: TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.w500)),
                              ],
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
    );
  }
}