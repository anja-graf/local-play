import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/game_preferences.dart';
import 'package:localplay/features/play_game/games/uno/uno.dart';
import 'package:localplay/features/play_game/games/uno/uno_rules.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno_table_game.dart';

const first = UnoCard(UnoColor.red, '5', serial: 200);
const old = UnoCard(UnoColor.red, '7', serial: 201);
const drawn = UnoCard(UnoColor.red, '7', serial: 202);
const other = UnoCard(UnoColor.blue, '3', serial: 203);
const wild = UnoCard(UnoColor.wild, 'Wild', serial: 204);

UnoGame setup({
  UnoRules rules = const UnoRules(playAfterDraw: true),
  UnoCard next = drawn,
}) {
  final game = UnoGame(['Host', 'Guest'], rules: rules, random: Random(42));
  game.players.first.hand
    ..clear()
    ..addAll([old, other]);
  game.discardPile
    ..clear()
    ..add(first);
  game.activeColor = UnoColor.red;
  game.drawPile
    ..clear()
    ..addAll([const UnoCard(UnoColor.yellow, '2', serial: 205), next]);
  return game;
}

void main() {
  test('only the newly drawn playable card can be played; no second draw', () {
    final game = setup(
      rules: const UnoRules(playAfterDraw: true, identicalNumbers: true),
    );
    game.drawCard();
    expect(game.currentPlayer, 0);
    expect(game.awaitingDrawDecision, isTrue);
    expect(game.canPlay(drawn), isTrue);
    expect(game.canPlay(old), isFalse);
    expect(game.canPlayCards([drawn, old]), isFalse);
    final count = game.drawPile.length;
    game.drawCard();
    expect(game.drawPile.length, count);
    game.playCard(drawn);
    expect(game.currentPlayer, 1);
    expect(game.awaitingDrawDecision, isFalse);
    expect(game.topCard, drawn);
    expect(game.canPlay(old), isTrue);
  });

  test('passing advances and leaves the drawn card in hand', () {
    final game = setup();
    game.drawCard();
    game.passAfterDraw();
    expect(game.currentPlayer, 1);
    expect(game.awaitingDrawDecision, isFalse);
    expect(game.players.first.hand, contains(drawn));
  });

  test('unplayable cards and disabled option advance immediately', () {
    final unplayable = setup(next: const UnoCard(UnoColor.green, '1'));
    unplayable.drawCard();
    expect(unplayable.currentPlayer, 1);
    expect(unplayable.awaitingDrawDecision, isFalse);
    final disabled = setup(rules: const UnoRules());
    disabled.drawCard();
    expect(disabled.currentPlayer, 1);
    expect(disabled.awaitingDrawDecision, isFalse);
  });

  test('drawn wild card can pick a colour; draw penalties are unchanged', () {
    final game = setup(next: wild);
    game.drawCard();
    expect(game.awaitingDrawDecision, isTrue);
    game.playCard(wild, chosenColor: UnoColor.blue);
    expect(game.activeColor, UnoColor.blue);
    expect(game.currentPlayer, 1);
    final penalty = setup(
      rules: const UnoRules(playAfterDraw: true, stackDrawCards: true),
    );
    penalty.pendingDraw = 2;
    penalty.drawCard();
    expect(penalty.currentPlayer, 1);
    expect(penalty.awaitingDrawDecision, isFalse);
    expect(penalty.pendingDraw, 0);
  });

  test(
    'the adapter exposes only the drawn card and explicit pass to its owner',
    () {
      const players = [
        TablePlayer('host', 'Host'),
        TablePlayer('guest', 'Guest'),
      ];
      UnoTableGame? candidate;
      String? drawnId;
      for (var seed = 0; seed < 100; seed++) {
        final game = UnoTableGame(
          players,
          Random(seed),
          rules: const UnoRules(playAfterDraw: true),
        );
        final before = game.view('host').hand.toSet();
        game.apply('host', const TableAction('draw'));
        final after = game.view('host');
        if (after.actions.any((a) => a.id == 'pass')) {
          candidate = game;
          drawnId = after.hand.toSet().difference(before).single;
          break;
        }
      }
      expect(candidate, isNotNull);
      final game = candidate!;
      final id = drawnId!;
      expect(game.view('host').gameData['playableCards'], [id]);
      expect(game.view('guest').gameData['playableCards'], isEmpty);
      expect(game.view('guest').hand, isNot(contains(id)));
      expect(
        () => game.apply('host', const TableAction('draw')),
        throwsA(isA<RuleError>()),
      );
      expect(
        () => game.apply('guest', const TableAction('pass')),
        throwsA(isA<RuleError>()),
      );
      game.apply('host', const TableAction('pass'));
      expect(game.view('guest').actions.map((a) => a.id), contains('draw'));
    },
  );

  test('the lobby option is persisted without changing the old default', () {
    const definition = UnoDefinition(rules: UnoRules(playAfterDraw: true));
    final decoded = GamePreferences.decode(
      const UnoDefinition(),
      GamePreferences.encode(definition),
    ) as UnoDefinition;
    expect(decoded.rules.playAfterDraw, isTrue);
    expect(
      (GamePreferences.decode(
        const UnoDefinition(),
        {},
      ) as UnoDefinition).rules.playAfterDraw,
      isFalse,
    );
  });
}
