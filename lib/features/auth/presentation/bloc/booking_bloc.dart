import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';

class BookingApiDatasource {
  final ApiClient apiClient;
  // Sesuaikan endpoint dengan API dosen
  static const String tablesEndpoint = '/bookings/tables';
  static const String createBookingEndpoint = '/bookings';

  BookingApiDatasource(this.apiClient);

  Future<List<dynamic>> fetchTables() async {
    final res = await apiClient.get(tablesEndpoint);
    final list = res['data'] ?? res['tables'] ?? [];
    return list is List ? list : [];
  }

  Future<Map<String, dynamic>> createBooking({
    required String tableId,
    required String date,
    required String startTime,
    required int durationHours,
  }) async {
    return apiClient.post(
      createBookingEndpoint,
      body: {
        'table_id': tableId,
        'date': date,
        'start_time': startTime,
        'duration_hours': durationHours,
      },
    );
  }
}

abstract class BookingEvent {}

class LoadTablesRequested extends BookingEvent {}

class SubmitBookingRequested extends BookingEvent {
  final String tableId;
  final String date;
  final String startTime;
  final int durationHours;

  SubmitBookingRequested({
    required this.tableId,
    required this.date,
    required this.startTime,
    required this.durationHours,
  });
}
