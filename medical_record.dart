// models/medical_record.dart
class MedicalRecord {
  final int id;
  final int petId;
  final int appointmentId;
  final int serviceId;
  final String? doctorName;
  final String? diagnosis;
  final String? treatment;
  final String? notes;
  final String? createdAt;

  // Additional fields from JOIN
  final String? petName;
  final int? ownerId; // ADD THIS - from pets.owner_id
  final String? ownerName;
  final String? serviceName;
  final int? userId; // ADD THIS - from appointments.user_id

  MedicalRecord({
    required this.id,
    required this.petId,
    required this.appointmentId,
    required this.serviceId,
    this.doctorName,
    this.diagnosis,
    this.treatment,
    this.notes,
    this.createdAt,
    this.petName,
    this.ownerId, // ADD THIS
    this.ownerName,
    this.serviceName,
    this.userId, // ADD THIS
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      id: json['id'],
      petId: json['pet_id'],
      appointmentId: json['appointment_id'],
      serviceId: json['service_id'],
      doctorName: json['doctor_name'],
      diagnosis: json['diagnosis'],
      treatment: json['treatment'],
      notes: json['notes'],
      createdAt: json['created_at'],
      petName: json['pet_name'],
      ownerId: json['owner_id'], // ADD THIS
      ownerName: json['owner_name'],
      serviceName: json['service_name'],
      userId: json['user_id'], // ADD THIS
    );
  }
}
