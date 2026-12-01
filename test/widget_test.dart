import 'package:flutter_test/flutter_test.dart';

import 'package:billiardz/core/network/api_client.dart';
import 'package:billiardz/features/auth/presentation/pages/login_page.dart';
import 'package:billiardz/main.dart';

void main() {
  testWidgets('Aplikasi menampilkan halaman login', (WidgetTester tester) async {
    await tester.pumpWidget(BilliardzApp(apiClient: ApiClient()));

    expect(find.byType(LoginPage), findsOneWidget);
  });
}