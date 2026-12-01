import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';

class ExtensionApiDatasource {
  final ApiClient apiClient;
  // Sesuaikan endpoint perpanjangan sesi dengan API dosen
  static const String extendEndpoint = '/sessions/extend';

  ExtensionApiDatasource(this.apiClient);

  Future<Map<String, dynamic>> extendSession({
    required String sessionId,
    required int additionalHours,
    required String paymentMethod,
  }) async {
    return apiClient.post(
      extendEndpoint,
      body: {
        'session_id': sessionId,
        'additional_hours': additionalHours,
        'payment_method': paymentMethod,
      },
    );
  }
}

abstract class ExtensionEvent {}

class ExtendSessionRequested extends ExtensionEvent {
  final String sessionId;
  final int additionalHours;
  final String paymentMethod;

  ExtendSessionRequested({
    required this.sessionId,
    required this.additionalHours,
    required this.paymentMethod,
  });
}

abstract class ExtensionState {}

class ExtensionInitial extends ExtensionState {}

class ExtensionLoading extends ExtensionState {}

class ExtensionSuccess extends ExtensionState {
  final Map<String, dynamic> extensionData;
  ExtensionSuccess(this.extensionData);
}

class ExtensionError extends ExtensionState {
  final String message;
  ExtensionError(this.message);
}

class ExtensionBloc extends Bloc<ExtensionEvent, ExtensionState> {
  final ExtensionApiDatasource datasource;

  ExtensionBloc(this.datasource) : super(ExtensionInitial()) {
    on<ExtendSessionRequested>((event, emit) async {
      emit(ExtensionLoading());
      try {
        final data = await datasource.extendSession(
          sessionId: event.sessionId,
          additionalHours: event.additionalHours,
          paymentMethod: event.paymentMethod,
        );
        emit(ExtensionSuccess(data));
      } catch (e) {
        emit(ExtensionError(e.toString().replaceFirst('Exception: ', '')));
      }
    });
  }
}