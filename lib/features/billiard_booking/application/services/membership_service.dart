import 'dart:convert';
import 'package:http/http.dart' as http;

class MembershipData {
  final int id;
  final int userId;
  final String level;
  final int poin;
  final int diskonPersen;
  final String tanggalBerakhir;
  final String namaLengkap;

  const MembershipData({
    required this.id,
    required this.userId,
    required this.level,
    required this.poin,
    required this.diskonPersen,
    required this.tanggalBerakhir,
    required this.namaLengkap,
  });
}

class MembershipService {
  static const String baseUrl =
      'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  List<Map<String, dynamic>> _extractList(dynamic body) {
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

  Map<String, dynamic> _extractMap(dynamic body) {
    if (body is Map && body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    if (body is Map) return Map<String, dynamic>.from(body);
    return {};
  }

  Future<List<Map<String, dynamic>>> _getList(String endpoint) async {
    final response =
        await http.get(Uri.parse('$baseUrl/$endpoint'), headers: _headers);
    if (response.statusCode == 200) {
      return _extractList(jsonDecode(response.body));
    }
    throw Exception('Gagal memuat /$endpoint (${response.statusCode})');
  }

  Future<String> _getNama(int userId) async {
    try {
      final users = await _getList('users');
      for (final u in users) {
        if ('${u['id']}' == '$userId' || '${u['id_users']}' == '$userId') {
          final nama = '${u['nama_lengkap'] ?? ''}'.trim();
          if (nama.isNotEmpty && nama != 'null') return nama;
        }
      }
    } catch (_) {}
    return 'Member Billiardz';
  }

  MembershipData _toData(Map<String, dynamic> m, String nama) {
    return MembershipData(
      id: int.tryParse('${m['id']}') ?? 0,
      userId: int.tryParse('${m['user_id']}') ?? 0,
      level: '${m['level'] ?? 'Silver'}',
      poin: int.tryParse('${m['poin']}') ?? 0,
      diskonPersen: int.tryParse('${m['diskon_persen']}') ?? 0,
      tanggalBerakhir: '${m['tanggal_berakhir'] ?? ''}',
      namaLengkap: nama,
    );
  }

  /// Mengembalikan null jika user belum punya membership.
  Future<MembershipData?> getMembership(int userId) async {
    final list = await _getList('membership');
    final cocok =
        list.where((m) => '${m['user_id']}' == '$userId').toList();
    if (cocok.isEmpty) return null;
    final nama = await _getNama(userId);
    return _toData(cocok.last, nama);
  }

  Future<MembershipData> createMembership(int userId) async {
    final berakhir = DateTime.now().add(const Duration(days: 365));
    final response = await http.post(
      Uri.parse('$baseUrl/membership'),
      headers: _headers,
      body: jsonEncode({
        'user_id': userId,
        'level': 'Silver',
        'poin': 0,
        'diskon_persen': 5,
        'tanggal_berakhir': berakhir.toIso8601String().substring(0, 10),
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final nama = await _getNama(userId);
      final data = _extractMap(jsonDecode(response.body));
      return _toData(data, nama);
    }
    throw Exception(
        'Gagal membuat membership (${response.statusCode}): ${response.body}');
  }

  Future<MembershipData> updateMembership(
    MembershipData current, {
    String? level,
    int? poin,
    int? diskonPersen,
  }) async {
    final body = {
      'user_id': current.userId,
      'level': level ?? current.level,
      'poin': poin ?? current.poin,
      'diskon_persen': diskonPersen ?? current.diskonPersen,
      'tanggal_berakhir': current.tanggalBerakhir.length >= 10
          ? current.tanggalBerakhir.substring(0, 10)
          : current.tanggalBerakhir,
    };
    final response = await http.put(
      Uri.parse('$baseUrl/membership/${current.id}'),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return MembershipData(
        id: current.id,
        userId: current.userId,
        level: '${body['level']}',
        poin: body['poin'] as int,
        diskonPersen: body['diskon_persen'] as int,
        tanggalBerakhir: '${body['tanggal_berakhir']}',
        namaLengkap: current.namaLengkap,
      );
    }
    throw Exception(
        'Gagal update membership (${response.statusCode}): ${response.body}');
  }
}