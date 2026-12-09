import 'package:flutter/material.dart';
import 'package:localplay/app.dart';
import 'package:localplay/core/services/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = AppSettings();
  await settings.load();

  AppSettings.instance = settings;

  runApp(const LocalPlayApp());
}
