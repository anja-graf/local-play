import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  static late AppSettings instance;

  late SharedPreferences _prefs;

  String language = 'en';
  String playerName = 'Player';
  String avatar = 'person';

  ThemeMode themeMode = ThemeMode.system;

  bool soundEnabled = true;
  bool vibrationEnabled = true;
  bool highContrast = false;

  double textScale = 1.0;
  String cardBack = 'classic';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();

    language = _prefs.getString('language') ?? 'en';
    playerName = _prefs.getString('playerName') ?? 'Player';
    avatar = _prefs.getString('avatar') ?? 'person';

    final savedTheme = _prefs.getString('theme') ?? 'system';
    themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedTheme,
      orElse: () => ThemeMode.system,
    );

    soundEnabled = _prefs.getBool('sound') ?? true;
    vibrationEnabled = _prefs.getBool('vibration') ?? true;
    highContrast = _prefs.getBool('highContrast') ?? false;

    textScale = _prefs.getDouble('textScale') ?? 1.0;
    cardBack = _prefs.getString('cardBack') ?? 'classic';

    notifyListeners();
  }

  Future<void> _save(String key, Object value) async {
    if (value is String) await _prefs.setString(key, value);
    if (value is bool) await _prefs.setBool(key, value);
    if (value is double) await _prefs.setDouble(key, value);
  }

  Future<void> setLanguage(String value) async {
    language = value;
    notifyListeners();
    await _save('language', value);
  }

  Future<void> setTheme(ThemeMode value) async {
    themeMode = value;
    notifyListeners();
    await _save('theme', value.name);
  }

  Future<void> setSound(bool value) async {
    soundEnabled = value;
    notifyListeners();
    await _save('sound', value);
  }

  Future<void> setVibration(bool value) async {
    vibrationEnabled = value;
    notifyListeners();
    await _save('vibration', value);
  }

  Future<void> setPlayerName(String value) async {
    playerName = value;
    notifyListeners();
    await _save('playerName', value);
  }

  Future<void> setAvatar(String value) async {
    avatar = value;
    notifyListeners();
    await _save('avatar', value);
  }

  Future<void> setCardBack(String value) async {
    cardBack = value;
    notifyListeners();
    await _save('cardBack', value);
  }

  Future<void> setTextScale(double value) async {
    textScale = value;
    notifyListeners();
    await _save('textScale', value);
  }

  Future<void> setHighContrast(bool value) async {
    highContrast = value;
    notifyListeners();
    await _save('highContrast', value);
  }
}
