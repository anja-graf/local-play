import 'package:flutter/material.dart';

import 'game_animation.dart';
import 'playing_card.dart';

class CardHand extends StatelessWidget {
  final List<String> cards;
  final Set<String> selected;
  final ValueChanged<String>? onToggleCard;
  final String emptyText;
  final String Function(String)? assetFor;
  final String Function(String)? labelFor;
  final bool showNames;
  final bool scroll;
  final bool Function(String)? canSwipe;
  final Future<bool> Function(String)? onSwipePlay;
  final bool animate;

  const CardHand({
    super.key,
    required this.cards,
    this.selected = const <String>{},
    this.onToggleCard,
    this.emptyText = 'No cards',
    this.assetFor,
    this.labelFor,
    this.showNames = false,
    this.scroll = false,
    this.canSwipe,
    this.onSwipePlay,
    this.animate = false,
  });

  Widget _face(String id) => PlayingCard(
    assetPath: assetFor?.call(id) ?? 'assets/cards/standard/$id.svg',
    label: labelFor?.call(id) ?? id.replaceAll('_', ' '),
    selected: selected.contains(id),
    showLabel: showNames,
  );

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return Text(emptyText);
    if (animate) {
      // A hand contains unique physical IDs. Table piles can contain repeated
      // hidden cards, so the non-animated path deliberately uses no ID keys.
      return AnimatedHand(
        cards: cards,
        cardBuilder: _face,
        scroll: scroll,
        canPlay: (id) => onSwipePlay != null && (canSwipe?.call(id) ?? true),
        onPlay: (id) async => await onSwipePlay?.call(id) ?? false,
        onTap: onToggleCard,
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final id in cards)
          GestureDetector(
            onTap: onToggleCard == null ? null : () => onToggleCard!(id),
            child: _face(id),
          ),
      ],
    );
  }
}
