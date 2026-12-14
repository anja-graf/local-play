import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/screens/settings_screen.dart';
import 'package:localplay/l10n/app_localizations.dart';
import 'package:localplay/l10n/game_localization.dart';
import 'package:localplay/l10n/localization.dart';
import 'package:localplay/features/play_game/game_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('supported language preferences map to locales', () {
    expect(localeForLanguage('en'), const Locale('en'));
    expect(localeForLanguage('de'), const Locale('de'));
    expect(localeForLanguage('sv'), const Locale('sv'));
    expect(localeForLanguage('system'), isNull);
    for (final code in ['fr', 'es', 'nl', 'tr', 'ar']) {
      expect(localeForLanguage(code), Locale(code));
      expect(AppLocalizations.supportedLocales, contains(Locale(code)));
    }
    expect(localeForLanguage('unknown'), const Locale('en'));
  });

  test('language choice survives reload', () async {
    final settings = AppSettings();
    final reloaded = AppSettings();
    addTearDown(settings.dispose);
    addTearDown(reloaded.dispose);
    await settings.load();
    await settings.setLanguage('sv');
    await reloaded.load();
    expect(reloaded.language, 'sv');
    await reloaded.setLanguage('system');
    await settings.load();
    expect(settings.language, 'system');
  });

  test('all game definitions have translated metadata', () async {
    final german = await AppLocalizations.delegate.load(const Locale('de'));
    final swedish = await AppLocalizations.delegate.load(const Locale('sv'));
    for (final game in GameRegistry.games) {
      expect(game.localizedDescription(german), isNot(game.description));
      expect(game.localizedDescription(swedish), isNot(game.description));
      expect(game.localizedLobbyInfo(german), isNotEmpty);
      expect(game.localizedLobbyInfo(swedish), isNotEmpty);
      expect(game.localizedPlayerRange(german), contains('Spieler'));
      expect(game.localizedPlayerRange(swedish), contains('spelare'));
    }
  });

  test(
    'additional languages load translated labels and placeholders',
    () async {
      const labels = <String, String>{
        'fr': 'Paramètres',
        'es': 'Ajustes',
        'nl': 'Instellingen',
        'tr': 'Ayarlar',
        'ar': 'الإعدادات',
      };
      for (final entry in labels.entries) {
        final l10n = await AppLocalizations.delegate.load(Locale(entry.key));
        expect(l10n.settings, entry.value);
        expect(l10n.networkName('LocalPlay-WiFi'), contains('LocalPlay-WiFi'));
        expect(l10n.playersCount(2, 4), contains('2/4'));
        for (final game in GameRegistry.games) {
          expect(game.localizedDescription(l10n), isNot(game.description));
          expect(game.localizedLobbyInfo(l10n), isNotEmpty);
        }
      }
    },
  );

  testWidgets('Arabic uses right-to-left layout', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(builder: (context) => Text(context.l10n.settings)),
      ),
    );
    await tester.pumpAndSettle();
    final label = find.text('الإعدادات');
    expect(label, findsOneWidget);
    expect(Directionality.of(tester.element(label)), TextDirection.rtl);
  });

  testWidgets('language dropdown changes visible labels immediately', (
    tester,
  ) async {
    final settings = AppSettings();
    await settings.load();
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      AnimatedBuilder(
        animation: settings,
        builder: (context, child) => MaterialApp(
          locale: localeForLanguage(settings.language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsScreen(settings: settings),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch').last);
    await tester.pumpAndSettle();
    expect(settings.language, 'de');
    expect(find.text('Einstellungen'), findsOneWidget);
    expect(find.text('Sprache'), findsNWidgets(2));
    await settings.setLanguage('sv');
    await tester.pumpAndSettle();
    expect(find.text('Inställningar'), findsOneWidget);
    expect(find.text('Språk'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
