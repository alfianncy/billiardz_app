import 'package:dio/dio.dart';
import '../../domain/entities/booking_entity.dart';
import '../helpers/api_clients.dart';

class BookingService {
  Map<String, dynamic> _extractMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map<String, dynamic>) {
        return rawData['data'] as Map<String, dynamic>;
      }
      return rawData;
    }
    return <String, dynamic>{};
  }

  Future<List<BookingEntity>> getBookings() async {
    try {
      final Response response = await ApiClient().get('bookings');
      dynamic rawData = response.data;
      if (rawData is Map<String, dynamic> && rawData.containsKey('data')) {
        rawData = rawData['data'];
      }

      if (rawData is List) {
        return rawData
            .where((item) => item is Map<String, dynamic>)
            .map((item) => BookingEntity.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  Future<BookingEntity?> getBookingById(int id) async {
    try {
      final Response response = await ApiClient().get('bookings/$id');
      final map = _extractMap(response.data);
      if (map.isEmpty) return null;
      return BookingEntity.fromJson(map);
    } catch (e) {
      return null;
    }
  }

  Future<BookingEntity> createBooking(BookingEntity booking) async {
    final Response response = await ApiClient().post(
      'bookings',
      booking.toJson(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? BookingEntity.fromJson(map) : booking;
  }

  Future<BookingEntity> updateBooking(BookingEntity booking) async {
    if (booking.id == null) {
      throw Exception('ID booking tidak ditemukan untuk pembaruan.');
    }
    final Response response = await ApiClient().put(
      'bookings/${booking.id}',
      booking.toUpdateJson(),
    );
    final map = _extractMap(response.data);
    return map.isNotEmpty ? BookingEntity.fromJson(map) : booking;
  }

  Future<bool> deleteBooking(int id) async {
    try {
      await ApiClient().delete('bookings/$id');
      return true;
    } catch (e) {
      return false;
    }
  }
}