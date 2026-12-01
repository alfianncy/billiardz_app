import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  // Ganti dengan Base URL API dari dosen
  static const String baseUrl = 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  final http.Client _client;
  String? _token;

  ApiClient({http.Client? client, String? token})
      : _client = client ?? http.Client(),
        _token = token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool withAuth = true,
  }) async {
    final response = await _client.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers(withAuth: withAuth),
    );
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers(withAuth: withAuth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _parseResponse(response);
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    dynamic body;
    if (response.body.isNotEmpty) {
      body = jsonDecode(response.body);
    }

    final Map<String, dynamic> decoded = body is Map<String, dynamic>
        ? body
        : <String, dynamic>{'data': body ?? []};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded['message']?.toString() ??
        'Request gagal (status: ${response.statusCode})';
    throw Exception(message);
  }
}