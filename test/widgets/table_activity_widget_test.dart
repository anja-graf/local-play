import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/widgets/table_activity_layer.dart';

GameViewState state(
  List<ActionView> actions, {
  int version = 1,
  bool turn = false,
}) => GameViewState(
  gameType: GameType.uno,
  phase: GamePhase.playing,
  title: 'UNO',
  status: 'Playing',
  you: 'host',
  version: version,
  players: [
    PlayerView(id: 'host', name: 'Host', turn: turn),
    PlayerView(id: 'b', name: 'Guest', turn: !turn, count: 4),
  ],
  actions: actions,
  gameData: {'activityRound': 1, 'activity': []},
);

void main() {
  testWidgets(
    'turn indicator distinguishes real actions from difficulty settings',
    (tester) async {
      Widget app(GameViewState view) => MaterialApp(
        home: Scaffold(
          body: TableActivityLayer(view: view, child: const SizedBox.expand()),
        ),
      );
      Finder announcement(String label) => find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.liveRegion == true &&
            widget.properties.label == label,
      );

      final waiting = state(const [ActionView('difficulty_easy', 'Easy')]);
      await tester.pumpWidget(app(waiting));
      expect(hasPlayableAction(waiting), isFalse);
      expect(find.text('Guest’s turn'), findsNothing);
      expect(announcement('Guest’s turn'), findsOneWidget);
      final waitingColor = tableSurface(
        tester.element(find.byType(TableActivityLayer)),
        waiting,
      );

      final ready = state(
        const [ActionView('draw', 'Draw')],
        version: 2,
        turn: true,
      );
      await tester.pumpWidget(app(ready));
      await tester.pump(const Duration(milliseconds: 300));
      expect(hasPlayableAction(ready), isTrue);
      expect(find.text('Your turn'), findsNothing);
      expect(announcement('Your turn'), findsOneWidget);
      expect(announcement('Guest’s turn'), findsNothing);
      final readyColor = tableSurface(
        tester.element(find.byType(TableActivityLayer)),
        ready,
      );
      expect(readyColor, isNot(waitingColor));
      expect(tester.takeException(), isNull);
    },
  );
}
