class GuestModel {
  final String id;
  final String guestName; // Nama Tamu / Instansi
  final String representation; // Mewakili / Instansi asal
  final String agendaPurpose; // Keperluan / MaksudAudiensi
  final String targetLeader; // Tujuan Menghadap (Bupati, Wakil Bupati, dll)
  final String visitDate; // Tanggal rencana berkunjung
  final String status; // Status: Menunggu, Diterima, Ditolak

  GuestModel({
    required this.id,
    required this.guestName,
    required this.representation,
    required this.agendaPurpose,
    required this.targetLeader,
    required this.visitDate,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'guest_name': guestName,
      'representation': representation,
      'agenda_purpose': agendaPurpose,
      'target_leader': targetLeader,
      'visit_date': visitDate,
      'status': status,
    };
  }

  factory GuestModel.fromMap(Map<String, dynamic> map) {
    return GuestModel(
      id: map['id'].toString(),
      guestName: map['guest_name'].toString(),
      representation: map['representation'].toString(),
      agendaPurpose: map['agenda_purpose'].toString(),
      targetLeader: map['target_leader'].toString(),
      visitDate: map['visit_date'].toString(),
      status: map['status'].toString(),
    );
  }
}