import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack.dart';
import 'package:localplay/features/play_game/widgets/default_game_view.dart';
import 'package:localplay/features/play_game/widgets/game_animation.dart';

GameViewState state({
  GameType type = GameType.president,
  List<String> hand = const ['first', 'second'],
  List<String> table = const [],
  List<ActionView> actions = const [
    ActionView('play', 'Play', selection: true),
  ],
  int version = 1,
}) => GameViewState(
  gameType: type,
  phase: GamePhase.playing,
  title: 'Test game',
  status: 'Your turn',
  you: 'host',
  players: const [PlayerView(id: 'host', name: 'Host')],
  version: version,
  hand: hand,
  table: table,
  actions: actions,
);

Widget harness(
  GameViewState view,
  List<TableAction> sent, {
  bool single = false,
  bool Function(String)? isWild,
  String? Function(String)? directSwipeAction,
}) => MaterialApp(
  home: Scaffold(
    body: ListView(
      children: [
        DefaultGameView(
          view: view,
          assetFor: (_) => '',
          singleSelection: single,
          isWild: isWild,
          directSwipeAction: directSwipeAction,
          onAction: (action) {
            sent.add(action);
            return true;
          },
        ),
      ],
    ),
  ),
);

void main() {
  test(
    'Blackjack exposes winner IDs only after finishing, including draws/losses',
    () {
      final outcomes = <String>{};
      for (var seed = 0; seed < 100; seed++) {
        final game = Blackjack(const [
          TablePlayer('host', 'Host'),
        ], Random(seed));
        if (!game.finished) {
          expect(game.view('host').gameData.containsKey('winnerIds'), isFalse);
          game.apply('host', const TableAction('stand'));
        }
        final result = game.view('host');
        expect(result.phase, GamePhase.finished);
        final note = result.players.single.note;
        final won = note == 'Won' || note == 'Blackjack — won';
        if (won) {
          expect(result.gameData['winnerIds'], ['host']);
        } else {
          expect(result.gameData['winnerIds'], isEmpty);
        }
        outcomes.add(won ? 'win' : 'not win');
      }
      expect(outcomes, containsAll(['win', 'not win']));
    },
  );

  testWidgets('multiple cards can be selected and played together', (
    tester,
  ) async {
    final sent = <TableAction>[];
    await tester.pumpWidget(harness(state(), sent));
    await tester.pumpAndSettle();
    await tester.tap(find.text('first'));
    await tester.tap(find.text('second'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Play'));
    await tester.tap(find.text('Play'));
    expect(sent.single.id, 'play');
    expect(sent.single.cards, ['first', 'second']);
  });

  testWidgets('UNO single-selection replaces the previous selection', (
    tester,
  ) async {
    final sent = <TableAction>[];
    await tester.pumpWidget(
      harness(state(type: GameType.uno), sent, single: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('first'));
    await tester.tap(find.text('second'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Play'));
    await tester.tap(find.text('Play'));
    expect(sent.single.cards, ['second']);
  });

  testWidgets('selection survives a version update but not a changed action', (
    tester,
  ) async {
    final sent = <TableAction>[];
    await tester.pumpWidget(harness(state(), sent));
    await tester.pumpAndSettle();
    await tester.tap(find.text('first'));
    await tester.pump();
    await tester.pumpWidget(harness(state(version: 2), sent));
    expect(find.text('1 card(s) selected'), findsOneWidget);
    await tester.pumpWidget(
      harness(
        state(
          version: 3,
          actions: const [ActionView('give', 'Give', selection: true)],
        ),
        sent,
      ),
    );
    expect(find.text('1 card(s) selected'), findsNothing);
    expect(sent, isEmpty);
  });

  testWidgets('swiping a wild card asks for colour and sends one card', (
    tester,
  ) async {
    final sent = <TableAction>[];
    final view = state(
      type: GameType.uno,
      hand: const ['wild'],
      actions: const [ActionView('play_red', 'Play wild red', selection: true)],
    );
    await tester.pumpWidget(
      harness(view, sent, single: true, isWild: (_) => true),
    );
    await tester.pumpAndSettle();
    final swipe = tester.widget<SwipeToPlay>(find.byType(SwipeToPlay));
    final pending = swipe.onPlay();
    await tester.pumpAndSettle();
    expect(find.text('Choose a colour'), findsOneWidget);
    await tester.tap(find.text('red'));
    await tester.pumpAndSettle();
    expect(await pending, isTrue);
    expect(sent.single.id, 'play_red');
    expect(sent.single.cards, ['wild']);
  });

  testWidgets(
    'old swipe callbacks cannot send an action after a version update',
    (tester) async {
      final sent = <TableAction>[];
      await tester.pumpWidget(harness(state(), sent));
      await tester.pumpAndSettle();
      final callback = tester
          .widget<SwipeToPlay>(find.byType(SwipeToPlay).first)
          .onPlay;
      await tester.pumpWidget(harness(state(version: 2), sent));
      expect(await callback(), isFalse);
      expect(sent, isEmpty);
    },
  );

  testWidgets('free play does not swipe a card into a give action', (
    tester,
  ) async {
    final sent = <TableAction>[];
    await tester.pumpWidget(
      harness(
        state(
          type: GameType.freePlay,
          actions: const [ActionView('give:guest', 'Give', selection: true)],
        ),
        sent,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwipeToPlay>(find.byType(SwipeToPlay).first).enabled,
      isFalse,
    );
  });

  testWidgets('hidden table cards can repeat without duplicate widget keys', (
    tester,
  ) async {
    final sent = <TableAction>[];
    await tester.pumpWidget(
      harness(state(table: const ['back', 'back']), sent),
    );
    await tester.pumpAndSettle();
    expect(find.text('back'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
