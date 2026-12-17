import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'app_localizations_en.dart';
import 'game_text.dart';

/// The persisted preference is independent of the platform locale.
const languageChoices = <String, String>{
  'en': 'English',
  'de': 'Deutsch',
  'sv': 'Svenska',
  'fr': 'Français',
  'es': 'Español',
  'nl': 'Nederlands',
  'tr': 'Türkçe',
  'ar': 'العربية',

  // Nordic languages.
  'da': 'Dansk',
  'nb': 'Norsk (bokmål)',
  'fi': 'Suomi',
  'is': 'Íslenska',

  // Western and Southern Europe.
  'pt': 'Português',
  'it': 'Italiano',
  'ca': 'Català',
  'gl': 'Galego',
  'eu': 'Euskara',
  'ga': 'Gaeilge',
  'cy': 'Cymraeg',
  'gsw': 'Schwiizerdütsch',
  'el': 'Ελληνικά',

  // Central and Eastern Europe.
  'pl': 'Polski',
  'cs': 'Čeština',
  'sk': 'Slovenčina',
  'hu': 'Magyar',
  'ro': 'Română',
  'bg': 'Български',
  'uk': 'Українська',
  'ru': 'Русский',
  'be': 'Беларуская',

  // Baltic languages.
  'et': 'Eesti',
  'lv': 'Latviešu',
  'lt': 'Lietuvių',

  // Southeastern Europe.
  'sl': 'Slovenščina',
  'hr': 'Hrvatski',
  'bs': 'Bosanski',
  'sr': 'Српски',
  'mk': 'Македонски',
  'sq': 'Shqip',

  // Caucasus and Kazakhstan.
  'hy': 'Հայերեն',
  'ka': 'ქართული',
  'az': 'Azərbaycanca',
  'kk': 'Қазақша',

  // Other international languages.
  'zh': '简体中文',
  'hi': 'हिन्दी',
  'ja': '日本語',
  'ko': '한국어',
  'id': 'Bahasa Indonesia',
};

/// Unknown or obsolete preferences fall back to English.
String supportedLanguage(String value) =>
    value == 'system' || languageChoices.containsKey(value) ? value : 'en';

Locale? localeForLanguage(String value) {
  final language = supportedLanguage(value);
  return language == 'system' ? null : Locale(language);
}

extension LocalizedContext on BuildContext {
  String gameText(String value) => translateGameText(
    Localizations.maybeLocaleOf(this)?.languageCode ?? 'en',
    value,
  );

  // English fallback also supports widgets in isolated test harnesses.
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();
}
