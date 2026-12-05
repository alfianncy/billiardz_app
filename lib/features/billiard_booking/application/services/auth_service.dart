import 'package:dio/dio.dart';

// ============================================================
// PENGATURAN KONEKSI KE API
// ============================================================
class DioClient {
  static const String baseUrl = 'https://apilearn.kaylabs.id/api/v1/p-10lb7nap';

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
}

// ============================================================
// LOGIN DAN REGISTRASI
// ============================================================
class AuthService {
  final Dio _dio = DioClient.dio;

  static const String _endpointUser = '/users';

  // ------------------------------------------------------------
  // LOGIN
  // ------------------------------------------------------------
  Future<Map<String, dynamic>> login({
    required String emailAtauHp,
    required String password,
  }) async {
    try {
      final semuaUser = await _ambilSemuaUser();

      final input = emailAtauHp.trim();
      final inputEmail = input.toLowerCase();
      final inputHp = _normalisasiHp(input);
      final sandiDiketik = password.trim();

      if (semuaUser.isEmpty) {
        throw Exception('Belum ada akun terdaftar, silakan daftar dulu');
      }

      for (final user in semuaUser) {
        if (user is! Map) continue;

        final email = (user['email'] ?? '').toString().trim().toLowerCase();
        final hpApi = _normalisasiHp(
            (user['no_hp'] ?? user['phone'] ?? '').toString());
        final sandiApi =
            (user['password'] ?? user['kata_sandi'] ?? '').toString().trim();

        final emailCocok = email.isNotEmpty && email == inputEmail;
        final hpCocok = inputHp.isNotEmpty && hpApi == inputHp;
        final sandiCocok = sandiApi == sandiDiketik;

        if ((emailCocok || hpCocok) && sandiCocok) {
          final hasil = Map<String, dynamic>.from(user);
          // Disediakan juga dengan nama 'name' agar kode lama tetap jalan.
          hasil['name'] ??= hasil['nama_lengkap'];
          return hasil;
        }
      }

      throw Exception('Email/No. WhatsApp atau kata sandi salah');
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  // ------------------------------------------------------------
  // REGISTRASI
  // ------------------------------------------------------------
  Future<Map<String, dynamic>> register({
    required String nama,
    required String noHp,
    required String email,
    required String password,
  }) async {
    try {
      final semuaUser = await _ambilSemuaUser();
      final emailBaru = email.trim().toLowerCase();
      final hpBaru = _normalisasiHp(noHp);

      for (final user in semuaUser) {
        if (user is! Map) continue;

        final emailLama = (user['email'] ?? '').toString().trim().toLowerCase();
        if (emailLama == emailBaru) {
          throw Exception('Email sudah terdaftar, silakan masuk');
        }

        final hpLama = _normalisasiHp(
            (user['no_hp'] ?? user['phone'] ?? '').toString());
        if (hpBaru.isNotEmpty && hpLama == hpBaru) {
          throw Exception('No. WhatsApp sudah terdaftar, silakan masuk');
        }
      }

      final sekarang = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll('T', ' ');

      final respon = await _dio.post(
        _endpointUser,
        data: {
          'nama_lengkap': nama.trim(),
          'no_hp': noHp.trim(),
          'email': email.trim(),
          'password': password.trim(),
          'role': 'member',
          'status': 'aktif',
          'created_at': sekarang,
        },
      );

      var data = respon.data;
      if (data is Map && data['data'] is Map) data = data['data'];
      if (data is Map) {
        final hasil = Map<String, dynamic>.from(data);
        hasil['name'] ??= hasil['nama_lengkap'];
        return hasil;
      }
      return {};
    } on DioException catch (e) {
      throw Exception(_pesanError(e));
    }
  }

  // ------------------------------------------------------------
  // FUNGSI BANTU
  // ------------------------------------------------------------

  Future<List<dynamic>> _ambilSemuaUser() async {
    final respon = await _dio.get(_endpointUser);
    final data = respon.data;

    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'] as List;
    return [];
  }

  /// 0812..., +62812..., 62812... dianggap sama (812...).
  String _normalisasiHp(String s) {
    var d = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = d.substring(2);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  String _pesanError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi ke server terlalu lambat, coba lagi.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Tidak bisa tersambung ke server. Cek internet kamu.';
    }

    final kode = e.response?.statusCode;
    if (kode == 404) {
      return 'Alamat API tidak ditemukan (404). Cek nama endpoint.';
    }
    if (kode != null) {
      return 'Server menolak permintaan (kode $kode): ${e.response?.data}';
    }
    return 'Terjadi kesalahan: ${e.message}';
  }
}