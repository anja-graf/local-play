import 'package:flutter/material.dart';
import '../../../core/game/game_model.dart';
import 'action_buttons.dart';
import 'card_hand.dart';
import 'game_animation.dart';
import 'player_list.dart';
import 'private_info.dart';

class DefaultGameView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;
  const DefaultGameView({super.key, required this.view, required this.onAction});
  @override State<DefaultGameView> createState() => _DefaultGameViewState();
}

class _DefaultGameViewState extends State<DefaultGameView> {
  final selected = <String>{};

  @override void didUpdateWidget(covariant DefaultGameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    selected.retainAll(widget.view.hand);
    if (widget.view.phase != GamePhase.playing) selected.clear();
  }

  void toggleCard(String id) => setState(() {
    if (!selected.add(id)) selected.remove(id);
  });

  void perform(ActionView action) {
    if (widget.onAction(action.toAction(selected))) {
      setState(selected.clear);
    }
  }

  /// The action used when a card is swiped up:
  /// 'play' if it exists, otherwise any action that takes selected cards.
  ActionView? get _playAction {
    final play = widget.view.actionById('play');
    if (play != null) return play;
    for (final a in widget.view.actions) {
      if (a.selection) return a;
    }
    return null;
  }

  /// The draw / hit action, if the game offers one right now.
  String? get _drawId {
    for (final id in const ['draw', 'hit']) {
      if (widget.view.actionById(id) != null) return id;
    }
    return null;
  }

  Future<bool> _swipePlay(String card) async {
    final action = _playAction;
    if (action == null) return false;

    final cards = selected.contains(card) ? selected.toList() : [card];
    final ok = widget.onAction(action.toAction(cards));

    if (ok && mounted) setState(selected.clear);
    return ok;
  }

  @override Widget build(BuildContext context) {
    final view = widget.view;
    final canSelect = view.actions.any((action) => action.selection);
    final canSwipe = _playAction != null && view.phase == GamePhase.playing;
    final drawId = _drawId;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(view.status, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8), Text(view.info),
      PrivateInfo(text: view.privateText, assetPath: view.privateCard),
      const SizedBox(height: 12), PlayerList(players: view.players, you: view.you),
      if (view.table.isNotEmpty || view.hand.isNotEmpty || drawId != null) ...[
        const Divider(height: 28),
        Text(view.tableLabel, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          children: [
            if (drawId != null)
              DeckPile(view: view, onAction: widget.onAction, actionId: drawId),
            CardHand(cards: view.table, emptyText: 'Empty'),
          ],
        ),
        const SizedBox(height: 16),
        Text('Your hand', style: Theme.of(context).textTheme.titleMedium),
        CardHand(
          cards: view.hand,
          selected: selected,
          onToggleCard: canSelect ? toggleCard : null,
          onSwipePlay: canSwipe ? _swipePlay : null,
        ),
        if (canSwipe)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('Swipe a card up to play it',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ),
      ],
      const SizedBox(height: 12),
      ActionButtons(actions: view.actions, hasSelection: selected.isNotEmpty,
        waiting: view.phase == GamePhase.playing, onAction: perform),
    ]);
  }
}