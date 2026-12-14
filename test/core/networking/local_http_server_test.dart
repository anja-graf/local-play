import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:localplay/core/game/hosting_room.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/networking/communication/local_http_server.dart';
import 'package:localplay/core/networking/communication/web_client_assets.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';

// Use a real loopback client even if the Flutter test binding installs fake HTTP.
class RealHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final enabled = Platform.environment['LOCALPLAY_HTTP_TESTS'] == '1';
  group(
    'Real HTTP server on port 80',
    () {
      late GameSession session;
      late LocalHttpServer server;
      late HttpClient client;
      setUp(() async {
        session = GameSession(const FreePlayDefinition());
        addTearDown(session.close);
        server = LocalHttpServer(
          onMessage: GameMessageHandler(session).handle,
          staticAssets: {...webClientAssets, ...GameMessageHandler.cardAssets},
        );
        addTearDown(server.stop);
        await server.start();
        client = RealHttpOverrides().createHttpClient(null);
        client.connectionTimeout = const Duration(seconds: 3);
        addTearDown(() => client.close(force: true));
      });
      Future<({int status, String body, String? mime, String? cache})> request(
        String method,
        String path, {
        String? body,
        String? token,
        bool json = true,
      }) async {
        final req = await client.openUrl(
          method,
          Uri.parse('http://127.0.0.1$path'),
        );
        if (json && method == 'POST') {
          req.headers.contentType = ContentType.json;
        }
        if (token != null) {
          req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        }
        if (body != null) req.write(body);
        final response = await req.close();
        final text = await utf8.decoder.bind(response).join();
        return (
          status: response.statusCode,
          body: text,
          mime: response.headers.contentType?.mimeType,
          cache: response.headers.value('cache-control'),
        );
      }

      Future<({int status, String body, String? mime, String? cache})> send(
        String type, {
        String? token,
        Map<String, dynamic> payload = const {},
      }) => request(
        'POST',
        '/api/message',
        token: token,
        body: jsonEncode({'type': type, 'payload': payload}),
      );
      test('HTTP join, state and action synchronize two clients', () async {
        final a = await send('join', payload: {'name': 'Alice'});
        final b = await send('join', payload: {'name': 'Bob'});
        expect(a.status, 200);
        expect(b.status, 200);
        final ta = jsonDecode(a.body)['token'] as String;
        final tb = jsonDecode(b.body)['token'] as String;
        session.start();
        final initial = jsonDecode((await send('state', token: ta)).body);
        final card = initial['hand'][0];
        final action = await send(
          'action',
          token: ta,
          payload: {
            'id': 'play',
            'cards': [card],
            'version': initial['version'],
          },
        );
        expect(action.status, 200);
        expect(action.mime, 'application/json');
        expect(action.cache, 'no-store');
        final other = jsonDecode((await send('state', token: tb)).body);
        expect(other['table'], [card]);
        expect(other['hand'], isNot(contains(card)));
        expect(other['version'], jsonDecode(action.body)['version']);
      });
      test('HTTP returns expected client error statuses', () async {
        expect((await request('GET', '/unknown')).status, 404);
        expect((await send('state')).status, 401);
        expect(
          (await request(
            'POST',
            '/api/message',
            body: '{}',
            json: false,
          )).status,
          415,
        );
        expect(
          (await request('POST', '/api/message', body: '{broken')).status,
          400,
        );
        expect((await request('POST', '/api/message', body: '[]')).status, 400);
        expect(
          (await request(
            'POST',
            '/api/message',
            body: List.filled(8193, 'x').join(),
          )).status,
          413,
        );
      });
      test(
        'Browser entry point, scripts, styles and cards are served',
        () async {
          for (final entry in {
            '/': 'text/html',
            '/play': 'text/html',
            '/web/app.js': 'text/javascript',
            '/web/style.css': 'text/css',
            '/web/games/ludo.js': 'text/javascript',
            '/cards/heart_ace.svg': 'image/svg+xml',
            '/cards/uno/R1.svg': 'image/svg+xml',
          }.entries) {
            final result = await request('GET', entry.key);
            expect(result.status, 200, reason: entry.key);
            expect(result.mime, entry.value);
            expect(result.body, isNotEmpty);
          }
        },
      );
    },
    skip: enabled ? false : 'Opt in with LOCALPLAY_HTTP_TESTS=1; port 80 must be free and accessible.',
  );

  test(
    'HostingRoom starts, preserves a room, and clears players when stopped',
    () async {
      // Mock only Android's hotspot channel; HTTP is a real loopback socket.
      // A null address deliberately bypasses actual multicast/mDNS.
      const channel = MethodChannel('offline_games/hotspot');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'start') {
          return {'ssid': 'LocalPlay', 'password': 'testpassword'};
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final room = HostingRoom(const FreePlayDefinition());
      addTearDown(room.close);
      await room.startHosting();
      await room.startHosting(); // Idempotent.
      expect(room.isHosting, isTrue);
      expect(room.info!.mdnsStarted, isFalse);
      expect(calls.where((method) => method == 'start').length, 1);
      final token = room.session.join('Alice');
      room.session.start();
      await expectLater(room.stopHosting(), throwsA(isA<RuleError>()));
      expect(room.isHosting, isTrue);
      room.session.reset();
      expect(room.session.authenticate(token), room.session.humans.last.id);
      await room.stopHosting();
      expect(room.isHosting, isFalse);
      expect(room.info, isNull);
      expect(room.session.humans.length, 1);
      expect(() => room.session.authenticate(token), throwsA(isA<RuleError>()));
      expect(calls, ['start', 'address', 'releaseMulticastLock', 'stop']);
    },
    skip: enabled ? false : 'Opt in with LOCALPLAY_HTTP_TESTS=1; port 80 must be free and accessible.',
  );
}
