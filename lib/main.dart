import 'package:flutter/material.dart';
import 'package:localplay/features/screens/home_screen.dart';
import 'package:localplay/core/theme/app_theme.dart';

import 'core/services/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = AppSettings();
  await settings.load();

  AppSettings.instance = settings;

  runApp(MyApp(settings: settings));
}

class MyApp extends StatelessWidget {
  final AppSettings settings;

  const MyApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, child) {
        final lightTheme = AppTheme.lightTheme;
        final darkTheme = ThemeData.dark(useMaterial3: true);

        final effectiveLightTheme = settings.highContrast
            ? lightTheme.copyWith(
                colorScheme: lightTheme.colorScheme.copyWith(
                  primary: Colors.black,
                  onPrimary: Colors.white,
                  surface: Colors.white,
                  onSurface: Colors.black,
                ),
              )
            : lightTheme;

        final effectiveDarkTheme = settings.highContrast
            ? darkTheme.copyWith(
                colorScheme: darkTheme.colorScheme.copyWith(
                  primary: Colors.white,
                  onPrimary: Colors.black,
                  surface: Colors.black,
                  onSurface: Colors.white,
                ),
              )
            : darkTheme;

        return MaterialApp(
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);

            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(settings.textScale),
              ),
              child: child!,
            );
          },
          title: 'LocalPlay',
          debugShowCheckedModeBanner: false,

          theme: effectiveLightTheme,
          darkTheme: effectiveDarkTheme,
          themeMode: settings.themeMode,
          home: const HomeScreen(),
        );
      },
    );
  }
}
