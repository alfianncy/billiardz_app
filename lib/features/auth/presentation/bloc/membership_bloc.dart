import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';

class MembershipApiDatasource {
  final ApiClient apiClient;
  // Sesuaikan endpoint membership dengan API dosen
  static const String membershipEndpoint = '/membership';
  static const String upgradeEndpoint = '/membership/upgrade';

  MembershipApiDatasource(this.apiClient);

  Future<Map<String, dynamic>> fetchMembership() async {
    final res = await apiClient.get(membershipEndpoint);
    return res['data'] is Map<String, dynamic>
        ? res['data'] as Map<String, dynamic>
        : res;
  }

  Future<Map<String, dynamic>> upgradeTier({required String targetTier}) async {
    return apiClient.post(
      upgradeEndpoint,
      body: {'target_tier': targetTier},
    );
  }
}

abstract class MembershipEvent {}

class LoadMembershipRequested extends MembershipEvent {}

class UpgradeTierRequested extends MembershipEvent {
  final String targetTier;
  UpgradeTierRequested(this.targetTier);
}

abstract class MembershipState {}

class MembershipInitial extends MembershipState {}

class MembershipLoading extends MembershipState {}

class MembershipLoaded extends MembershipState {
  final Map<String, dynamic> memberData;
  MembershipLoaded(this.memberData);
}

class MembershipError extends MembershipState {
  final String message;
  MembershipError(this.message);
}

class MembershipBloc extends Bloc<MembershipEvent, MembershipState> {
  final MembershipApiDatasource datasource;

  MembershipBloc(this.datasource) : super(MembershipInitial()) {
    on<LoadMembershipRequested>((event, emit) async {
      emit(MembershipLoading());
      try {
        final data = await datasource.fetchMembership();
        emit(MembershipLoaded(data));
      } catch (e) {
        emit(MembershipError(e.toString().replaceFirst('Exception: ', '')));
      }
    });

    on<UpgradeTierRequested>((event, emit) async {
      emit(MembershipLoading());
      try {
        await datasource.upgradeTier(targetTier: event.targetTier);
        final updated = await datasource.fetchMembership();
        emit(MembershipLoaded(updated));
      } catch (e) {
        emit(MembershipError(e.toString().replaceFirst('Exception: ', '')));
      }
    });
  }
}