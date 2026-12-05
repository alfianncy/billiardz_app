class AuthSession {
  static int? userId;
  static String? nama;
  static String? email;
  static String? role;

  static bool get isLoggedIn => userId != null;

  static void set({
    required int id,
    required String namaLengkap,
    required String emailUser,
    required String roleUser,
  }) {
    userId = id;
    nama = namaLengkap;
    email = emailUser;
    role = roleUser;
  }

  static void clear() {
    userId = null;
    nama = null;
    email = null;
    role = null;
  }
}