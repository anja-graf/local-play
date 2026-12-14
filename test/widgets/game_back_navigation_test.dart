import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/lobby/host_page.dart';
import 'package:localplay/features/play_game/game_page.dart';
import 'package:localplay/features/select_game/select_game_page.dart';
import 'package:localplay/features/select_game/widgets/game_artwork.dart';
import 'package:localplay/features/select_game/widgets/game_artwork_hero.dart';

void main() {
  setUp(() {
    AppSettings.instance = AppSettings();
    addTearDown(AppSettings.instance.dispose);
  });

  testWidgets('System back confirms round exit and returns via lobby', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: SelectGamePage()));
    await tester.pumpAndSettle();

    final artwork = find.byWidgetPredicate(
      (w) => w is GameArtworkHero && w.type == GameType.freePlay,
    );
    await tester.ensureVisible(artwork);
    await tester.pumpAndSettle();
    final size = tester.getSize(artwork);
    await tester.tap(artwork);
    await tester.pumpAndSettle();
    final lobby = find.byType(HostPage);
    final room = tester.widget<HostPage>(lobby).room;

    await tester.tap(find.text('Start Game'));
    await tester.pumpAndSettle();
    expect(find.byType(GamePage), findsOneWidget);
    expect(room.session.started, isTrue);

    // Android system back (not the AppBar's explicit back button).
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('End game?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(GamePage), findsOneWidget);
    expect(room.session.started, isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('End round'));
    await tester.pumpAndSettle();
    expect(lobby, findsOneWidget);
    expect(room.session.started, isFalse);
    expect(find.byType(GamePage), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SelectGamePage), findsOneWidget);
    expect(tester.getSize(artwork), size);
    expect(
      find.descendant(of: artwork, matching: find.byType(GameArtwork)),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
