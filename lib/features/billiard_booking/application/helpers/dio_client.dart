import 'package:dio/dio.dart';

/// Pengaturan koneksi ke API (dipakai oleh semua service).
///
/// Letakkan di: lib/features/billiard_booking/application/services/dio_client.dart
class DioClient {
  // Alamat dasar API dari dosen.
  static const String baseUrl = 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  // Satu objek Dio yang dipakai bersama.
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,

      // PENTING: satuannya DETIK, bukan milidetik.
      // Sebelumnya hanya 20 milidetik, sehingga koneksi selalu dibatalkan.
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),

      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
}