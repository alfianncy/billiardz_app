import 'package:dio/dio.dart';
import '../helpers/api_clients.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/extension_entity.dart';

class ExtensionService {
  String _formatDateOnly(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _calculateNewEndTime({
    required String startTimeRaw,
    required int totalDurationHours,
  }) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(startTimeRaw.trim());
    if (match == null) {
      return '+${totalDurationHours}j';
    }
    final startHour = int.tryParse(match.group(1) ?? '') ?? 0;
    final minute = match.group(2) ?? '00';
    final endHour = (startHour + totalDurationHours) % 24;
    return '${endHour.toString().padLeft(2, '0')}:$minute';
  }

  Map<String, dynamic> _extractDataMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is Map<String, dynamic>) {
        return rawData['data'] as Map<String, dynamic>;
      }
      return rawData;
    }
    return <String, dynamic>{};
  }

  Future<({BookingEntity booking, Perpanjangan extension})> extendBooking({
    required BookingEntity currentBooking,
    required int additionalHours,
    required int pricePerHour,
    String status = 'extended',
  }) async {
    if (currentBooking.id == null) {
      throw Exception('ID booking tidak ditemukan untuk perpanjangan.');
    }
    if (additionalHours <= 0) {
      throw Exception('Durasi tambahan minimal 1 jam.');
    }

    final updatedDuration = currentBooking.durasi_jam + additionalHours;
    final additionalCost = additionalHours * pricePerHour;
    final updatedTotalPrice = currentBooking.total_harga + additionalCost;
    final newEndTime = _calculateNewEndTime(
      startTimeRaw: currentBooking.jam_mulai,
      totalDurationHours: updatedDuration,
    );
    final extensionDate = _formatDateOnly(DateTime.now());

    final extensionRecord = Perpanjangan(
      booking_id: currentBooking.id!,
      tambahan_jam: additionalHours,
      biaya_tambahan: additionalCost,
      jam_selesai_baru: newEndTime,
      tanggal_perpanjangan: extensionDate,
      status: status,
    );

    final Response extResponse = await ApiClient().post(
      'perpanjangan',
      extensionRecord.toMap(),
    );

    final extData = _extractDataMap(extResponse.data);
    final savedExtension = extData.isNotEmpty
        ? Perpanjangan.fromMap(extData)
        : extensionRecord;

    final updatedBooking = currentBooking.copyWith(
      durasi_jam: updatedDuration,
      total_harga: updatedTotalPrice,
      status: status,
    );

    final Response bookingResponse = await ApiClient().put(
      'bookings/${currentBooking.id}',
      updatedBooking.toUpdateJson(),
    );

    final bookingData = _extractDataMap(bookingResponse.data);
    final resolvedBooking = bookingData.isNotEmpty
        ? BookingEntity.fromJson(bookingData)
        : updatedBooking;

    return (
      booking: resolvedBooking.durasi_jam > 0 ? resolvedBooking : updatedBooking,
      extension: savedExtension,
    );
  }

  Future<BookingEntity> extendBookingDuration({
    required BookingEntity currentBooking,
    required int additionalHours,
    required int pricePerHour,
  }) async {
    final result = await extendBooking(
      currentBooking: currentBooking,
      additionalHours: additionalHours,
      pricePerHour: pricePerHour,
    );
    return result.booking;
  }
}