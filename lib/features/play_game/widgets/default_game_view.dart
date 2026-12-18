import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';
import 'action_buttons.dart';
import 'card_hand.dart';
import 'game_animation.dart';
import 'player_list.dart';
import 'playing_card.dart';
import 'private_info.dart';
import 'table_activity_layer.dart';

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
  final bool Function(String, Set<String>)? resetSelectionFor;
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
    this.resetSelectionFor,
    this.drawActionId = 'draw',
    this.showEventLog = false,
    this.showDiscardTop = false,
  });

  @override
  State<DefaultGameView> createState() => _DefaultGameViewState();
}

class _DefaultGameViewState extends State<DefaultGameView> {
  final selected = <String>{};
  bool _showGestureButtons = false;
  String? _draggingCard;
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
    if (oldWidget.view.version != view.version) _draggingCard = null;
    selected.retainAll(view.hand);
    if (widget.canSelectCard != null) {
      selected.removeWhere((id) => !widget.canSelectCard!(id));
    }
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
      if (widget.singleSelection ||
          (widget.resetSelectionFor?.call(id, selected) ?? false)) {
        selected.clear();
      }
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
      (_isWild(card)
          ? _colourActions.isNotEmpty
          : _swipeAction(card) != null ||
                view.players.any((p) => _canGive(card, p.id)));

  ActionView? _giveAction(String recipient) {
    if (recipient == view.you) return null;
    final targeted = view.actionById('give:$recipient');
    if (targeted?.selection == true) return targeted;
    if (view.gameData['giveTargetId'] == recipient) {
      final favor = view.actionById('give');
      if (favor?.selection == true) return favor;
    }
    return null;
  }

  bool _canGive(String card, String recipient) =>
      _playing &&
      view.hand.contains(card) &&
      (widget.canSelectCard?.call(card) ?? true) &&
      _giveAction(recipient) != null;

  Future<bool> _give(String card, String recipient, int version) async {
    if (version != view.version || !_canGive(card, recipient)) return false;
    final action = _giveAction(recipient)!;
    final cards = action.id == 'give' || !selected.contains(card)
        ? [card]
        : selected.toList();
    return _perform(action, cards);
  }

  // The held card is part of the selection. Additional fingers may add or
  // remove compatible cards without opening the normal card details dialog.
  void _dragChanged(String card, bool active) {
    if (active) {
      _draggingCard ??= card;
    } else if (_draggingCard == card) {
      _draggingCard = null;
    }
  }

  bool _selectDuringDrag(String card) {
    final held = _draggingCard;
    if (held == null) return false;
    if (held == card ||
        widget.singleSelection ||
        _isWild(held) ||
        _isWild(card) ||
        !_canSelect ||
        (view.actionById('play') == null &&
            !view.actions.any((a) => a.id.startsWith('give:'))) ||
        !(widget.canSelectCard?.call(card) ?? true) ||
        (widget.resetSelectionFor?.call(card, {held}) ?? false)) {
      return true;
    }
    setState(() {
      if (!selected.contains(held)) {
        selected.clear();
        selected.add(held);
      }
      if (!selected.remove(card)) selected.add(card);
    });
    return true;
  }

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
                label: Text(context.gameText(action.id.substring(5))),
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
    if (action?.id == 'give' && view.gameData['giveTargetId'] != null) {
      return false;
    }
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

  Future<void> _cardMenu(String card) async {
    final version = view.version;
    final options = view.actions
        .where(
          (a) =>
              a.selection &&
              (a.id == 'play' ||
                  a.id == 'playHidden' ||
                  a.id.startsWith('give:') ||
                  a.id == 'returnDeck'),
        )
        .toList();
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(context.gameText(_label(card))),
                subtitle: Text(context.gameText('Card actions')),
              ),
              for (final action in options)
                ListTile(
                  leading: Icon(
                    action.id == 'playHidden'
                        ? Icons.visibility_off
                        : action.id.startsWith('give:')
                        ? Icons.person_add_alt_1
                        : Icons.style,
                  ),
                  title: Text(context.gameText(action.label)),
                  onTap: () => Navigator.pop(context, action.id),
                ),
              ListTile(
                leading: const Icon(Icons.check_box_outlined),
                title: Text(
                  selected.contains(card)
                      ? context.l10n.deselect
                      : context.l10n.selectCard,
                ),
                onTap: () => Navigator.pop(context, 'select'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || choice == null || version != view.version) return;
    if (choice == 'select') {
      _toggle(card);
    } else {
      final action = view.actionById(choice);
      if (action != null) _perform(action, [card]);
    }
  }

