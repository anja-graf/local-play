import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/screens/home_screen.dart';
import 'package:localplay/main.dart';

void main() {
  testWidgets('LocalPlay app launches successfully', (
    WidgetTester tester,
  ) async {
    // Provide mock storage for the test.
    SharedPreferences.setMockInitialValues({});

    // Initialize application settings, just like main().
    final settings = AppSettings();
    await settings.load();

    // Initialize the singleton used by HomeScreen.
    AppSettings.instance = settings;

    // Launch the application.
    await tester.pumpWidget(MyApp(settings: settings));

    // Verify that the home screen appears.
    expect(find.byType(HomeScreen), findsOneWidget);

    // Verify that no unexpected exception occurred.
    expect(tester.takeException(), isNull);
  });
}
