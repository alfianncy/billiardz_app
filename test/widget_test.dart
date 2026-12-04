import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:billiardz/features/billiard_booking/presentation/pages/login_page.dart';

void main() {
  testWidgets('LoginPage menampilkan form email, password, dan tombol masuk',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginPage(),
      ),
    );

    expect(find.text('Billiardz'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}