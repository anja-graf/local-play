import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/core/game/hosting_room.dart';
import 'package:localplay/core/networking/communication/host_service.dart';
import 'package:localplay/core/networking/connection/hotspot_service.dart';
import 'package:localplay/features/play_game/game_registry.dart';
import 'package:localplay/features/lobby/widgets/invite_players_sheet.dart';
import 'package:localplay/features/lobby/widgets/connection_qr_code.dart';

class _TestRoom extends HostingRoom {
  _TestRoom() : super(GameRegistry.forType(GameType.uno));
  @override
  HostingInfo get info => const HostingInfo(
    hotspot: HotspotInfo(
      ssid: 'TestNetwork',
      password: 'TestPassword',
      address: '192.168.43.1',
    ),
    mdnsStarted: true,
  );
  @override
  bool get isHosting => true;
}

void main() {
  testWidgets(
    'invite is a dismissible overlay with contrast and private details',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final room = _TestRoom();
      addTearDown(room.session.close);
      room.session.join('Guest');
      room.session.start();
      final version = room.session.viewState('host').version;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showInvitePlayersSheet(context, room),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(InvitePlayersSheet), findsOneWidget);
      expect(find.textContaining('TestPassword'), findsNothing);
      expect(find.textContaining('TestNetwork'), findsNothing);
      final qr = tester.widget<QrImageView>(find.byType(QrImageView));
      expect(qr.backgroundColor, Colors.white);
      expect(
        tester.widget<ConnectionQrCode>(find.byType(ConnectionQrCode)).data,
        wifiQr('TestNetwork', 'TestPassword'),
      );
      Finder textWith(String value) => find.byWidgetPredicate(
        (w) =>
            (w is SelectableText && (w.data?.contains(value) ?? false)) ||
            (w is Text && (w.data?.contains(value) ?? false)),
      );
      Future<void> tapVisible(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      // Wi-Fi details show only credentials and initially mask the password.
      await tapVisible(find.text('Connection details'));
      expect(textWith('TestNetwork'), findsOneWidget);
      expect(textWith('TestPassword'), findsNothing);
      expect(textWith('192.168.43.1'), findsNothing);
      expect(textWith('game.local'), findsNothing);
      await tapVisible(find.byTooltip('Show password'));
      expect(textWith('TestPassword'), findsOneWidget);

      // Changing tabs preserves expansion but removes Wi-Fi credentials.
      await tapVisible(find.text('2 · Website QR Code'));
      expect(
        tester.widget<ConnectionQrCode>(find.byType(ConnectionQrCode)).data,
        'http://192.168.43.1/',
      );
      expect(
        tester.widget<QrImageView>(find.byType(QrImageView)).backgroundColor,
        Colors.white,
      );
      expect(textWith('IP fallback: http://192.168.43.1/'), findsOneWidget);
      expect(textWith('http://game.local/'), findsOneWidget);
      expect(textWith('TestNetwork'), findsNothing);
      expect(textWith('TestPassword'), findsNothing);
      expect(find.byTooltip('Show password'), findsNothing);
      expect(find.byTooltip('Hide password'), findsNothing);

      // The password must be hidden again on returning to Wi-Fi.
      await tapVisible(find.text('1 · Wi-Fi'));
      expect(
        tester.widget<ConnectionQrCode>(find.byType(ConnectionQrCode)).data,
        wifiQr('TestNetwork', 'TestPassword'),
      );
      expect(textWith('TestNetwork'), findsOneWidget);
      expect(textWith('TestPassword'), findsNothing);
      expect(find.byTooltip('Show password'), findsOneWidget);
      expect(textWith('192.168.43.1'), findsNothing);
      expect(textWith('game.local'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(InvitePlayersSheet), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(room.session.started, isTrue);
      expect(room.session.viewState('host').version, version);
    },
  );
}
