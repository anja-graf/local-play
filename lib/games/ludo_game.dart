
import 'package:flutter/material.dart';
import 'package:flutter_ludo/flutter_ludo.dart' as ludo;

// Using the ready-made LUDO setup and game implementation.
class LocalLudoGame extends StatelessWidget {
  const LocalLudoGame({super.key});

  @override
  Widget build(BuildContext context) {
    return const ludo.LudoSetup();
  }
}
