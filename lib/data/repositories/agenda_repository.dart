import 'package:cloud_firestore/cloud_firestore.dart';

class AgendaRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mengambil semua agenda secara real-time
  Stream<QuerySnapshot> getAgendasStream() {
    return _firestore.collection('agendas').orderBy('date', descending: false).snapshots();
  }

  // Menambah agenda baru ke Firestore
  Future<void> addAgenda({
    required String title,
    required String description,
    required String date,
    required String time,
    required String location,
    required String leader,
    required String status,
  }) async {
    await _firestore.collection('agendas').add({
      'title': title,
      'description': description,
      'date': date,
      'time': time,
      'location': location,
      'leader': leader,
      'status': status,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Mengupdate agenda
  Future<void> updateAgenda(String id, Map<String, dynamic> data) async {
    await _firestore.collection('agendas').doc(id).update(data);
  }

  // Menghapus agenda
  Future<void> deleteAgenda(String id) async {
    await _firestore.collection('agendas').doc(id).delete();
  }
}