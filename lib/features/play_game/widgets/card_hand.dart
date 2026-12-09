import 'package:flutter/material.dart';
import 'game_animation.dart';
import 'playing_card.dart';

class CardHand extends StatelessWidget {
  final List<String> cards;
  final Set<String> selected;
  final ValueChanged<String>? onToggleCard;
  final String emptyText;

  /// Optional: swipe a card up to play it. Return true if accepted.
  final Future<bool> Function(String card)? onSwipePlay;

  const CardHand({
    super.key,
    required this.cards,
    this.selected = const <String>{},
    this.onToggleCard,
    this.onSwipePlay,
    this.emptyText = 'No cards',
  });

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return Text(emptyText);
    return Wrap(children: [
      for (final id in cards)
        CardEntrance(
          key: ValueKey(id),
          child: SwipeToPlay(
            enabled: onSwipePlay != null,
            onPlay: () => onSwipePlay!(id),
            child: PlayingCard(
              assetPath: 'assets/cards/standard/$id.svg',
              label: id.replaceAll('_', ' '),
              selected: onToggleCard != null && selected.contains(id),
              onTap: onToggleCard == null ? null : () => onToggleCard!(id),
            ),
          ),
        ),
    ]);
  }
}