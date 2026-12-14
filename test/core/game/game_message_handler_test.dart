import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/networking/communication/network_message.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';

Matcher errorCode(int code) => isA<NetworkMessageException>().having(
  (e) => e.statusCode,
  'statusCode',
  code,
);

void main() {
  late GameSession session;
  late GameMessageHandler handler;
  setUp(() {
    session = GameSession(const FreePlayDefinition(), random: Random(42));
    handler = GameMessageHandler(session);
    addTearDown(session.close);
  });
  Map<String, dynamic> send(
    String type, {
    String? token,
    Map<String, dynamic> payload = const {},
  }) => handler.handle(NetworkMessage(type: type, payload: payload), token);
  String join(String name) =>
      send('join', payload: {'name': name})['token'] as String;

  test('Join, state, action and leave form a complete protocol flow', () {
    final a = join('Alice');
    final b = join('Bob');
    expect(send('state', token: a)['phase'], 'lobby');
    session.start();
    final initial = send('state', token: a);
    final card = (initial['hand'] as List).first as String;
    final result = send(
      'action',
      token: a,
      payload: {
        'id': 'play',
        'cards': [card],
        'version': initial['version'],
      },
    );
    expect(result['table'], [card]);
    expect(result['hand'], hasLength(4));
    final other = send('state', token: b);
    expect(other['table'], result['table']);
    expect(other['version'], result['version']);
    expect(other['hand'], isNot(contains(card)));
    session.reset();
    expect(send('leave', token: a), {'ok': true});
    expect(() => send('state', token: a), throwsA(errorCode(401)));
    expect(send('state', token: b)['phase'], 'lobby');
  });
  test(
    'Missing, empty and invalid tokens are rejected for all private endpoints',
    () {
      for (final type in ['state', 'action', 'leave']) {
        for (final token in <String?>[null, '', 'bogus']) {
          expect(() => send(type, token: token), throwsA(errorCode(401)));
        }
      }
    },
  );
  test('Malformed joins and unknown message types return 400', () {
    expect(() => send('join', payload: {'name': 7}), throwsA(errorCode(400)));
    expect(() => send('join'), throwsA(errorCode(400)));
    expect(() => send('unknown'), throwsA(errorCode(400)));
  });
  test('Malformed actions and stale versions leave the state unchanged', () {
    final a = join('Alice');
    session.start();
    final before = send('state', token: a);
    for (final payload in <Map<String, dynamic>>[
      {'id': 'draw'},
      {'id': 'draw', 'version': '1'},
      {'id': 'draw', 'version': -1},
      {'id': 42, 'version': before['version']},
      {
        'id': 'play',
        'cards': [1],
        'version': before['version'],
      },
    ]) {
      expect(
        () => send('action', token: a, payload: payload),
        throwsA(errorCode(400)),
      );
      expect(send('state', token: a), before);
    }
  });
  test('Remote player cannot impersonate host or play another hand', () {
    final a = join('Alice');
    session.start();
    final before = send('state', token: a);
    final hostCard = session.viewState(GameSession.hostId).hand.first;
    for (final payload in <Map<String, dynamic>>[
      {'id': 'collect', 'playerId': 'host', 'version': before['version']},
      {
        'id': 'play',
        'cards': [hostCard],
        'version': before['version'],
      },
    ]) {
      expect(
        () => send('action', token: a, payload: payload),
        throwsA(errorCode(400)),
      );
      expect(send('state', token: a), before);
    }
  });
  test('Asset allowlist covers standard, UNO and role cards', () {
    final assets = GameMessageHandler.cardAssets;
    for (final suit in suits) {
      for (final rank in ranks) {
        expect(
          assets['/cards/${suit}_$rank.svg'],
          'assets/cards/standard/${suit}_$rank.svg',
        );
      }
    }
    expect(assets['/cards/back.svg'], 'assets/cards/standard/back.svg');
    for (final color in ['R', 'G', 'B', 'Y']) {
      for (final value in [...List.generate(10, (i) => '$i'), 'S', 'R', 'A2']) {
        expect(
          assets['/cards/uno/$color$value.svg'],
          'assets/cards/uno/$color$value.svg',
        );
      }
    }
    for (final face in ['W4', 'WC', 'BLANK']) {
      expect(assets['/cards/uno/$face.svg'], 'assets/cards/uno/$face.svg');
    }
    for (final role in ['werewolf', 'seer', 'villager']) {
      expect(
        assets['/assets/cards/werewolf/$role.svg'],
        'assets/cards/werewolf/$role.svg',
      );
    }
    expect(assets['/../pubspec.yaml'], isNull);
  });
}
