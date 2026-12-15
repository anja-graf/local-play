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
    'turn banner distinguishes real actions from difficulty settings',
    (tester) async {
      Widget app(GameViewState view) => MaterialApp(
        home: Scaffold(
          body: TableActivityLayer(view: view, child: const SizedBox.expand()),
        ),
      );
      await tester.pumpWidget(
        app(state(const [ActionView('difficulty_easy', 'Easy')])),
      );
      expect(find.text('Guest’s turn'), findsOneWidget);
      await tester.pumpWidget(
        app(state(const [ActionView('draw', 'Draw')], version: 2, turn: true)),
      );
      await tester.pump(const Duration(milliseconds: 220));
      expect(find.text('Your turn'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
