// lib/core/http_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class HttpClient {
  final http.Client _client;
  HttpClient([http.Client? client]) : _client = client ?? http.Client();

  /// Faz GET e retorna JSON como Map.
  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final res = await _client.get(uri);
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
    final Map<String, dynamic> jsonMap = jsonDecode(res.body) as Map<String, dynamic>;
    return jsonMap;
  }
}
