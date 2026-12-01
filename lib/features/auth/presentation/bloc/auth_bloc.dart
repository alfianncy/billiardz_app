import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/auth_api_datasource.dart';

abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String identifier;
  final String password;
  LoginRequested({required this.identifier, required this.password});
}

class RegisterRequested extends AuthEvent {
  final String name;
  final String phone;
  final String email;
  final String password;
  RegisterRequested({
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
  });
}

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final Map<String, dynamic> userData;
  AuthSuccess(this.userData);
}

class RegisterSuccess extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthApiDatasource datasource;

  AuthBloc(this.datasource) : super(AuthInitial()) {
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final data = await datasource.login(
          emailOrUsername: event.identifier,
          password: event.password,
        );
        emit(AuthSuccess(data));
      } catch (e) {
        emit(AuthError(e.toString().replaceFirst('Exception: ', '')));
      }
    });

    on<RegisterRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await datasource.register(
          name: event.name,
          phone: event.phone,
          email: event.email,
          password: event.password,
        );
        emit(RegisterSuccess());
      } catch (e) {
        emit(AuthError(e.toString().replaceFirst('Exception: ', '')));
      }
    });
  }
}