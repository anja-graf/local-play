import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The quiet zone and the modules must not inherit the dark theme.
class ConnectionQrCode extends StatelessWidget {
  const ConnectionQrCode({super.key, required this.data});
  final String data;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 232),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: AspectRatio(
        aspectRatio: 1,
        child: QrImageView(
          data: data,
          version: QrVersions.auto,
          backgroundColor: Colors.white,
          padding: const EdgeInsets.all(4),
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Colors.black,
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Colors.black,
          ),
        ),
      ),
    ),
  );
}

String wifiQr(String ssid, String password) {
  String escape(String s) => s
      .replaceAll('\\', '\\\\')
      .replaceAll(';', r'\;')
      .replaceAll(':', r'\:')
      .replaceAll(',', r'\,')
      .replaceAll('"', r'\"');
  return 'WIFI:T:WPA;S:${escape(ssid)};P:${escape(password)};;';
}
