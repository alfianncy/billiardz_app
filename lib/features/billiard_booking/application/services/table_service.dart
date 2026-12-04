import 'package:dio/dio.dart';
import '../../domain/entities/table_entity.dart';
import '../helpers/api_clients.dart';

class TableService {
  Map<String, dynamic> _extractMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map<String, dynamic>) {
        return rawData['data'] as Map<String, dynamic>;
      }
      return rawData;
    }
    return <String, dynamic>{};
  }

  Future<List<Meja>> getTables() async {
    try {
      final Response response = await ApiClient().get('meja');
      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .where((item) => item is Map<String, dynamic>)
            .map((item) => Meja.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Meja?> getTableById(int id) async {
    try {
      final Response response = await ApiClient().get('meja/$id');
      final map = _extractMap(response.data);
      if (map.isEmpty) return null;
      return Meja.fromMap(map);
    } catch (e) {
      return null;
    }
  }

  Future<Meja> createTable(Meja meja) async {
    final Response response = await ApiClient().post(
      'meja',
      meja.toMap(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? Meja.fromMap(map) : meja;
  }

  Future<Meja> updateTable(Meja meja, String id) async {
    final Response response = await ApiClient().put(
      'meja/$id',
      meja.toMap(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? Meja.fromMap(map) : meja;
  }

  Future<bool> deleteTable(String id) async {
    try {
      await ApiClient().delete('meja/$id');
      return true;
    } catch (e) {
      return false;
    }
  }
}