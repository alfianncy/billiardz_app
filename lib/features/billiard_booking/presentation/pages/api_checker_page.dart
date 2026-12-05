import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../application/services/auth_service.dart'; // berisi DioClient

/// Halaman sementara untuk mengecek koneksi ke API dosen.
/// Menekan satu tombol akan mengetes semua resource dan menampilkan
/// status, jumlah data, nama field, dan contoh isi data pertama.
///
/// Letakkan di: lib/features/billiard_booking/presentation/pages/api_checker_page.dart

/// Hasil tes untuk satu resource.
class _HasilTes {
  final String resource;
  final bool berhasil;
  final String ringkasan;
  final String contohData;

  const _HasilTes({
    required this.resource,
    required this.berhasil,
    required this.ringkasan,
    required this.contohData,
  });
}

class ApiCheckerPage extends StatefulWidget {
  const ApiCheckerPage({super.key});

  @override
  State<ApiCheckerPage> createState() => _ApiCheckerPageState();
}

class _ApiCheckerPageState extends State<ApiCheckerPage> {
  // Resource yang dibuat di API dosen.
  static const List<String> _daftarResource = [
    'users',
    'meja',
    'reservasi',
    'pembayaran',
    'membership',
    'booking',
    'perpanjangan',
  ];

  final List<_HasilTes> _hasil = [];
  bool _sedangTes = false;

  static const Color _brandBlue = Color(0xFF0A14E6);
  static const Color _textPrimary = Color(0xFF111318);
  static const Color _textSecondary = Color(0xFF5D6475);
  static const Color _borderLight = Color(0xFFE3E7F2);

  // ------------------------------------------------------------
  // Tes semua resource satu per satu.
  // ------------------------------------------------------------
  Future<void> _tesSemua() async {
    setState(() {
      _sedangTes = true;
      _hasil.clear();
    });

    for (final nama in _daftarResource) {
      final hasil = await _tesSatu(nama);
      if (!mounted) return;
      setState(() => _hasil.add(hasil));
    }

    if (mounted) {
      setState(() => _sedangTes = false);
    }
  }

  // ------------------------------------------------------------
  // Tes satu resource: panggil GET /nama-resource.
  // ------------------------------------------------------------
  Future<_HasilTes> _tesSatu(String nama) async {
    try {
      final respon = await DioClient.dio.get('/$nama');
      final data = respon.data;

      // API bisa mengirim daftar langsung, atau dibungkus {"data": [...]}.
      List<dynamic> daftar = [];
      if (data is List) {
        daftar = data;
      } else if (data is Map && data['data'] is List) {
        daftar = data['data'] as List;
      } else if (data is Map) {
        // Bukan daftar: tampilkan isi apa adanya.
        return _HasilTes(
          resource: nama,
          berhasil: true,
          ringkasan: 'OK • kode ${respon.statusCode} • bentuk data: objek',
          contohData: _keTeks(data),
        );
      }

      if (daftar.isEmpty) {
        return _HasilTes(
          resource: nama,
          berhasil: true,
          ringkasan: 'OK • kode ${respon.statusCode} • 0 data (resource masih kosong)',
          contohData: '-',
        );
      }

      final pertama = daftar.first;
      String namaField = '-';
      if (pertama is Map) {
        namaField = pertama.keys.join(', ');
      }

      return _HasilTes(
        resource: nama,
        berhasil: true,
        ringkasan: 'OK • kode ${respon.statusCode} • ${daftar.length} data\nField: $namaField',
        contohData: _keTeks(pertama),
      );
    } on DioException catch (e) {
      return _HasilTes(
        resource: nama,
        berhasil: false,
        ringkasan: _jelaskanError(e),
        contohData: '-',
      );
    } catch (e) {
      return _HasilTes(
        resource: nama,
        berhasil: false,
        ringkasan: 'Error: $e',
        contohData: '-',
      );
    }
  }

  /// Mengubah data menjadi teks JSON yang rapi.
  /// Kolom kata sandi disensor supaya aman kalau di-screenshot.
  String _keTeks(dynamic data) {
    dynamic aman = data;
    if (data is Map) {
      final salinan = <String, dynamic>{};
      data.forEach((kunci, nilai) {
        final k = kunci.toString().toLowerCase();
        final rahasia = k.contains('pass') || k.contains('sandi');
        salinan[kunci.toString()] = rahasia ? '***' : nilai;
      });
      aman = salinan;
    }
    return const JsonEncoder.withIndent('  ').convert(aman);
  }

  /// Penjelasan error dalam bahasa yang mudah dipahami.
  String _jelaskanError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'GAGAL • koneksi terlalu lambat (timeout)';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'GAGAL • tidak bisa tersambung.\n'
          'Kalau dijalankan di Chrome, ini biasanya diblokir CORS. '
          'Coba jalankan di Windows atau emulator Android.';
    }

    final kode = e.response?.statusCode;
    if (kode == 404) {
      return 'GAGAL • 404: resource ini tidak ada. Cek nama resource di API dosen.';
    }
    if (kode != null) {
      return 'GAGAL • server menjawab kode $kode';
    }
    return 'GAGAL • ${e.message}';
  }

  // ------------------------------------------------------------
  // TAMPILAN
  // ------------------------------------------------------------
  Widget _buildKartuHasil(_HasilTes h) {
    final warna = h.berhasil ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                h.berhasil ? Icons.check_circle : Icons.error,
                color: warna,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '/${h.resource}',
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            h.ringkasan,
            style: const TextStyle(color: _textSecondary, fontSize: 12),
          ),
          if (h.contohData != '-') ...[
            const SizedBox(height: 8),
            const Text(
              'Contoh data pertama:',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7FC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                h.contohData,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Tes Koneksi API',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderLight),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alamat API',
                  style: TextStyle(
                    color: _textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                SelectableText(
                  DioClient.baseUrl,
                  style: TextStyle(color: _textPrimary, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _sedangTes ? null : _tesSemua,
              icon: _sedangTes
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.wifi_tethering),
              label: Text(
                _sedangTes ? 'Sedang mengetes...' : 'Tes Semua Resource',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ..._hasil.map(_buildKartuHasil),
        ],
      ),
    );
  }
}