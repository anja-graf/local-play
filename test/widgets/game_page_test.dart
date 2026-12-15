import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_session.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/game_page.dart';
import 'package:localplay/features/play_game/widgets/game_animation.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';

void main() {
  testWidgets('Host UI updates after remote player action and local draw', (
    tester,
  ) async {
    final session = GameSession(const FreePlayDefinition());
    addTearDown(session.close);
    final alice = session.authenticate(session.join('Alice'));
    session.start(initialHandSize: 0);
    await tester.pumpWidget(MaterialApp(home: GamePage(session: session)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Free play: agree on your own rules.'), findsOneWidget);
    session.apply(
      alice,
      const TableAction('draw'),
      version: session.viewState(alice).version,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Alice drew a card.'), findsOneWidget);
    final deck = find.byType(DeckPile);
    expect(deck, findsOneWidget);
    await tester.ensureVisible(deck);
    await tester.pump();
    await tester.tap(deck);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(session.viewState(GameSession.hostId).hand.length, 1);
    expect(find.text('Host drew a card.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
