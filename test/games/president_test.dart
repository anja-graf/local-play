import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/president/president.dart';

const players = [
  TablePlayer('host', 'Host'),
  TablePlayer('alice', 'Alice'),
  TablePlayer('bob', 'Bob'),
];

void main() {
  late President game;
  String turn() => game.view('host').players.singleWhere((p) => p.turn).id;
  setUp(() => game = President(players, Random(42)));
  test('All 52 cards are dealt; club three holder starts', () {
    expect(game.deck, isEmpty);
    expect(game.hands.values.expand((h) => h).toSet().length, 52);
    expect(game.handOf(turn()), contains('club_three'));
  });
  test('Out-of-turn play and passing an empty trick are rejected', () {
    final active = turn();
    final other = players.firstWhere((p) => p.id != active).id;
    expect(
      () => game.apply(other, TableAction('play', [game.handOf(other).first])),
      throwsA(isA<RuleError>()),
    );
    expect(
      () => game.apply(active, const TableAction('pass')),
      throwsA(isA<RuleError>()),
    );
  });
  test('Mixed ranks are rejected; equal rank group can lead', () {
    final active = turn();
    final hand = game.handOf(active);
    final first = hand.first;
    final different = hand.firstWhere((c) => rankOf(c) != rankOf(first));
    expect(
      () => game.apply(active, TableAction('play', [first, different])),
      throwsA(isA<RuleError>()),
    );
    final pair = <String>[];
    for (final rank in ranks) {
      final group = hand.where((c) => rankOf(c) == rank).toList();
      if (group.length >= 2) {
        pair.addAll(group.take(2));
        break;
      }
    }
    game.apply(active, TableAction('play', pair));
    expect(game.view(active).table, pair);
    expect(game.handOf(active), isNot(contains(pair.first)));
    final next = turn();
    expect(
      () => game.apply(next, TableAction('play', [game.handOf(next).first])),
      throwsA(isA<RuleError>()),
    );
  });
  test('Lower rank cannot beat a higher rank and two passes reset trick', () {
    final leader = turn();
    final nextId =
        players[(players.indexWhere((p) => p.id == leader) + 1) %
                players.length]
            .id;
    // Controlled hands isolate the trick rules from shuffled cards.
    game.handOf(leader)
      ..clear()
      ..addAll(['heart_king', 'heart_two']);
    game.handOf(nextId)
      ..clear()
      ..addAll(['club_three', 'club_two']);
    game.apply(leader, const TableAction('play', ['heart_king']));
    expect(
      () => game.apply(nextId, const TableAction('play', ['club_three'])),
      throwsA(isA<RuleError>()),
    );
    game.apply(turn(), const TableAction('pass'));
    game.apply(turn(), const TableAction('pass'));
    expect(game.view(leader).table, isEmpty);
    expect(turn(), leader);
  });
  test('Finishing all but one player ends the game and assigns placements', () {
    final first = turn();
    final second =
        players[(players.indexWhere((p) => p.id == first) + 1) % players.length]
            .id;
    game.handOf(first)
      ..clear()
      ..add('club_three');
    game.handOf(second)
      ..clear()
      ..add('club_four');
    game.apply(first, const TableAction('play', ['club_three']));
    game.apply(second, const TableAction('play', ['club_four']));
    expect(game.finished, isTrue);
    expect(
      game.view(first).players.map((p) => p.note),
      unorderedEquals(['#1', '#2', '#3']),
    );
    expect(game.view(first).actions, isEmpty);
  });
}
