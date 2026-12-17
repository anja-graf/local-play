import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/features/play_game/games/uno/uno.dart';
import 'package:localplay/features/play_game/games/uno/uno_rules.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';
import 'package:localplay/core/game/game_model.dart';

void main() {
  UnoGame game(UnoRules rules, {int count = 3}) => UnoGame(
    List.generate(count, (i) => 'P$i'),
    rules: rules,
    random: Random(9),
    continueAfterWin: true,
  );

  test('default draw two skips the opponent in two player UNO', () {
    final g = game(const UnoRules(), count: 2);
    final attack = UnoCard(g.activeColor, '+2', serial: 200);
    g.players[0].hand.add(attack);
    final before = g.players[1].hand.length;
    g.playCard(attack);
    expect(g.players[1].hand.length, before + 2);
    expect(g.currentPlayer, 0);
  });
  test('optional penalty rule gives the next player their normal turn', () {
    final g = game(const UnoRules(skipAfterPenalty: false), count: 2);
    final attack = UnoCard(g.activeColor, '+2', serial: 200);
    g.players[0].hand.add(attack);
    final before = g.players[1].hand.length;
    g.playCard(attack);
    expect(g.players[1].hand.length, before + 2);
    expect(g.currentPlayer, 1);
  });
  test('mixed stacking adds +4 and +2, then consumes the full penalty', () {
    final g = game(const UnoRules(stackDrawCards: true));
    const four = UnoCard(UnoColor.wild, '+4', serial: 200);
    const two = UnoCard(UnoColor.blue, '+2', serial: 201);
    g.players[0].hand.add(four);
    g.players[1].hand.add(two);
    final before = g.players[2].hand.length;
    g.playCard(four, chosenColor: UnoColor.red);
    expect(g.currentPlayer, 1);
    expect(g.pendingDraw, 4);
    expect(g.canPlay(two), isTrue);
    expect(g.canPlay(const UnoCard(UnoColor.red, '1')), isFalse);
    g.playCard(two);
    expect(g.pendingDraw, 6);
    expect(g.currentPlayer, 2);
    g.drawCard();
    expect(g.pendingDraw, 0);
    expect(g.players[2].hand.length, before + 6);
    expect(g.currentPlayer, 0);
  });
  test(
    'identical number cards share one turn; mixed or repeated IDs are rejected',
    () {
      final g = game(const UnoRules(identicalNumbers: true));
      final first = UnoCard(g.activeColor, '7', serial: 200);
      final second = UnoCard(g.activeColor, '7', serial: 201);
      final different = UnoCard(g.activeColor, '8', serial: 202);
      g.activePlayer.hand.addAll([first, second, different]);
      final size = g.activePlayer.hand.length;
      expect(g.canPlayCards([first, first]), isFalse);
      expect(g.canPlayCards([first, different]), isFalse);
      g.playCards([first, different]);
      expect(g.activePlayer.hand.length, size);
      g.playCards([first, second]);
      expect(g.players[0].hand.length, size - 2);
      expect(g.currentPlayer, 1);
      expect(g.topCard, second);
    },
  );
  test('jump-in only accepts an exact number and colour outside the turn', () {
    final g = game(const UnoRules(jumpIn: true));
    final exact = UnoCard(g.topCard.color, g.topCard.value, serial: 200);
    final mismatch = UnoCard(
      g.topCard.color,
      g.topCard.value == '7' ? '8' : '7',
      serial: 201,
    );
    g.players[1].hand.addAll([exact, mismatch]);
    expect(g.canJumpIn(1, mismatch), isFalse);
    expect(g.canJumpIn(1, exact), isTrue);
    g.jumpIn(1, exact);
    expect(g.currentPlayer, 2);
    expect(g.topCard, exact);
  });
  test('starting cards are configured by the host definition', () {
    final definition = UnoDefinition(rules: const UnoRules(startingCards: 11));
    final g = definition.createGame([
      const TablePlayer('host', 'Host'),
      const TablePlayer('guest', 'Guest'),
    ], Random(7));
    expect(g.view('host').hand.length, 11);
    expect(g.view('guest').hand.length, 11);
    expect(g.view('host').actions.any((a) => a.id == 'drawTable'), isFalse);
  });
}
