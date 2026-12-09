
import 'dart:math';

import 'package:flutter/material.dart';

import '../widgets/playing_card.dart';
import '../widgets/shuffle_button.dart';

class ShufflePlayground extends StatefulWidget {
  final String gameName;

  const ShufflePlayground({super.key, required this.gameName});

  @override
  State<ShufflePlayground> createState() => _ShufflePlaygroundState();
}

class _ShufflePlaygroundState extends State<ShufflePlayground> {
  int shuffleCount = 0;

  List<PlayingCard> cards = [
    const PlayingCard(
      symbol: '3',
      color: Color(0xFF91A982),
      rotation: -0.12,
    ),
    const PlayingCard(
      symbol: '7',
      color: Color(0xFFE68F80),
    ),
    const PlayingCard(
      symbol: '♥',
      color: Color(0xFFE9C96A),
      rotation: 0.12,
    ),
  ];

  void shuffleCards() {
    setState(() {
      cards.shuffle(Random());
      shuffleCount++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.gameName),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ready to play?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 45),

                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: cards,
                ),

                const SizedBox(height: 55),

                ShuffleButton(onPressed: shuffleCards),

                const SizedBox(height: 20),

                Text(
                  'Shuffled $shuffleCount times',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
