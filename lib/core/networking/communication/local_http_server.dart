import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:localplay/core/networking/communication/network_message.dart';

import 'web_client_assets.dart';

class LocalHttpServer {
  HttpServer? _server;
  String? _canonicalAddress;

  /// Set only from the host's actual hotspot address, never from a request.
  void setCanonicalAddress(String? address) {
    final parsed = address == null ? null : InternetAddress.tryParse(address);
    _canonicalAddress = parsed?.type == InternetAddressType.IPv4
        ? parsed!.address
        : null;
  }

  static bool _isGameLocal(String? host) =>
      host != null &&
      RegExp(
        r'^game\.local\.?(?::[0-9]+)?$',
        caseSensitive: false,
      ).hasMatch(host.trim());

  Uri? canonicalPageUri(String? host, String path) {
    final address = _canonicalAddress;
    if (address == null ||
        !_isGameLocal(host) ||
        (path != '/' && path != '/play')) {
      return null;
    }
    return Uri(scheme: 'http', host: address, path: path);
  }

  /// Backup for browsers/proxies where the server-side host check is missed.
  /// Run before loading the game scripts, and never move tokens across origins.
  @visibleForTesting
  String canonicalNavigationHtml(String html) {
    final address = _canonicalAddress;
    if (address == null) return html;
    final script =
        '''<script>
(function () {
  var hostname = window.location.hostname.toLowerCase();
  if (hostname !== 'game.local' && hostname !== 'game.local.') return;
  var target = new URL(window.location.href);
  target.protocol = 'http:';
  target.hostname = ${jsonEncode(address)};
  target.port = '';
  window.location.replace(target.href);
})();
</script>''';
    final head = RegExp(
      r'<head(?:\s[^>]*)?>',
      caseSensitive: false,
    ).firstMatch(html);
    if (head == null) return html;
    return html.replaceRange(head.end, head.end, '\n$script\n');
  }

  final MessageHandler onMessage;
  final String webAsset;
  final Map<String, String> staticAssets;

  LocalHttpServer({
    required this.onMessage,
    this.webAsset = 'assets/web_client/index.html',
    this.staticAssets = const {},
  });

  Future<void> start() async {
    if (_server != null) return;

    final server = await HttpServer.bind(InternetAddress.anyIPv4, 80);

    _server = server;
    server.listen(_handle);
  }

  Future<Map<String, dynamic>> _readJson(HttpRequest request) async {
    final bytes = <int>[];

    await for (final chunk in request.timeout(const Duration(seconds: 5))) {
      bytes.addAll(chunk);

      if (bytes.length > 8192) {
        throw const NetworkMessageException('Request too large', 413);
      }
    }

    final data = jsonDecode(utf8.decode(bytes));

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }

    return data;
  }

  String? _token(HttpRequest request) {
    final auth = request.headers.value(HttpHeaders.authorizationHeader);

    return auth != null && auth.startsWith('Bearer ')
        ? auth.substring(7)
        : null;
  }

  void _json(HttpResponse response, Object data, [int status = 200]) {
    response.statusCode = status;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(data));
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;

    response.headers.set('Cache-Control', 'no-store');
    response.headers.set('X-Content-Type-Options', 'nosniff');

    try {
      final path = request.uri.path;

      // Main website
      if (request.method == 'GET' && (path == '/' || path == '/play')) {
        final target =
            canonicalPageUri(request.headers.host, path) ??
            canonicalPageUri(request.requestedUri.host, path);
        if (target != null) {
          response.statusCode = HttpStatus.temporaryRedirect;
          final destination = target.replace(
            query: request.uri.hasQuery ? request.uri.query : null,
          );
          response.headers.set(
            HttpHeaders.locationHeader,
            destination.toString(),
          );
          return;
        }
        final html = await rootBundle.loadString(webAsset);

        response.headers.contentType = ContentType.html;
        response.write(canonicalNavigationHtml(html));
      }
      // Static assets: SVG, CSS, JavaScript
      else if (request.method == 'GET' && staticAssets.containsKey(path)) {
        final asset = staticAssets[path]!;
        final data = await rootBundle.load(asset);

        response.headers.contentType = staticAssetContentType(path);

        response.add(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      }
      // Client communication
      else if (request.method == 'POST' && path == '/api/message') {
        if (request.headers.contentType?.mimeType != 'application/json') {
          throw const NetworkMessageException('Expected application/json', 415);
        }

        final message = NetworkMessage.fromJson(await _readJson(request));

        final result = await onMessage(message, _token(request));

        _json(response, result);
      }
      // Unknown endpoint
      else {
        _json(response, {'error': 'Not found'}, 404);
      }
    } on NetworkMessageException catch (e) {
      _json(response, {'error': e.message}, e.statusCode);
    } on FormatException {
      _json(response, {'error': 'Invalid JSON message'}, 400);
    } on TimeoutException {
      _json(response, {'error': 'Request timeout'}, 408);
    } catch (e, stack) {
      debugPrint('LocalHttpServer error: $e\n$stack');

      _json(response, {'error': 'Server error'}, 500);
    } finally {
      await response.close();
    }
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    _canonicalAddress = null;

    await server?.close(force: true);
  }
}
