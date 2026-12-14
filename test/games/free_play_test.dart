import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/free_play/free_play.dart';

const players = [
  TablePlayer('host', 'Host'),
  TablePlayer('alice', 'Alice'),
  TablePlayer('bob', 'Bob'),
];

void main() {
  late FreePlay game;
  setUp(() => game = FreePlay(players, Random(42), 5));
  test('Deals the requested number of cards without duplication', () {
    expect(game.deck.length, 37);
    expect(game.hands.values.every((h) => h.length == 5), isTrue);
    expect(
      <dynamic>{...game.deck, ...game.hands.values.expand((h) => h)}.length,
      52,
    );
  });
  test('Draw, play, take and give transfer the same physical card', () {
    game.apply('host', const TableAction('draw'));
    final card = game.handOf('host').last;
    game.apply('host', TableAction('play', [card]));
    expect(game.view('alice').table, [card]);
    expect(game.handOf('host'), isNot(contains(card)));
    game.apply('alice', const TableAction('take'));
    expect(game.handOf('alice'), contains(card));
    game.apply('alice', TableAction('give:bob', [card]));
    expect(game.handOf('bob'), contains(card));
    expect(game.handOf('alice'), isNot(contains(card)));
    expect(
      game.deck.length + game.hands.values.fold<int>(0, (n, h) => n + h.length),
      52,
    );
  });
  test('Hidden card is masked in all public views until flipped', () {
    final card = game.handOf('host').first;
    game.apply('host', TableAction('playHidden', [card]));
    for (final p in players) {
      expect(game.view(p.id).table, ['back']);
    }
    game.apply('alice', const TableAction('flip'));
    expect(game.view('bob').table, [card]);
    game.apply('bob', const TableAction('flip'));
    expect(game.view('alice').table, ['back']);
  });
  test('Host can deal, shuffle and collect all cards', () {
    game.apply('host', const TableAction('deal'));
    expect(game.hands.values.every((h) => h.length == 6), isTrue);
    final before = game.deck.toSet();
    game.apply('host', const TableAction('shuffle'));
    expect(game.deck.toSet(), before);
    game.apply('host', TableAction('playHidden', [game.handOf('host').first]));
    game.apply('host', const TableAction('collect'));
    expect(game.hands.values.every((h) => h.isEmpty), isTrue);
    expect(game.view('host').table, isEmpty);
    expect(game.deck.length, 52);
    expect(game.deck.toSet().length, 52);
  });
  test(
    'Invalid ownership, duplicate selection and non-host actions are rejected',
    () {
      final before = game.view('alice').toJson();
      final own = game.handOf('alice').first;
      for (final action in [
        TableAction('play', [game.handOf('host').first]),
        TableAction('play', [own, own]),
        const TableAction('play'),
        const TableAction('give:missing', ['x']),
        const TableAction('collect'),
        const TableAction('deal'),
        const TableAction('shuffle'),
        const TableAction('take'),
        const TableAction('flip'),
      ]) {
        expect(() => game.apply('alice', action), throwsA(isA<RuleError>()));
        expect(game.view('alice').toJson(), before);
      }
    },
  );
  test('Empty deck and impossible deal are rejected without losing cards', () {
    final full = FreePlay([players.first], Random(1), 52);
    expect(
      () => full.apply('host', const TableAction('draw')),
      throwsA(isA<RuleError>()),
    );
    expect(
      () => full.apply('host', const TableAction('deal')),
      throwsA(isA<RuleError>()),
    );
    expect(full.handOf('host').length, 52);
  });
}
