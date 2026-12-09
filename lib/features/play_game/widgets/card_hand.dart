import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'game_animation.dart';
import 'playing_card.dart';

class CardHand extends StatelessWidget {
  final List<String> cards;
  final Set<String> selected;
  final ValueChanged<String>? onToggleCard;
  final String emptyText;

  /// Swipe a card up to play it. Return true if the move was accepted.
  final Future<bool> Function(String card)? onSwipePlay;

  /// Which cards may be swiped right now (default: all).
  final bool Function(String card)? canSwipe;

  /// Optional custom card image (card id -> asset path, .svg or .png).
  final String Function(String card)? assetFor;

  /// If set, tapping a card calls this (for example to open a
  /// description dialog) instead of toggling the selection.
  final ValueChanged<String>? onCardTap;

  /// Show the card's name under it (useful when cards share one image).
  final bool showNames;

  const CardHand({
    super.key,
    required this.cards,
    this.selected = const <String>{},
    this.onToggleCard,
    this.onSwipePlay,
    this.canSwipe,
    this.assetFor,
    this.onCardTap,
    this.showNames = false,
    this.emptyText = 'No cards',
  });

  String _name(String id) {
    final i = id.lastIndexOf('_');
    final base = i > 0 && int.tryParse(id.substring(i + 1)) != null
        ? id.substring(0, i)
        : id;
    return base
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Widget _customFace(String id, bool isSelected) {
    final path = assetFor!(id);
    final isSvg = path.endsWith('.svg');

    Widget fallback() => Center(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              _name(id),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Colors.black87),
            ),
          ),
        );

    final Widget image = path.isEmpty
        ? fallback()
        : isSvg
            ? SvgPicture.asset(path, fit: BoxFit.contain)
            : Image.asset(
                path,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => fallback(),
              );

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 76,
      height: 112,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isSvg ? null : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.amber : Colors.transparent,
          width: 2,
        ),
      ),
      child: image,
    );

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          if (showNames)
            SizedBox(
              width: 76,
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  _name(id),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.amber : Colors.white70,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return Text(emptyText);

    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final id in cards)
          CardEntrance(
            key: ValueKey(id),
            child: SwipeToPlay(
              enabled: onSwipePlay != null && (canSwipe?.call(id) ?? true),
              onTap: onCardTap != null
                  ? () => onCardTap!(id)
                  : (onToggleCard == null ? null : () => onToggleCard!(id)),
              onPlay: () => onSwipePlay!(id),
              child: assetFor != null
                  ? _customFace(
                      id,
                      onToggleCard != null && selected.contains(id),
                    )
                  : PlayingCard(
                      assetPath: 'assets/cards/standard/$id.svg',
                      label: id.replaceAll('_', ' '),
                      selected: onToggleCard != null && selected.contains(id),
                      onTap:
                          onToggleCard == null ? null : () => onToggleCard!(id),
                    ),
            ),
          ),
      ],
    );
  }
}