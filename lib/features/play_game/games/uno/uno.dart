import 'dart:math';

import 'uno_rules.dart';

enum RobotDifficulty { easy, medium, hard }

enum UnoColor { red, yellow, green, blue, wild }

class UnoCard {
  final UnoColor color;
  final String value;

  final int serial;

  const UnoCard(this.color, this.value, {this.serial = 0});

  // Each physical card has a unique ID, even when its face is identical.
  String get id => '${assetName}_$serial';

  bool get isWild => color == UnoColor.wild;

  bool get isAction => ['Skip', 'Reverse', '+2', '+4'].contains(value);

  String get label => value;

  String get assetName {
    if (isWild) {
      return value == '+4' ? 'W4' : 'WC';
    }

    final colorCode = {
      UnoColor.red: 'R',
      UnoColor.yellow: 'Y',
      UnoColor.green: 'G',
      UnoColor.blue: 'B',
    }[color]!;

    final valueCode = {'Skip': 'S', 'Reverse': 'R', '+2': 'A2'}[value] ?? value;

    return '$colorCode$valueCode';
  }

  String get assetPath => assetPathForId(id);

  static String assetPathForId(String id) =>
      'assets/cards/uno/${id.split("_").first}.svg';
}

class UnoPlayer {
  final String name;
  final List<UnoCard> hand;
  final bool isBot;

  UnoPlayer(this.name, {List<UnoCard>? cards, this.isBot = false})
    : hand = cards ?? [];
}

class UnoGame {
  final Random random;
  final List<UnoPlayer> players;
  final List<UnoCard> drawPile = [];
  final List<UnoCard> discardPile = [];

  int currentPlayer = 0;
  int direction = 1;

  UnoColor activeColor = UnoColor.red;

  // Ranked mode keeps the first winner but lets the remaining seats play on.
  // The original single-winner mode remains available for direct callers.
  final bool continueAfterWin;
  final UnoRules rules;
  int pendingDraw = 0;
  // Only the newly drawn card is eligible until the player plays or passes.
  UnoCard? _drawnCard;
  bool get awaitingDrawDecision => _drawnCard != null;
  int drawPenalty(UnoCard card) => card.value == '+2'
      ? 2
      : card.value == '+4'
      ? 4
      : 0;
  final List<int> _placements = [];
  List<int> get placements => List.unmodifiable(_placements);
  String? winner;
  bool get finished =>
      continueAfterWin ? _placements.length == players.length : winner != null;
  bool isActive(int index) => !finished && !_placements.contains(index);
  int get activeCount => players.length - _placements.length;
  String message = 'Game started';

  // UNO announcement state.
  int? unoPlayerIndex;
  bool unoCalled = false;

  UnoGame(
    List<String> playerNames, {
    Set<int> botPlayers = const {},
    this.continueAfterWin = false,
    this.rules = const UnoRules(),
    Random? random,
  }) : random = random ?? Random(),
       players = playerNames.asMap().entries.map((entry) {
         return UnoPlayer(entry.value, isBot: botPlayers.contains(entry.key));
       }).toList() {
    if (rules.startingCards < 1 ||
        rules.startingCards > 15 ||
        rules.startingCards * players.length >= 76) {
      throw ArgumentError('Invalid UNO starting hand size');
    }
    _createDeck();
    _shuffle(drawPile);

    for (var i = 0; i < rules.startingCards; i++) {
      for (final player in players) {
        player.hand.add(_drawFromPile());
      }
    }

    var firstCard = _drawFromPile();

    while (firstCard.isAction || firstCard.isWild) {
      drawPile.add(firstCard);
      _shuffle(drawPile);
      firstCard = _drawFromPile();
    }

    discardPile.add(firstCard);
    activeColor = firstCard.color;

    message = '${players[currentPlayer].name} starts';
  }

  UnoCard get topCard => discardPile.last;

  UnoPlayer get activePlayer => players[currentPlayer];

