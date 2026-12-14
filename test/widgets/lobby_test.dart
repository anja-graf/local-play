import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/hosting_room.dart';
import 'package:localplay/core/game/models/game_type.dart';
import 'package:localplay/core/services/app_settings.dart';
import 'package:localplay/features/lobby/host_page.dart';
import 'package:localplay/features/play_game/game_registry.dart';
import 'package:localplay/features/select_game/select_game_page.dart';
import 'package:localplay/features/play_game/games/free_play/free_play_definition.dart';
import 'package:localplay/features/play_game/games/uno/uno_definition.dart';

void main() {
  setUp(() {
    AppSettings.instance = AppSettings();
    addTearDown(AppSettings.instance.dispose);
  });
  test('Wi-Fi QR escapes special characters in network credentials', () {
    expect(wifiQr('LocalPlay', 'secret'), 'WIFI:T:WPA;S:LocalPlay;P:secret;;');
    expect(
      wifiQr(r'A;B:C,D"E\F', 'p;w'),
      r'WIFI:T:WPA;S:A\;B\:C\,D\"E\\F;P:p\;w;;',
    );
  });
  testWidgets('Game selection lists each registered game', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: SelectGamePage()));
    await tester.pumpAndSettle();
    for (final game in GameRegistry.games) {
      final title = game.type == GameType.freePlay ? 'Free Play' : game.name;
      expect(find.text(title), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets('Lobby updates when a player joins and can remove them', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(600, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final room = HostingRoom(const FreePlayDefinition());
    addTearDown(room.close);
    await tester.pumpWidget(MaterialApp(home: HostPage(room: room)));
    expect(find.text('1 players'), findsOneWidget);
    final token = room.session.join('Alice');
    await tester.pumpAndSettle();
    expect(find.text('2 players'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Remove player'));
    await tester.tap(find.byTooltip('Remove player'));
    await tester.pumpAndSettle();
    expect(find.text('1 players'), findsOneWidget);
    expect(find.text('Alice'), findsNothing);
    expect(room.session.humans.length, 1);
    expect(() => room.session.authenticate(token), throwsException);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets(
    'Over-capacity lobby disables Start Game until excess player leaves',
    (tester) async {
      final room = HostingRoom(const FreePlayDefinition());
      addTearDown(room.close);
      const smallerGame = UnoDefinition();
      final limit = smallerGame.maxPlayers;
      expect(room.session.definition.maxPlayers, greaterThan(limit));
      for (var i = 1; i <= limit; i++) {
        room.session.join('P$i');
      }
      room.session.selectGame(smallerGame);
      await tester.pumpWidget(MaterialApp(home: HostPage(room: room)));
      final start = find.ancestor(
        of: find.text('Start Game'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      );
      expect(tester.widget<FilledButton>(start).onPressed, isNull);
      room.session.leave(room.session.humans.last.id);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(start).onPressed, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
