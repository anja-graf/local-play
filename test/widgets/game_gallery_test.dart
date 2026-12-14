import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/game_registry.dart';
import 'package:localplay/features/select_game/widgets/game_gallery_card.dart';
import 'package:localplay/features/select_game/widgets/game_artwork.dart';
import 'package:localplay/features/select_game/widgets/bot_stepper.dart';
import 'package:localplay/features/select_game/widgets/game_info_sheet.dart';

void main() {
  testWidgets('gallery card contains only game navigation and information', (
    tester,
  ) async {
    final game = GameRegistry.forType(GameType.uno);
    var opened = 0;
    var infoOpened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 170,
              child: GameGalleryCard(
                game: game,
                onOpen: () => opened++,
                onInfo: () => infoOpened++,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(BotStepper), findsNothing);
    expect(find.byTooltip('Add bot'), findsNothing);
    expect(find.byTooltip('Remove bot'), findsNothing);
    expect(find.byType(GameArtwork), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(
      find.descendant(
        of: find.byType(GameArtwork),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('How to play'));
    expect(infoOpened, 1);
    expect(opened, 0);
    await tester.tap(find.text('UNO'));
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recognisable game artwork is drawn without image assets', (
    tester,
  ) async {
    for (final type in [GameType.uno, GameType.werewolf, GameType.ludo]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 170,
                height: 110,
                child: GameArtwork(type: type),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(GameArtwork), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(
        find.descendant(
          of: find.byType(GameArtwork),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('lobby bot stepper starts at zero and respects capacity', (
    tester,
  ) async {
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: StatefulBuilder(
                builder: (context, setState) => BotStepper(
                  count: count,
                  maximum: 2,
                  onChanged: (value) => setState(() => count = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Add bot'));
    await tester.pumpAndSettle();
    expect(count, 1);
    await tester.tap(find.byTooltip('Add bot'));
    await tester.pumpAndSettle();
    expect(count, 2);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.add_circle_outline),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Remove bot'));
    await tester.pumpAndSettle();
    expect(count, 1);
  });

  testWidgets('info sheet shows actual rules and alternative names', (
    tester,
  ) async {
    final game = GameRegistry.forType(GameType.president);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGameInfoSheet(context, game),
              child: const Text('Info'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Info'));
    await tester.pumpAndSettle();
    expect(find.text('Also known as'), findsOneWidget);
    expect(find.textContaining('Arschloch'), findsOneWidget);
    expect(find.textContaining('Be the first to empty'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
