import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/game/game_model.dart';
import '../../widgets/card_flight.dart';
import 'uno.dart';

class UnoView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const UnoView({super.key, required this.view, required this.onAction});

  @override
  State<UnoView> createState() => _UnoViewState();
}

class _UnoViewState extends State<UnoView> {
  String? selected;

  final GlobalKey _drawPileKey = GlobalKey();
  final GlobalKey _discardPileKey = GlobalKey();
  final Map<String, GlobalKey> _handKeys = {};
  final Set<String> _hiddenHandCards = {};

  bool _initialDealStarted = false;

  GlobalKey _handKeyFor(String id) {
    return _handKeys.putIfAbsent(id, GlobalKey.new);
  }

  @override
  void initState() {
    super.initState();

    // The UNO engine deals seven cards before the view is created.
    // Hide them briefly so the initial deal animation can be shown.
    if (widget.view.hand.isNotEmpty) {
      _hiddenHandCards.addAll(widget.view.hand);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _animateInitialDeal();
      });
    }
  }

  @override
  void didUpdateWidget(covariant UnoView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.view.version != widget.view.version ||
        !widget.view.hand.contains(selected) ||
        widget.view.phase != GamePhase.playing) {
      selected = null;
    }

    // Remove keys for cards that are no longer in the hand.
    _handKeys.removeWhere((id, key) => !widget.view.hand.contains(id));
  }

  void _animateInitialDeal() {
    if (!mounted || _initialDealStarted) return;
    _initialDealStarted = true;

    final cards = List<String>.of(widget.view.hand);
    if (cards.isEmpty) return;

    final sourceRect = CardFlightOverlay.captureRect(_drawPileKey);
    final targetKeys = cards.map(_handKeyFor).toList();
    final targetRects = targetKeys.map(CardFlightOverlay.captureRect).toList();

    if (sourceRect == null || targetRects.any((rect) => rect == null)) {
      setState(() => _hiddenHandCards.clear());
      return;
    }

    CardFlightOverlay.fly(
      context: context,
      from: sourceRect.center,
      fromRect: sourceRect,
      to: targetKeys.first,
      cards: cards,
      targetRects: targetRects.cast<Rect>(),
      assetPathForCard: UnoCard.assetPathForId,
      onFinished: () {
        if (!mounted) return;
        setState(() => _hiddenHandCards.clear());
      },
    );
  }

  void _animateNewHandCards(List<String> previousHand, Rect? sourceRect) {
    if (!mounted || sourceRect == null) return;

    final newCards = widget.view.hand
        .where((id) => !previousHand.contains(id))
        .toList();

    if (newCards.isEmpty) return;

    setState(() {
      _hiddenHandCards.addAll(newCards);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final targetKeys = newCards.map(_handKeyFor).toList();
      final targetRects = targetKeys
          .map(CardFlightOverlay.captureRect)
          .toList();

      if (targetRects.any((rect) => rect == null)) {
        setState(() {
          _hiddenHandCards.removeAll(newCards);
        });
        return;
      }

      CardFlightOverlay.fly(
        context: context,
        from: sourceRect.center,
        fromRect: sourceRect,
        to: targetKeys.first,
        cards: newCards,
        targetRects: targetRects.cast<Rect>(),
        assetPathForCard: UnoCard.assetPathForId,
        onFinished: () {
          if (!mounted) return;
          setState(() {
            _hiddenHandCards.removeAll(newCards);
          });
        },
      );
    });
  }

  void _animatePlayedCard(String cardId, Rect? sourceRect) {
    if (!mounted || sourceRect == null) return;

    // Only animate if the played card is still the visible discard card.
    // Bots may have played another card immediately after the human action.
    if (!widget.view.table.contains(cardId)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final targetRect = CardFlightOverlay.captureRect(_discardPileKey);

      if (targetRect == null) return;

      CardFlightOverlay.fly(
        context: context,
        from: sourceRect.center,
        fromRect: sourceRect,
        to: _discardPileKey,
        cards: [cardId],
        assetPathForCard: UnoCard.assetPathForId,
      );
    });
  }

  void _perform(ActionView action) {
    final cardId = selected;
    if (action.selection && cardId == null) return;

    final previousHand = List<String>.of(widget.view.hand);

    Rect? sourceRect;

    if (action.id == 'draw') {
      sourceRect = CardFlightOverlay.captureRect(_drawPileKey);
    } else if (action.selection && cardId != null) {
      sourceRect = CardFlightOverlay.captureRect(_handKeyFor(cardId));
    }

    if (!widget.onAction(
      action.toAction(cardId == null ? const <String>[] : [cardId]),
    )) {
      return;
    }

    setState(() => selected = null);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (action.id == 'draw') {
        _animateNewHandCards(previousHand, sourceRect);
      } else if (action.selection && cardId != null) {
        _animatePlayedCard(cardId, sourceRect);

        // A bot may have played a penalty card that affected your hand.
        // Animate any cards that were added to your own hand.
        _animateNewHandCards(
          previousHand,
          CardFlightOverlay.captureRect(_drawPileKey),
        );
      }
    });
  }

  bool _enabled(ActionView action) {
    if (!action.selection) return true;

    final card = selected;
    if (card == null) return false;

    final face = card.split('_').first;
    final wild = face == 'WC' || face == 'W4';

    return action.id == 'play' ? !wild : wild;
  }

  Widget _card(String id, {bool interactive = false, GlobalKey? key}) {
    final active = selected == id;
    final hidden = _hiddenHandCards.contains(id);

    return Opacity(
      opacity: hidden ? 0 : 1,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        offset: active ? const Offset(0, -0.10) : Offset.zero,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: active ? 1.07 : 1,
          child: GestureDetector(
            key: key,
            onTap: interactive
                ? () => setState(() => selected = active ? null : id)
                : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: active ? Colors.amber : Colors.transparent,
                  width: 2,
                ),
              ),
              child: SvgPicture.asset(
                UnoCard.assetPathForId(id),
                width: 72,
                height: 108,
                fit: BoxFit.contain,
                semanticsLabel: id.split('_').first,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final canSelect = view.actions.any((a) => a.selection);

    final drawActions = view.actions.where((a) => a.id == 'draw');
    final draw = drawActions.isEmpty ? null : drawActions.first;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF125B37),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final player in view.players)
                Chip(
                  backgroundColor: player.turn ? Colors.amber : Colors.white,
                  label: Text(
                    '${player.name}'
                    '${player.id == view.you ? " (you)" : ""}'
                    '${player.bot ? " 🤖" : ""}'
                    ' · ${player.count ?? 0}',
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            view.status,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            view.info,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 12,
            children: [
              Column(
                children: [
                  const Text(
                    'Draw pile',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    key: _drawPileKey,
                    onTap: draw == null ? null : () => _perform(draw),
                    child: Container(
                      width: 72,
                      height: 108,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'UNO',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    view.tableLabel,
                    style: const TextStyle(color: Colors.white),
                  ),
                  for (final id in view.table) _card(id, key: _discardPileKey),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Your cards',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final id in view.hand)
                _card(id, key: _handKeyFor(id), interactive: canSelect),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in view.actions)
                FilledButton(
                  onPressed: _enabled(action) ? () => _perform(action) : null,
                  child: Text(action.label),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
