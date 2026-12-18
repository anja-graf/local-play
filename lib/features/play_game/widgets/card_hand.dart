import 'dart:math' as math;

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
  final bool Function(String)? chooseBeforeFlight;
  final bool Function(String, String)? canGiveTo;
  final Future<bool> Function(String, String)? onGive;
  final void Function(String, bool)? onDragChanged;
  final Future<bool> Function(String)? onReturnToDeck;
  final void Function(int, Offset)? onDropIndex;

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
    this.chooseBeforeFlight,
    this.canGiveTo,
    this.onGive,
    this.onDragChanged,
    this.onReturnToDeck,
    this.onDropIndex,
  });

  Widget _face(String id, double width) => PlayingCard(
    width: width,
    height: width * 102 / 72,
    assetPath: assetFor?.call(id) ?? 'assets/cards/standard/$id.svg',
    label: labelFor?.call(id) ?? id.replaceAll('_', ' '),
    selected: selected.contains(id),
    showLabel: showNames,
  );

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return Text(emptyText);
    return LayoutBuilder(
      builder: (context, constraints) {
        final desiredColumns = math.min(4, cards.length);
        final width =
            constraints.hasBoundedWidth &&
                !scroll &&
                constraints.maxWidth >= 280
            ? math.min(
                72.0,
                math.max(56.0, constraints.maxWidth / desiredColumns - 10),
              )
            : 72.0;
        return _buildCards(width);
      },
    );
  }

  Widget _tableDrag(int index, double width, Widget child) {
    if (onDropIndex == null) return child;
    return LongPressDraggable<String>(
      delay: const Duration(milliseconds: 180),
      data: 'table:$index',
      maxSimultaneousDrags: 1,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        type: MaterialType.transparency,
        child: _face(cards[index], width),
      ),
      childWhenDragging: Opacity(opacity: 0.25, child: child),
      onDragEnd: (details) {
        if (!details.wasAccepted) onDropIndex!(index, details.offset);
      },
      child: child,
    );
  }

  Widget _buildCards(double width) {
    if (animate) {
      // A hand contains unique physical IDs. Table piles can contain repeated
      // hidden cards, so the non-animated path deliberately uses no ID keys.
      return AnimatedHand(
        cards: cards,
        selected: selected,
        cardBuilder: (id) => _face(id, width),
        scroll: scroll,
        canPlay: (id) => onSwipePlay != null && (canSwipe?.call(id) ?? true),
        onPlay: (id) async => await onSwipePlay?.call(id) ?? false,
        onTap: onToggleCard,
        chooseBeforeFlight: chooseBeforeFlight,
        canGiveTo: canGiveTo,
        onGive: onGive,
        onDragChanged: onDragChanged,
        onReturnToDeck: onReturnToDeck,
      );
    }
    final faces = <Widget>[
      for (var i = 0; i < cards.length; i++)
        _tableDrag(
          i,
          width,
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
                    child: _face(cards[i], width),
                  )
                : _face(cards[i], width),
          ),
        ),
    ];
    if (scroll) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: faces),
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      runSpacing: 4,
      children: faces,
    );
  }
}
