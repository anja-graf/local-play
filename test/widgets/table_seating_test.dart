import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/widgets/table_activity_layer.dart';
import 'package:localplay/features/play_game/widgets/game_animation.dart';

void main() {
  GameViewState state() => GameViewState(
    gameType: GameType.uno,
    phase: GamePhase.playing,
    title: 'UNO',
    status: 'Playing',
    you: 'host',
    players: const [
      PlayerView(id: 'host', name: 'Host', turn: true),
      PlayerView(id: 'bot', name: 'Bot', bot: true, count: 4),
    ],
    actions: const [
      ActionView('difficulty_easy', 'Easy'),
      ActionView('difficulty_medium', 'Medium'),
    ],
    gameData: {
      'botDifficulty': 'medium',
      'activityRound': 1,
      'activity': [
        {'id': 1, 'actor': 'bot', 'kind': 'draw', 'label': 'Drew earlier'},
        {'id': 2, 'actor': 'bot', 'kind': 'play', 'label': 'Played recently'},
      ],
    },
  );
  Widget app(List<TableAction> sent) => MaterialApp(
    home: Scaffold(
      body: TableActivityLayer(
        view: state(),
        onAction: (action) {
          sent.add(action);
          return true;
        },
        child: const SizedBox.expand(),
      ),
    ),
  );
  testWidgets('opponent backs show public count without private card IDs', (
    tester,
  ) async {
    await tester.pumpWidget(app([]));
    expect(tester.widget<OpponentHand>(find.byType(OpponentHand)).count, 4);
    expect(find.byIcon(Icons.diamond_outlined), findsNWidgets(4));
  });
  testWidgets('history stays closed until its icon is pressed', (tester) async {
    await tester.pumpWidget(app([]));
    expect(find.text('Bot Drew earlier'), findsNothing);
    await tester.tap(find.byTooltip('Recent actions'));
    await tester.pumpAndSettle();
    expect(find.text('Bot Drew earlier'), findsOneWidget);
  });
  testWidgets('bot avatar opens existing global difficulty controls', (
    tester,
  ) async {
    final sent = <TableAction>[];
    await tester.pumpWidget(app(sent));
    expect(find.text('Easy'), findsNothing);
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Easy'));
    await tester.pumpAndSettle();
    expect(sent.single.id, 'difficulty_easy');
  });
  testWidgets('holding and dragging to the table submits one play', (
    tester,
  ) async {
    var plays = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TableActivityLayer(
            view: state(),
            child: Column(
              children: [
                const ActivityAnchor(
                  name: 'table',
                  child: SizedBox(
                    key: ValueKey('target'),
                    width: 120,
                    height: 80,
                  ),
                ),
                const SizedBox(height: 110),
                SwipeToPlay(
                  onPlay: () async {
                    plays++;
                    return true;
                  },
                  child: const SizedBox(
                    key: ValueKey('card'),
                    width: 65,
                    height: 95,
                    child: ColoredBox(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('card'))),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(
      tester.getCenter(find.byKey(const ValueKey('target'))),
    );
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(plays, 1);
  });
}
