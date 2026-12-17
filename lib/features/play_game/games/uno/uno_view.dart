import 'package:flutter/material.dart';

import '../../../../core/game/game_model.dart';
import '../../widgets/default_game_view.dart';
import 'uno.dart';

/// UNO supplies its art and single-card / wild-card selection policy.
class UnoView extends StatelessWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const UnoView({super.key, required this.view, required this.onAction});

  @override
  Widget build(BuildContext context) => DefaultGameView(
    key: ValueKey(view.gameType),
    view: view,
    onAction: onAction,
    assetFor: UnoCard.assetPathForId,
    isWild: (id) {
      final face = id.split('_').first;
      return face == 'WC' || face == 'W4';
    },
    singleSelection:
        view.gameData['identicalNumbers'] != true ||
        view.actions.any((a) => a.id == 'jumpIn'),
    fallbackSwipeAction: 'jumpIn',
    canSelectCard: (id) =>
        (view.gameData['playableCards'] as List?)?.contains(id) ?? true,
    resetSelectionFor: (id, selected) =>
        selected.isNotEmpty &&
        (!RegExp(r'^[RYGB][0-9]$').hasMatch(id.split('_').first) ||
            selected.first.split('_').first != id.split('_').first),
    showDrawPile: true,
    deckLabel: 'UNO',
    showEventLog: true,
    showDiscardTop: true,
  );
}
