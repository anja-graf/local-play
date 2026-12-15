import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/poker/poker_view.dart';

GameViewState state(int version, {bool canRaise = true}) => GameViewState(
  gameType: GameType.poker,
  phase: GamePhase.playing,
  title: 'Poker',
  status: 'Your turn',
  you: 'a',
  version: version,
  players: const [PlayerView(id: 'a', name: 'A')],
  actions: canRaise
      ? const [ActionView('raise', 'Raise'), ActionView('allIn', 'All-in')]
      : const [],
  gameData: {
    'street': 'Preflop',
    'pot': 30,
    'stacks': {'a': 980},
    'minRaiseTo': canRaise ? 40 : 0,
    'maxRaiseTo': canRaise ? 1000 : 0,
    'yourStreetBet': 20,
    'betLabel': 'Raise',
  },
);

void main() {
  testWidgets(
    'poker slider sends raise target, all-in and respects new state',
    (tester) async {
      final sent = <TableAction>[];
      Future<void> render(GameViewState view) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                PokerView(
                  view: view,
                  onAction: (action) {
                    sent.add(action);
                    return true;
                  },
                ),
              ],
            ),
          ),
        ),
      );
      await render(state(1));
      tester.widget<Slider>(find.byType(Slider)).onChanged!(250);
      await tester.pump();
      await tester.ensureVisible(find.text('Raise 250'));
      await tester.tap(find.text('Raise 250'));
      expect(sent.single.id, 'raise:250');
      await tester.ensureVisible(find.text('All-in'));
      await tester.tap(find.text('All-in'));
      expect(sent.last.id, 'allIn');
      await render(state(2));
      expect(tester.widget<Slider>(find.byType(Slider)).value, 40);
      await render(state(3, canRaise: false));
      expect(find.byType(Slider), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
