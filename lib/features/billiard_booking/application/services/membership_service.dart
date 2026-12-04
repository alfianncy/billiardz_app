import 'package:dio/dio.dart';
import '../../domain/entities/membership_entity.dart';
import '../helpers/api_clients.dart';

class MembershipService {
  Map<String, dynamic> _extractMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }
    return <String, dynamic>{};
  }

  Future<List<Membership>> getMembership() async {
    try {
      final Response response = await ApiClient().get('membership');

      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .map((item) => Membership.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Membership> createMembership(Membership item) async {
    final Map<String, dynamic> data = item.toMap();
    final Response response = await ApiClient().post('membership', data);
    return Membership.fromMap(_extractMap(response.data));
  }

  Future<Membership> updateMembership(Membership item, String id) async {
    final Map<String, dynamic> data = item.toMap();
    final Response response = await ApiClient().put('membership/$id', data);
    return Membership.fromMap(_extractMap(response.data));
  }

  Future<Membership> getMembershipById(String id) async {
    final Response response = await ApiClient().get('membership/$id');
    return Membership.fromMap(_extractMap(response.data));
  }

  Future<Membership> deleteMembership(Membership item) async {
    final Response response = await ApiClient().delete('membership/${item.id}');
    return Membership.fromMap(_extractMap(response.data));
  }
}