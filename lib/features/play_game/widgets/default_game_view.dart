import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';
import 'action_buttons.dart';
import 'card_hand.dart';
import 'game_animation.dart';
import 'player_list.dart';
import 'playing_card.dart';
import 'private_info.dart';
import 'turn_banner.dart'; // NEW
import 'callout_overlay.dart';

/// Configurable card-table UI. Game-specific views supply card art and rules;
/// the host remains responsible for validating actions and advancing bots.
class DefaultGameView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;
  final String Function(String)? assetFor;
  final String Function(String)? labelFor;
  final String Function(String)? descriptionFor;
  final bool Function(String)? isWild;
  final String? rulesText;
  final bool singleSelection;
  final bool showCardNames;
  final bool scrollHand;
  final bool sortHand;
  final bool showDrawPile;
  final String? deckLabel;
  final String? deckAsset;
  final String? Function(String)? directSwipeAction;
  final String? fallbackSwipeAction;
  final bool Function(String)? canSelectCard;
  final String drawActionId;
  final bool showEventLog;
  final bool showDiscardTop;

  const DefaultGameView({
    super.key,
    required this.view,
    required this.onAction,
    this.assetFor,
    this.labelFor,
    this.descriptionFor,
    this.isWild,
    this.rulesText,
    this.singleSelection = false,
    this.showCardNames = false,
    this.scrollHand = false,
    this.sortHand = false,
    this.showDrawPile = false,
    this.deckLabel,
    this.deckAsset,
    this.directSwipeAction,
    this.fallbackSwipeAction,
    this.canSelectCard,
    this.drawActionId = 'draw',
    this.showEventLog = false,
    this.showDiscardTop = false,
  });

  @override
  State<DefaultGameView> createState() => _DefaultGameViewState();
}

class _DefaultGameViewState extends State<DefaultGameView> {
  final selected = <String>{};
  GameViewState get view => widget.view;
  bool get _playing => view.phase == GamePhase.playing;
  bool get _canSelect => _playing && view.actions.any((a) => a.selection);

  Set<String> _selectionIds(GameViewState state) => {
    for (final action in state.actions)
      if (action.selection) action.id,
  };

  @override
  void didUpdateWidget(covariant DefaultGameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    selected.retainAll(view.hand);
    final before = _selectionIds(oldWidget.view);
    final after = _selectionIds(view);
    if (!_canSelect ||
        oldWidget.view.gameType != view.gameType ||
        oldWidget.view.you != view.you ||
        before.length != after.length ||
        !before.containsAll(after)) {
      selected.clear();
    }
  }

  String _label(String id) =>
      widget.labelFor?.call(id) ?? id.replaceAll('_', ' ');

  void _toggle(String id) {
    if (!_canSelect ||
        !view.hand.contains(id) ||
        !(widget.canSelectCard?.call(id) ?? true)) {
      return;
    }
    setState(() {
      if (selected.remove(id)) return;
      if (widget.singleSelection) selected.clear();
      selected.add(id);
    });
  }

  bool _perform(ActionView action, [Iterable<String>? cards]) {
    if (!_playing || view.actionById(action.id) == null) return false;
    final selection = cards ?? selected;
    if (action.selection &&
        (selection.isEmpty || selection.any((id) => !view.hand.contains(id)))) {
      return false;
    }
    final ok = widget.onAction(action.toAction(selection));
    if (ok && mounted && !action.id.startsWith('difficulty_')) {
      setState(selected.clear);
    }
    return ok;
  }

  // Do not guess from the first available action (Free Play also offers give
  // and playHidden). Only the explicit play/give actions can be swiped.
  ActionView? _swipeAction(String card) {
    final directId = widget.directSwipeAction?.call(card);
    if (directId != null) {
      final direct = view.actionById(directId);
      if (direct != null && !direct.selection) return direct;
    }
    return view.actionById('play') ??
        (widget.fallbackSwipeAction == null
            ? null
            : view.actionById(widget.fallbackSwipeAction!));
  }