  Future<void> _deckMenu() async {
    final version = view.version;
    final choices = view.actions
        .where(
          (a) =>
              ['shuffle', 'deal', 'collect', 'drawTable'].contains(a.id) ||
              a.id.startsWith('drawGive:'),
        )
        .toList();
    if (choices.isEmpty) return;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in choices)
              ListTile(
                title: Text(context.gameText(action.label)),
                onTap: () => Navigator.pop(context, action.id),
              ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null || version != view.version) return;
    final action = view.actionById(choice);
    if (action != null) _perform(action);
  }

  Future<void> _tableMenu([int? slot]) async {
    final version = view.version;
    final suffix = slot == null ? '' : ':$slot';
    final choices = view.actions
        .where(
          (a) =>
              a.id == 'take$suffix' ||
              a.id == 'flip$suffix' ||
              (slot != null &&
                  (a.id == 'tableDeck:$slot' ||
                      a.id.startsWith('tableGive:$slot:'))),
        )
        .toList();
    if (choices.isEmpty) return;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in choices)
              ListTile(
                leading: Icon(action.id == 'flip' ? Icons.flip : Icons.style),
                title: Text(context.gameText(action.label)),
                onTap: () => Navigator.pop(context, action.id),
              ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null || version != view.version) return;
    final action = view.actionById(choice);
    if (action != null) _perform(action);
  }

  Future<void> _tapCard(String card) async {
    if (_selectDuringDrag(card)) return;
    if (_isWild(card) && _canSwipe(card)) {
      await _swipe(card, view.version);
      return;
    }
    if (view.actionById('playHidden') != null && _canSelect) {
      await _cardMenu(card);
      return;
    }
    final description = widget.descriptionFor;
    if (description == null) {
      _toggle(card);
      return;
    }
    final before = _selectionIds(view);
    final toggle = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.gameText(_label(card))),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayingCard(
                assetPath: widget.assetFor?.call(card) ?? '',
                label: context.gameText(_label(card)),
                width: 96,
                height: 145,
              ),
              const SizedBox(height: 8),
              Text(context.gameText(description(card))),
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
      content: SingleChildScrollView(
        child: Text(context.gameText(widget.rulesText ?? '')),
      ),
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
          !a.id.startsWith('play_') &&
          a.id != 'bot_step' &&
          !a.id.startsWith('take:') &&
          !a.id.startsWith('flip:') &&
          !a.id.startsWith('tableDeck:') &&
          !a.id.startsWith('tableGive:') &&
          (widget.isWild == null ||
              selected.length != 1 ||
              !a.selection ||
              (a.id == 'play'
                  ? !_isWild(selected.single)
                  : !a.id.startsWith('play_') || _isWild(selected.single))))
        a,
  ];

  bool get _hasDeckMenu => view.actions.any(
    (a) => ['shuffle', 'deal', 'collect', 'drawTable'].contains(a.id),
  );

  bool _redundant(ActionView a, List<String> cards) =>
      (a.id == widget.drawActionId &&
          view.gameData['drawCount'] != 0 &&
          !a.label.toLowerCase().contains('pass')) ||
      (a.id == 'play' && selected.isEmpty && cards.any(_canSwipe)) ||
      (a.id == 'playHidden' && selected.isEmpty) ||
      (a.id == 'returnDeck' && selected.isEmpty) ||
      a.id.startsWith('drawGive:') ||
      (a.id.startsWith('give:') &&
          selected.isEmpty &&
          view.actionById('playHidden') != null) ||
      [
        'take',
        'flip',
        'shuffle',
        'deal',
        'collect',
        'drawTable',
      ].contains(a.id);

  Widget _gestureHint(List<String> cards) {
    final hints = <String>[
      if (cards.any(_canSwipe))
        'Swipe up or hold and drag a card to the table.',
      if (view.actionById(widget.drawActionId) != null &&
          view.gameData['drawCount'] != 0)
        'Tap the deck or drag it to your hand to draw.',
      if (view.actions.any((a) => a.id.startsWith('give:') || a.id == 'give'))
        'Drag a card to a player to give it.',
      if (view.actionById('playHidden') != null) 'Tap a card for options.',
      if (view.actionById('returnDeck') != null)
        'Drag a card to the draw pile to shuffle it in.',
      if (view.actions.any((a) => a.id.startsWith('tableGive:')))
        'Drag table cards to a player or to the draw pile.',
      if (view.actions.any((a) => a.id.startsWith('drawGive:')))
        'Drag the draw pile to a player to deal a card.',
      if (view.gameData['identicalNumbers'] == true)
        'Tap identical number cards, then swipe one to play them together.',
      if (view.actionById('jumpIn') != null)
        'You can jump in with an identical card.',
      if (_hasDeckMenu) 'Hold the deck or tap ⋯ for deck actions.',
      if (view.actionById('drawTable') != null)
        'Drag the deck to the table, or use its menu.',
      if (view.actionById('take') != null || view.actionById('flip') != null)
        'Tap a table card to take or flip it.',
    ];
    return hints.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Text(
              hints.map(context.gameText).join('  '),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          );
  }

  bool get _stackedTable => view.gameData['stackedTable'] == true;

  int _tableSlot(int index) => _stackedTable ? view.table.length - 1 : index;

  void _dropTableCard(int index, Offset point, int version) {
    if (!mounted || view.version != version) return;
    final slot = _tableSlot(index);
    final recipient = ActivityAnchor.playerAt(context, point);
    final id = recipient != null && recipient != view.you
        ? 'tableGive:$slot:$recipient'
        : (ActivityAnchor.rectFor(
                context,
                'deck',
              )?.inflate(12).contains(point) ??
              false)
        ? 'tableDeck:$slot'
        : (ActivityAnchor.rectFor(
                context,
                'hand',
              )?.inflate(12).contains(point) ??
              false)
        ? 'take:$slot'
        : null;
    final action = id == null ? null : view.actionById(id);
    if (action != null) _perform(action);
  }

  Widget _table() {
    final version = view.version;
    final hand = CardHand(
      cards: _stackedTable && view.table.isNotEmpty
          ? [view.table.last]
          : view.table,
      onDropIndex: view.gameData['tableSlots'] is List && _playing
          ? (i, point) => _dropTableCard(i, point, version)
          : null,
      emptyText: context.l10n.emptyPile,
      assetFor: widget.assetFor,
      labelFor: (id) => context.gameText(_label(id)),
      showNames: widget.showCardNames,
      scroll: false,
      lastAnchor: widget.showDiscardTop && !ActivityAnchor.hasHeader(context)
          ? null
          : 'discard',
      onTapIndex: view.gameData['tableSlots'] is List
          ? (index) {
              final slots = view.gameData['tableSlots'] as List;
              final slot = _tableSlot(index);
              if (slot < slots.length && slots[slot] is int) {
                _tableMenu(slots[slot] as int);
              }
            }
          : null,
      onToggleCard:
          view.actionById('take') != null || view.actionById('flip') != null
          ? (id) {
              if (id == view.table.lastOrNull) _tableMenu();
            }
          : null,
    );
    if (!_stackedTable || view.table.length < 2) return hand;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          left: 6,
          top: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 6, bottom: 6),
          child: hand,
        ),
      ],
    );
  }

  Widget _piles() {
    final drawId = widget.drawActionId;
    final draw = view.actionById(drawId);
    final back = widget.deckAsset;
    final showDeck = widget.showDrawPile || draw != null;
    final table = _table();
    final canDrawTable = view.actionById('drawTable') != null;
    final canDragDeck =
        canDrawTable || (draw != null && view.gameData['drawCount'] != 0);
    final currentVersion = view.version;
    final deckFace = back == null && widget.deckLabel == null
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
                ? (back.endsWith('.svg')
                      ? SvgPicture.asset(back, fit: BoxFit.contain)
                      : Image.asset(
                          back,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.style, color: Colors.white),
                        ))
                : Text(
                    widget.deckLabel!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          );
    final pile = DeckPile(
      view: view,
      onAction: (action) => draw != null && _perform(draw, action.cards),
      actionId: drawId,
      back: deckFace,
    );
    final deckWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                drawId == 'hit'
                    ? context.l10n.drawPileHit
                    : context.l10n.drawPile,
                textAlign: TextAlign.center,
              ),
            ),
            if (_hasDeckMenu)
              IconButton(
                tooltip: context.gameText('Deck actions'),
                visualDensity: VisualDensity.compact,
                onPressed: _deckMenu,
                icon: const Icon(Icons.more_horiz, size: 19),
              ),
          ],
        ),
        const SizedBox(height: 4),
        ActivityAnchor(
          name: 'deck',
          child: GestureDetector(
            onLongPress: _hasDeckMenu ? _deckMenu : null,
            child: canDragDeck
                ? Draggable<int>(
                    data: currentVersion,
                    maxSimultaneousDrags: 1,
                    affinity: Axis.vertical,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    onDragEnd: (details) {
                      if (details.wasAccepted ||
                          !mounted ||
                          view.version != currentVersion) {
                        return;
                      }
                      final recipient = ActivityAnchor.playerAt(
                        context,
                        details.offset,
                      );
                      final action = view.actionById('drawGive:$recipient');
                      if (action != null) _perform(action);
                    },
                    feedback: Material(
                      type: MaterialType.transparency,
                      child:
                          deckFace ??
                          const SizedBox(
                            width: 72,
                            height: 102,
                            child: Card(child: Icon(Icons.style)),
                          ),
                    ),
                    child: pile,
                  )
                : pile,
          ),
        ),
        if (view.gameData['drawCount'] case final int count)
          Text(context.l10n.cardsCount(count)),
      ],
    );
    final tableWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.gameText(view.tableLabel), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        ActivityAnchor(
          name: 'table',
          assetFor: widget.assetFor ?? (id) => 'assets/cards/standard/$id.svg',
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 112, minWidth: 80),
            child: widget.showDiscardTop && !ActivityAnchor.hasHeader(context)
                ? AnimatedSwitcher(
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
                : Center(child: table),
          ),
        ),
      ],
    );
    final dropTable = canDrawTable
        ? DragTarget<int>(
            onWillAcceptWithDetails: (details) =>
                details.data == view.version &&
                view.actionById('drawTable') != null,
            onAcceptWithDetails: (details) {
              final action = view.actionById('drawTable');
              if (details.data == view.version && action != null) {
                _perform(action);
              }
            },
            builder: (context, candidates, rejected) => DecoratedBox(
              decoration: BoxDecoration(
                border: candidates.isEmpty
                    ? null
                    : Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: tableWidget,
            ),
          )
        : tableWidget;
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: !showDeck
            ? dropTable
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(flex: 2, child: deckWidget),
                  const SizedBox(width: 8),
                  Expanded(flex: 3, child: dropTable),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = [...view.hand];
    if (widget.sortHand) cards.sort((a, b) => _label(a).compareTo(_label(b)));
    final version = view.version;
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
        PlayerList(players: view.players, you: view.you),
        const Divider(height: 28),
        _piles(),
        const SizedBox(height: 16),
        Text(
          context.l10n.yourHand,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ActivityAnchor(
          name: 'hand',
          child: DragTarget<int>(
            onWillAcceptWithDetails: (details) =>
                details.data == view.version &&
                view.actionById(widget.drawActionId) != null &&
                view.gameData['drawCount'] != 0,
            onAcceptWithDetails: (details) {
              final action = view.actionById(widget.drawActionId);
              if (details.data == view.version && action != null) {
                _perform(action);
              }
            },
            builder: (context, candidates, rejected) => AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              constraints: const BoxConstraints(minHeight: 76),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: candidates.isEmpty
                      ? Colors.transparent
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
              child: CardHand(
                cards: cards,
                emptyText: context.l10n.noCards,
                selected: selected,
                assetFor: widget.assetFor,
                labelFor: (id) => context.gameText(_label(id)),
                showNames: widget.showCardNames,
                scroll: widget.scrollHand,
                animate: true,
                onToggleCard: _canSelect || widget.descriptionFor != null
                    ? _tapCard
                    : null,
                canSwipe: _canSwipe,
                onSwipePlay: (id) => _swipe(id, version),
                chooseBeforeFlight: _isWild,
                canGiveTo: _canGive,
                onGive: (id, recipient) => _give(id, recipient, version),
                onDragChanged: _dragChanged,
                onReturnToDeck: view.actionById('returnDeck') == null
                    ? null
                    : (id) async {
                        if (view.version != version) return false;
                        final action = view.actionById('returnDeck');
                        return action != null &&
                            _perform(
                              action,
                              selected.contains(id) ? selected.toList() : [id],
                            );
                      },
              ),
            ),
          ),
        ),
        PrivateInfo(text: view.privateText, assetPath: view.privateCard),
        if (view.gameData['decisionPrompt'] == true ||
            view.phase == GamePhase.finished)
          Text(context.gameText(view.status), textAlign: TextAlign.center),
        if (_playing && _showGestureButtons) _gestureHint(cards),
        if (selected.isNotEmpty)
          Text(context.l10n.cardsSelected(selected.length)),
        if (_playing &&
            (_showGestureButtons || _buttons.any((a) => _redundant(a, cards))))
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () =>
                  setState(() => _showGestureButtons = !_showGestureButtons),
              icon: Icon(
                _showGestureButtons ? Icons.expand_less : Icons.expand_more,
              ),
              label: Text(
                context.gameText(
                  _showGestureButtons
                      ? 'Hide action buttons'
                      : 'Show action buttons',
                ),
              ),
            ),
          ),
        ActionButtons(
          actions: _showGestureButtons
              ? _buttons
              : _buttons.where((a) => !_redundant(a, cards)).toList(),
          hasSelection: selected.isNotEmpty,
          waiting:
              _playing &&
              view.actions.isEmpty &&
              view.gameData['roundComplete'] != true,
          onAction: (action) {
            _perform(action);
          },
        ),
      ],
    );
  }
}
