import 'package:flutter/material.dart';

import '../../../core/game/game_model.dart';
import 'action_buttons.dart';
import 'card_flight.dart';
import 'card_hand.dart';
import 'player_list.dart';
import 'private_info.dart';
import 'playing_card.dart';

class DefaultGameView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const DefaultGameView({
    super.key,
    required this.view,
    required this.onAction,
  });

  @override
  State<DefaultGameView> createState() => _DefaultGameViewState();
}

class _DefaultGameViewState extends State<DefaultGameView> {
  final selected = <String>{};

  final _deckCardKey = GlobalKey();
  final _tableKey = GlobalKey();
  final _handKey = GlobalKey();
  final _flightCardKey = GlobalKey();

  int _shuffleNonce = 0;
  bool _flightPending = false;
  String? _flightCardId;

  @override
  void didUpdateWidget(covariant DefaultGameView oldWidget) {
    super.didUpdateWidget(oldWidget);

    selected.retainAll(widget.view.hand);

    if (widget.view.phase != GamePhase.playing) {
      selected.clear();
    }
  }

  void toggleCard(String id) {
    setState(() {
      if (!selected.add(id)) {
        selected.remove(id);
      }
    });
  }

  void perform(ActionView action) {
    final id = action.id;

    final isDealAction = id == 'draw' || id == 'deal';
    final previousHand = List<String>.of(widget.view.hand);

    GlobalKey? source;
    GlobalKey? destination;
    List<String> flyingCards = [];
    bool faceDown = false;

    switch (id) {
      case 'draw':
      case 'deal':
        source = _deckCardKey;
        break;

      case 'play':
        source = _handKey;
        destination = _tableKey;
        flyingCards = selected.toList();
        break;

      case 'playHidden':
        source = _handKey;
        destination = _tableKey;
        flyingCards = List.of(selected);
        faceDown = true;
        break;

      case 'take':
        source = _tableKey;
        destination = _handKey;
        if (widget.view.table.isNotEmpty) {
          flyingCards = [widget.view.table.last];
          faceDown = flyingCards.first == 'back';
        }
        break;

      case 'collect':
        source = _tableKey;
        destination = _deckCardKey;
        flyingCards = List.of(widget.view.table);
        faceDown = true;

        if (flyingCards.isEmpty && widget.view.hand.isNotEmpty) {
          source = _handKey;
          flyingCards = List.of(widget.view.hand);
        }
        break;

      case 'shuffle':
        setState(() => _shuffleNonce++);
        break;
    }

    final sourceRect = source == null
        ? null
        : CardFlightOverlay.captureRect(source);

    if (isDealAction) {
      setState(() {
        _flightPending = true;
        _flightCardId = null;
      });
    }

    if (!widget.onAction(action.toAction(selected))) {
      if (isDealAction && mounted) {
        setState(() => _flightPending = false);
      }
      return;
    }

    setState(selected.clear);

    if (isDealAction) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final newCards = widget.view.hand
            .where((card) => !previousHand.contains(card))
            .toList();

        if (newCards.isEmpty) {
          setState(() => _flightPending = false);
          return;
        }

        final newCard = newCards.last;

        // Give the new card its own key before measuring its position.
        setState(() {
          _flightCardId = newCard;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          CardFlightOverlay.fly(
            context: context,
            from: sourceRect?.center,
            fromRect: sourceRect,
            to: _flightCardKey,
            cards: [newCard],
            faceDown: true,
            onFinished: () {
              if (!mounted) return;

              setState(() {
                _flightCardId = null;
                _flightPending = false;
              });
            },
          );
        });
      });

      return;
    }

    if (destination != null && flyingCards.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        CardFlightOverlay.fly(
          context: context,
          from: sourceRect?.center,
          fromRect: sourceRect,
          to: destination!,
          cards: flyingCards,
          faceDown: faceDown,
        );
      });
    }
  }

  Widget _buildDeck(GameViewState view) {
    final count = view.gameData['deckCount'];

    if (count is! int) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayingCard(
          key: _deckCardKey,
          assetPath: 'assets/cards/standard/back.svg',
          label: 'Draw pile',
          width: 48,
          height: 68,
        ),
        const SizedBox(width: 8),
        Text('Draw pile: $count'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final canSelect = view.actions.any((action) => action.selection);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(view.status, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(view.info),

        PrivateInfo(text: view.privateText, assetPath: view.privateCard),

        const SizedBox(height: 12),

        PlayerList(players: view.players, you: view.you),

        if (view.gameData['deckCount'] is int) ...[
          const SizedBox(height: 12),
          _buildDeck(view),
        ],

        if (view.table.isNotEmpty || view.hand.isNotEmpty) ...[
          const Divider(height: 28),

          Text(view.tableLabel, style: Theme.of(context).textTheme.titleMedium),

          Container(
            key: _tableKey,
            child: CardHand(cards: view.table, emptyText: 'Empty'),
          ),

          const SizedBox(height: 16),

          Text('Your hand', style: Theme.of(context).textTheme.titleMedium),

          Container(
            key: _handKey,
            child: CardHand(
              cards: view.hand,
              selected: selected,
              onToggleCard: canSelect ? toggleCard : null,
              shuffleNonce: _shuffleNonce,
              flightCardId: _flightCardId,
              flightCardKey: _flightCardKey,
              suppressEntrance: _flightPending,
            ),
          ),
        ],

        const SizedBox(height: 12),

        ActionButtons(
          actions: view.actions,
          hasSelection: selected.isNotEmpty,
          waiting: view.phase == GamePhase.playing,
          onAction: perform,
        ),
      ],
    );
  }
}
