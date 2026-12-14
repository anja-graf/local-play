import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'app_localizations_en.dart';

/// The persisted preference is independent of the platform locale.
const languageChoices = <String, String>{
  'en': 'English',
  'de': 'Deutsch',
  'sv': 'Svenska',
};

/// Older versions displayed additional, not yet implemented languages.
String supportedLanguage(String value) =>
    value == 'system' || languageChoices.containsKey(value) ? value : 'en';

Locale? localeForLanguage(String value) {
  final language = supportedLanguage(value);
  return language == 'system' ? null : Locale(language);
}

extension LocalizedContext on BuildContext {
  // English fallback also supports widgets in isolated test harnesses.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? AppLocalizationsEn();
}