  List<ActionView> get _colourActions => [
    for (final action in view.actions)
      if (action.selection && action.id.startsWith('play_')) action,
  ];

  bool _isWild(String card) => widget.isWild?.call(card) ?? false;

  bool _canSwipe(String card) =>
      _playing &&
      view.hand.contains(card) &&
      (widget.canSelectCard?.call(card) ?? true) &&
      (_isWild(card) ? _colourActions.isNotEmpty : _swipeAction(card) != null);

  Future<ActionView?> _chooseColour() {
    final options = _colourActions;
    const colours = {
      'red': Colors.red,
      'blue': Colors.blue,
      'green': Colors.green,
      'yellow': Colors.amber,
    };
    return showDialog<ActionView>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.chooseColour),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final action in options)
              OutlinedButton.icon(
                icon: Icon(
                  Icons.circle,
                  color: colours[action.id.substring(5)],
                ),
                label: Text(action.id.substring(5)),
                onPressed: () => Navigator.pop(context, action),
              ),
          ],
        ),
      ),
    );
  }

  Future<bool> _swipe(String card, int version) async {
    if (view.version != version || !_canSwipe(card)) {
      return false;
    }
    final action = _isWild(card) ? await _chooseColour() : _swipeAction(card);
    if (!mounted ||
        view.version != version ||
        action == null ||
        !_canSwipe(card)) {
      return false;
    }
    final cards = action.selection
        ? (action.id == 'play' && selected.contains(card)
              ? selected.toList()
              : [card])
        : const <String>[];
    return _perform(action, cards);
  }

  Future<void> _tapCard(String card) async {
    final description = widget.descriptionFor;
    if (description == null) {
      _toggle(card);
      return;
    }
    final before = _selectionIds(view);
    final toggle = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_label(card)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayingCard(
                assetPath: widget.assetFor?.call(card) ?? '',
                label: _label(card),
                width: 96,
                height: 145,
              ),
              const SizedBox(height: 8),
              Text(description(card)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.close),
          ),
          if (_canSelect && (widget.canSelectCard?.call(card) ?? true))
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                selected.contains(card)
                    ? context.l10n.deselect
                    : context.l10n.selectCard,
              ),
            ),
        ],
      ),
    );
    if (mounted && toggle == true) {
      final after = _selectionIds(view);
      if (before.length == after.length && before.containsAll(after)) {
        _toggle(card);
      }
    }
  }

  void _showRules() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.howToPlay),
      content: SingleChildScrollView(child: Text(widget.rulesText ?? '')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.gotIt),
        ),
      ],
    ),
  );

  List<ActionView> get _buttons => [
    for (final a in view.actions)
      if (!a.id.startsWith('difficulty_') &&
          a.id != 'bot_step' &&
          (widget.isWild == null ||
              selected.length != 1 ||
              !a.selection ||
              (a.id == 'play'
                  ? !_isWild(selected.single)
                  : !a.id.startsWith('play_') || _isWild(selected.single))))
        a,
  ];

  Widget _info() {
    if (!widget.showEventLog) return Text(view.info);
    final lines = view.info.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(lines.first, textAlign: TextAlign.center),
        if (lines.length > 1)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 1; i < lines.length; i++)
                    Text(
                      lines[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: i == lines.length - 1
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _difficulty() {
    final actions = view.actions
        .where((a) => a.id.startsWith('difficulty_'))
        .toList();
    if (actions.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Text(context.l10n.botDifficulty),
        Wrap(
          spacing: 8,
          children: [
            for (final action in actions)
              ChoiceChip(
                label: Text(action.label.replaceFirst('● ', '')),
                selected:
                    action.id == 'difficulty_${view.gameData['botDifficulty']}',
                onSelected: (value) {
                  if (value) _perform(action);
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _table() => CardHand(
    cards: view.table,
    emptyText: context.l10n.emptyPile,
    assetFor: widget.assetFor,
    labelFor: widget.labelFor,
    showNames: widget.showCardNames,
  );

  Widget _piles() {
    final drawId = widget.drawActionId;
    final draw = view.actionById(drawId);
    final back = widget.deckAsset;
    final showDeck = widget.showDrawPile || draw != null;
    final table = _table();
    final deckWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          drawId == 'hit' ? context.l10n.drawPileHit : context.l10n.drawPile,
        ),
        const SizedBox(height: 4),
        DeckPile(
          view: view,
          onAction: (action) => draw != null && _perform(draw, action.cards),
          actionId: drawId,
          back: back == null && widget.deckLabel == null
              ? null
              : Container(
                  width: 72,
                  height: 102,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white70),
                  ),
                  child: back != null
                      ? Image.asset(
                          back,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.style, color: Colors.white),
                        )
                      : Text(
                          widget.deckLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
        ),
        if (view.gameData['drawCount'] case final int count)
          Text(context.l10n.cardsCount(count)),
      ],
    );
    final tableWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(view.tableLabel, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        if (widget.showDiscardTop)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: KeyedSubtree(
              key: ValueKey(view.table.lastOrNull),
              child: table,
            ),
          )
        else
          table,
      ],
    );
    if (!showDeck) return tableWidget;
    if (widget.showDiscardTop) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        runSpacing: 12,
        children: [deckWidget, tableWidget],
      );
    }
    return Column(
      children: [deckWidget, const SizedBox(height: 12), tableWidget],
    );
  }

  // NEW: your hand sits in a green glowing frame on your turn,
  // and is slightly dimmed while you wait.
  Widget _handFrame({required bool mine, required Widget child}) {
    const green = Color(0xFF43A047);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: (mine || !_playing) ? 1 : 0.75,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: mine ? green : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            if (mine)
              BoxShadow(
                color: green.withAlpha(90),
                blurRadius: 14,
                spreadRadius: 1,
              ),
          ],
        ),
        child: child,
      ),
    );
  }

    @override
      Widget build(BuildContext context) =>
      CalloutOverlay(view: view, child: _content(context));

       Widget _content(BuildContext context) {
    final cards = [...view.hand];
    if (widget.sortHand) cards.sort((a, b) => _label(a).compareTo(_label(b)));
    final version = view.version;
    final mine = TurnBanner.isMine(view); // NEW
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.rulesText != null)
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: context.l10n.howToPlayTooltip,
              onPressed: _showRules,
              icon: const Icon(Icons.help_outline),
            ),
          ),
        // NEW: replaces the plain status text and the bot spinner.
        TurnBanner(view: view),
        const SizedBox(height: 8),
        _info(),
        PrivateInfo(text: view.privateText, assetPath: view.privateCard),
        const SizedBox(height: 12),
        PlayerList(players: view.players, you: view.you),
        const Divider(height: 28),
        _piles(),
        const SizedBox(height: 16),
        // NEW: the hand is wrapped in the glowing frame.
        _handFrame(
          mine: mine,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.yourHand,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              CardHand(
                cards: cards,
                emptyText: context.l10n.noCards,
                selected: selected,
                assetFor: widget.assetFor,
                labelFor: widget.labelFor,
                showNames: widget.showCardNames,
                scroll: widget.scrollHand,
                animate: true,
                onToggleCard: _canSelect || widget.descriptionFor != null
                    ? _tapCard
                    : null,
                canSwipe: _canSwipe,
                onSwipePlay: (id) => _swipe(id, version),
              ),
              if (_playing && cards.isNotEmpty && cards.any(_canSwipe))
                Text(context.l10n.swipeCard, textAlign: TextAlign.center),
            ],
          ),
        ),
        if (selected.isNotEmpty)
          Text(context.l10n.cardsSelected(selected.length)),
        const SizedBox(height: 12),
        ActionButtons(
          actions: _buttons,
          hasSelection: selected.isNotEmpty,
          waiting: _playing && view.actions.isEmpty,
          onAction: (action) {
            _perform(action);
          },
        ),
        const SizedBox(height: 12),
        _difficulty(),
      ],
    );
  }
}