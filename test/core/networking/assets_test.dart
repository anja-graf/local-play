import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/networking/communication/web_client_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Requires the real project's asset directories, which are declared in pubspec.yaml.
  final assets = {
    '/': 'assets/web_client/index.html',
    ...webClientAssets,
    ...GameMessageHandler.cardAssets,
  };
  for (final entry in assets.entries) {
    test('Served asset exists: ${entry.key}', () async {
      final bytes = await rootBundle.load(entry.value);
      expect(
        bytes.lengthInBytes,
        greaterThan(0),
        reason: 'Missing/empty ${entry.value}',
      );
    });
  }
}
