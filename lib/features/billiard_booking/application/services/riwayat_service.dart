import 'package:dio/dio.dart';
import '../../domain/entities/riwayat_entity.dart';
import '../helpers/api_clients.dart';

class RiwayatService {
  Map<String, dynamic> _extractMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map<String, dynamic>) {
        return rawData['data'] as Map<String, dynamic>;
      }
      return rawData;
    }
    return <String, dynamic>{};
  }

  Future<List<Riwayat>> getRiwayat() async {
    try {
      final Response response = await ApiClient().get('riwayat');
      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .where((item) => item is Map<String, dynamic>)
            .map((item) => Riwayat.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Riwayat?> getRiwayatById(int id) async {
    try {
      final Response response = await ApiClient().get('riwayat/$id');
      final map = _extractMap(response.data);
      if (map.isEmpty) return null;
      return Riwayat.fromMap(map);
    } catch (e) {
      return null;
    }
  }

  Future<Riwayat> createRiwayat(Riwayat riwayat) async {
    final Response response = await ApiClient().post(
      'riwayat',
      riwayat.toMap(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? Riwayat.fromMap(map) : riwayat;
  }

  Future<Riwayat> updateRiwayat(Riwayat riwayat, String id) async {
    final Response response = await ApiClient().put(
      'riwayat/$id',
      riwayat.toMap(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? Riwayat.fromMap(map) : riwayat;
  }

  Future<bool> deleteRiwayat(String id) async {
    try {
      await ApiClient().delete('riwayat/$id');
      return true;
    } catch (e) {
      return false;
    }
  }
}