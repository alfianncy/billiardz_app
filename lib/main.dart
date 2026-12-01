import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/datasources/auth_api_datasource.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';

void main() {
  final apiClient = ApiClient();
  runApp(BilliardzApp(apiClient: apiClient));
}

class BilliardzApp extends StatelessWidget {
  final ApiClient apiClient;

  const BilliardzApp({super.key, required this.apiClient});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ApiClient>.value(
      value: apiClient,
      child: BlocProvider(
        create: (ctx) => AuthBloc(
          AuthApiDatasource(ctx.read<ApiClient>()),
        ),
        child: MaterialApp(
          title: 'Billiardz',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const LoginPage(),
        ),
      ),
    );
  }
}