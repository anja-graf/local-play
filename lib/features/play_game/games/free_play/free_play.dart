import 'dart:math';

import '../../../../core/game/game_model.dart';
import 'free_play_options.dart';

class _TableCard {
  final String id;
  bool faceUp;
  _TableCard(this.id, this.faceUp);
}

class FreePlay extends StandardCardGame {
  static const gameName = 'Classic Cards · Free Play';
  static const minPlayers = 1;
  static const maxPlayers = 12;
  final List<_TableCard> _pile = [];
  String _status = 'Free play: agree on your own rules.';
  final FreePlayOptions options;
  FreePlay(
    List<TablePlayer> players,
    Random random,
    int initialHandSize, {
    this.options = const FreePlayOptions(),
  }) : super(players, random) {
    require(options.valid, 'Invalid Free Play deck options');
    if (options.lowestRank != 2 || options.jokers != 0) {
      deck
        ..clear()
        ..addAll(options.cards())
        ..shuffle(random);
    }
    require(
      players.length >= minPlayers && players.length <= maxPlayers,
      'Invalid number of Free Play players',
    );
    require(
      initialHandSize >= 0 && initialHandSize * players.length <= deck.length,
      'Too many starting cards',
    );
    for (var i = 0; i < initialHandSize; i++) {
      for (final p in players) {
        draw(p.id);
      }
    }
  }
  @override
  GameType get type => GameType.freePlay;
  @override
  String get title => gameName;
  @override
  bool get finished => false;
  @override
  void apply(String playerId, TableAction action) {
    final id = action.id;
    final cards = action.cards;
    final name = nameOf(playerId);
    if (id.startsWith('drawGive:')) {
      final target = id.substring('drawGive:'.length);
      require(
        cards.isEmpty &&
            target != playerId &&
            hands.containsKey(target) &&
            deck.isNotEmpty,
        'Invalid recipient or empty draw pile',
      );
      draw(target);
      _status = '$name dealt a card to ${nameOf(target)}.';
      announce(playerId, 'drawGive', 'Dealt a card', target: target);
      return;
    } else if (id == 'returnDeck') {
      checkSelection(playerId, cards);
      removeCards(playerId, cards);
      deck.addAll(cards);
      deck.shuffle(random);
      _status = '$name shuffled cards into the draw pile.';
      announce(
        playerId,
        'returnDeck',
        'Returned cards to deck',
        count: cards.length,
      );
      return;
    } else if (id.startsWith('tableGive:') || id.startsWith('tableDeck:')) {
      final parts = id.split(':');
      final toDeck = parts.first == 'tableDeck';
      require(cards.isEmpty && parts.length >= 2, 'Invalid table action');
      final slot = int.tryParse(parts[1]);
      require(
        slot != null && slot >= 0 && slot < _pile.length,
        'Unknown table slot',
      );
      final target = toDeck ? null : parts.skip(2).join(':');
      require(
        toDeck
            ? parts.length == 2
            : target != playerId && hands.containsKey(target),
        'Unknown recipient',
      );
      final card = _pile.removeAt(slot!);
      if (toDeck) {
        deck.add(card.id);
        deck.shuffle(random);
        _status = '$name returned a table card to the draw pile.';
        announce(playerId, 'tableDeck', 'Returned a table card to deck');
      } else {
        final recipient = target!;
        handOf(recipient).add(card.id);
        _status = '$name gave a table card to ${nameOf(recipient)}.';
        announce(playerId, 'tableGive', 'Gave a table card', target: recipient);
      }
      return;
    } else if (id == 'draw') {
      require(cards.isEmpty, 'No card selection expected');
      draw(playerId);
      _status = '$name drew a card.';
    } else if (id == 'drawTable') {
      require(
        cards.isEmpty && deck.isNotEmpty,
        'The draw pile is empty or selection is invalid',
      );
      final card = deck.removeLast();
      _pile.add(_TableCard(card, true));
      _status = '$name drew a card to the table.';
      announce(playerId, 'drawTable', 'Drew to table', publicCards: [card]);
      return;
    } else if (id == 'play' || id == 'playHidden') {
      checkSelection(playerId, cards);
      removeCards(playerId, cards);
      _pile.addAll(cards.map((c) => _TableCard(c, id == 'play')));
      _status = '$name played ${cards.length} card(s).';
    } else if (id == 'take' ||
        id == 'flip' ||
        id.startsWith('take:') ||
        id.startsWith('flip:')) {
      require(
        cards.isEmpty && _pile.isNotEmpty,
        'The table is empty or selection is invalid',
      );
      final slot = id.contains(':')
          ? int.tryParse(id.split(':').last)
          : _pile.length - 1;
      require(
        slot != null && slot >= 0 && slot < _pile.length,
        'Unknown table slot',
      );
      final index = slot!;
      if (id.startsWith('take')) {
        final card = _pile.removeAt(index);
        handOf(playerId).add(card.id);
        _status = '$name took a table card.';
        announce(
          playerId,
          'take',
          'Took a table card',
          publicCards: card.faceUp ? [card.id] : const [],
        );
      } else {
        final card = _pile[index];
        card.faceUp = !card.faceUp;
        _status = '$name flipped a table card.';
        announce(
          playerId,
          'flip',
          'Flipped a card',
          publicCards: card.faceUp ? [card.id] : const [],
        );
      }
      return;
    } else if (id.startsWith('give:')) {
      final target = id.substring(5);
      require(
        target != playerId && hands.containsKey(target),
        'Unknown recipient',
      );
      checkSelection(playerId, cards);
      removeCards(playerId, cards);
      handOf(target).addAll(cards);
      _status = '$name gave ${cards.length} card(s) to ${nameOf(target)}.';
    } else if (id == 'shuffle' || id == 'deal' || id == 'collect') {
      require(playerId == 'host', 'Only the host can do that');
      if (id == 'shuffle') {
        deck.shuffle(random);
        _status = 'Draw pile shuffled.';
      } else if (id == 'deal') {
        require(
          deck.length >= players.length,
          'Not enough cards to deal to everyone',
        );
        for (final p in players) {
          draw(p.id);
        }
        _status = 'One card dealt to each player.';
      } else {
        for (final h in hands.values) {
          deck.addAll(h);
          h.clear();
        }
        deck.addAll(_pile.map((c) => c.id));
        _pile.clear();
        deck.shuffle(random);
        _status = 'All cards collected and shuffled.';
      }
    } else {
      throw const RuleError('Unknown action');
    }
    if (id == 'play' || id == 'playHidden') {
      announce(
        playerId,
        'play',
        id == 'play' ? 'Played face up' : 'Played face down',
        count: cards.length,
        publicCards: id == 'play' ? cards : const [],
      );
    } else if (id.startsWith('give:')) {
      announce(
        playerId,
        'give',
        'Gave ${cards.length} card(s)',
        count: cards.length,
        target: id.substring(5),
      );
    } else {
      const labels = {
        'draw': 'Drew a card',
        'take': 'Took a table card',
        'flip': 'Flipped a card',
        'shuffle': 'Shuffled',
        'deal': 'Dealt cards',
        'collect': 'Collected cards',
      };
      announce(
        playerId,
        id,
        labels[id] ?? 'Updated table',
        publicCards: id == 'flip' && _pile.isNotEmpty && _pile.last.faceUp
            ? [_pile.last.id]
            : const [],
      );
    }
  }

