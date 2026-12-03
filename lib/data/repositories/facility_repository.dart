import 'package:cloud_firestore/cloud_firestore.dart';

class FacilityRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mengambil data fasilitas
  Stream<QuerySnapshot> getFacilitiesStream() {
    return _firestore.collection('facilities').snapshots();
  }

  // Mengambil data peminjaman fasilitas
  Stream<QuerySnapshot> getBookingsStream() {
    return _firestore.collection('facility_bookings').orderBy('bookingDate', descending: true).snapshots();
  }

  // Menambah peminjaman fasilitas
  Future<void> bookFacility({
    required String facilityName,
    required String borrowerName,
    required String department,
    required String bookingDate,
    required String notes,
  }) async {
    await _firestore.collection('facility_bookings').add({
      'facilityName': facilityName,
      'borrowerName': borrowerName,
      'department': department,
      'bookingDate': bookingDate,
      'notes': notes,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Update status peminjaman (Disetujui/Ditolak)
  Future<void> updateBookingStatus(String id, String status) async {
    await _firestore.collection('facility_bookings').doc(id).update({'status': status});
  }
}