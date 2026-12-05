import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  static const String baseUrl =
      'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, dynamic> _extractMap(dynamic body) {
    if (body is Map && body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    if (body is Map) return Map<String, dynamic>.from(body);
    return {};
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);

  Future<Map<String, dynamic>> createPayment({
    required int reservasiId,
    required String metodeBayar,
    required int jumlahBayar,
    String statusBayar = 'lunas',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/pembayaran'),
      headers: _headers,
      body: jsonEncode({
        'reservasi_id': reservasiId,
        'metode_bayar': metodeBayar,
        'jumlah_bayar': jumlahBayar,
        'tanggal_bayar': _today(),
        'status_bayar': statusBayar,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _extractMap(jsonDecode(response.body));
    }
    throw Exception(
        'Gagal membuat pembayaran (${response.statusCode}): ${response.body}');
  }

  Future<Map<String, dynamic>> createRiwayat({
    required int userId,
    required int mejaId,
    required int reservasiId,
    required String tanggalMain,
    required int durasiJam,
    required int totalBayar,
    required String metodeBayar,
    String status = 'selesai',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/riwayat'),
      headers: _headers,
      body: jsonEncode({
        'user_id': userId,
        'meja_id': mejaId,
        'reservasi_id': reservasiId,
        'tanggal_main': tanggalMain,
        'durasi_jam': durasiJam,
        'total_bayar': totalBayar,
        'metode_bayar': metodeBayar,
        'status': status,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _extractMap(jsonDecode(response.body));
    }
    throw Exception(
        'Gagal membuat riwayat (${response.statusCode}): ${response.body}');
  }
}