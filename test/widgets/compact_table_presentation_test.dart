import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/widgets/default_game_view.dart';
import 'package:localplay/features/play_game/widgets/table_activity_layer.dart';

GameViewState snapshot({bool thinking = false}) => GameViewState(
  gameType: GameType.uno,
  phase: GamePhase.playing,
  title: 'UNO',
  status: thinking ? 'Bot is thinking…' : 'Your turn',
  info: 'Last action',
  you: 'host',
  players: [
    PlayerView(id: 'host', name: 'Host', turn: !thinking),
    PlayerView(id: 'bot', name: 'Bot', bot: true, turn: thinking, count: 3),
  ],
  actions: thinking ? [] : const [ActionView('draw', 'Draw card')],
  gameData: {'botThinking': thinking, 'drawCount': 5},
);

void main() {
  testWidgets('bot thinking ring does not move the table', (tester) async {
    const tableKey = ValueKey('table-position');
    Widget frame(bool thinking) => MaterialApp(
      home: Scaffold(
        body: TableActivityLayer(
          view: snapshot(thinking: thinking),
          child: const Center(
            child: SizedBox(key: tableKey, height: 100, width: 100),
          ),
        ),
      ),
    );
    await tester.pumpWidget(frame(false));
    await tester.pumpAndSettle();
    final initial = tester.getTopLeft(find.byKey(tableKey));
    expect(find.text('Your turn'), findsNothing);
    await tester.pumpWidget(frame(true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(tableKey)), initial);
    expect(find.text('Bot is thinking…'), findsNothing);
    await tester.pumpWidget(frame(false));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('gesture hints expand only with action buttons', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DefaultGameView(
              view: snapshot(),
              onAction: (_) => true,
              showDrawPile: true,
            ),
          ),
        ),
      ),
    );
    const gestureHint = 'Tap the deck or drag it to your hand to draw.';
    expect(find.text('Your turn'), findsNothing);
    expect(find.text('Last action'), findsNothing);
    expect(find.text(gestureHint), findsNothing);
    await tester.tap(find.text('Show action buttons'));
    await tester.pump();
    expect(find.text(gestureHint), findsOneWidget);
    await tester.tap(find.text('Hide action buttons'));
    await tester.pump();
    expect(find.text(gestureHint), findsNothing);
  });
}
