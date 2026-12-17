import 'package:flutter/material.dart';

import 'game_animation.dart';
import 'playing_card.dart';
import 'table_activity_layer.dart';

class CardHand extends StatelessWidget {
  final List<String> cards;
  final Set<String> selected;
  final ValueChanged<String>? onToggleCard;
  final ValueChanged<int>? onTapIndex;
  final String emptyText;
  final String Function(String)? assetFor;
  final String Function(String)? labelFor;
  final bool showNames;
  final bool scroll;
  final bool Function(String)? canSwipe;
  final Future<bool> Function(String)? onSwipePlay;
  final bool animate;
  final String? lastAnchor;

  const CardHand({
    super.key,
    required this.cards,
    this.selected = const <String>{},
    this.onToggleCard,
    this.onTapIndex,
    this.emptyText = 'No cards',
    this.assetFor,
    this.labelFor,
    this.showNames = false,
    this.scroll = false,
    this.canSwipe,
    this.onSwipePlay,
    this.animate = false,
    this.lastAnchor,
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
    final faces = <Widget>[
      for (var i = 0; i < cards.length; i++)
        GestureDetector(
          onTap: onTapIndex != null
              ? () => onTapIndex!(i)
              : onToggleCard == null
              ? null
              : () => onToggleCard!(cards[i]),
          child: i == cards.length - 1 && lastAnchor != null
              ? ActivityAnchor(
                  name: lastAnchor!,
                  cardId: cards[i],
                  child: _face(cards[i]),
                )
              : _face(cards[i]),
        ),
    ];
    if (scroll) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: faces),
      );
    }
    return Wrap(alignment: WrapAlignment.center, children: faces);
  }
}