  void _createDeck() {
    var serial = 0;
    void add(UnoColor color, String value) {
      drawPile.add(UnoCard(color, value, serial: serial++));
    }

    for (final color in [
      UnoColor.red,
      UnoColor.yellow,
      UnoColor.green,
      UnoColor.blue,
    ]) {
      add(color, '0');

      for (var i = 1; i <= 9; i++) {
        add(color, '$i');
        add(color, '$i');
      }

      for (final action in ['Skip', 'Reverse', '+2']) {
        add(color, action);
        add(color, action);
      }
    }

    for (var i = 0; i < 4; i++) {
      add(UnoColor.wild, 'Wild');
      add(UnoColor.wild, '+4');
    }
  }

  void _shuffle(List<UnoCard> cards) {
    cards.shuffle(random);
  }

  bool get canDraw => drawPile.isNotEmpty || discardPile.length > 1;

  UnoCard _drawFromPile() {
    if (drawPile.isEmpty) {
      if (discardPile.length <= 1) {
        throw StateError('No cards available');
      }

      final top = discardPile.removeLast();
      drawPile.addAll(discardPile);

      discardPile
        ..clear()
        ..add(top);

      _shuffle(drawPile);
    }

    return drawPile.removeLast();
  }

  bool canPlay(UnoCard card) {
    if (_drawnCard != null && card != _drawnCard) return false;
    if (pendingDraw > 0) return drawPenalty(card) > 0;
    return card.isWild ||
        card.color == activeColor ||
        card.value == topCard.value;
  }

  // Player announces UNO.
  void callUno(int playerIndex) {
    if (unoPlayerIndex != playerIndex || unoCalled || finished) {
      return;
    }

    unoCalled = true;
    message = '${players[playerIndex].name} says UNO!';
  }

  // Another participant can catch an unannounced UNO.
  void catchUno(int catcherIndex) {
    if (catcherIndex < 0 ||
        catcherIndex >= players.length ||
        catcherIndex == unoPlayerIndex ||
        !isActive(catcherIndex)) {
      return;
    }
    penalizeUno();
  }

  // Also used when the offender explicitly continues without calling UNO.
  void penalizeUno() {
    final offender = unoPlayerIndex;
    if (offender == null || unoCalled || finished) return;
    final count = _drawForPlayer(offender, 2);
    message = '${players[offender].name} forgot UNO and draws $count cards';
    _clearUno();
  }

  void _clearUno() {
    unoPlayerIndex = null;
    unoCalled = false;
  }

  void drawCard() {
    if (finished || awaitingDrawDecision) return;

    // The next player has taken their turn.
    _clearUno();

    if (pendingDraw > 0) {
      final count = _drawForPlayer(currentPlayer, pendingDraw);
      pendingDraw = 0;
      message = '${activePlayer.name} drew $count cards';
      if (rules.skipAfterPenalty) _advanceTurn();
      return;
    }
    if (canDraw) {
      final card = _drawFromPile();
      activePlayer.hand.add(card);
      message = '${activePlayer.name} drew a card';
      if (rules.playAfterDraw && canPlay(card)) {
        _drawnCard = card;
        return;
      }
    } else {
      message = '${activePlayer.name} passes (no cards available)';
    }
    _advanceTurn();
  }

  void passAfterDraw() {
    if (finished || !awaitingDrawDecision) return;
    message = '${activePlayer.name} passes';
    _advanceTurn();
  }

  bool canJumpIn(int index, UnoCard card) =>
      rules.jumpIn &&
      pendingDraw == 0 &&
      (unoPlayerIndex == null || unoCalled) &&
      isActive(index) &&
      index != currentPlayer &&
      players[index].hand.contains(card) &&
      int.tryParse(card.value) != null &&
      card.color == topCard.color &&
      card.value == topCard.value;

