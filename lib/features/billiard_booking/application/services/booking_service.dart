import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:billiardz/features/billiard_booking/domain/entities/booking_entity.dart';

class BookingService {
  static const String baseUrl =
      'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  List<dynamic> _extractList(dynamic body) {
    if (body is List) return body;
    if (body is Map && body['data'] is List) return body['data'] as List;
    return [];
  }

  Map<String, dynamic> _extractMap(dynamic body) {
    if (body is Map && body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    if (body is Map) return Map<String, dynamic>.from(body);
    return {};
  }

  // READ
  Future<List<BookingEntity>> getBookings() async {
    final response =
        await http.get(Uri.parse('$baseUrl/reservasi'), headers: _headers);

    if (response.statusCode == 200) {
      final list = _extractList(jsonDecode(response.body));
      return list
          .map((e) => BookingEntity.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    throw Exception('Gagal mengambil data booking (${response.statusCode})');
  }

  // CREATE
  Future<Map<String, dynamic>> createBooking({
    int? userId,
    required int mejaId,
    String? namaPemesan,
    required String jamMulai,
    required int durasiJam,
    required int totalHarga,
    String? metodePembayaran,
    String? catatan,
    String? tanggalMain,
  }) async {
    final tanggal =
        tanggalMain ?? DateTime.now().toIso8601String().substring(0, 10);

    final response = await http.post(
      Uri.parse('$baseUrl/reservasi'),
      headers: _headers,
      body: jsonEncode({
        'user_id': userId,
        'meja_id': mejaId,
        'tanggal_main': tanggal,
        'jam_mulai': jamMulai,
        'durasi_jam': durasiJam,
        'total_harga': totalHarga,
        'status': 'pending',
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _extractMap(jsonDecode(response.body));
    }
    throw Exception(
        'Gagal membuat booking (${response.statusCode}): ${response.body}');
  }

  // UPDATE (objek BookingEntity)
  Future<BookingEntity> updateBooking(BookingEntity booking) async {
    final response = await http.put(
      Uri.parse('$baseUrl/reservasi/${booking.id}'),
      headers: _headers,
      body: jsonEncode(booking.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return BookingEntity.fromJson(_extractMap(jsonDecode(response.body)));
    }
    throw Exception('Gagal mengubah booking (${response.statusCode})');
  }

  // UPDATE status saja (dipakai setelah pembayaran)
  Future<void> updateStatus({
    required Object id,
    required Map<String, dynamic> dataLengkap,
    required String status,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/reservasi/$id'),
      headers: _headers,
      body: jsonEncode({...dataLengkap, 'status': status}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
          'Gagal update status (${response.statusCode}): ${response.body}');
    }
  }

  // DELETE
  Future<void> deleteBooking(Object id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/reservasi/$id'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Gagal menghapus booking (${response.statusCode})');
    }
  }

  // MEJA
  Future<List<dynamic>> getMeja() async {
    final response =
        await http.get(Uri.parse('$baseUrl/meja'), headers: _headers);

    if (response.statusCode == 200) {
      return _extractList(jsonDecode(response.body));
    }
    throw Exception('Gagal mengambil data meja (${response.statusCode})');
  }
}