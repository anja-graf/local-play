import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/l10n/app_localizations.dart';
import 'package:localplay/l10n/localization.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every language choice has app and framework localizations', () async {
    const expectedSettings = <String, String>{
      'ar': 'الإعدادات',
      'az': 'Parametrlər',
      'be': 'Налады',
      'bg': 'Настройки',
      'bs': 'Postavke',
      'ca': 'Configuració',
      'cs': 'Nastavení',
      'cy': 'Gosodiadau',
      'da': 'Indstillinger',
      'de': 'Einstellungen',
      'el': 'Ρυθμίσεις',
      'en': 'Settings',
      'es': 'Ajustes',
      'et': 'Seaded',
      'eu': 'Ezarpenak',
      'fi': 'Asetukset',
      'fr': 'Paramètres',
      'ga': 'Socruithe',
      'gl': 'Configuración',
      'gsw': 'Istellige',
      'hi': 'सेटिंग्स',
      'hr': 'Postavke',
      'hu': 'Beállítások',
      'hy': 'Կարգավորումներ',
      'id': 'Pengaturan',
      'is': 'Stillingar',
      'it': 'Impostazioni',
      'ja': '設定',
      'ka': 'პარამეტრები',
      'kk': 'Баптаулар',
      'ko': '설정',
      'lt': 'Nustatymai',
      'lv': 'Iestatījumi',
      'mk': 'Поставки',
      'nb': 'Innstillinger',
      'nl': 'Instellingen',
      'pl': 'Ustawienia',
      'pt': 'Definições',
      'ro': 'Setări',
      'ru': 'Настройки',
      'sk': 'Nastavenia',
      'sl': 'Nastavitve',
      'sq': 'Cilësimet',
      'sr': 'Подешавања',
      'sv': 'Inställningar',
      'tr': 'Ayarlar',
      'uk': 'Налаштування',
      'zh': '设置',
    };
    expect(languageChoices.keys, unorderedEquals(expectedSettings.keys));
    expect(
      AppLocalizations.supportedLocales,
      unorderedEquals(languageChoices.keys.map((code) => Locale(code))),
    );

    for (final entry in expectedSettings.entries) {
      final locale = Locale(entry.key);
      expect(localeForLanguage(entry.key), locale);
      expect(
        GlobalMaterialLocalizations.delegate.isSupported(locale),
        isTrue,
        reason: 'Missing Material localization for ${entry.key}',
      );
      expect(
        GlobalCupertinoLocalizations.delegate.isSupported(locale),
        isTrue,
        reason: 'Missing Cupertino localization for ${entry.key}',
      );
      expect(
        GlobalWidgetsLocalizations.delegate.isSupported(locale),
        isTrue,
        reason: 'Missing Widgets localization for ${entry.key}',
      );
      await GlobalMaterialLocalizations.delegate.load(locale);
      await GlobalCupertinoLocalizations.delegate.load(locale);
      await GlobalWidgetsLocalizations.delegate.load(locale);
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.settings, entry.value, reason: entry.key);
      expect(l10n.networkName('LocalPlay-WiFi'), contains('LocalPlay-WiFi'));
      expect(l10n.networkPassword('test-password'), contains('test-password'));
      expect(l10n.errorMessage('example-error'), contains('example-error'));
      expect(
        l10n.ipFallback('http://192.168.1.1'),
        contains('http://192.168.1.1'),
      );
      expect(l10n.playersCount(2, 4), contains('2/4'));
      expect(l10n.cardsSelected(7), contains('7'));
    }
  });
}
