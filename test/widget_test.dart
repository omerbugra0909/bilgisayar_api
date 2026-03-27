// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:bilgisayar_api/app.dart';
import 'package:bilgisayar_api/features/bilgisayar/services/bilgisayar_api_service.dart';

void main() {
  testWidgets('bilgisayar listesi sayfa basligini gosterir', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      BilgisayarApp(serviceOverride: BilgisayarApiService()),
    );

    expect(find.text('Bilgisayar Islevleri'), findsOneWidget);
  });
}
