import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack.dart';

const players = [
  TablePlayer('host', 'Host'),
  TablePlayer('alice', 'Alice'),
  TablePlayer('bob', 'Bob'),
];

void main() {
  test('Blackjack scores number cards, face cards and multiple aces', () {
    expect(blackjackScore(['heart_two', 'club_seven']), 9);
    expect(blackjackScore(['heart_queen', 'club_king']), 20);
    expect(blackjackScore(['heart_ace', 'club_king']), 21);
    expect(blackjackScore(['heart_ace', 'club_ace', 'spade_nine']), 21);
    expect(blackjackScore(['heart_ace', 'club_king', 'spade_five']), 16);
    expect(blackjackScore(['heart_king', 'club_king', 'spade_five']), 25);
  });
  Blackjack activeGame() => Iterable<int>.generate(200)
      .map((s) => Blackjack(players, Random(s)))
      .firstWhere(
        (g) => players.every(
          (p) => g.view(p.id).actions.any((a) => a.id == 'hit'),
        ),
      );
  test('Initial hands are private and dealer hole card is hidden', () {
    final game = activeGame();
    expect(game.view('host').hand.length, 2);
    expect(
      game
          .view('alice')
          .hand
          .toSet()
          .intersection(game.view('host').hand.toSet()),
      isEmpty,
    );
    expect(game.view('host').table.last, 'back');
    expect(game.view('host').table, game.view('alice').table);
  });
  test('Hit draws exactly one card; bust removes player actions', () {
    final game = activeGame();
    game.handOf('host')
      ..clear()
      ..addAll(['heart_ten', 'club_king']);
    game.deck.add('spade_five');
    game.apply('host', const TableAction('hit'));
    expect(game.handOf('host').length, 3);
    expect(blackjackScore(game.handOf('host')), 25);
    expect(game.view('host').actions, isEmpty);
    expect(
      () => game.apply('host', const TableAction('hit')),
      throwsA(isA<RuleError>()),
    );
  });
  test(
    'After all stand, dealer reveals cards and final results are reported',
    () {
      final game = activeGame();
      for (final p in players) {
        game.apply(p.id, const TableAction('stand'));
      }
      expect(game.finished, isTrue);
      final view = game.view('host');
      expect(view.table, isNot(contains('back')));
      expect(blackjackScore(view.table), greaterThanOrEqualTo(17));
      expect(view.players.every((p) => p.note.isNotEmpty), isTrue);
      expect(view.actions, isEmpty);
    },
  );
}
