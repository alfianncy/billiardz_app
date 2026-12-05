import 'dart:convert';
import 'package:http/http.dart' as http;

class MejaData {
  final int id;
  final String noMeja;
  final String tipeMeja;
  final int hargaPerJam;
  final String status;

  const MejaData({
    required this.id,
    required this.noMeja,
    required this.tipeMeja,
    required this.hargaPerJam,
    required this.status,
  });

  String get name => noMeja;
  String get nama => noMeja;
  String get type => tipeMeja;
  String get tipe => tipeMeja;
  int get price => hargaPerJam;
  int get harga => hargaPerJam;

  bool get tersedia {
    final s = status.toLowerCase();
    return s.contains('tersedia') || s == 'available' || s == 'kosong';
  }

  bool get isAvailable => tersedia;

  factory MejaData.fromJson(Map<String, dynamic> j) {
    return MejaData(
      id: int.tryParse('${j['id']}') ?? 0,
      noMeja: '${j['no_meja'] ?? ''}',
      tipeMeja: '${j['tipe_meja'] ?? ''}',
      hargaPerJam: int.tryParse('${j['harga_per_jam']}') ?? 0,
      status: '${j['status'] ?? ''}',
    );
  }
}

class MejaService {
  static const String baseUrl =
      'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  List<Map<String, dynamic>> _list(dynamic body) {
    List raw = [];
    if (body is List) {
      raw = body;
    } else if (body is Map && body['data'] is List) {
      raw = body['data'] as List;
    }
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<MejaData>> getMeja() async {
    final response = await http.get(
      Uri.parse('$baseUrl/meja'),
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      return _list(jsonDecode(response.body))
          .map(MejaData.fromJson)
          .toList();
    }
    throw Exception('Gagal memuat meja (${response.statusCode})');
  }

  Future<List<Map<String, dynamic>>> getReservasiRaw() async {
    final response = await http.get(
      Uri.parse('$baseUrl/reservasi'),
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      return _list(jsonDecode(response.body));
    }
    throw Exception('Gagal memuat reservasi (${response.statusCode})');
  }

  // Alias untuk pemanggilan lama
  Future<List<MejaData>> getTables() => getMeja();
  Future<List<MejaData>> fetchTables() => getMeja();
  Future<List<MejaData>> getAllMeja() => getMeja();
}