  @override
  GameViewState view(String playerId) => projection(
    playerId: playerId,
    status: _status,
    hand: List.of(handOf(playerId)),
    table: _pile.map((c) => c.faceUp ? c.id : 'back').toList(),
    tableLabel: 'Table · ${_pile.length} cards',
    info: 'Draw pile: ${deck.length}',
    gameData: {
      'drawCount': deck.length,
      'cardBack': options.cardBack,
      'cardSet': options.cardSet,
      'stackedTable': options.stackedTable,
      'cardBackAsset': options.asset('back'),
      'tableSlots': [for (var i = 0; i < _pile.length; i++) i],
    },
    publicPlayers: cardPlayers(),
    actions: [
      if (deck.isNotEmpty) ...[
        actionButton('draw', 'Draw card'),
        actionButton('drawTable', 'Draw face up to table'),
        for (final p in players)
          if (p.id != playerId)
            actionButton('drawGive:${p.id}', 'Deal to ${p.name}'),
      ],
      if (handOf(playerId).isNotEmpty) ...[
        actionButton('play', 'Play face up', selection: true),
        actionButton('playHidden', 'Play face down', selection: true),
        actionButton('returnDeck', 'Shuffle into draw pile', selection: true),
        for (final p in players)
          if (p.id != playerId)
            actionButton('give:${p.id}', 'Give to ${p.name}', selection: true),
      ],
      if (_pile.isNotEmpty) ...[
        actionButton('take', 'Take top card'),
        actionButton('flip', 'Flip top card'),
        for (var i = 0; i < _pile.length; i++) ...[
          actionButton('take:$i', 'Take card into hand'),
          actionButton('flip:$i', 'Flip card'),
          actionButton('tableDeck:$i', 'Shuffle into draw pile'),
          for (final p in players)
            if (p.id != playerId)
              actionButton('tableGive:$i:${p.id}', 'Give to ${p.name}'),
        ],
      ],
      if (playerId == 'host') ...[
        if (deck.isNotEmpty) actionButton('shuffle', 'Shuffle draw pile'),
        if (deck.length >= players.length)
          actionButton('deal', 'Deal one to everyone'),
        actionButton('collect', 'Collect all cards'),
      ],
    ],
  );
}
