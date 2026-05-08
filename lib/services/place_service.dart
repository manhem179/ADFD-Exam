import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class Place {
  final int id;
  final String name;
  final String image;
  final bool isFavorite;

  Place({
    required this.id,
    required this.name,
    required this.image,
    this.isFavorite = false,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}

class PlaceService {
  static const String baseUrl = 'http://localhost:8080/api';
  String? authToken;

  PlaceService({this.authToken});

  void setAuthToken(String? token) {
    authToken = token;
  }

  Future<List<Place>> getAllPlaces() async {
    try {
      final headers = <String, String>{
        'Accept': 'application/json',
      };
      if (authToken != null && authToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${authToken!}';
      }

      final response = await http.get(
        Uri.parse('$baseUrl/places'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((place) => Place.fromJson(place)).toList();
      } else {
        throw Exception('Failed to load places: ${response.statusCode}');
      }
    } catch (e) {
      final err = e.toString();
      if (kIsWeb && err.contains('Failed to fetch')) {
        throw Exception('Error fetching places: Failed to fetch. Likely the backend at $baseUrl is not reachable or the request is blocked by CORS. If you run the app on Flutter Web, enable CORS on the server or use a proxy. Original error: $e');
      }
      if (err.contains('Connection refused') || err.contains('ECONNREFUSED')) {
        throw Exception('Error fetching places: Cannot connect to $baseUrl — is the backend running? Original: $e');
      }
      throw Exception('Error fetching places: $e');
    }
  }

  /// Simple diagnostic check for the server. Returns a human readable string.
  Future<String> diagnoseServer({Duration timeout = const Duration(seconds: 5)}) async {
    try {
      final headers = <String, String>{'Accept': 'application/json'};
      if (authToken != null && authToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer ${authToken!}';
      }
      final response = await http.get(Uri.parse('$baseUrl/places'), headers: headers).timeout(timeout);
      final bodySummary = response.body.length > 200 ? response.body.substring(0, 200) + '...' : response.body;
      return 'HTTP ${response.statusCode}: ${bodySummary}';
    } catch (e) {
      final err = e.toString();
      if (kIsWeb && err.contains('Failed to fetch')) {
        return 'Failed to fetch — likely CORS (blocked by browser) or server offline. If you run Flutter Web, enable CORS on the backend or use a dev proxy. Also ensure the server allows the Authorization header if you send a token.';
      }
      return 'Error: $err';
    }
  }
}
