import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:localplay/core/services/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Default settings are loaded when storage is empty', () async {
    final settings = AppSettings();
    addTearDown(settings.dispose);
    await settings.load();
    expect(settings.playerName, 'Player');
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.soundEnabled, isTrue);
    expect(settings.vibrationEnabled, isTrue);
    expect(settings.textScale, 1.0);
  });
  test('Settings persist across instances and notify listeners', () async {
    final settings = AppSettings();
    addTearDown(settings.dispose);
    await settings.load();
    var notifications = 0;
    settings.addListener(() => notifications++);
    await settings.setPlayerName('Alice');
    await settings.setTheme(ThemeMode.dark);
    await settings.setVibration(false);
    await settings.setSound(false);
    await settings.setTextScale(1.2);
    await settings.setHighContrast(true);
    await settings.setLanguage('de');
    await settings.setAvatar('star');
    await settings.setCardBack('alternate');
    expect(notifications, 9);
    final restored = AppSettings();
    addTearDown(restored.dispose);
    await restored.load();
    expect(restored.playerName, 'Alice');
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.vibrationEnabled, isFalse);
    expect(restored.soundEnabled, isFalse);
    expect(restored.textScale, 1.2);
    expect(restored.highContrast, isTrue);
    expect(restored.language, 'de');
    expect(restored.avatar, 'star');
    expect(restored.cardBack, 'alternate');
  });
}
