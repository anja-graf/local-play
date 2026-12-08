
import 'dart:math';

import '../../../../core/game/game_model.dart';

class ExplodingKittensGame {
  static const String explodingKitten = 'exploding_kitten';
  static const String defuse = 'defuse';
  static const String attack = 'attack';
  static const String skip = 'skip';
  static const String favor = 'favor';
  static const String shuffle = 'shuffle';
  static const String seeTheFuture = 'see_the_future';
  static const String nope = 'nope';

  static const List<String> catCards = [
    'tacocat',
    'cattermelon',
    'hairy_potato_cat',
    'rainbow_ralphing_cat',
    'beard_cat',
  ];

  final List<String> playerNames;
  final Random random;

  final Map<int, List<String>> hands = {};
  final List<String> deck = [];
  final List<String> discardPile = [];

  final Set<int> eliminatedPlayers = {};
  final Map<int, List<String>> futureCards = {};

  int currentPlayer = 0;
  int turnsRemaining = 1;
  int? winner;

  int _cardSerial = 0;

  ExplodingKittensGame(
    this.playerNames, {
    Random? random,
  }) : random = random ?? Random() {
    _startGame();
  }

  bool get finished => winner != null;

  String get currentPlayerName => playerNames[currentPlayer];

  int get playerCount => playerNames.length;

  int get aliveCount => playerNames.length - eliminatedPlayers.length;

  bool isAlive(int player) => !eliminatedPlayers.contains(player);

  List<String> handOf(int player) => hands[player] ?? [];

  String get status {
    if (finished) {
      return '${playerNames[winner!]} wins!';
    }

    return '${playerNames[currentPlayer]} is playing';
  }

  // Card IDs contain a serial number at the end.
  // This also works for card names containing underscores.
  String cardType(String card) {
    final separator = card.lastIndexOf('_');

    if (separator == -1) return card;

    return card.substring(0, separator);
  }

  String _newCard(String type) {
    _cardSerial++;
    return '${type}_$_cardSerial';
  }

  void _startGame() {
    require(
      playerNames.length >= 2 && playerNames.length <= 5,
      'Exploding Kittens supports 2–5 players.',
    );

    require(
      playerNames.toSet().length == playerNames.length,
      'Player names must be unique.',
    );

    for (int i = 0; i < playerNames.length; i++) {
      hands[i] = [];
    }

    final cards = <String>[];

    void addCards(String type, int amount) {
      for (int i = 0; i < amount; i++) {
        cards.add(_newCard(type));
      }
    }

    // Action cards.
    addCards(attack, 4);
    addCards(skip, 4);
    addCards(favor, 4);
    addCards(shuffle, 4);
    addCards(seeTheFuture, 5);
    addCards(nope, 5);

    // Cat cards.
    for (final cat in catCards) {
      addCards(cat, 4);
    }

    // Defuse cards.
    final defuses = <String>[];

    for (int i = 0; i < 6; i++) {
      defuses.add(_newCard(defuse));
    }

    // One fewer Exploding Kitten than players.
    final kittens = <String>[];

    for (int i = 0; i < playerNames.length - 1; i++) {
      kittens.add(_newCard(explodingKitten));
    }

    cards.shuffle(random);
    defuses.shuffle(random);

    // Each player receives seven regular cards
    // and one Defuse card.
    for (int i = 0; i < playerNames.length; i++) {
      for (int j = 0; j < 7; j++) {
        hands[i]!.add(cards.removeLast());
      }

      hands[i]!.add(defuses.removeLast());
    }

    // Remaining cards form the draw pile.
    deck.addAll(cards);
    deck.addAll(defuses);
    deck.addAll(kittens);

    deck.shuffle(random);

    currentPlayer = 0;
    turnsRemaining = 1;
  }

  void apply(int player, TableAction action) {
    require(!finished, 'The game is already finished.');
    require(player == currentPlayer, 'It is not your turn.');
    require(isAlive(player), 'This player has been eliminated.');

    switch (action.id) {
      case 'draw':
        _drawCard(player);
        break;

      case 'play':
        _playCards(player, action.cards);
        break;

      default:
        throw const RuleError('Unknown action.');
    }
  }

  // --------------------------------------------------
  // PLAYING CARDS
  // --------------------------------------------------

  void _playCards(int player, List<String> selectedCards) {
    require(selectedCards.isNotEmpty, 'Select a card first.');

    final hand = handOf(player);

    require(
      selectedCards.toSet().length == selectedCards.length &&
          selectedCards.every(hand.contains),
      'You do not own those cards.',
    );

    // Two matching cat cards.
    if (selectedCards.length == 2) {
      final firstType = cardType(selectedCards[0]);
      final secondType = cardType(selectedCards[1]);

      require(
        catCards.contains(firstType) && firstType == secondType,
        'Select two matching cat cards.',
      );

      _removeAndDiscard(player, selectedCards);

      _stealRandomCard(player);

      // Playing cat cards does not end the turn.
      return;
    }

    require(
      selectedCards.length == 1,
      'Select one card or two matching cat cards.',
    );

    final card = selectedCards.first;
    final type = cardType(card);

    require(
      type != explodingKitten && type != defuse,
      'You cannot play this card.',
    );

    require(
      !catCards.contains(type),
      'Cat cards must be played as a matching pair.',
    );

    // Nope requires another player's action to cancel.
    // Reaction handling is not supported by the current
    // TableAction interface.
    require(
      type != nope,
      'Nope can only be used to cancel another action.',
    );

    _removeAndDiscard(player, selectedCards);

    switch (type) {
      case attack:
        _playAttack(player);
        break;

      case skip:
        _playSkip();
        break;

      case favor:
        _playFavor(player);
        break;

      case shuffle:
        deck.shuffle(random);
        futureCards.clear();

        // Your turn continues.
        break;

      case seeTheFuture:
        futureCards[player] = deck.reversed.take(3).toList();

        // Your turn continues.
        break;

      default:
        throw const RuleError('This card cannot be played.');
    }
  }