  void jumpIn(int index, UnoCard card) {
    if (!canJumpIn(index, card)) return;
    _drawnCard = null;
    currentPlayer = index;
    playCard(card);
  }

  bool canPlayCards(List<UnoCard> cards) {
    if (finished ||
        cards.isEmpty ||
        cards.toSet().length != cards.length ||
        !cards.every(activePlayer.hand.contains) ||
        !cards.every(canPlay)) {
      return false;
    }
    if (cards.length == 1) return true;
    final first = cards.first;
    return rules.identicalNumbers &&
        pendingDraw == 0 &&
        int.tryParse(first.value) != null &&
        cards.every((c) => c.color == first.color && c.value == first.value);
  }

  void playCard(UnoCard card, {UnoColor? chosenColor}) =>
      playCards([card], chosenColor: chosenColor);

  void playCards(List<UnoCard> cards, {UnoColor? chosenColor}) {
    if (!canPlayCards(cards)) return;
    final card = cards.first;
    _drawnCard = null;

    // Playing or drawing ends the previous player's UNO opportunity.
    _clearUno();

    final playerIndex = currentPlayer;
    final player = activePlayer;
    final activeBeforePlay = activeCount;

    for (final item in cards) {
      player.hand.remove(item);
      discardPile.add(item);
    }

    activeColor = card.isWild ? (chosenColor ?? UnoColor.red) : card.color;

    final placed = player.hand.isEmpty;
    if (placed) {
      winner ??= player.name;
      _placements.add(playerIndex);
      if (!continueAfterWin) {
        message = '$winner wins!';
        return;
      }
      // As in President, the last remaining player receives the final place.
      if (activeCount == 1) {
        _placements.add(
          players.asMap().keys.firstWhere(
            (index) => !_placements.contains(index),
          ),
        );
      }
      if (finished) {
        pendingDraw = 0;
        message =
            '${player.name} finished #${_placements.indexOf(playerIndex) + 1}! '
            'All placements decided.';
        return;
      }
    }

    // Remember who must announce UNO.
    if (player.hand.length == 1) {
      unoPlayerIndex = playerIndex;
      unoCalled = false;
    }

    message =
        '${player.name} played ${cards.length > 1 ? '${cards.length} × ' : ''}${card.label}';
    if (placed) {
      message += _placements.length == 1
          ? ' — ${player.name} wins!'
          : ' — Finished #${_placements.length}!';
    }

    int steps = 1;

    switch (card.value) {
      case 'Skip':
        steps = 2;
        message += ' - next player skipped';
        break;

      case 'Reverse':
        direction *= -1;

        if (activeBeforePlay == 2) {
          steps = 2;
        }

        message += ' - direction reversed';
        break;

      case '+2':
      case '+4':
        final amount = drawPenalty(card);
        if (rules.stackDrawCards) {
          pendingDraw += amount;
          message += ' - draw $pendingDraw or stack';
        } else {
          final target = _nextIndex(currentPlayer);
          final count = _drawForPlayer(target, amount);
          steps = rules.skipAfterPenalty ? 2 : 1;
          message += ' - ${players[target].name} draws $count';
        }
        break;
    }

    for (var i = 0; i < steps; i++) {
      currentPlayer = _nextIndex(currentPlayer);
    }
  }

  int nextActiveIndex(int from) {
    // All callers advance only while the round is still running.
    for (var step = 1; step <= players.length; step++) {
      final index = (from + step * direction + players.length) % players.length;
      if (!_placements.contains(index)) return index;
    }
    throw StateError('No active UNO player');
  }

  int _nextIndex(int from) => nextActiveIndex(from);

  int _drawForPlayer(int index, int amount) {
    var drawn = 0;
    while (drawn < amount && canDraw) {
      players[index].hand.add(_drawFromPile());
      drawn++;
    }
    return drawn;
  }

  void _advanceTurn() {
    _drawnCard = null;
    currentPlayer = _nextIndex(currentPlayer);
  }
}
