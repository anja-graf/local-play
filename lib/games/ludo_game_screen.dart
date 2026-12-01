
import 'package:flutter/material.dart';
import 'ludo_game.dart';

class LudoGameScreen extends StatelessWidget {
  const LudoGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LOCALPLAY LUDO',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF65AC8A),
      ),
      body: const LocalLudoGame(),
    );
  }
}
