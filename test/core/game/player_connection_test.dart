import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/game_registry.dart';

void main() {
  test(
    'presence expires independently of the game version and preserves identity',
    () async {
      final session = GameSession(GameRegistry.forType(GameType.uno));
      addTearDown(session.close);
      final token = session.join('Guest');
      final id = session.authenticate(token);
      session.start();
      final version = session.viewState(id).version;
      final now = DateTime.now();
      expect(
        session.connectionStatus(id, now: now),
        PlayerConnectionStatus.connected,
      );
      expect(
        session.connectionStatus(id, now: now.add(const Duration(seconds: 8))),
        PlayerConnectionStatus.reconnecting,
      );
      expect(
        session.connectionStatus(id, now: now.add(const Duration(seconds: 20))),
        PlayerConnectionStatus.disconnected,
      );
      expect(session.authenticate(token), id);
      expect(session.connectionStatus(id), PlayerConnectionStatus.connected);
      expect(session.viewState(id).version, version);
      expect(session.humans.any((p) => p.id == id), isTrue);
      expect(session.started, isTrue);
    },
  );

  test('removing a guest invalidates their token and presence', () {
    final session = GameSession(GameRegistry.forType(GameType.uno));
    addTearDown(session.close);
    final token = session.join('Guest');
    final id = session.authenticate(token);
    session.leave(id);
    expect(session.connectionStatus(id), PlayerConnectionStatus.disconnected);
    expect(() => session.authenticate(token), throwsA(isA<RuleError>()));
  });
}
