import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentSummary {
  final int reservasiId;
  final int? userId;
  final int mejaId;
  final String tanggalMain;
  final String jamMulai;
  final int durasiJam;
  final int totalHarga;
  final String statusReservasi;

  final String noMeja;
  final String tipeMeja;

  final String? pembayaranId;
  final String? metodeBayar;
  final int? jumlahBayar;
  final String? tanggalBayar;
  final String? statusBayar;

  const PaymentSummary({
    required this.reservasiId,
    required this.userId,
    required this.mejaId,
    required this.tanggalMain,
    required this.jamMulai,
    required this.durasiJam,
    required this.totalHarga,
    required this.statusReservasi,
    required this.noMeja,
    required this.tipeMeja,
    this.pembayaranId,
    this.metodeBayar,
    this.jumlahBayar,
    this.tanggalBayar,
    this.statusBayar,
  });
}

class PaymentSummaryService {
  static const String baseUrl =
      'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  static const Map<String, String> _headers = {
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

  Future<List<Map<String, dynamic>>> _getList(String endpoint) async {
    final response =
        await http.get(Uri.parse('$baseUrl/$endpoint'), headers: _headers);
    if (response.statusCode == 200) {
      return _extractList(jsonDecode(response.body));
    }
    throw Exception('Gagal memuat /$endpoint (${response.statusCode})');
  }

  Future<PaymentSummary> getSummary(int reservasiId) async {
    final reservasiList = await _getList('reservasi');
    Map<String, dynamic>? reservasi;
    for (final e in reservasiList) {
      if ('${e['id']}' == '$reservasiId') {
        reservasi = e;
        break;
      }
    }
    if (reservasi == null) {
      throw Exception('Reservasi #$reservasiId tidak ditemukan');
    }

    final mejaId = int.tryParse('${reservasi['meja_id']}') ?? 0;

    String noMeja = 'Meja $mejaId';
    String tipeMeja = '-';
    try {
      final mejaList = await _getList('meja');
      for (final m in mejaList) {
        if ('${m['id']}' == '$mejaId') {
          noMeja = '${m['no_meja'] ?? noMeja}';
          tipeMeja = '${m['tipe_meja'] ?? tipeMeja}';
          break;
        }
      }
    } catch (_) {}

    Map<String, dynamic>? bayar;
    try {
      final bayarList = await _getList('pembayaran');
      final cocok = bayarList
          .where((e) => '${e['reservasi_id']}' == '$reservasiId')
          .toList();
      if (cocok.isNotEmpty) bayar = cocok.last;
    } catch (_) {}

    return PaymentSummary(
      reservasiId: reservasiId,
      userId: int.tryParse('${reservasi['user_id']}'),
      mejaId: mejaId,
      tanggalMain: '${reservasi['tanggal_main'] ?? ''}',
      jamMulai: '${reservasi['jam_mulai'] ?? ''}',
      durasiJam: int.tryParse('${reservasi['durasi_jam']}') ?? 0,
      totalHarga: int.tryParse('${reservasi['total_harga']}') ?? 0,
      statusReservasi: '${reservasi['status'] ?? ''}',
      noMeja: noMeja,
      tipeMeja: tipeMeja,
      pembayaranId: bayar == null ? null : '${bayar['id']}',
      metodeBayar: bayar == null ? null : '${bayar['metode_bayar']}',
      jumlahBayar:
          bayar == null ? null : int.tryParse('${bayar['jumlah_bayar']}'),
      tanggalBayar: bayar == null ? null : '${bayar['tanggal_bayar']}',
      statusBayar: bayar == null ? null : '${bayar['status_bayar']}',
    );
  }
}