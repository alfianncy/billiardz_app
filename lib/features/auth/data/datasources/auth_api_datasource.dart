import '../../../../core/network/api_client.dart';

class AuthApiDatasource {
  final ApiClient apiClient;
  // Sesuaikan nama resource dengan yang ada di API dosen
  static const String usersEndpoint = '/users';

  AuthApiDatasource(this.apiClient);

  List<dynamic> _extractUsers(Map<String, dynamic> res) {
    final raw = res['data'] ?? res['users'] ?? res['items'] ?? [];
    return raw is List ? raw : [];
  }

  Future<Map<String, dynamic>> login({
    required String emailOrUsername,
    required String password,
  }) async {
    final res = await apiClient.get(usersEndpoint, withAuth: false);
    final users = _extractUsers(res);
    final input = emailOrUsername.trim().toLowerCase();

    for (final u in users) {
      if (u is! Map) continue;

      final email = (u['email'] ?? '').toString().toLowerCase();
      final username = (u['username'] ?? '').toString().toLowerCase();
      final phone = (u['phone'] ?? u['no_hp'] ?? u['whatsapp'] ?? '').toString();
      final pass = (u['password'] ?? u['kata_sandi'] ?? '').toString();

      final idMatch = email == input || username == input || phone == input;
      if (idMatch && pass == password) {
        return Map<String, dynamic>.from(u);
      }
    }

    throw Exception('Email/No. WhatsApp atau kata sandi salah');
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    // Cek email/no HP belum dipakai
    final existing = await apiClient.get(usersEndpoint, withAuth: false);
    for (final u in _extractUsers(existing)) {
      if (u is! Map) continue;
      final e = (u['email'] ?? '').toString().toLowerCase();
      final p = (u['phone'] ?? '').toString();
      if (e == email.toLowerCase() || p == phone) {
        throw Exception('Email atau nomor HP sudah terdaftar');
      }
    }

    return apiClient.post(
      usersEndpoint,
      withAuth: false,
      body: {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
      },
    );
  }
}