class DispositionModel {
  final String id;
  final String sender;
  final String subject;
  final String dateReceived;
  final String targetLeader;
  final String? note;

  DispositionModel({
    required this.id,
    required this.sender,
    required this.subject,
    required this.dateReceived,
    required this.targetLeader,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'subject': subject,
      'date_received': dateReceived,
      'target_leader': targetLeader,
      'note': note,
    };
  }

  factory DispositionModel.fromMap(Map<String, dynamic> map) {
    return DispositionModel(
      id: map['id']?.toString() ?? '',
      sender: map['sender']?.toString() ?? '',
      subject: map['subject']?.toString() ?? '',
      dateReceived: map['date_received']?.toString() ?? '',
      targetLeader: map['target_leader']?.toString() ?? '',
      note: map['note']?.toString(),
    );
  }
}