import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/widgets/action_buttons.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));
  testWidgets(
    'Selection-dependent action is disabled until a card is selected',
    (tester) async {
      const play = ActionView('play', 'Play', selection: true);
      const draw = ActionView('draw', 'Draw');
      ActionView? chosen;
      Future<void> render(bool selected) => tester.pumpWidget(
        wrap(
          ActionButtons(
            actions: const [play, draw],
            hasSelection: selected,
            onAction: (a) => chosen = a,
          ),
        ),
      );
      await render(false);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Play'))
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Draw'));
      expect(chosen, same(draw));
      await render(true);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Play'))
            .onPressed,
        isNotNull,
      );
      await tester.tap(find.text('Play'));
      expect(chosen, same(play));
    },
  );
  testWidgets('Empty waiting state displays a message rather than actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(ActionButtons(actions: const [], waiting: true, onAction: (_) {})),
    );
    expect(find.text('Waiting for other players…'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });
}
