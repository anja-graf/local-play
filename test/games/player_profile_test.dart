import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/networking/communication/network_message.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';

void main() {
  test('host and browser avatars are public in lobby and playing state', () {
    final session = GameSession(
      const FreePlayDefinition(),
      hostName: 'Host',
      hostAvatar: '🐼',
    );
    addTearDown(session.close);
    final handler = GameMessageHandler(session);
    final joined = handler.handle(
      const NetworkMessage(
        type: 'join',
        payload: {'name': 'Guest', 'avatar': '🦊'},
      ),
      null,
    );
    final token = joined['token'] as String;
    final id = session.authenticate(token);
    void checkProfiles() {
      final state = session.viewState(id);
      expect(state.players.firstWhere((p) => p.id == id).avatar, '🦊');
      expect(
        state.players.firstWhere((p) => p.id == GameSession.hostId).avatar,
        '🐼',
      );
      final players =
          handler.handle(const NetworkMessage(type: 'state'), token)['players']
              as List;
      expect(players.firstWhere((p) => p['id'] == id)['avatar'], '🦊');
    }

    checkProfiles();
    session.start();
    checkProfiles();
    session.reset();
    checkProfiles();
  });

  test('legacy clients and invalid avatar values use the default', () {
    final session = GameSession(const FreePlayDefinition());
    addTearDown(session.close);
    final handler = GameMessageHandler(session);
    for (final payload in <Map<String, dynamic>>[
      {'name': 'Legacy'},
      {'name': 'Invalid', 'avatar': '<script>'},
      {'name': 'Wrong type', 'avatar': 12},
    ]) {
      final token =
          handler.handle(
                NetworkMessage(type: 'join', payload: payload),
                null,
              )['token']
              as String;
      final id = session.authenticate(token);
      final player = session.humans.firstWhere((p) => p.id == id);
      expect(player.avatar, 'person');
      expect(
        PlayerView.fromPlayer(player).toJson().containsKey('avatar'),
        isFalse,
      );
      session.leave(id);
    }
  });
}
