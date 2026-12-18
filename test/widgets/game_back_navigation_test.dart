import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/lobby/host_page.dart';
import 'package:localplay/features/play_game/game_page.dart';
import 'package:localplay/features/select_game/select_game_page.dart';
import 'package:localplay/features/select_game/widgets/game_artwork.dart';
import 'package:localplay/features/select_game/widgets/game_artwork_hero.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettings.instance = AppSettings();
    addTearDown(AppSettings.instance.dispose);
  });

  testWidgets('System back confirms round exit and returns via lobby', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: SelectGamePage()));
    await pumpNavigation(tester);

    final artwork = find.byWidgetPredicate(
      (w) => w is GameArtworkHero && w.type == GameType.freePlay,
    );
    await tester.ensureVisible(artwork);
    await pumpNavigation(tester);
    final size = tester.getSize(artwork);
    await tester.tap(artwork);
    await pumpNavigation(tester);
    final lobby = find.byType(HostPage);
    final room = tester.widget<HostPage>(lobby).room;

    await tester.tap(find.text('Start Game'));
    await pumpNavigation(tester);
    expect(find.byType(GamePage), findsOneWidget);
    expect(room.session.started, isTrue);

    // Android system back (not the AppBar's explicit back button).
    await tester.binding.handlePopRoute();
    await pumpNavigation(tester);
    expect(find.text('End game?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await pumpNavigation(tester);
    expect(find.byType(GamePage), findsOneWidget);
    expect(room.session.started, isTrue);

    await tester.binding.handlePopRoute();
    await pumpNavigation(tester);
    await tester.tap(find.text('End round'));
    await pumpNavigation(tester);
    await pumpNavigation(tester);
    expect(lobby, findsOneWidget);
    expect(room.session.started, isFalse);
    expect(find.byType(GamePage), findsNothing);

    await tester.pageBack();
    await pumpNavigation(tester);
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
