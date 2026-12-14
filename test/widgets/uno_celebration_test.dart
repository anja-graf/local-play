import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/features/play_game/widgets/game_animation.dart';

void main() {
  testWidgets('Dismissed winner stays dismissed until a new result milestone', (
    tester,
  ) async {
    Future<void> show(String id, String message) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WinCelebration(
              active: true,
              eventId: id,
              message: message,
              confetti: false,
              child: const Center(child: Text('Game')),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
    }

    await show('uno-winner', 'Bot 1 wins!');
    expect(find.text('Bot 1 wins!'), findsOneWidget);
    await tester.tap(find.text('Tap to dismiss'));
    await tester.pump();
    expect(find.text('Bot 1 wins!'), findsNothing);

    await show('uno-winner', 'Bot 1 wins!');
    expect(find.text('Bot 1 wins!'), findsNothing);
    await show('uno-place-2', 'You finished #2!');
    expect(find.text('You finished #2!'), findsOneWidget);
    expect(find.text('Bot 1 wins!'), findsNothing);
    expect(find.text('Game'), findsOneWidget);
  });
}
