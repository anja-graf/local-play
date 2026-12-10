import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/networking/connection/hotspot_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('offline_games/hotspot');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;
  setUp(() {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'start') {
        return {
          'ssid': 'LocalPlay',
          'password': 'testpassword',
          'address': '192.168.1.1',
        };
      }
      if (call.method == 'address') return '192.168.1.1';
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));
  test(
    'Hotspot platform contract passes correct method names and parses data',
    () async {
      final service = HotspotService();
      final info = await service.start();
      expect(info.ssid, 'LocalPlay');
      expect(info.password, 'testpassword');
      expect(info.address, '192.168.1.1');
      expect(await service.getAddress(), info.address);
      await service.acquireMulticastLock();
      await service.releaseMulticastLock();
      await service.stop();
      expect(calls, [
        'start',
        'address',
        'acquireMulticastLock',
        'releaseMulticastLock',
        'stop',
      ]);
    },
  );
  test('Null start response fails explicitly', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    await expectLater(HotspotService().start(), throwsStateError);
  });
  test('Platform exception is propagated', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'denied'),
    );
    await expectLater(
      HotspotService().start(),
      throwsA(isA<PlatformException>()),
    );
  });
}
