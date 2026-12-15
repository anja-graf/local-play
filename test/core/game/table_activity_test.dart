import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/game/models/table_activity.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/poker/poker_hand_evaluator.dart';

void main() {
  test('public history is bounded, ordered and immutable', () {
    final history = TableActivity();
    final cards = ['heart_ace'];
    history.add('host', 'play', 'Played', publicCards: cards);
    cards.clear();
    expect(history.events.single['cards'], ['heart_ace']);
    for (var i = 0; i < 20; i++) {
      history.add('host', 'draw', 'Drew');
    }
    expect(history.events.length, TableActivity.limit);
    expect(history.events.last['id'], 21);
    expect(() => history.events.clear(), throwsUnsupportedError);
  });
  test(
    'face-down cards and gives never put private IDs in public activity',
    () async {
      final session = GameSession(
        const FreePlayDefinition(),
        random: Random(4),
      );
      addTearDown(session.close);
      final guest = session.authenticate(session.join('Guest'));
      session.start(initialHandSize: 3);
      var host = session.viewState(GameSession.hostId);
      final hidden = host.hand.first;
      session.apply(
        host.you,
        TableAction('playHidden', [hidden]),
        version: host.version,
      );
      host = session.viewState(host.you);
      final given = host.hand.first;
      session.apply(
        host.you,
        TableAction('give:$guest', [given]),
        version: host.version,
      );
      final guestView = session.viewState(guest);
      final history = guestView.gameData['activity'] as List;
      expect(history, hasLength(2));
      expect(history.every((e) => !(e as Map).containsKey('cards')), isTrue);
      expect(history.last['target'], guest);
      expect(guestView.table.last, 'back');
      expect(guestView.hand, contains(given));
      expect(guestView.hand, isNot(contains(hidden)));
      expect(
        session.viewState(GameSession.hostId).gameData['activity'],
        history,
      );
      final round = guestView.gameData['activityRound'];
      session.reset();
      session.start(initialHandSize: 2);
      expect(session.viewState(guest).gameData['activityRound'], isNot(round));
      expect(session.viewState(guest).gameData['activity'], isEmpty);
    },
  );
  test('best five cards identify royal flush from seven cards', () {
    const cards = [
      'heart_ten',
      'heart_jack',
      'heart_queen',
      'heart_king',
      'heart_ace',
      'spade_ace',
      'club_two',
    ];
    final best = PokerHandEvaluator.bestCards(cards);
    expect(best.toSet(), cards.take(5).toSet());
    expect(
      PokerHandEvaluator.label(PokerHandEvaluator.best(best)),
      'Royal flush',
    );
  });
}
