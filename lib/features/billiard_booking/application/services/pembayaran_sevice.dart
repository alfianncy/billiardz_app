import 'package:dio/dio.dart';
import '../../domain/entities/pembayaran_entity.dart';
import '../helpers/api_clients.dart';

class PembayaranService {
  Map<String, dynamic> _extractMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map<String, dynamic>) {
        return rawData['data'] as Map<String, dynamic>;
      }
      return rawData;
    }
    return <String, dynamic>{};
  }

  Future<List<Payment>> getPembayaran() async {
    try {
      final Response response = await ApiClient().get('pembayaran');
      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .where((item) => item is Map<String, dynamic>)
            .map((item) => Payment.fromMap(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Payment?> getPembayaranById(int id) async {
    try {
      final Response response = await ApiClient().get('pembayaran/$id');
      final map = _extractMap(response.data);
      if (map.isEmpty) return null;
      return Payment.fromMap(map);
    } catch (e) {
      return null;
    }
  }

  Future<Payment> createPembayaran(Payment payment) async {
    final Response response = await ApiClient().post(
      'pembayaran',
      payment.toMap(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? Payment.fromMap(map) : payment;
  }

  Future<Payment> updatePembayaran(Payment payment, String id) async {
    final Response response = await ApiClient().put(
      'pembayaran/$id',
      payment.toMap(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? Payment.fromMap(map) : payment;
  }

  Future<bool> deletePembayaran(String id) async {
    try {
      await ApiClient().delete('pembayaran/$id');
      return true;
    } catch (e) {
      return false;
    }
  }
}