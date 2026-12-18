import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/play_game/game_page.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack_definition.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/blackjack/blackjack.dart';

// Route, Hero and dialog transitions are finite, but some UI animations
// can keep scheduling frames indefinitely. Advance a fixed number of frames
// instead of waiting for the entire scheduler to become idle.
Future<void> pumpNavigation(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump();
}

class SingleRoundBlackjackDefinition extends BlackjackDefinition {
  const SingleRoundBlackjackDefinition();

  @override
  TableGame createGame(
    List<TablePlayer> players,
    Random random, {
    int initialHandSize = 5,
  }) => Blackjack(players, random, continuous: false);
}

void main() {
  setUp(() {
    AppSettings.instance = AppSettings();
    addTearDown(AppSettings.instance.dispose);
  });

  Future<void> openGame(WidgetTester tester, GameSession session) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                await Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => GamePage(session: session),
                  ),
                );
                // Mirror HostPage's handling of the round after navigation.
                session.reset();
              },
              child: const Text('Open game'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open game'));
    await pumpNavigation(tester);
    expect(find.byType(GamePage), findsOneWidget);
  }

  testWidgets('Finished round returns directly without confirmation', (
    tester,
  ) async {
    final session = GameSession(
      const SingleRoundBlackjackDefinition(),
      random: Random(7),
    );
    addTearDown(session.close);
    session.start();
    const host = GameSession.hostId;
    if (session.hasRemainingHumanPlayers) {
      session.apply(
        host,
        const TableAction('stand'),
        version: session.viewState(host).version,
      );
    }
    expect(session.hasRemainingHumanPlayers, isFalse);
    await openGame(tester, session);
    await tester.binding.handlePopRoute();
    await pumpNavigation(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(GamePage), findsNothing);
    expect(find.text('Open game'), findsOneWidget);
    expect(session.started, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Active round still requires confirmation', (tester) async {
    final session = GameSession(const FreePlayDefinition(), random: Random(7));
    addTearDown(session.close);
    session.start();
    await openGame(tester, session);
    await tester.binding.handlePopRoute();
    await pumpNavigation(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(session.started, isTrue);
    // Dismiss the dialog without ending the game.
    await tester.tap(find.text('Cancel'));
    await pumpNavigation(tester);
    expect(find.byType(GamePage), findsOneWidget);
    expect(session.started, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
