
import 'package:flutter/material.dart';
import '../../../../core/game/game_model.dart';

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
  final Set<String> _selectedCards = {};

  // Identify the actual active player using the player ID.
  PlayerView? get _activePlayer {
    for (final player in widget.view.players) {
      if (player.turn) return player;
    }
    return null;
  }

  bool get _finished =>
      widget.view.phase == GamePhase.finished;

  bool get _isYourTurn =>
      _activePlayer?.id == widget.view.you && !_finished;

  String get _turnText {
    if (_finished) return widget.view.status;

    final player = _activePlayer;

    if (player == null) return 'Waiting for next turn';

    if (player.id == widget.view.you) {
      return 'Your turn!';
    }

    return player.bot
        ? "${player.name}'s turn (Bot)"
        : "${player.name}'s turn";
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
        return 'End your turn. The next player must take two turns. If they already owe turns, those turns are added.';
      case 'skip':
        return 'End your turn immediately without drawing.';
      case 'favor':
        return 'The next player must give you one card.';
      case 'shuffle':
        return 'Shuffle the draw pile.';
      case 'see_the_future':
        return 'Look at the next three cards in the draw pile.';
      case 'nope':
        return 'Cancel another action. Reaction handling is not implemented yet.';
      case 'defuse':
        return 'Save yourself when you draw an Exploding Kitten. Put the kitten back into the draw pile.';
      case 'exploding_kitten':
        return 'If you draw this card without a Defuse card, you are eliminated!';
      case 'tacocat':
      case 'cattermelon':
      case 'hairy_potato_cat':
      case 'rainbow_ralphing_cat':
      case 'beard_cat':
        return 'Play two matching cat cards together to steal a random card from the another player.';
      default:
        return 'A game card.';
    }
  }

  @override
  void didUpdateWidget(covariant ExplodingKittensView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.view.version != widget.view.version) {
      _selectedCards.clear();
    }
  }

  void _toggleCard(String card) {
    if (!_isYourTurn) return;

    setState(() {
      if (!_selectedCards.add(card)) {
        _selectedCards.remove(card);
      }
    });
  }

  void _perform(ActionView action) {
    if (!_isYourTurn) return;

    final cards = action.selection
        ? _selectedCards.toList()
        : <String>[];

    if (widget.onAction(action.toAction(cards))) {
      setState(() => _selectedCards.clear());
    }
  }

  void _showCardInfo(String card) {
    final selected = _selectedCards.contains(card);
    final path = _assetPath(card);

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
          if (_isYourTurn &&
              !['defuse', 'exploding_kitten', 'nope'].contains(
                _cardType(card),
              ))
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
                '1. You can play useful cards from your hand.\n'
                '2. You can play two matching cat cards together.\n'
                '3. When you are ready, press Draw a card.\n'
                '4. Your turn ends after drawing, unless a special card changes the turn.',
              ),
              SizedBox(height: 14),
              Text(
                'IMPORTANT CARDS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                '💣 Exploding Kitten: You are eliminated unless you have Defuse.\n\n'
                '🛡 Defuse: Saves you from an Exploding Kitten. The kitten goes back into the draw pile.\n\n'
                '⚔ Attack: End your turn. The next player takes two turns. Existing owed turns are added.\n\n'
                '⏭ Skip: Remove one remaining turn without drawing.\n\n'
                '❤️ Favor: Take one card from the next player.\n\n'
                '🔀 Shuffle: Shuffle the draw pile. Your turn continues.\n\n'
                '👀 See the Future: Look at the next three cards. Your turn continues.\n\n'
                '🐱 Cat cards: Play two matching cards together to steal a random card. Your turn continues.\n\n'
                '🚫 Nope: Cancels another action. Not implemented yet.\n\n'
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
                  player.note.isNotEmpty
                      ? player.note
                      : '${player.count ?? 0} cards',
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

  Widget _hand() {
    if (widget.view.hand.isEmpty) {
      return const Center(
        child: Text(
          'No cards in your hand',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final card in widget.view.hand)
            GestureDetector(
              onTap: () => _showCardInfo(card),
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
        ],
      ),
    );
  }

  Widget _actions() {
    if (!_isYourTurn) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final action in widget.view.actions)
          ElevatedButton(
            onPressed: action.selection &&
                    _selectedCards.isEmpty
                ? null
                : () => _perform(action),
            style: ElevatedButton.styleFrom(
              backgroundColor: action.id == 'draw'
                  ? Colors.deepOrange
                  : Colors.white,
              foregroundColor: action.id == 'draw'
                  ? Colors.white
                  : Colors.black,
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

  Widget _discardPile() {
    final discard = widget.view.table;

    if (discard.isEmpty) {
      return const Text(
        'Empty',
        style: TextStyle(color: Colors.white54, fontSize: 11),
      );
    }

    return _cardImage(discard.last, small: true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      color: const Color(0xFF202020),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Compact title and rules button.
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

          // Clearly shows whose turn it is.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _finished
                    ? Icons.emoji_events
                    : _isYourTurn
                        ? Icons.person
                        : Icons.smart_toy,
                color: _finished
                    ? Colors.amber
                    : _isYourTurn
                        ? Colors.greenAccent
                        : Colors.orangeAccent,
                size: 16,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _turnText,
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

          Text(
            widget.view.info,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
            ),
          ),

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

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'DISCARD',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              _discardPile(),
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
            height: 112,
            child: _hand(),
          ),

          const Text(
            'Tap a card to see its description.',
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

          if (!_finished && _isYourTurn) ...[
            const SizedBox(height: 8),
            _actions(),
          ],

          if (!_finished && !_isYourTurn)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Wait for your turn...',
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
    );
  }
}
