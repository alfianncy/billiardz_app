import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/user_entity.dart';
import '../helpers/api_clients.dart';
import '../helpers/user_info.dart';

class LoginService {
  Future<List<UserModel>> getUsers() async {
    try {
      debugPrint('[LoginService] Memanggil ApiClient().get("users")...');
      final Response response = await ApiClient().get('users');
      debugPrint('[LoginService] Status code: ${response.statusCode}');
      debugPrint('[LoginService] Raw response.data: ${response.data}');

      dynamic rawData = response.data;
      if (rawData is Map && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        final List<UserModel> parsedUsers = [];
        for (final item in rawData) {
          if (item is Map) {
            final mapItem = Map<String, dynamic>.from(item);
            try {
              parsedUsers.add(UserModel.fromMap(mapItem));
            } catch (e, st) {
              debugPrint('[LoginService][WARN] Gagal UserModel.fromMap untuk item $mapItem: $e');
              debugPrint('[LoginService][STACKTRACE] $st');
            }
          }
        }
        debugPrint('[LoginService] Total user ter-parse: ${parsedUsers.length}');
        return parsedUsers;
      }

      debugPrint('[LoginService][WARN] rawData bukan List, tipe: ${rawData.runtimeType}');
      return [];
    } catch (e, st) {
      debugPrint('[LoginService][ERROR] getUsers gagal: $e');
      debugPrint('[LoginService][STACKTRACE] $st');
      return [];
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final cleanEmail = email.trim().toLowerCase();
      final cleanPassword = password.trim();
      debugPrint('[LoginService] Proses login untuk email="$cleanEmail"');

      final List<UserModel> users = await getUsers();
      for (final u in users) {
        debugPrint(
          '[LoginService] Cek user -> email="${u.email.trim().toLowerCase()}", password="${u.password.trim()}"',
        );
      }

      final UserModel? matchedUser = users.cast<UserModel?>().firstWhere(
            (user) =>
                user != null &&
                user.email.trim().toLowerCase() == cleanEmail &&
                user.password.trim() == cleanPassword,
            orElse: () => null,
          );

      if (matchedUser != null) {
        final resolvedId = matchedUser.id_users > 0
            ? matchedUser.id_users
            : (matchedUser.id ?? 1);
        final resolvedName = matchedUser.nama_lengkap.isNotEmpty
            ? matchedUser.nama_lengkap
            : matchedUser.email;

        UserInfo.setSession(
          id: resolvedId,
          authToken: matchedUser.email,
          name: resolvedName,
        );
        debugPrint('[LoginService] Login cocok! Session tersimpan untuk id=$resolvedId, name="$resolvedName"');
        return true;
      }

      debugPrint('[LoginService] Tidak ada user yang cocok di daftar users.');
      return false;
    } catch (e, st) {
      debugPrint('[LoginService][ERROR] login gagal: $e');
      debugPrint('[LoginService][STACKTRACE] $st');
      return false;
    }
  }
}