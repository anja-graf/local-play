import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'playing_card.dart';

class CardHand extends StatefulWidget {
  final List<String> cards;
  final Set<String> selected;
  final ValueChanged<String>? onToggleCard;
  final String emptyText;
  final int shuffleNonce;
  final String? flightCardId;
  final GlobalKey? flightCardKey;
  final bool suppressEntrance;

  const CardHand({
    super.key,
    required this.cards,
    this.selected = const <String>{},
    this.onToggleCard,
    this.emptyText = 'No cards',
    this.shuffleNonce = 0,
    this.flightCardId,
    this.flightCardKey,
    this.suppressEntrance = false,
  });

  @override
  State<CardHand> createState() => _CardHandState();
}

class _CardHandState extends State<CardHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shuffleController;
  Set<String> _newCards = {};

  @override
  void initState() {
    super.initState();

    _newCards = widget.cards.toSet();

    if (widget.suppressEntrance) {
      _newCards.clear();
    }

    _shuffleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void didUpdateWidget(covariant CardHand oldWidget) {
    super.didUpdateWidget(oldWidget);

    final previousCards = oldWidget.cards.toSet();

    _newCards = widget.cards
        .where((card) => !previousCards.contains(card))
        .toSet();

    if (widget.suppressEntrance) {
      _newCards.clear();
    }

    if (widget.shuffleNonce != oldWidget.shuffleNonce) {
      _shuffleController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shuffleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return Text(widget.emptyText);
    }

    return Wrap(
      children: [
        for (var index = 0; index < widget.cards.length; index++)
          _buildAnimatedCard(widget.cards[index], index),
      ],
    );
  }

  Widget _buildAnimatedCard(String id, int index) {
    final isFlightCard = id == widget.flightCardId;

    return AnimatedBuilder(
      key: ValueKey(id),
      animation: _shuffleController,
      child: PlayingCard(
        key: isFlightCard && widget.flightCardKey != null
            ? widget.flightCardKey
            : ValueKey(id),
        assetPath: 'assets/cards/standard/$id.svg',
        label: id.replaceAll('_', ' '),
        selected: widget.onToggleCard != null && widget.selected.contains(id),
        onTap: widget.onToggleCard == null
            ? null
            : () => widget.onToggleCard!(id),
        animateIn:
            _newCards.contains(id) && !isFlightCard && !widget.suppressEntrance,
      ),
      builder: (context, child) {
        final progress = _shuffleController.value;

        final fade = 1 - progress;
        final phase = progress * math.pi * 8 + index * 0.8;

        final vertical = math.sin(phase) * 7 * fade;
        final rotation = math.sin(phase) * 0.07 * fade;

        return Transform.translate(
          offset: Offset(0, vertical),
          child: Transform.rotate(angle: rotation, child: child),
        );
      },
    );
  }
}
