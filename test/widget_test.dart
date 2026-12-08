import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:localplay/app.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/screens/home_screen.dart';

void main() {
  testWidgets('LocalPlay home screen launches successfully', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final settings = AppSettings();
    await settings.load();

    AppSettings.instance = settings;

    await tester.pumpWidget(const LocalPlayApp());

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Host Game'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
