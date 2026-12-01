import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';

class RiwayatApiDatasource {
  final ApiClient apiClient;
  // Sesuaikan endpoint riwayat dengan API dosen
  static const String historyEndpoint = '/bookings/history';

  RiwayatApiDatasource(this.apiClient);

  Future<List<dynamic>> fetchHistory({String? status}) async {
    final query = status != null ? '?status=$status' : '';
    final res = await apiClient.get('$historyEndpoint$query');
    final list = res['data'] ?? res['history'] ?? [];
    return list is List ? list : [];
  }
}

abstract class RiwayatEvent {}

class LoadRiwayatRequested extends RiwayatEvent {
  final String? status;
  LoadRiwayatRequested({this.status});
}

abstract class RiwayatState {}

class RiwayatInitial extends RiwayatState {}

class RiwayatLoading extends RiwayatState {}

class RiwayatLoaded extends RiwayatState {
  final List<dynamic> items;
  RiwayatLoaded(this.items);
}

class RiwayatError extends RiwayatState {
  final String message;
  RiwayatError(this.message);
}

class RiwayatBloc extends Bloc<RiwayatEvent, RiwayatState> {
  final RiwayatApiDatasource datasource;

  RiwayatBloc(this.datasource) : super(RiwayatInitial()) {
    on<LoadRiwayatRequested>((event, emit) async {
      emit(RiwayatLoading());
      try {
        final items = await datasource.fetchHistory(status: event.status);
        emit(RiwayatLoaded(items));
      } catch (e) {
        emit(RiwayatError(e.toString().replaceFirst('Exception: ', '')));
      }
    });
  }
}