  void _removeAndDiscard(int player, List<String> cards) {
    for (final card in cards) {
      handOf(player).remove(card);
      discardPile.add(card);
    }
  }

  // --------------------------------------------------
  // ATTACK
  // --------------------------------------------------

  void _playAttack(int player) {
    final previousTurns = turnsRemaining;

    final next = _nextAlivePlayer(player);

    if (next == null) return;

    currentPlayer = next;

    // The next player receives their normal two turns,
    // plus any turns the previous player still owed.
    turnsRemaining = previousTurns + 2;

    _clearOldFutureCards();
  }

  // --------------------------------------------------
  // SKIP
  // --------------------------------------------------

  void _playSkip() {
    turnsRemaining--;

    if (turnsRemaining <= 0) {
      _advancePlayer();
    }
  }

  // --------------------------------------------------
  // FAVOR
  // --------------------------------------------------

  void _playFavor(int player) {
    // The current interface does not allow choosing
    // a target or selecting a specific card.
    // Therefore, the next alive player gives a random card.
    _stealRandomCard(player);

    // Favor does not end the turn.
  }

  // --------------------------------------------------
  // STEALING CARDS
  // --------------------------------------------------

  void _stealRandomCard(int player) {
    final target = _nextAlivePlayer(player);

    if (target == null) return;

    final targetHand = handOf(target);

    if (targetHand.isEmpty) return;

    final index = random.nextInt(targetHand.length);

    final stolenCard = targetHand.removeAt(index);

    handOf(player).add(stolenCard);
  }

  // --------------------------------------------------
  // DRAWING CARDS
  // --------------------------------------------------

  void _drawCard(int player) {
    require(deck.isNotEmpty, 'The draw pile is empty.');

    final card = deck.removeLast();
    final type = cardType(card);

    if (type == explodingKitten) {
      _handleExplodingKitten(player, card);
      return;
    }

    handOf(player).add(card);

    // Drawing ends one turn.
    turnsRemaining--;

    if (turnsRemaining <= 0) {
      _advancePlayer();
    }
  }

  void _handleExplodingKitten(int player, String card) {
    final defuseCard = handOf(player).where(
      (c) => cardType(c) == defuse,
    ).firstOrNull;

    if (defuseCard != null) {
      // Remove the Defuse card.
      handOf(player).remove(defuseCard);
      discardPile.add(defuseCard);

      // Put the Exploding Kitten back randomly.
      final position = random.nextInt(deck.length + 1);

      deck.insert(position, card);

      // Surviving with Defuse still ends the turn.
      turnsRemaining--;

      if (turnsRemaining <= 0) {
        _advancePlayer();
      }

      return;
    }

    // No Defuse: eliminate the player.
    discardPile.add(card);

    eliminatedPlayers.add(player);

    hands[player]!.clear();

    futureCards.remove(player);

    if (aliveCount == 1) {
      winner = List.generate(
        playerNames.length,
        (i) => i,
      ).firstWhere(isAlive);

      return;
    }

    _advancePlayer();
  }

  // --------------------------------------------------
  // PLAYER TURN MANAGEMENT
  // --------------------------------------------------

  int? _nextAlivePlayer(int from) {
    for (int step = 1; step <= playerNames.length; step++) {
      final index = (from + step) % playerNames.length;

      if (isAlive(index)) {
        return index;
      }
    }

    return null;
  }

  void _advancePlayer() {
    if (finished) return;

    final next = _nextAlivePlayer(currentPlayer);

    if (next == null) return;

    currentPlayer = next;
    turnsRemaining = 1;

    _clearOldFutureCards();
  }

  void _clearOldFutureCards() {
    futureCards.removeWhere(
      (player, cards) => player != currentPlayer,
    );
  }

  // --------------------------------------------------
  // BOT
  // --------------------------------------------------

  void playBotTurn(int player) {
    if (finished || player != currentPlayer || !isAlive(player)) {
      return;
    }

    final hand = handOf(player);

    // Play a pair of matching cat cards if available.
    for (final cat in catCards) {
      final matchingCards = hand
          .where((card) => cardType(card) == cat)
          .toList();

      if (matchingCards.length >= 2) {
        _playCards(player, matchingCards.take(2).toList());
        return;
      }
    }

    // Prefer useful cards.
    const preferredCards = [
      attack,
      skip,
      seeTheFuture,
      shuffle,
      favor,
    ];

    for (final preferredType in preferredCards) {
      String? selectedCard;

      for (final card in hand) {
        if (cardType(card) == preferredType) {
          selectedCard = card;
          break;
        }
      }

      if (selectedCard != null) {
        _playCards(player, [selectedCard]);
        return;
      }
    }

    // When no useful cards remain, draw.
    _drawCard(player);
  }

  // --------------------------------------------------
  // PUBLIC INFORMATION
  // --------------------------------------------------

  List<String> futureFor(int player) {
    return List.unmodifiable(futureCards[player] ?? []);
  }

  String get discardTop {
    return discardPile.isEmpty ? '' : discardPile.last;
  }
}
