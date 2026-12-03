class AgendaModel {
  final String id;
  final String title;
  final String date;
  final String time;
  final String location;
  final String leader;
  final String status;
  final String companion;   // Tambahkan baris ini
  final String speechText;  // Tambahkan baris ini

  AgendaModel({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.leader,
    required this.status,
    this.companion = '-',    // Tambahkan parameter ini
    this.speechText = '-',   // Tambahkan parameter ini
  });

  factory AgendaModel.fromMap(Map<String, dynamic> map, String documentId) {
    return AgendaModel(
      id: documentId,
      title: map['title'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      location: map['location'] ?? '',
      leader: map['leader'] ?? '',
      status: map['status'] ?? 'Terjadwal',
      companion: map['companion'] ?? '-',   // Parsing data dari Firebase
      speechText: map['speechText'] ?? '-', // Parsing data dari Firebase
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'date': date,
      'time': time,
      'location': location,
      'leader': leader,
      'status': status,
      'companion': companion,
      'speechText': speechText,
    };
  }
}