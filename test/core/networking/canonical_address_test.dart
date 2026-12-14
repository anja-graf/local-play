import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/networking/communication/local_http_server.dart';

void main() {
  test(
    'game.local document navigation redirects only to trusted hotspot IP',
    () {
      final server = LocalHttpServer(onMessage: (_, _) => {});
      expect(server.canonicalPageUri('game.local', '/'), isNull);
      server.setCanonicalAddress('192.168.43.1');
      expect(
        server.canonicalPageUri('game.local', '/').toString(),
        'http://192.168.43.1/',
      );
      expect(
        server.canonicalPageUri('GAME.LOCAL:80', '/play').toString(),
        'http://192.168.43.1/play',
      );
      expect(server.canonicalPageUri('192.168.43.1', '/'), isNull);
      expect(server.canonicalPageUri('game.local', '/api/message'), isNull);
      expect(server.canonicalPageUri('game.local.evil.test', '/'), isNull);
      server.setCanonicalAddress('https://example.com');
      expect(server.canonicalPageUri('game.local', '/'), isNull);
    },
  );
  test('recognizes normalized game.local authorities', () {
    final server = LocalHttpServer(onMessage: (_, _) => {});
    server.setCanonicalAddress('192.168.43.1');
    for (final host in ['game.local.', ' GAME.LOCAL:80 ', 'game.local:8080']) {
      expect(
        server.canonicalPageUri(host, '/').toString(),
        'http://192.168.43.1/',
      );
    }
    expect(server.canonicalPageUri('game.local.evil.test', '/'), isNull);
  });

  test('HTML navigation fallback runs before application scripts', () {
    final server = LocalHttpServer(onMessage: (_, _) => {});
    const html =
        '<html><head><title>Local Play</title></head>'
        '<body><script src="/web/app.js"></script></body></html>';
    expect(server.canonicalNavigationHtml(html), html);
    server.setCanonicalAddress('192.168.43.1');
    final result = server.canonicalNavigationHtml(html);
    expect(
      result,
      contains("hostname !== 'game.local' && hostname !== 'game.local.'"),
    );
    expect(result, contains('target.hostname = "192.168.43.1";'));
    expect(result, contains('window.location.replace(target.href)'));
    expect(
      result.indexOf('window.location.replace'),
      lessThan(result.indexOf('/web/app.js')),
    );
    expect(result, contains('<title>Local Play</title>'));
  });
}
