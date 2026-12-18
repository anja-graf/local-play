import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/features/play_game/widgets/game_animation.dart';
import 'package:localplay/features/play_game/widgets/table_activity_layer.dart';

void main() {
  testWidgets(
    'a second tap updates the moving card fan, cancelling removes it',
    (tester) async {
      final selected = <String>{};
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (context, update) => AnimatedHand(
                  cards: const ['A', 'B', 'C'],
                  selected: selected,
                  cardBuilder: (id) => SizedBox(
                    width: 60,
                    height: 85,
                    child: Center(child: Text(id)),
                  ),
                  canPlay: (_) => true,
                  onPlay: (_) async => false,
                  onTap: (id) => update(() {
                    selected.addAll(['A', id]);
                  }),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('A')),
        pointer: 1,
      );
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump();
      await tester.pump();
      expect(
        tester.widget<CardFlightFan>(find.byType(CardFlightFan)).faces.length,
        1,
      );
      await tester.tap(find.text('B'), pointer: 2);
      await tester.pump();
      await tester.pump();
      expect(
        tester.widget<CardFlightFan>(find.byType(CardFlightFan)).faces.length,
        2,
      );
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(find.byType(CardFlightFan), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
