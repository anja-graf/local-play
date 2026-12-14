import 'package:flutter/material.dart';
import 'package:localplay/l10n/app_localizations.dart';
import 'package:localplay/l10n/localization.dart';

import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/core/theme/app_theme.dart';
import 'package:localplay/features/screens/home_screen.dart';

class LocalPlayApp extends StatelessWidget {
  const LocalPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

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
          title: 'LocalPlay',
          debugShowCheckedModeBanner: false,
          theme: effectiveLightTheme,
          darkTheme: effectiveDarkTheme,
          themeMode: settings.themeMode,
          locale: localeForLanguage(settings.language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);

            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(settings.textScale),
              ),
              child: child!,
            );
          },
          home: const HomeScreen(),
        );
      },
    );
  }
}
