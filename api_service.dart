// api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'models/user.dart';
import 'models/pet.dart';
import 'models/service.dart';
import 'models/appointment.dart';
import 'models/medical_record.dart';

class ApiService {
  // IMPORTANT: change this to your PC IP or server IP when using emulator / real device
  // Example: 'http://192.168.1.20:3000/api'
  static const String _baseUrl = 'http://localhost:3000/api';

  // ---------- CURRENT USER / ROLE STATE ----------
  static int? _currentUserId;
  static String? _currentUserRole;

  static void setCurrentUser(int userId, String role) {
    _currentUserId = userId;
    _currentUserRole = role;
  }

  static void clearCurrentUser() {
    _currentUserId = null;
    _currentUserRole = null;
  }

  static int? get currentUserId => _currentUserId;
  static bool get isAdmin => _currentUserRole == 'admin';

  // ---------- AUTH ----------
  static Future<AppUser> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final user = AppUser.fromJson(jsonDecode(response.body));
      // set current user + role
      setCurrentUser(user.id, user.role);
      return user;
    } else {
      throw Exception(jsonDecode(response.body)['error'] ?? 'Login failed');
    }
  }

  static Future<AppUser> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode == 201) {
      final user = AppUser.fromJson(jsonDecode(response.body));
      // set current user + role
      setCurrentUser(user.id, user.role);
      return user;
    } else {
      throw Exception(jsonDecode(response.body)['error'] ?? 'Register failed');
    }
  }

  static Future<List<AppUser>> getAllUsers() async {
    final response = await http.get(Uri.parse('$_baseUrl/auth/users'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => AppUser.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  // ---------- SERVICES ----------
  static Future<List<ClinicService>> getServices() async {
    final response = await http.get(Uri.parse('$_baseUrl/services'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ClinicService.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load services');
    }
  }

  // ---------- PETS ----------
  /// Explicit: get pets for a given user (used on user side)
  // Get user's pets (for dropdown in booking)
  static Future<List<Pet>> getUserPets(int userId) async {
    final response = await http.get(Uri.parse('$_baseUrl/pets/user/$userId'));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Pet.fromJson(json)).toList();
    }
    throw Exception('Failed to fetch user pets');
  }

  /// Admin sees all pets; normal user sees only their own pets automatically
  static Future<List<Pet>> getAllPets() async {
    String url = '$_baseUrl/pets';

    // If NOT admin and we know current user -> filter by userId
    if (!isAdmin && _currentUserId != null) {
      url += '?userId=$_currentUserId';
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Pet.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load pets');
    }
  }

  // Add Pet
  static Future<Pet> createPet(Pet pet) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/pets'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(pet.toJson()),
    );
    if (response.statusCode == 201) {
      return Pet.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create pet');
  }

  static Future<Pet> updatePet(int id, Pet pet) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/pets/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(pet.toJson()),
    );
    if (response.statusCode == 200) {
      return Pet.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update pet');
    }
  }

  static Future<void> deletePet(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/pets/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete pet');
    }
  }

  // ---------- APPOINTMENTS ----------
  /// Explicit user appointments (used on user side screens)
  static Future<List<Appointment>> getUserAppointments(int userId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/appointments/user/$userId'),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Appointment.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  /// Admin sees all; normal user auto-filtered by their userId (if set)
  static Future<List<Appointment>> getAllAppointments() async {
    String url = '$_baseUrl/appointments';

    if (!isAdmin && _currentUserId != null) {
      url += '?userId=$_currentUserId';
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Appointment.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  // Create Appointment
  static Future<Appointment> createAppointment(Appointment appointment) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/appointments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(appointment.toJson()),
    );
    if (response.statusCode == 201) {
      return Appointment.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create appointment');
  }

  static Future<Appointment> updateAppointmentStatus(
    int id,
    String status,
  ) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/appointments/$id/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode == 200) {
      return Appointment.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update status');
    }
  }

  // ---------- MEDICAL RECORDS ----------
  static Future<List<MedicalRecord>> getMedicalRecordsForPet(int petId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/medical-records/pet/$petId'),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => MedicalRecord.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load medical records');
    }
  }

  /// Admin sees all records for a service; normal user filtered by their userId (if backend supports ?userId=)
  static Future<List<MedicalRecord>> getRecordsByService(int serviceId) async {
    String url = '$_baseUrl/medical-records/service/$serviceId';

    if (!isAdmin && _currentUserId != null) {
      url += '?userId=$_currentUserId';
    }

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => MedicalRecord.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load records by service');
    }
  }

  static Future<void> createMedicalRecord({
    required int appointmentId,
    String? doctorName,
    required String diagnosis,
    required String treatment,
    String? notes,
  }) async {
    final uri = Uri.parse('$_baseUrl/medical-records');

    final body = jsonEncode({
      'appointment_id': appointmentId,
      'doctor_name': doctorName,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'notes': notes,
    });

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create medical record: ${response.body}');
    }
  }
}
