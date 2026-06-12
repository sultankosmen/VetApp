import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/animal.dart';
import '../models/appointment.dart';
import '../models/vaccination.dart';

/// HTTP client for the veterinary clinic REST API.
class ApiService {
  // ---- SINGLETON YAPISI (LateInitializationError Hatasını Çözen Kısım) ----
  static final ApiService _instance = ApiService._internal();

  factory ApiService() {
    return _instance;
  }

  ApiService._internal()
      : _client = http.Client(),
        _baseUrl = 'http://localhost:5059/api'; 
        // NOT: Tarayıcıda 'localhost', tablette test ederken '192.168.1.105:5059/api' yapmalısın.
  // -----------------------------------------------------------------------

  // Testler veya özel durumlar için eski constructor yapısını da koruyoruz:
  ApiService.withClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? 'http://localhost:5059/api';

  final http.Client _client;
  final String _baseUrl;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// Decodes a JSON list response into model instances.
  List<T> _decodeList<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
    final dynamic decoded = jsonDecode(response.body);
    final List<dynamic> items;
    if (decoded is List) {
      items = decoded;
    } else if (decoded is Map<String, dynamic>) {
      items = decoded['data'] as List<dynamic>? ??
          decoded['items'] as List<dynamic>? ??
          [];
    } else {
      items = [];
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList();
  }

  T _decodeSingle<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
    final dynamic decoded = jsonDecode(response.body);
    final Map<String, dynamic> map;
    if (decoded is Map<String, dynamic>) {
      map = decoded.containsKey('data')
          ? decoded['data'] as Map<String, dynamic>
          : decoded;
    } else {
      throw ApiException(response.statusCode, 'Invalid response format');
    }
    return fromJson(map);
  }

  // --- Animals ---

  Future<List<Animal>> getAnimals() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/animals'),
      headers: _headers,
    );
    return _decodeList(response, Animal.fromJson);
  }

  Future<Animal> getAnimal(int id) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/animals/$id'),
      headers: _headers,
    );
    return _decodeSingle(response, Animal.fromJson);
  }

  // --- Appointments ---

  Future<List<Appointment>> getAppointments() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/appointments'),
      headers: _headers,
    );
    return _decodeList(response, Appointment.fromJson);
  }

  Future<Appointment> createAppointment(Appointment appointment) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl/appointments'),
      headers: _headers,
      body: jsonEncode(appointment.toJson()),
    );
    return _decodeSingle(response, Appointment.fromJson);
  }

  // --- Vaccinations ---

  Future<List<Vaccination>> getVaccinations() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/vaccinations'),
      headers: _headers,
    );
    return _decodeList(response, Vaccination.fromJson);
  }

  Future<List<Vaccination>> getVaccinationsByAnimal(int animalId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/vaccinations?animalId=$animalId'),
      headers: _headers,
    );
    return _decodeList(response, Vaccination.fromJson);
  }

  void dispose() => _client.close();
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}