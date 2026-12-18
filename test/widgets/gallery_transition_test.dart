import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/lobby/host_page.dart';
import 'package:localplay/features/select_game/select_game_page.dart';
import 'package:localplay/features/select_game/widgets/gallery_page_route.dart';
import 'package:localplay/features/select_game/widgets/game_artwork_hero.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettings.instance = AppSettings();
    addTearDown(AppSettings.instance.dispose);
  });

  testWidgets('Gallery artwork expands into the lobby and returns', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: SelectGamePage()));
    await tester.pumpAndSettle();

    final source = find.byType(GameArtworkHero).first;
    final artwork = tester.widget<GameArtworkHero>(source);
    final initialSize = tester.getSize(source);
    await tester.tap(source);
    await tester.pumpAndSettle();

    final lobby = find.byType(HostPage);
    expect(lobby, findsOneWidget);
    final target = find.descendant(
      of: lobby,
      matching: find.byType(GameArtworkHero),
    );
    expect(tester.widget<GameArtworkHero>(target).type, artwork.type);
    expect(tester.getSize(target).width, greaterThan(initialSize.width));
    final route = ModalRoute.of(tester.element(lobby))!;
    expect(route, isA<GalleryPageRoute<void>>());
    expect(route.transitionDuration, const Duration(milliseconds: 440));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SelectGamePage), findsOneWidget);
    expect(tester.widget<GameArtworkHero>(source).type, artwork.type);
    expect(tester.getSize(source), initialSize);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
    'Reduced motion disables the shared artwork flight and page animation',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const SelectGamePage(),
        ),
      );
      await tester.pumpAndSettle();
      final source = find.byType(GameArtworkHero).first;
      final mode = find.descendant(of: source, matching: find.byType(HeroMode));
      expect(tester.widget<HeroMode>(mode).enabled, isFalse);
      await tester.tap(source);
      await tester.pumpAndSettle();
      final route = ModalRoute.of(tester.element(find.byType(HostPage)))!;
      expect(route.transitionDuration, Duration.zero);
      expect(route.reverseTransitionDuration, Duration.zero);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
