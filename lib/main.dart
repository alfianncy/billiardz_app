import 'package:flutter/material.dart';
import 'features/billiard_booking/presentation/pages/login_page.dart';
import 'package:billiardz/app_navigator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BilliardzApp());
}

class BilliardzApp extends StatelessWidget {
  const BilliardzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Billiardz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F17),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2563EB),
          secondary: Color(0xFF3B82F6),
          surface: Color(0xFF111827),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0F17),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const LoginPage(),
    );
  }
}