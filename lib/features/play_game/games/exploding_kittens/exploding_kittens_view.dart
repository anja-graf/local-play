import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/game/game_model.dart';
import '../../widgets/game_animation.dart';

class ExplodingKittensView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const ExplodingKittensView({
    super.key,
    required this.view,
    required this.onAction,
  });

  @override
  State<ExplodingKittensView> createState() =>
      _ExplodingKittensViewState();
}

class _ExplodingKittensViewState
    extends State<ExplodingKittensView> {
  /// Pause before each bot move so every step can be followed.
  static const Duration _botDelay = Duration(milliseconds: 1500);

  final Set<String> _selectedCards = {};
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
  void didUpdateWidget(covariant ExplodingKittensView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.view.version != widget.view.version) {
      _selectedCards.clear();
      _scheduleBotStep();
    } else if (_botTimer?.isActive != true) {
      _scheduleBotStep();
    }
  }

  @override
  void dispose() {
    _botTimer?.cancel();
    super.dispose();
  }

  ActionView? get _botStepAction {
    for (final action in widget.view.actions) {
      if (action.id == 'bot_step') return action;
    }
    return null;
  }

  void _scheduleBotStep() {
    _botTimer?.cancel();
    _botTimer = null;

    if (_finished || _botStepAction == null) return;

    _botTimer = Timer(_botDelay, () {
      if (!mounted) return;

      final step = _botStepAction;
      if (step == null) return;

      widget.onAction(step.toAction(<String>[]));
    });
  }

  // --------------------------------------------------
  // STATE HELPERS
  // --------------------------------------------------

  bool get _finished =>
      widget.view.phase == GamePhase.finished;

  /// Actions the player can actually see (without the hidden bot step).
  List<ActionView> get _visibleActions => [
        for (final a in widget.view.actions)
          if (a.id != 'bot_step') a,
      ];

  bool get _canAct => !_finished && _visibleActions.isNotEmpty;

  ActionView? get _selectionAction {
    for (final a in _visibleActions) {
      if (a.selection) return a;
    }
    return null;
  }

  ActionView? _findAction(String id) {
    for (final a in _visibleActions) {
      if (a.id == id) return a;
    }
    return null;
  }

  bool get _botIsThinking => !_finished && _botStepAction != null;

  int? get _drawCount {
    final match = RegExp(r'Draw pile: (\d+)').firstMatch(widget.view.info);
    return match == null ? null : int.parse(match.group(1)!);
  }

  String _cardType(String card) {
    final separator = card.lastIndexOf('_');
    return separator == -1 ? card : card.substring(0, separator);
  }

  String _cardName(String card) {
    return _cardType(card)
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  String _assetPath(String card) {
    switch (_cardType(card)) {
      case 'attack':
        return 'assets/cards/exploding_kittens/AttackCard.png';
      case 'exploding_kitten':
        return 'assets/cards/exploding_kittens/BombCard.png';
      case 'defuse':
        return 'assets/cards/exploding_kittens/DefuseCard.png';
      case 'favor':
        return 'assets/cards/exploding_kittens/FavourCard.png';
      case 'shuffle':
        return 'assets/cards/exploding_kittens/ShuffleCard.png';
      case 'see_the_future':
        return 'assets/cards/exploding_kittens/FutureCard.png';
      case 'nope':
        return 'assets/cards/exploding_kittens/NopeCard.png';
      case 'skip':
        return 'assets/cards/exploding_kittens/SkipCard.png';
      case 'tacocat':
      case 'cattermelon':
      case 'hairy_potato_cat':
      case 'rainbow_ralphing_cat':
      case 'beard_cat':
        return 'assets/cards/exploding_kittens/CatCard.png';
      default:
        return '';
    }
  }

  String _cardDescription(String card) {
    switch (_cardType(card)) {
      case 'attack':
        return 'End your turn without drawing. The next player must take two turns. If you already owed extra turns, they are added.';
      case 'skip':
        return 'End one of your turns immediately without drawing.';
      case 'favor':
        return 'Choose a player. They must give you a card of their choice.';
      case 'shuffle':
        return 'Shuffle the draw pile. Your turn continues.';
      case 'see_the_future':
        return 'Look at the next three cards in the draw pile.';
      case 'nope':
        return 'Cancel another player\'s action when the reaction window opens. A Nope can itself be Noped.';
      case 'defuse':
        return 'Save yourself when you draw an Exploding Kitten. You choose where it goes back in the draw pile.';
      case 'exploding_kitten':
        return 'If you draw this card without a Defuse card, you are eliminated!';
      case 'tacocat':
      case 'cattermelon':
      case 'hairy_potato_cat':
      case 'rainbow_ralphing_cat':
      case 'beard_cat':
        return 'Play two matching cats to steal a random card from a player. '
            'Play three matching cats to name a card and take it if they have it. '
            'Play five different cards together to take any card from the discard pile.';
      default:
        return 'A game card.';
    }
  }

  // --------------------------------------------------
  // ACTIONS
  // --------------------------------------------------

  void _toggleCard(String card) {
    if (_selectionAction == null) return;

    setState(() {
      if (!_selectedCards.add(card)) {
        _selectedCards.remove(card);
      }
    });
  }

  void _perform(ActionView action) {
    if (!_canAct) return;

    final cards = action.selection
        ? _selectedCards.toList()
        : <String>[];

    if (widget.onAction(action.toAction(cards))) {
      setState(() => _selectedCards.clear());
    }
  }

  /// Can this card be swiped up right now?
  bool _canSwipe(String card) {
    if (_finished) return false;

    if (_cardType(card) == 'nope' && _findAction('nope') != null) {
      return true;
    }

    return _selectionAction != null;
  }

  /// Called when a card is swiped up.
  /// - Nope card during a reaction window: plays the Nope.
  /// - Otherwise: plays / gives the card. If the card is part of your
  ///   current selection, the whole selection is played (pairs, triples,
  ///   five different cards).
  Future<bool> _swipePlay(String card) async {
    ActionView? action;
    List<String> cards = const [];

    if (_cardType(card) == 'nope') {
      action = _findAction('nope');
    }

    if (action == null) {
      final selection = _selectionAction;

      if (selection != null) {
        action = selection;
        cards = selection.id == 'play' && _selectedCards.contains(card)
            ? _selectedCards.toList()
            : [card];
      }
    }

    if (action == null) return false;

    final ok = widget.onAction(action.toAction(cards));

    if (ok && mounted) setState(() => _selectedCards.clear());

    return ok;
  }

  // --------------------------------------------------
  // DIALOGS
  // --------------------------------------------------

  void _showCardInfo(String card) {
    final selected = _selectedCards.contains(card);
    final path = _assetPath(card);
    final selection = _selectionAction;

    // Any card except the Exploding Kitten can be part of a
    // five-different-cards combo, so everything is selectable.
    final selectable = selection != null &&
        _cardType(card) != 'exploding_kitten';

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_cardName(card)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (path.isNotEmpty)
              SizedBox(
                height: 145,
                child: Image.asset(
                  path,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 12),
            Text(
              _cardDescription(card),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (selectable)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _toggleCard(card);
              },
              child: Text(selected ? 'Deselect' : 'Select'),
            ),
        ],
      ),
    );
  }

  void _showRules() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Play'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GOAL',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Avoid drawing an Exploding Kitten. Be the last player remaining!',
              ),
              SizedBox(height: 14),
              Text(
                'YOUR TURN',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                '1. Play as many cards as you like. Swipe a card up to play it, '
                'or tap cards to select several and press Play.\n'
                '2. Tap the draw pile to draw and end your turn.\n'
                '3. Skip and Attack end your turn without drawing.',
              ),
              SizedBox(height: 14),
              Text(
                'CARDS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                '💣 Exploding Kitten: You are eliminated unless you have a Defuse.\n\n'
                '🛡 Defuse: Saves you. You choose where the kitten goes back in the pile.\n\n'
                '⚔ Attack: End your turn. The next player takes two turns. Owed turns are added.\n\n'
                '⏭ Skip: End one turn without drawing.\n\n'
                '❤️ Favor: Choose a player. They give you a card of their choice.\n\n'
                '🔀 Shuffle: Shuffle the draw pile. Your turn continues.\n\n'
                '👀 See the Future: Look at the next three cards.\n\n'
                '🐱 Cat cards: Two matching cats steal a random card. Three matching cats let you name a card to take.\n\n'
                '🃏 Five different cards: Select five cards with different names and play them together to take any card from the discard pile.\n\n'
                '🚫 Nope: Cancel any other action when the reaction window opens. You can Nope a Nope.\n\n',
              ),
              SizedBox(height: 14),
              Text(
                'WINNING',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'If you draw an Exploding Kitten and cannot Defuse it, you are eliminated. The last player alive wins!',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // WIDGETS
  // --------------------------------------------------

  Widget _cardImage(
    String card, {
    bool small = false,
  }) {
    final path = _assetPath(card);

    return Container(
      width: small ? 55 : 75,
      height: small ? 80 : 108,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 3,
            offset: Offset(1, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: path.isEmpty
          ? Center(
              child: Text(
                _cardName(card),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10),
              ),
            )
          : Image.asset(
              path,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Center(
                child: Text(
                  _cardName(card),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
    );
  }

  String _playerSubtitle(PlayerView player) {
    if (player.note == 'Eliminated') return player.note;

    final count = '${player.count ?? 0} cards';

    return player.note.isEmpty ? count : '${player.note} • $count';
  }

  Widget _players() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final player in widget.view.players)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: player.turn
                  ? Colors.deepOrange.shade800
                  : player.note == 'Eliminated'
                      ? Colors.red.shade900
                      : Colors.white10,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: player.turn
                    ? Colors.orangeAccent
                    : Colors.white24,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (player.bot)
                      const Icon(
                        Icons.smart_toy,
                        color: Colors.white70,
                        size: 13,
                      ),
                    if (player.bot) const SizedBox(width: 4),
                    Text(
                      player.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  _playerSubtitle(player),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// info = first line stats, remaining lines = event log.
  Widget _infoAndLog() {
    final lines = widget.view.info.split('\n');
    final stats = lines.first;
    final log = lines.skip(1).toList();

    return Column(
      children: [
        Text(
          stats,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
          ),
        ),
        if (log.isNotEmpty) ...[
          const SizedBox(height: 6),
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
                        color: i == log.length - 1
                            ? Colors.white
                            : Colors.white54,
                        fontSize: 11,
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

  Widget _hand() {
    if (widget.view.hand.isEmpty) {
      return const Center(
        child: Text(
          'No cards in your hand',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    // Sorted copy so identical cards sit together.
    final cards = [...widget.view.hand]
      ..sort((a, b) {
        final byType = _cardType(a).compareTo(_cardType(b));
        return byType != 0 ? byType : a.compareTo(b);
      });

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Let swiped cards fly out of the box without being clipped.
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final card in cards)
            CardEntrance(
              key: ValueKey(card),
              child: SwipeToPlay(
                enabled: _canSwipe(card),
                onTap: () => _showCardInfo(card),
                onPlay: () => _swipePlay(card),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _selectedCards.contains(card)
                          ? Colors.yellow
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: _cardImage(card),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _buttonColor(ActionView action) {
    if (action.id == 'draw') return Colors.deepOrange;
    if (action.id == 'nope') return Colors.red.shade700;
    if (action.id == 'pass') return Colors.grey.shade400;
    return Colors.white;
  }

  Color _buttonTextColor(ActionView action) {
    if (action.id == 'draw' || action.id == 'nope') {
      return Colors.white;
    }
    return Colors.black;
  }

  Widget _actions() {
    if (!_canAct) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final action in _visibleActions)
          ElevatedButton(
            onPressed: action.selection && _selectedCards.isEmpty
                ? null
                : () => _perform(action),
            style: ElevatedButton.styleFrom(
              backgroundColor: _buttonColor(action),
              foregroundColor: _buttonTextColor(action),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
            ),
            child: Text(
              action.label,
              style: const TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _deckPile() {
    final draw = _findAction('draw');

    return TapToDraw(
      enabled: draw != null,
      pulse: draw != null,
      flyDistance: 140,
      radius: 7,
      onDraw: () =>
          draw != null && widget.onAction(draw.toAction(const <String>[])),
      child: Container(
        width: 55,
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepOrange.shade700, Colors.red.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: Colors.white54, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 3,
              offset: Offset(1, 2),
            ),
          ],
        ),
        child: const Text('💣', style: TextStyle(fontSize: 26)),
      ),
    );
  }

  Widget _discardPile() {
    final discard = widget.view.table;

    if (discard.isEmpty) {
      return const SizedBox(
        width: 55,
        height: 80,
        child: Center(
          child: Text(
            'Empty',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ),
      );
    }

    final top = discard.last;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: KeyedSubtree(
        key: ValueKey(top),
        child: _cardImage(top, small: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final drawCount = _drawCount;

    return WinCelebration(
      active: false,
      message: widget.view.status,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        color: const Color(0xFF202020),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title and rules button.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  '🐱 EXPLODING KITTENS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'How to play',
                  onPressed: _showRules,
                  icon: const Icon(
                    Icons.help_outline,
                    color: Colors.white70,
                    size: 21,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Status line (comes from the game logic).
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_botIsThinking)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.orangeAccent,
                    ),
                  )
                else
                  Icon(
                    _finished
                        ? Icons.emoji_events
                        : _canAct
                            ? Icons.person
                            : Icons.hourglass_bottom,
                    color: _finished
                        ? Colors.amber
                        : _canAct
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                    size: 16,
                  ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.view.status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            _players(),

            const SizedBox(height: 8),

            _infoAndLog(),

            if (widget.view.privateText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  widget.view.privateText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 11,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // Draw pile (tap to draw) and discard pile.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const Text(
                      'DRAW',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _deckPile(),
                    if (drawCount != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '$drawCount cards',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 28),
                Column(
                  children: [
                    const Text(
                      'DISCARD',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _discardPile(),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            const Text(
              'YOUR CARDS',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            SizedBox(
              height: 120,
              child: _hand(),
            ),

            const Text(
              'Tap a card for details • Swipe it up to play • Tap the draw pile to draw',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10,
              ),
            ),

            if (_selectedCards.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(5),
                child: Text(
                  '${_selectedCards.length} card(s) selected',
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 11,
                  ),
                ),
              ),

            if (!_finished && _canAct) ...[
              const SizedBox(height: 8),
              _actions(),
            ],

            if (!_finished && !_canAct)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Waiting for other players...',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ),

            if (_finished)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  widget.view.status,
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}