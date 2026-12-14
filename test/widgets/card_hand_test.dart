import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/features/play_game/widgets/card_hand.dart';
import 'package:localplay/features/play_game/widgets/playing_card.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));
  testWidgets('Empty hand displays fallback text', (tester) async {
    await tester.pumpWidget(
      wrap(const CardHand(cards: [], emptyText: 'Empty hand')),
    );
    expect(find.text('Empty hand'), findsOneWidget);
    expect(find.byType(PlayingCard), findsNothing);
  });
  testWidgets('Selected card and callback correspond to the same card ID', (
    tester,
  ) async {
    String? tapped;
    await tester.pumpWidget(
      wrap(
        CardHand(
          cards: const ['heart_ace', 'club_two'],
          selected: const {'club_two'},
          onToggleCard: (id) => tapped = id,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final widgets = tester
        .widgetList<PlayingCard>(find.byType(PlayingCard))
        .toList();
    expect(widgets.length, 2);
    expect(widgets[0].selected, isFalse);
    expect(widgets[1].selected, isTrue);
    await tester.tap(find.byType(PlayingCard).at(1));
    expect(tapped, 'club_two');
  });
}
