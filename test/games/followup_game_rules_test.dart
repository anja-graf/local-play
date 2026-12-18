import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/game_preferences.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack_definition.dart';
import 'package:localplay/features/play_game/games/free_play/free_play.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_options.dart';
import 'package:localplay/features/play_game/games/president/president.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const players = [TablePlayer('host', 'Host'), TablePlayer('guest', 'Guest')];
  test(
    'Free Play deals privately, gives table cards and returns them to the deck',
    () {
      final game = FreePlay(players, Random(42), 0);
      expect(game.view('host').gameData['stackedTable'], isTrue);
      game.apply('host', const TableAction('drawGive:guest'));
      final privateCard = game.view('guest').hand.single;
      expect(game.view('host').hand, isEmpty);
      expect(game.activity.events.last['cards'], anyOf(isNull, isEmpty));
      expect(game.deck.length, 51);
      game.apply('guest', TableAction('playHidden', [privateCard]));
      expect(game.view('host').table, ['back']);
      expect(
        () => game.apply('host', const TableAction('tableGive:0:unknown')),
        throwsA(isA<RuleError>()),
      );
      game.apply('host', const TableAction('tableGive:0:guest'));
      expect(game.view('guest').hand, [privateCard]);
      expect(game.activity.events.last['cards'], anyOf(isNull, isEmpty));
      game.apply('guest', TableAction('returnDeck', [privateCard]));
      expect(game.deck.length, 52);
      game.apply('host', const TableAction('drawTable'));
      game.apply('guest', const TableAction('tableDeck:0'));
      expect(game.deck.toSet().length, 52);
      expect(game.view('host').table, isEmpty);
      expect(game.view('guest').hand, isEmpty);
    },
  );
  test('Free Play can return a card even to an empty deck', () {
    final game = FreePlay(players, Random(2), 0);
    while (game.deck.isNotEmpty) {
      game.apply('host', const TableAction('draw'));
    }
    expect(game.view('host').gameData['drawCount'], 0);
    final card = game.view('host').hand.first;
    game.apply('host', TableAction('returnDeck', [card]));
    expect(game.deck, [card]);
  });
  test('Blackjack automatically schedules another round with fresh hands', () {
    final game = const BlackjackDefinition().createGame(
      players,
      Random(42),
    ) as Blackjack;
    for (final p in players) {
      if (game.view(p.id).actions.any((a) => a.id == 'stand')) {
        game.apply(p.id, const TableAction('stand'));
      }
    }
    expect(game.finished, isFalse);
    expect(game.hasAutomaticStep, isTrue);
    expect(game.view('host').gameData['roundComplete'], isTrue);
    expect(game.automaticStepDelay, const Duration(seconds: 2));
    final epoch = game.actionEpoch;
    game.automaticStep();
    expect(game.view('host').gameData['blackjackRound'], 2);
    expect(game.actionEpoch, greaterThan(epoch));
    expect(game.view('host').hand.length, 2);
    expect(game.view('guest').hand.length, 2);
  });
  test(
    'solo Blackjack finishes immediately and schedules a short result break',
    () {
      final game = const BlackjackDefinition().createGame([
        players.first,
      ], Random(42)) as Blackjack;
      if (game.view('host').actions.any((a) => a.id == 'stand')) {
        game.apply('host', const TableAction('stand'));
      }
      expect(game.view('host').gameData['roundComplete'], isTrue);
      expect(game.hasAutomaticStep, isTrue);
      expect(game.automaticStepDelay, const Duration(seconds: 2));
      game.automaticStep();
      expect(game.view('host').gameData['blackjackRound'], 2);
      expect(game.view('host').hand.length, 2);
    },
  );
  test('President four equal ranks beat a higher single card on your turn', () {
    final game = President([
      ...players,
      const TablePlayer('third', 'Third'),
    ], Random(2));
    final lead = game.view('host').players.firstWhere((p) => p.turn).id;
    final next = game
        .players[(game.players.indexWhere((p) => p.id == lead) + 1) %
            game.players.length]
        .id;
    game.handOf(lead)
      ..clear()
      ..addAll(['heart_two', 'heart_king']);
    game.handOf(next)
      ..clear()
      ..addAll([
        'heart_three',
        'diamond_three',
        'club_three',
        'spade_three',
        'heart_four',
      ]);
    game.apply(lead, const TableAction('play', ['heart_two']));
    game.apply(
      next,
      const TableAction('play', [
        'heart_three',
        'diamond_three',
        'club_three',
        'spade_three',
      ]),
    );
    expect(game.view(lead).table.length, 4);
  });
  test('Lobby options persist independently per game', () async {
    SharedPreferences.setMockInitialValues({});
    expect(const UnoDefinition().rules.identicalNumbers, isTrue);
    const free = FreePlayDefinition(
      options: FreePlayOptions(lowestRank: 7, jokers: 2, stackedTable: false),
    );
    await GamePreferences.save(free);
    await GamePreferences.saveHand(GameType.freePlay, 3);
    final restored = await GamePreferences.load(
      const FreePlayDefinition(),
    ) as FreePlayDefinition;
    expect(restored.options.deckSize, 34);
    expect(restored.options.stackedTable, isFalse);
    expect(await GamePreferences.loadHand(GameType.freePlay), 3);
    expect(await GamePreferences.loadHand(GameType.uno), 5);
  });
}
