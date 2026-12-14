import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/game_registry.dart';

void main() {
  final uno = GameRegistry.forType(GameType.uno);
  final werewolf = GameRegistry.forType(GameType.werewolf);
  final free = GameRegistry.forType(GameType.freePlay);
  final ludo = GameRegistry.forType(GameType.ludo);

  test('manual bot counts override automatic fill, per game', () async {
    final session = GameSession(uno, random: Random(4));
    addTearDown(session.close);
    expect(session.botsNeeded, 1);
    session.setBotCount(uno, 0);
    expect(session.botsNeeded, 0);
    expect(session.canStart, isFalse);
    session.setBotCount(uno, 3);
    expect(session.canStart, isTrue);
    session.setBotCount(werewolf, 6);
    expect(session.botsNeeded, 3);
    session.selectGame(werewolf);
    expect(session.botsNeeded, 6);
    session.selectGame(uno);
    expect(session.botsNeeded, 3);
    expect(() => session.setBotCount(free, 1), throwsA(isA<RuleError>()));
    expect(() => session.setBotCount(uno, -1), throwsA(isA<RuleError>()));
  });

  test('manual lobby defaults to zero bots and preserves explicit choices', () {
    final session = GameSession(uno);
    addTearDown(session.close);
    session.prepareManualBots();
    expect(session.botsNeeded, 0);
    expect(session.canStart, isFalse);
    session.setBotCount(uno, 2);
    session.prepareManualBots();
    expect(session.botsNeeded, 2);
    session.selectGame(werewolf);
    session.prepareManualBots();
    expect(session.botsNeeded, 0);
    session.selectGame(uno);
    session.prepareManualBots();
    expect(session.botsNeeded, 2);
    session.selectGame(free);
    session.prepareManualBots();
    expect(session.botsNeeded, 0);
    expect(session.canStart, isTrue);
  });

  test(
    'remote humans have priority over planned bots and see lobby previews',
    () {
      final session = GameSession(ludo);
      addTearDown(session.close);
      session.setBotCount(ludo, 3);
      final token = session.join('Guest');
      final guest = session.authenticate(token);
      expect(session.botsNeeded, 2);
      expect(
        session.viewState(guest).players.where((p) => p.bot),
        hasLength(2),
      );
      session.join('Guest 2');
      expect(session.botsNeeded, 1);
      session.join('Guest 3');
      expect(session.botsNeeded, 0);
      expect(() => session.join('Guest 4'), throwsA(isA<RuleError>()));
      session.leave(guest);
      expect(session.botsNeeded, 1);
    },
  );

  test('manual bots are part of the actual round; names cannot collide', () {
    final session = GameSession(uno, hostName: 'Bot 1', random: Random(7));
    addTearDown(session.close);
    session.setBotCount(uno, 5);
    final before = session.viewState(GameSession.hostId).players;
    expect(before, hasLength(6));
    expect(before.map((p) => p.name).toSet(), hasLength(6));
    session.start();
    final after = session.viewState(GameSession.hostId).players;
    expect(after.map((p) => p.id), before.map((p) => p.id));
    expect(after.map((p) => p.name), before.map((p) => p.name));
    expect(() => session.setBotCount(uno, 2), throwsA(isA<RuleError>()));
    session.reset();
    expect(session.botsNeeded, 5);
  });

  test('Free Play safely reduces hand capacity for a larger group', () {
    final session = GameSession(free, random: Random(7));
    addTearDown(session.close);
    expect(session.maxInitialHandSize, 8);
    for (var i = 1; i < free.maxPlayers; i++) {
      session.join('Guest $i');
    }
    expect(session.humans, hasLength(12));
    expect(session.maxInitialHandSize, 4);
    expect(() => session.start(initialHandSize: 5), throwsA(isA<RuleError>()));
    session.start(initialHandSize: 4);
    expect(session.viewState(GameSession.hostId).hand, hasLength(4));
  });

  test('every game can initialize at the advertised capacity', () {
    for (final definition in GameRegistry.games) {
      final players = List.generate(
        definition.maxPlayers,
        (i) => TablePlayer('p$i', 'Player $i'),
      );
      for (var seed = 0; seed < 4; seed++) {
        final game = definition.createGame(
          players,
          Random(seed),
          initialHandSize: definition.initialHandLimit(players.length) ?? 5,
        );
        expect(
          game.view(players.first.id).players,
          hasLength(players.length),
          reason: '${definition.name}, seed $seed',
        );
      }
    }
  });
}
