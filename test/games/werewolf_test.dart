import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/werewolf/werewolf.dart';

void main() {
  final players = List.generate(5, (i) => TablePlayer('p$i', 'Player $i'));
  late Werewolf game;
  late String wolf, seer, victim;
  setUp(() {
    game = Werewolf(players, Random(42));
    wolf = players
        .singleWhere(
          (p) => game.view(p.id).privateCard!.endsWith('/werewolf.svg'),
        )
        .id;
    seer = players
        .singleWhere((p) => game.view(p.id).privateCard!.endsWith('/seer.svg'))
        .id;
    victim = players.firstWhere((p) => p.id != wolf && p.id != seer).id;
  });
  void finishNight() {
    game.apply(wolf, TableAction('vote:$victim'));
    game.apply(seer, TableAction('inspect:$wolf'));
  }

  test(
    'Roles are assigned privately; living roles are not exposed publicly',
    () {
      final roles = players.map(
        (p) => game.view(p.id).privateCard!.split('/').last,
      );
      expect(
        roles,
        unorderedEquals([
          'werewolf.svg',
          'seer.svg',
          'villager.svg',
          'villager.svg',
          'villager.svg',
        ]),
      );
      for (final p in players) {
        final view = game.view(p.id);
        expect(view.players.every((p) => p.note == 'Alive' && !p.turn), isTrue);
        expect(
          view.players.every((p) => !p.toJson().containsKey('role')),
          isTrue,
        );
      }
    },
  );
  test(
    'Only wolf and seer act at night; self-target and duplicate votes rejected',
    () {
      expect(game.view(victim).actions, isEmpty);
      expect(
        () => game.apply(victim, TableAction('vote:$wolf')),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => game.apply(wolf, TableAction('vote:$wolf')),
        throwsA(isA<RuleError>()),
      );
      game.apply(wolf, TableAction('vote:$victim'));
      expect(
        () => game.apply(wolf, TableAction('vote:$victim')),
        throwsA(isA<RuleError>()),
      );
      expect(game.view(wolf).actions, isEmpty);
    },
  );
  test('Night ends after both special roles act; seer vision is private', () {
    final epoch = game.actionEpoch;
    finishNight();
    expect(game.actionEpoch, epoch + 1);
    expect(game.view(wolf).status, contains('DAY 1'));
    expect(game.view(victim).actions, isEmpty);
    expect(
      game.view(victim).players.singleWhere((p) => p.id == victim).note,
      contains('Eliminated'),
    );
    final vision = 'Night 1: ${game.nameOf(wolf)} is werewolf.';
    expect(game.view(seer).privateText, contains(vision));
    expect(game.view(wolf).privateText, isNot(contains(vision)));
  });
  test('Village wins when its vote eliminates the last wolf', () {
    finishNight();
    final alive = players.where((p) => p.id != victim);
    game.apply(wolf, TableAction('vote:$seer'));
    for (final p in alive.where((p) => p.id != wolf)) {
      game.apply(p.id, TableAction('vote:$wolf'));
    }
    expect(game.finished, isTrue);
    expect(game.view(seer).status, contains('Village wins!'));
    expect(game.view(seer).actions, isEmpty);
    expect(
      game.view(seer).players.every((p) => p.note.contains(' · ')),
      isTrue,
    );
  });
  test('A tied day vote eliminates nobody and starts next night', () {
    finishNight();
    final alive = players
        .where((p) => p.id != victim)
        .map((p) => p.id)
        .toList();
    game.apply(alive[0], TableAction('vote:${alive[1]}'));
    game.apply(alive[1], TableAction('vote:${alive[0]}'));
    game.apply(alive[2], TableAction('vote:${alive[0]}'));
    game.apply(alive[3], TableAction('vote:${alive[1]}'));
    expect(game.view(seer).status, contains('NIGHT 2'));
    expect(
      game.view(seer).players.where((p) => p.note.startsWith('Alive')).length,
      4,
    );
  });
}
