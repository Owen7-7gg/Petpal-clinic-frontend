// models/appointment.dart
class Appointment {
  final int? id;
  final int userId; // ADD THIS - the user who made the appointment
  final int petId;
  final int serviceId;
  final String appointmentTime;
  final String status;
  final String? createdAt;

  // Additional fields from JOIN
  final String? ownerName;
  final String? petName;
  final String? serviceName;

  Appointment({
    this.id,
    required this.userId, // ADD THIS
    required this.petId,
    required this.serviceId,
    required this.appointmentTime,
    required this.status,
    this.createdAt,
    this.ownerName,
    this.petName,
    this.serviceName,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      userId: json['user_id'], // ADD THIS
      petId: json['pet_id'],
      serviceId: json['service_id'],
      appointmentTime: json['appointment_time'],
      status: json['status'] ?? 'Pending',
      createdAt: json['created_at'],
      ownerName: json['owner_name'],
      petName: json['pet_name'],
      serviceName: json['service_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId, // ADD THIS
      'pet_id': petId,
      'service_id': serviceId,
      'appointment_time': appointmentTime,
      'status': status,
      'created_at': createdAt,
      'owner_name': ownerName,
      'pet_name': petName,
      'service_name': serviceName,
    };
  }
}
