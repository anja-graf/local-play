import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/ludo/ludo.dart';

const players = [
  TablePlayer('host', 'Host'),
  TablePlayer('alice', 'Alice'),
  TablePlayer('bob', 'Bob'),
];

// A deterministic die sequence for testing the adapter, not the package's rules.
class FixedRandom implements Random {
  final int value;
  FixedRandom(this.value);
  @override
  int nextInt(int max) => value % max;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0.0;
}

void main() {
  test('Initial board has four pieces per participant and shared geometry', () {
    final game = LudoGame(players, Random(42));
    final data = game.view('host').gameData;
    final size = data['size'] as int;
    final pieces = data['pieces'] as List;
    expect(pieces.length, 12);
    expect((data['cells'] as List).length, size * size);
    expect(pieces.map((p) => p['id']).toSet().length, 12);
    for (final p in pieces) {
      expect(p['row'], inInclusiveRange(0, size - 1));
      expect(p['col'], inInclusiveRange(0, size - 1));
    }
    expect(game.view('alice').gameData, data);
  });
  test(
    'Only active player can roll; unexpected actions and cards are rejected',
    () {
      final game = LudoGame(players, FixedRandom(0));
      expect(game.view('host').actions.map((a) => a.id), ['roll']);
      expect(game.view('alice').actions, isEmpty);
      expect(
        () => game.apply('alice', const TableAction('roll')),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => game.apply('host', const TableAction('move_999')),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => game.apply('host', const TableAction('roll', ['card'])),
        throwsA(isA<RuleError>()),
      );
      game.apply('host', const TableAction('roll'));
      expect(game.view('alice').actions.map((a) => a.id), ['roll']);
    },
  );
  test(
    'Rolling six enables a legal piece move and updates the shared board',
    () {
      final game = LudoGame(players, FixedRandom(5));
      final before = game.view('host').gameData['pieces'];
      game.apply('host', const TableAction('roll'));
      expect(game.view('host').gameData['dice'], 6);
      final moves = game
          .view('host')
          .actions
          .where((a) => a.id.startsWith('move_'));
      expect(moves, isNotEmpty);
      game.apply('host', TableAction(moves.first.id));
      expect(game.view('host').gameData['pieces'], isNot(equals(before)));
      expect(game.view('host').gameData, game.view('alice').gameData);
    },
  );
  test('Player limits and at least one human are enforced', () {
    expect(
      () => LudoGame([players.first], Random(1)),
      throwsA(isA<RuleError>()),
    );
    expect(
      () =>
          LudoGame(List.generate(5, (i) => TablePlayer('$i', '$i')), Random(1)),
      throwsA(isA<RuleError>()),
    );
    expect(
      () => LudoGame([
        const TablePlayer('a', 'A', bot: true),
        const TablePlayer('b', 'B', bot: true),
      ], Random(1)),
      throwsA(isA<RuleError>()),
    );
  });
}
