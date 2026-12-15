import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/game/game_message_handler.dart';
import 'package:localplay/core/networking/communication/network_message.dart';
import 'package:localplay/features/play_game/games/poker/poker_definition.dart';
import 'package:localplay/features/play_game/games/poker/poker.dart';
import 'package:localplay/features/play_game/games/poker/poker_hand_evaluator.dart';
import 'package:localplay/features/play_game/games/poker/poker_pots.dart';

const players = [
  TablePlayer('a', 'A'),
  TablePlayer('b', 'B'),
  TablePlayer('c', 'C'),
];
int score(String cards) => PokerHandEvaluator.best(cards.split(' '));
String turn(Poker game) => game.view('a').players.singleWhere((p) => p.turn).id;
int stackTotal(Poker game) => (game.view('a').gameData['stacks'] as Map).values
    .cast<int>()
    .fold(0, (a, b) => a + b);
void callOrCheck(Poker game) {
  final id = turn(game);
  final actions = game.view(id).actions;
  game.apply(
    id,
    TableAction(actions.any((a) => a.id == 'call') ? 'call' : 'check'),
  );
}

void main() {
  test(
    'session protocol accepts a raise target and rejects a stale version',
    () {
      final session = GameSession(const PokerDefinition(), random: Random(17));
      addTearDown(session.close);
      final token = session.join('Guest');
      final guest = session.authenticate(token);
      final handler = GameMessageHandler(session);
      session.start();
      var view = session.viewState(guest);
      if (!view.players.singleWhere((p) => p.id == guest).turn) {
        final host = session.viewState(GameSession.hostId);
        session.apply(
          GameSession.hostId,
          const TableAction('call'),
          version: host.version,
        );
        view = session.viewState(guest);
      }
      final payload = {
        'id': 'raise:100',
        'cards': <String>[],
        'version': view.version,
      };
      final message = NetworkMessage(type: 'action', payload: payload);
      final next = handler.handle(message, token);
      expect(next['version'], greaterThan(view.version));
      expect(
        () => handler.handle(message, token),
        throwsA(isA<NetworkMessageException>()),
      );
    },
  );
  test('all ten hand labels and category ordering', () {
    final examples = <String, String>{
      'High card': 'spade_ace club_king heart_nine diamond_six club_two',
      'One pair': 'spade_ace heart_ace club_king diamond_six club_two',
      'Two pair': 'spade_ace heart_ace club_king diamond_king club_two',
      'Three of a kind': 'spade_ace heart_ace club_ace diamond_six club_two',
      'Straight': 'spade_five heart_six club_seven diamond_eight club_nine',
      'Flush': 'heart_ace heart_king heart_nine heart_six heart_two',
      'Full house': 'spade_ace heart_ace club_ace diamond_six club_six',
      'Four of a kind': 'spade_ace heart_ace club_ace diamond_ace club_six',
      'Straight flush':
          'heart_five heart_six heart_seven heart_eight heart_nine',
      'Royal flush': 'heart_ten heart_jack heart_queen heart_king heart_ace',
    };
    var last = -1;
    for (final entry in examples.entries) {
      final value = score(entry.value);
      expect(PokerHandEvaluator.label(value), entry.key);
      expect(value, greaterThan(last));
      last = value;
    }
  });
  test('wheel, kickers, board ties and seven-card best hand', () {
    expect(
      score('spade_ace club_two heart_three diamond_four club_five'),
      lessThan(score('spade_two club_three heart_four diamond_five club_six')),
    );
    expect(
      score('spade_ace heart_ace club_king diamond_six club_two'),
      greaterThan(score('spade_ace heart_ace club_queen diamond_six club_two')),
    );
    const board = 'heart_ten heart_jack heart_queen heart_king heart_ace';
    expect(
      score('$board club_two spade_three'),
      score('$board club_four spade_five'),
    );
    expect(
      PokerHandEvaluator.label(
        score(
          'spade_ace heart_ace club_ace diamond_king club_king heart_king spade_two',
        ),
      ),
      'Full house',
    );
  });
  test('main and side pots: small stack can win only the main pot', () {
    final s = settlePokerPots(
      contributions: {'a': 50, 'b': 200, 'c': 200},
      live: {'a', 'b', 'c'},
      scores: {'a': 3, 'b': 2, 'c': 1},
      oddChipOrder: ['b', 'c', 'a'],
    );
    expect(s.payouts, {'a': 150, 'b': 300});
    expect(s.pots.map((p) => p['amount']), [150, 300]);
    expect(s.refunds, isEmpty);
  });
  test('folded chips, ties, odd chip and uncalled excess', () {
    final s = settlePokerPots(
      contributions: {'a': 51, 'b': 51, 'c': 20, 'd': 80},
      live: {'a', 'b', 'd'},
      scores: {'a': 9, 'b': 9, 'd': 1},
      oddChipOrder: ['b', 'a', 'c', 'd'],
    );
    expect(s.payouts, {'b': 87, 'a': 86});
    expect(s.refunds, {'d': 29});
  });
  test('heads up blind positions and first action', () {
    final game = Poker(players.take(2).toList(), Random(1));
    final view = game.view('a');
    final dealer = view.players.singleWhere((p) => p.note.contains(' · D'));
    expect(dealer.note, contains(' · SB'));
    expect(turn(game), dealer.id);
    callOrCheck(game);
    callOrCheck(game);
    expect(game.view('a').table, hasLength(3));
    expect(turn(game), isNot(dealer.id));
  });
  test(
    'private cards stay private until showdown; checks advance all streets',
    () {
      final game = Poker(players, Random(2));
      final a = game.view('a');
      final b = game.view('b');
      expect(a.hand, hasLength(2));
      expect(a.hand.toSet().intersection(b.hand.toSet()), isEmpty);
      expect(a.gameData['revealedHands'], isEmpty);
      for (
        var i = 0;
        i < 30 && game.view('a').gameData['handOver'] != true;
        i++
      ) {
        callOrCheck(game);
        final data = game.view('a').gameData;
        if (data['handOver'] != true) {
          expect(stackTotal(game) + (data['pot'] as int), 3000);
        }
      }
      final end = game.view('a');
      expect(end.gameData['handOver'], isTrue);
      expect(end.table, hasLength(5));
      expect(end.gameData['revealedHands'], hasLength(3));
      expect(stackTotal(game), 3000);
      expect(game.finished, isFalse);
      final old = Map<String, int>.from(end.gameData['stacks'] as Map);
      game.apply('a', const TableAction('nextHand'));
      expect(game.view('a').gameData['handNumber'], 2);
      expect(game.view('a').gameData['revealedHands'], isEmpty);
      expect(
        stackTotal(game) + (game.view('a').gameData['pot'] as int),
        old.values.reduce((a, b) => a + b),
      );
    },
  );
  test('rejects out-of-turn and invalid raise without changing chips', () {
    final game = Poker(players, Random(3));
    final id = turn(game);
    final data = game.view(id).gameData;
    final before = stackTotal(game);
    final outsider = players.firstWhere((p) => p.id != id).id;
    expect(
      () => game.apply(outsider, const TableAction('fold')),
      throwsA(isA<RuleError>()),
    );
    expect(
      () => game.apply(
        id,
        TableAction('raise:${(data['minRaiseTo'] as int) - 1}'),
      ),
      throwsA(isA<RuleError>()),
    );
    expect(
      () => game.apply(
        id,
        TableAction('raise:${(data['maxRaiseTo'] as int) + 1}'),
      ),
      throwsA(isA<RuleError>()),
    );
    expect(stackTotal(game), before);
    expect(turn(game), id);
    game.apply(id, const TableAction('raise:100'));
    expect(game.view(turn(game)).gameData['minRaiseTo'], 180);
  });
  test('all-in runs out board without further actions and conserves chips', () {
    final game = Poker(players, Random(4));
    game.apply(turn(game), const TableAction('allIn'));
    for (
      var i = 0;
      i < 10 && game.view('a').gameData['handOver'] != true;
      i++
    ) {
      game.apply(turn(game), const TableAction('call'));
    }
    expect(game.view('a').gameData['handOver'], isTrue);
    expect(game.view('a').table, hasLength(5));
    expect(stackTotal(game), 3000);
    expect(game.view('a').gameData['revealedHands'], hasLength(3));
  });
  test('folded cards are never exposed', () {
    final game = Poker(players, Random(5));
    final folded = turn(game);
    game.apply(folded, const TableAction('fold'));
    for (
      var i = 0;
      i < 30 && game.view('a').gameData['handOver'] != true;
      i++
    ) {
      callOrCheck(game);
    }
    expect(game.view('a').gameData['handOver'], isTrue);
    expect(
      (game.view('a').gameData['revealedHands'] as Map).containsKey(folded),
      isFalse,
    );
    expect(stackTotal(game), 3000);
  });
  test('bot produces legal actions without private opponent information', () {
    final game = Poker(const [
      TablePlayer('a', 'A'),
      TablePlayer('b', 'Bot', bot: true),
    ], Random(6));
    for (var i = 0; i < 150 && !game.finished; i++) {
      final view = game.view('a');
      if (game.hasAutomaticStep) {
        game.automaticStep();
      } else if (view.gameData['handOver'] == true) {
        game.apply('a', const TableAction('nextHand'));
      } else {
        callOrCheck(game);
      }
      final data = game.view('a').gameData;
      expect(
        stackTotal(game) + (data['handOver'] == true ? 0 : data['pot'] as int),
        2000,
      );
    }
  });
}
