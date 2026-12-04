import 'package:dio/dio.dart';
import '../../domain/entities/user_entity.dart';
import '../helpers/api_clients.dart';
import '../helpers/user_info.dart';

class LoginService {
  Future<List<UserModel>> getUsers() async {
    try {
      final Response response = await ApiClient().get('users');
      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .where((item) => item is Map<String, dynamic>)
            .map((item) => UserModel.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final List<UserModel> users = await getUsers();

      final UserModel? matchedUser = users.cast<UserModel?>().firstWhere(
            (user) =>
                user != null &&
                user.email.trim().toLowerCase() == email.trim().toLowerCase() &&
                user.password.trim() == password.trim(),
            orElse: () => null,
          );

      if (matchedUser != null) {
        final resolvedId =
            matchedUser.id_users > 0 ? matchedUser.id_users : (matchedUser.id ?? 1);
        final resolvedName = matchedUser.nama_lengkap.isNotEmpty
            ? matchedUser.nama_lengkap
            : matchedUser.email;

        UserInfo.setSession(
          id: resolvedId,
          authToken: matchedUser.email,
          name: resolvedName,
        );
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }
}