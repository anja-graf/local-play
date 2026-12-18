import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/uno/uno.dart';
import 'package:localplay/features/play_game/games/uno/uno_table_game.dart';

const players = [
  TablePlayer('host', 'Host'),
  TablePlayer('alice', 'Alice'),
  TablePlayer('bob', 'Bob'),
];

void main() {
  late UnoGame game;
  setUp(() => game = UnoGame(['Host', 'Alice', 'Bob'], random: Random(42)));
  List<UnoCard> allCards() => [
    ...game.drawPile,
    ...game.discardPile,
    ...game.players.expand((p) => p.hand),
  ];
  // Use real cards from the shuffled deck, relocating them without duplication.
  UnoCard moveCard(UnoColor color, String value, List<UnoCard> destination) {
    final card = allCards().firstWhere(
      (c) => c.color == color && c.value == value,
    );
    for (final pile in [
      game.drawPile,
      game.discardPile,
      ...game.players.map((p) => p.hand),
    ]) {
      pile.remove(card);
    }
    destination.add(card);
    return card;
  }

  void prepareRedFive() {
    game.drawPile.addAll(game.discardPile);
    game.discardPile.clear();
    moveCard(UnoColor.red, '5', game.discardPile);
    game.activeColor = UnoColor.red;
    // Keep at least two cards after playing so turn rules are not masked by UNO.
    game.drawPile.addAll(game.players[0].hand);
    game.players[0].hand.clear();
    moveCard(UnoColor.green, '7', game.players[0].hand);
    moveCard(UnoColor.blue, '8', game.players[0].hand);
  }

  test(
    '108 physical cards have unique IDs and initial hands contain seven cards',
    () {
      expect(allCards().length, 108);
      expect(allCards().map((c) => c.id).toSet().length, 108);
      expect(game.players.every((p) => p.hand.length == 7), isTrue);
      expect(game.topCard.isWild || game.topCard.isAction, isFalse);
      expect(game.activeColor, game.topCard.color);
      final duplicateFaces = allCards()
          .where((c) => c.assetName == 'R1')
          .toList();
      expect(duplicateFaces.length, 2);
      expect(duplicateFaces.first.id, isNot(duplicateFaces.last.id));
      expect(duplicateFaces.first.assetPath, duplicateFaces.last.assetPath);
    },
  );
  test('Match colour or value, allow wild cards, reject other cards', () {
    prepareRedFive();
    expect(game.canPlay(const UnoCard(UnoColor.red, '9')), isTrue);
    expect(game.canPlay(const UnoCard(UnoColor.blue, '5')), isTrue);
    expect(game.canPlay(const UnoCard(UnoColor.wild, 'Wild')), isTrue);
    expect(game.canPlay(const UnoCard(UnoColor.blue, '2')), isFalse);
  });
  test('Ordinary play changes colour and moves to next player', () {
    prepareRedFive();
    final card = moveCard(UnoColor.blue, '5', game.activePlayer.hand);
    game.playCard(card);
    expect(game.topCard, same(card));
    expect(game.activeColor, UnoColor.blue);
    expect(game.currentPlayer, 1);
    expect(allCards().length, 108);
  });
  test('Illegal or unowned cards do not change state', () {
    prepareRedFive();
    final before = List.of(game.activePlayer.hand);
    game.playCard(before.first);
    game.playCard(const UnoCard(UnoColor.red, '5', serial: 999));
    expect(game.currentPlayer, 0);
    expect(game.activePlayer.hand, before);
    expect(game.topCard.value, '5');
  });
  test('Skip skips the next player', () {
    prepareRedFive();
    final card = moveCard(UnoColor.red, 'Skip', game.activePlayer.hand);
    game.playCard(card);
    expect(game.currentPlayer, 2);
  });
  test('Reverse switches direction', () {
    prepareRedFive();
    final card = moveCard(UnoColor.red, 'Reverse', game.activePlayer.hand);
    game.playCard(card);
    expect(game.direction, -1);
    expect(game.currentPlayer, 2);
  });
  test('Draw two adds two cards to next player and skips them', () {
    prepareRedFive();
    final card = moveCard(UnoColor.red, '+2', game.activePlayer.hand);
    final count = game.players[1].hand.length;
    game.playCard(card);
    expect(game.players[1].hand.length, count + 2);
    expect(game.currentPlayer, 2);
    expect(allCards().length, 108);
  });
  test('Wild draw four chooses colour and penalizes next player', () {
    prepareRedFive();
    final card = moveCard(UnoColor.wild, '+4', game.activePlayer.hand);
    final count = game.players[1].hand.length;
    game.playCard(card, chosenColor: UnoColor.green);
    expect(game.players[1].hand.length, count + 4);
    expect(game.currentPlayer, 2);
    expect(game.activeColor, UnoColor.green);
    expect(allCards().map((c) => c.id).toSet().length, 108);
  });
  test('Drawing adds a card and advances turn', () {
    final n = game.activePlayer.hand.length;
    game.drawCard();
    expect(game.players[0].hand.length, n + 1);
    expect(game.currentPlayer, 1);
  });
  test('An empty draw pile recycles discards but preserves top card', () {
    final top = game.topCard;
    final recycled = game.drawPile.removeLast();
    game.discardPile.insert(0, recycled);
    // Move the remaining cards into another hand to simulate exhaustion.
    game.players[2].hand.addAll(game.drawPile);
    game.drawPile.clear();
    game.drawCard();
    expect(game.topCard, same(top));
    expect(game.discardPile, [top]);
    expect(game.players[0].hand, contains(recycled));
    expect(allCards().length, 108);
  });
  void prepareUno() {
    prepareRedFive();
    game.drawPile.add(game.players[0].hand.removeLast());
    final card = moveCard(UnoColor.red, '1', game.activePlayer.hand);
    game.playCard(card);
  }

  test('Calling UNO protects the player from the penalty', () {
    prepareUno();
    expect(game.unoPlayerIndex, 0);
    game.callUno(0);
    game.catchUno(1);
    expect(game.unoCalled, isTrue);
    expect(game.players[0].hand.length, 1);
  });
  test(
    'Another player can catch missed UNO and apply two-card penalty once',
    () {
      prepareUno();
      game.catchUno(0);
      expect(game.players[0].hand.length, 1);
      game.catchUno(1);
      expect(game.players[0].hand.length, 3);
      game.catchUno(2);
      expect(game.players[0].hand.length, 3);
    },
  );
  test('Playing final card wins and ends further moves', () {
    prepareRedFive();
    game.drawPile.addAll(game.players[0].hand);
    game.players[0].hand.clear();
    final card = moveCard(UnoColor.red, '1', game.activePlayer.hand);
    game.playCard(card);
    expect(game.winner, 'Host');
    game.drawCard();
    expect(game.players[0].hand, isEmpty);
  });
  group('Host adapter', () {
    test(
      'Private unique IDs, shared discard, correct turn and action validation',
      () {
        final table = UnoTableGame(players, Random(42));
        final host = table.view('host');
        final alice = table.view('alice');
        expect(host.hand.toSet().intersection(alice.hand.toSet()), isEmpty);
        expect(host.table, alice.table);
        expect(alice.actions, isEmpty);
        expect(
          () => table.apply('alice', const TableAction('draw')),
          throwsA(isA<RuleError>()),
        );
        expect(
          () => table.apply('host', const TableAction('draw', ['bad'])),
          throwsA(isA<RuleError>()),
        );
        expect(table.view('host').toJson(), host.toJson());
        table.apply('host', const TableAction('draw'));
        expect(table.view('host').hand.length, 8);
        expect(table.view('alice').actions.map((a) => a.id), contains('draw'));
      },
    );
    test('Bot progresses to human turn or finished game', () {
      final table = UnoTableGame([
        players.first,
        const TablePlayer('bot', 'Bot', bot: true),
      ], Random(42));

      table.apply('host', const TableAction('draw'));

      expect(table.hasAutomaticStep, isTrue);

      // Execute scheduled bot moves.
      for (var i = 0; i < 100 && table.hasAutomaticStep; i++) {
        table.automaticStep();
      }

      expect(table.hasAutomaticStep, isFalse);
      expect(
        table.finished ||
            table.view('host').players.any((p) => p.id == 'host' && p.turn),
        isTrue,
      );
    });
  });
}
