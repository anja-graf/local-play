import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';

void main() {
  test('Standard deck has all 52 unique cards', () {
    final deck = standardDeck(Random(42));
    expect(deck.length, 52);
    expect(deck.toSet(), {
      for (final suit in suits)
        for (final rank in ranks) '${suit}_$rank',
    });
    expect(standardDeck(Random(42)), deck);
    expect(rankOf('club_queen'), 'queen');
  });
  test('TableAction parses selections and defaults to no cards', () {
    final action = TableAction.fromJson({
      'id': 'play',
      'cards': ['heart_ace'],
    });
    expect(action.id, 'play');
    expect(action.cards, ['heart_ace']);
    expect(TableAction.fromJson({'id': 'draw'}).cards, isEmpty);
  });
  test('TableAction rejects malformed or oversized input', () {
    for (final payload in <Map<String, dynamic>>[
      {},
      {'id': 42},
      {'id': List.filled(101, 'x').join()},
      {'id': 'play', 'cards': 'bad'},
      {
        'id': 'play',
        'cards': [1],
      },
      {'id': 'play', 'cards': List.filled(53, 'heart_ace')},
    ]) {
      expect(() => TableAction.fromJson(payload), throwsA(isA<RuleError>()));
    }
  });
  test('ActionView passes a selection only when requested', () {
    const selected = ActionView('play', 'Play', selection: true);
    final cards = ['heart_ace'];
    final action = selected.toAction(cards);
    cards.clear();
    expect(action.cards, ['heart_ace']);
    expect(const ActionView('draw', 'Draw').toAction(['x']).cards, isEmpty);
    expect(selected.toJson(), {
      'id': 'play',
      'label': 'Play',
      'selection': true,
    });
  });
  test('View snapshots copy lists and withVersion preserves payload', () {
    final hand = ['heart_ace'];
    final view = GameViewState(
      gameType: GameType.freePlay,
      phase: GamePhase.playing,
      title: 'Test',
      status: 'Ready',
      you: 'host',
      hand: hand,
      players: [const PlayerView(id: 'host', name: 'Host', count: 1)],
      gameData: {'example': 1},
    );
    hand.clear();
    expect(view.hand, ['heart_ace']);
    expect(() => view.hand.clear(), throwsUnsupportedError);
    expect(view.withVersion(5).toJson(), {...view.toJson(), 'version': 5});
    expect(view.version, 0);
    expect(view.toJson().containsKey('privateCard'), isFalse);
  });
}
