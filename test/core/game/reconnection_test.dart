import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/networking/communication/network_message.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';

void main() {
  late GameSession session;
  late DateTime now;
  late String oldToken;
  late String player;
  late GameMessageHandler handler;

  setUp(() {
    now = DateTime.utc(2026, 12, 14);
    session = GameSession(
      const FreePlayDefinition(),
      random: Random(42),
      clock: () => now,
    );
    addTearDown(session.close);
    oldToken = session.join('Alice', avatar: '🐱');
    player = session.authenticate(oldToken);
    handler = GameMessageHandler(session);
  });

  Map<String, dynamic> send(
    String type, [
    Map<String, dynamic> payload = const {},
  ]) => handler.handle(NetworkMessage(type: type, payload: payload), null);
  void disconnect() => now = now.add(const Duration(seconds: 16));

  test('only disconnected humans can request recovery', () {
    expect(session.reconnectablePlayers, isEmpty);
    expect(
      () => session.requestReconnection(player),
      throwsA(isA<RuleError>()),
    );
    disconnect();
    expect(session.reconnectablePlayers.single.id, player);
    expect(
      () => session.requestReconnection(GameSession.hostId),
      throwsA(isA<RuleError>()),
    );
    final listed = (send('reconnectPlayers')['players'] as List).single as Map;
    expect(listed.keys.toSet(), {'id', 'name', 'avatar'});
  });

  test(
    'host-approved recovery preserves private hand, player ID and version',
    () {
      session.start();
      final original = session.view(player);
      disconnect();
      final id =
          send('requestReconnect', {'playerId': player})['requestId'] as String;
      expect(id, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(send('reconnectStatus', {'requestId': id}), {'status': 'pending'});
      expect(send('reconnectStatus', {'requestId': player}), {
        'status': 'expired',
      });
      expect(
        () => session.requestReconnection(player),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => send('approveReconnect', {'requestId': id}),
        throwsA(isA<NetworkMessageException>()),
      );
      expect(session.resolveReconnection(id, approve: true), isTrue);
      final response = send('reconnectStatus', {'requestId': id});
      final token = response['token'] as String;
      expect(token, isNot(oldToken));
      expect(send('reconnectStatus', {'requestId': id}), response);
      expect(session.cancelReconnection(id), isFalse);
      expect(() => session.authenticate(oldToken), throwsA(isA<RuleError>()));
      expect(session.authenticate(token), player);
      expect(session.view(player), original);
      expect(session.reconnectionStatus(id), {'status': 'expired'});
    },
  );

  test('return of original browser invalidates pending and approved but unclaimed requests', () {
    disconnect();
    final pending = session.requestReconnection(player);
    expect(session.authenticate(oldToken), player);
    expect(session.resolveReconnection(pending, approve: true), isFalse);
    expect(session.reconnectionStatus(pending), {'status': 'denied'});
    disconnect();
    final approved = session.requestReconnection(player);
    expect(session.resolveReconnection(approved, approve: true), isTrue);
    expect(session.authenticate(oldToken), player);
    expect(session.reconnectionStatus(approved), {'status': 'denied'});
  });

  test('decline, cancellation and expiration do not invalidate original credentials', () {
    disconnect();
    final denied = session.requestReconnection(player);
    session.resolveReconnection(denied, approve: false);
    expect(session.reconnectionStatus(denied), {'status': 'denied'});
    final cancelled = session.requestReconnection(player);
    session.resolveReconnection(cancelled, approve: true);
    expect(session.cancelReconnection(cancelled), isTrue);
    expect(session.reconnectionStatus(cancelled), {'status': 'expired'});
    final expired = session.requestReconnection(player);
    now = now.add(const Duration(minutes: 3));
    expect(session.reconnectionStatus(expired), {'status': 'expired'});
    expect(session.pendingReconnections, isEmpty);
    expect(session.authenticate(oldToken), player);
  });

  test('removed player cannot recover an old seat', () {
    disconnect();
    final id = session.requestReconnection(player);
    session.leave(player);
    expect(session.reconnectionStatus(id), {'status': 'expired'});
    expect(session.resolveReconnection(id, approve: true), isFalse);
  });
}
