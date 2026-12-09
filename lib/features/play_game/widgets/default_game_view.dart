import 'dart:async';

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

  /// Optional: custom card art (card id -> asset path).
  final String Function(String card)? assetFor;

  /// Optional: wild cards ask for a colour (actions named play_<colour>).
  final bool Function(String card)? isWild;

  /// Optional: coloured panel behind the whole game.
  final Color? background;

  /// Optional: shows a "?" button with these rules.
  final String? rulesText;

  /// Pause before each bot move (only used by games with bot steps).
  final Duration botDelay;

  /// Show each card's name under it.
  final bool showCardNames;

  const DefaultGameView({
    super.key,
    required this.view,
    required this.onAction,
    this.assetFor,
    this.isWild,
    this.background,
    this.rulesText,
    this.botDelay = const Duration(milliseconds: 1500),
    this.showCardNames = false,
  });

  @override
  State<DefaultGameView> createState() => _DefaultGameViewState();
}

class _DefaultGameViewState extends State<DefaultGameView> {
  final selected = <String>{};
  Timer? _botTimer;

  // --------------------------------------------------
  // LIFECYCLE / BOT TIMER
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();
    _scheduleBotStep();
  }

  @override
  void didUpdateWidget(covariant DefaultGameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    selected.retainAll(widget.view.hand);
    if (widget.view.phase != GamePhase.playing) selected.clear();

    if (oldWidget.view.version != widget.view.version ||
        _botTimer?.isActive != true) {
      _scheduleBotStep();
    }
  }

  @override
  void dispose() {
    _botTimer?.cancel();
    super.dispose();
  }

  bool get _finished => widget.view.phase == GamePhase.finished;

  ActionView? get _botStep => widget.view.actionById('bot_step');

  void _scheduleBotStep() {
    _botTimer?.cancel();
    _botTimer = null;

    if (_finished || _botStep == null) return;

    _botTimer = Timer(widget.botDelay, () {
      if (!mounted) return;
      final step = _botStep;
      if (step == null) return;
      widget.onAction(step.toAction(const <String>[]));
    });
  }

  // --------------------------------------------------
  // ACTION HELPERS
  // --------------------------------------------------

  void toggleCard(String id) => setState(() {
        if (!selected.add(id)) selected.remove(id);
      });

  void perform(ActionView action) {
    if (widget.onAction(action.toAction(selected))) {
      setState(selected.clear);
    }
  }

  /// "nope_12" -> "nope". Ids without a numeric suffix stay as they are.
  String _typeOf(String card) {
    final i = card.lastIndexOf('_');
    if (i > 0 && int.tryParse(card.substring(i + 1)) != null) {
      return card.substring(0, i);
    }
    return card;
  }

  /// Colour actions of a wild card: play_red, play_blue, ...
  List<ActionView> get _colourActions => [
        for (final a in widget.view.actions)
          if (a.selection && a.id.startsWith('play_')) a,
      ];

  /// The action used when this card is swiped up.
  ActionView? _cardAction(String card) {
    // A card with its own action (for example a Nope card).
    final direct = widget.view.actionById(_typeOf(card));
    if (direct != null && !direct.selection) return direct;

    final play = widget.view.actionById('play');
    if (play != null) return play;

    for (final a in widget.view.actions) {
      if (a.selection && !a.id.startsWith('play_')) return a;
    }
    return null;
  }

  bool _canSwipeCard(String card) {
    if (_finished) return false;
    if ((widget.isWild?.call(card) ?? false) && _colourActions.isNotEmpty) {
      return true;
    }
    return _cardAction(card) != null;
  }

  Future<ActionView?> _pickColour() {
    const colours = <String, Color>{
      'red': Colors.red,
      'yellow': Colors.amber,
      'green': Colors.green,
      'blue': Colors.blue,
    };

    return showDialog<ActionView>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose a colour'),
        content: Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final a in _colourActions)
              GestureDetector(
                onTap: () => Navigator.pop(ctx, a),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colours[a.id.substring(5)] ?? Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 4),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<bool> _swipePlay(String card) async {
    ActionView? action;

    if ((widget.isWild?.call(card) ?? false) && _colourActions.isNotEmpty) {
      action = await _pickColour();
    } else {
      action = _cardAction(card);
    }

    if (action == null || !mounted) return false;

    final cards = action.selection
        ? (selected.contains(card) ? selected.toList() : [card])
        : <String>[];

    final ok = widget.onAction(action.toAction(cards));

    if (ok && mounted) setState(selected.clear);
    return ok;
  }

  /// The draw / hit action, if the game offers one right now.
  String? get _drawId {
    for (final id in const ['draw', 'hit']) {
      if (widget.view.actionById(id) != null) return id;
    }
    return null;
  }

  bool _fits(ActionView a, bool? wild) {
    if (wild == null || !a.selection) return true;
    if (a.id == 'play') return !wild;
    if (a.id.startsWith('play_')) return wild;
    return true;
  }

  /// Buttons shown to the player (no hidden bot or difficulty actions).
  List<ActionView> get _buttons {
    final one = selected.length == 1 ? selected.first : null;
    final isWild = widget.isWild;
    final wild = (one != null && isWild != null) ? isWild(one) : null;

    return [
      for (final a in widget.view.actions)
        if (a.id != 'bot_step' &&
            !a.id.startsWith('difficulty_') &&
            _fits(a, wild))
          a,
    ];
  }

  List<ActionView> get _difficultyActions => [
        for (final a in widget.view.actions)
          if (a.id.startsWith('difficulty_')) a,
      ];

  // --------------------------------------------------
  // DIALOGS
  // --------------------------------------------------

  void _showRules() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('How to Play'),
        content: SingleChildScrollView(child: Text(widget.rulesText ?? '')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // WIDGETS
  // --------------------------------------------------

  /// info = first line stats, remaining lines = event log.
  Widget _info() {
    final lines = widget.view.info.split('\n');
    final log = lines.skip(1).toList();

    return Column(
      children: [
        Text(lines.first, textAlign: TextAlign.center),
        if (log.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < log.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Text(
                      log[i],
                      style: TextStyle(
                        fontSize: 12,
                        color: i == log.length - 1
                            ? Colors.white
                            : Colors.white60,
                        fontWeight: i == log.length - 1
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
    /// Private info (for example the See the Future cards) has a light
  /// background, so its text must be dark even inside a dark game panel.
  Widget _privateInfo(GameViewState view) {
    final info = PrivateInfo(text: view.privateText, assetPath: view.privateCard);

    if (widget.background == null) return info;

    final theme = Theme.of(context);

    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          bodyColor: Colors.black,
          displayColor: Colors.black,
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.black),
        child: info,
      ),
    );
  }
  Widget _difficulty() {
    final actions = _difficultyActions;
    if (actions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          const Text('Bot difficulty', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final a in actions)
                ChoiceChip(
                  label: Text(a.label.replaceFirst('● ', '')),
                  selected: a.label.startsWith('●'),
                  onSelected: (_) =>
                      widget.onAction(a.toAction(const <String>[])),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final canSelect = view.actions.any((a) => a.selection);
    final drawId = _drawId;
    final thinking = !_finished && _botStep != null;
    final canSwipeAny = !_finished &&
        view.phase == GamePhase.playing &&
        view.hand.any(_canSwipeCard);

    Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (thinking) ...[
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                view.status,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (widget.rulesText != null)
              IconButton(
                tooltip: 'How to play',
                onPressed: _showRules,
                icon: const Icon(Icons.help_outline),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _info(),
        _privateInfo(view),
        const SizedBox(height: 12),
        PlayerList(players: view.players, you: view.you),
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
              CardHand(
                cards: view.table,
                emptyText: 'Empty',
                assetFor: widget.assetFor,
                showNames: widget.showCardNames,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Your hand', style: Theme.of(context).textTheme.titleMedium),
          CardHand(
            cards: view.hand,
            selected: selected,
            assetFor: widget.assetFor,
            showNames: widget.showCardNames,
            onToggleCard: canSelect ? toggleCard : null,
            onSwipePlay: canSwipeAny ? _swipePlay : null,
            canSwipe: _canSwipeCard,
          ),
          if (canSwipeAny)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Swipe a card up to play it',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ),
        ],
        const SizedBox(height: 12),
        ActionButtons(
          actions: _buttons,
          hasSelection: selected.isNotEmpty,
          waiting: view.phase == GamePhase.playing,
          onAction: perform,
        ),
        _difficulty(),
      ],
    );

    final bg = widget.background;
    if (bg == null) return body;

    final theme = Theme.of(context);

    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: body,
        ),
      ),
    );
  }
}