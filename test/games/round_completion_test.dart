import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';

void main() {
  test('Ranked UNO continues after first winner and assigns last place', () {
    final game = UnoGame(
      ['A', 'B', 'C'],
      random: Random(4),
      continueAfterWin: true,
    );
    final color = game.activeColor;
    for (var i = 0; i < 3; i++) {
      game.players[i].hand
        ..clear()
        ..add(UnoCard(color, '${i + 1}', serial: 200 + i));
    }
    game.playCard(game.activePlayer.hand.single);
    expect(game.winner, 'A');
    expect(game.finished, isFalse);
    expect(game.placements, [0]);
    expect(game.currentPlayer, 1);
    expect(game.isActive(0), isFalse);
    expect(game.isActive(1), isTrue);
    expect(game.isActive(2), isTrue);
    expect(game.nextActiveIndex(2), 1);
    game.playCard(game.activePlayer.hand.single);
    expect(game.finished, isTrue);
    expect(game.winner, 'A');
    expect(game.placements, [0, 1, 2]);
  });

  test('UNO draw penalties and reverse skip ranked players', () {
    final game = UnoGame(
      ['A', 'B', 'C', 'D'],
      random: Random(4),
      continueAfterWin: true,
    );
    final color = game.activeColor;
    game.players[0].hand
      ..clear()
      ..add(UnoCard(color, '1', serial: 200));
    game.playCard(game.activePlayer.hand.single);
    expect(game.currentPlayer, 1);
    game.players[1].hand
      ..clear()
      ..addAll([
        UnoCard(color, 'Reverse', serial: 201),
        UnoCard(color, '+2', serial: 202),
      ]);
    game.playCard(game.activePlayer.hand.first);
    expect(game.currentPlayer, 3);
    expect(game.nextActiveIndex(1), 3);
    game.callUno(1);
    game.players[3].hand.add(UnoCard(color, '+2', serial: 203));
    final before = game.players[2].hand.length;
    game.playCard(game.activePlayer.hand.last);
    expect(game.players[2].hand.length, before + 2);
    expect(game.players[0].hand, isEmpty);
    expect(game.currentPlayer, 1);
  });

  test('UNO human waiting for a bot turn still counts as remaining', () async {
    final session = GameSession(const UnoDefinition(), random: Random(7));
    addTearDown(session.close);
    session.start();
    const host = GameSession.hostId;
    session.apply(
      host,
      const TableAction('draw'),
      version: session.viewState(host).version,
    );
    expect(session.viewState(host).phase, GamePhase.playing);
    expect(session.hasRemainingHumanPlayers, isTrue);
    session.reset();
    expect(session.hasRemainingHumanPlayers, isFalse);
  });

  test('Blackjack waits for the other human after the host stands', () async {
    const host = GameSession.hostId;
    final participants = [
      const TablePlayer(host, 'Host'),
      const TablePlayer('player1', 'Guest'),
    ];
    final seed = Iterable<int>.generate(200).firstWhere((s) {
      final game = Blackjack(participants, Random(s));
      return participants.every(
        (p) => game.view(p.id).actions.any((a) => a.id == 'stand'),
      );
    });
    final session = GameSession(
      const BlackjackDefinition(),
      random: Random(seed),
    );
    addTearDown(session.close);
    final guest = session.authenticate(session.join('Guest'));
    session.start();
    session.apply(
      host,
      const TableAction('stand'),
      version: session.viewState(host).version,
    );
    expect(session.viewState(host).actions, isEmpty);
    expect(session.hasRemainingHumanPlayers, isTrue);
    session.apply(
      guest,
      const TableAction('stand'),
      version: session.viewState(guest).version,
    );
    expect(session.viewState(host).phase, GamePhase.playing);
    expect(session.viewState(host).gameData['roundComplete'], isTrue);
    expect(session.hasRemainingHumanPlayers, isTrue);
  });
}
