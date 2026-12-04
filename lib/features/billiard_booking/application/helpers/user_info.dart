class UserInfo {
  UserInfo._();

  static int? userId;
  static String? token;
  static String? fullName;

  static void setSession({
    required int id,
    String? authToken,
    String? name,
  }) {
    userId = id;
    token = authToken;
    fullName = name;
  }

  static void clearSession() {
    userId = null;
    token = null;
    fullName = null;
  }
}