class FacilityBookingModel {
  final String? id;
  final String facilityName;
  final String borrowerName;
  final String department;
  final String startDate;
  final String startTime;
  final String endTime;
  final String purpose;
  final String status;

  FacilityBookingModel({
    this.id,
    required this.facilityName,
    required this.borrowerName,
    required this.department,
    required this.startDate,
    required this.startTime,
    required this.endTime,
    required this.purpose,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'facilityName': facilityName,
      'borrowerName': borrowerName,
      'department': department,
      'startDate': startDate,
      'startTime': startTime,
      'endTime': endTime,
      'purpose': purpose,
      'status': status,
    };
  }

  factory FacilityBookingModel.fromMap(Map<String, dynamic> map) {
    return FacilityBookingModel(
      id: map['id']?.toString(),
      facilityName: map['facilityName'] ?? '',
      borrowerName: map['borrowerName'] ?? '',
      department: map['department'] ?? '',
      startDate: map['startDate'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      purpose: map['purpose'] ?? '',
      status: map['status'] ?? 'Pending',
    );
  }
}