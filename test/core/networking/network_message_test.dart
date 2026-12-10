import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/networking/communication/network_message.dart';
import 'package:localplay/core/networking/communication/web_client_assets.dart';

void main() {
  test('NetworkMessage round trips through JSON', () {
    const message = NetworkMessage(
      type: 'action',
      payload: {
        'id': 'play',
        'cards': ['heart_ace'],
        'version': 4,
      },
    );
    final decoded = NetworkMessage.fromJson(
      jsonDecode(jsonEncode(message.toJson())) as Map<String, dynamic>,
    );
    expect(decoded.toJson(), message.toJson());
  });
  test('Missing or null payload defaults to an empty map', () {
    expect(NetworkMessage.fromJson({'type': 'state'}).payload, isEmpty);
    expect(
      NetworkMessage.fromJson({'type': 'state', 'payload': null}).payload,
      isEmpty,
    );
  });
  test('Invalid envelopes are rejected with status 400', () {
    for (final data in <Map<String, dynamic>>[
      {},
      {'type': ''},
      {'type': 1},
      {'type': 'state', 'payload': []},
      {'type': 'state', 'payload': 'bad'},
    ]) {
      expect(
        () => NetworkMessage.fromJson(data),
        throwsA(
          isA<NetworkMessageException>().having(
            (e) => e.statusCode,
            'statusCode',
            400,
          ),
        ),
      );
    }
  });
  test('Static files have appropriate MIME types', () {
    for (final entry in {
      'a.svg': 'image/svg+xml',
      'a.js': 'text/javascript',
      'a.css': 'text/css',
      'a.html': 'text/html',
      'a.bin': 'application/octet-stream',
    }.entries) {
      expect(staticAssetContentType(entry.key).mimeType, entry.value);
    }
  });
}
