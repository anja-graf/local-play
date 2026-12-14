import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/hosting_room.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';

void main() {
  test(
    'Room owns the same session when switching games without a server',
    () async {
      final room = HostingRoom(const FreePlayDefinition(), hostName: 'Alex');
      addTearDown(room.close);
      expect(room.isHosting, isFalse);
      expect(room.info, isNull);
      final session = room.session;
      final token = session.join('Alice');
      final id = session.authenticate(token);
      session.start();
      session.reset();
      session.selectGame(const UnoDefinition());
      expect(room.session, same(session));
      expect(session.authenticate(token), id);
      expect(session.humans.first.name, 'Alex');
      await room.stopHosting(); // No-op when server was never started.
      expect(session.humans.length, 2);
    },
  );
  test(
    'Closing a room resets an active round and closes the session',
    () async {
      final room = HostingRoom(const FreePlayDefinition());
      room.session.start();
      await room.close();
      expect(room.session.started, isFalse);
      expect(room.session.canStart, isFalse);
      expect(() => room.session.join('Alice'), throwsA(isA<RuleError>()));
    },
  );
}
