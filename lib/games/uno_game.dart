
import 'dart:math';

enum RobotDifficulty { easy, medium, hard }

enum UnoColor { red, yellow, green, blue, wild }

class UnoCard {
  final UnoColor color;
  final String value;

  const UnoCard(this.color, this.value);

  bool get isWild => color == UnoColor.wild;

  bool get isAction => ['Skip', 'Reverse', '+2', '+4'].contains(value);

  String get label => value;
}

class UnoPlayer {
  final String name;
  final List<UnoCard> hand;
  final bool isBot;

  UnoPlayer(
    this.name, {
    List<UnoCard>? cards,
    this.isBot = false,
  }) : hand = cards ?? [];
}

class UnoGame {
  final List<UnoPlayer> players;
  final List<UnoCard> drawPile = [];
  final List<UnoCard> discardPile = [];

  int currentPlayer = 0;
  int direction = 1;

  UnoColor activeColor = UnoColor.red;

  String? winner;
  String message = 'Game started';

  // UNO announcement state.
  int? unoPlayerIndex;
  bool unoCalled = false;

  UnoGame(
    List<String> playerNames, {
    Set<int> botPlayers = const {},
  }) : players = playerNames.asMap().entries.map((entry) {
          return UnoPlayer(
            entry.value,
            isBot: botPlayers.contains(entry.key),
          );
        }).toList() {
    _createDeck();
    _shuffle(drawPile);

    for (var i = 0; i < 7; i++) {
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
    for (final color in [
      UnoColor.red,
      UnoColor.yellow,
      UnoColor.green,
      UnoColor.blue,
    ]) {
      drawPile.add(UnoCard(color, '0'));

      for (var i = 1; i <= 9; i++) {
        drawPile
          ..add(UnoCard(color, '$i'))
          ..add(UnoCard(color, '$i'));
      }

      for (final action in ['Skip', 'Reverse', '+2']) {
        drawPile
          ..add(UnoCard(color, action))
          ..add(UnoCard(color, action));
      }
    }

    for (var i = 0; i < 4; i++) {
      drawPile
        ..add(const UnoCard(UnoColor.wild, 'Wild'))
        ..add(const UnoCard(UnoColor.wild, '+4'));
    }
  }

  void _shuffle(List<UnoCard> cards) {
    cards.shuffle(Random());
  }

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
    return card.isWild ||
        card.color == activeColor ||
        card.value == topCard.value;
  }

  // Player announces UNO.
  void callUno(int playerIndex) {
    if (unoPlayerIndex != playerIndex ||
        unoCalled ||
        winner != null) {
      return;
    }

    unoCalled = true;
    message = '${players[playerIndex].name} says UNO!';
  }

  // Another player catches someone who forgot UNO.
  void catchUno(int catcherIndex) {
    if (unoPlayerIndex == null ||
        unoCalled ||
        catcherIndex != currentPlayer ||
        catcherIndex == unoPlayerIndex ||
        winner != null) {
      return;
    }

    final playerWhoForgot = players[unoPlayerIndex!];

    for (var i = 0; i < 2; i++) {
      try {
        playerWhoForgot.hand.add(_drawFromPile());
      } catch (_) {
        break;
      }
    }

    message =
        '${playerWhoForgot.name} forgot UNO! '
        'They draw 2 penalty cards.';

    _clearUno();
  }

  void _clearUno() {
    unoPlayerIndex = null;
    unoCalled = false;
  }

  void drawCard() {
    if (winner != null) return;

    // The next player has taken their turn.
    _clearUno();

    try {
      activePlayer.hand.add(_drawFromPile());
      message = '${activePlayer.name} drew a card';
      _advanceTurn();
    } catch (_) {
      message = 'No cards available';
    }
  }

  void playCard(UnoCard card, {UnoColor? chosenColor}) {
    if (winner != null ||
        !activePlayer.hand.contains(card) ||
        !canPlay(card)) {
      return;
    }

    // Playing or drawing ends the previous player's UNO opportunity.
    _clearUno();

    final playerIndex = currentPlayer;
    final player = activePlayer;

    player.hand.remove(card);
    discardPile.add(card);

    activeColor = card.isWild
        ? (chosenColor ?? UnoColor.red)
        : card.color;

    if (player.hand.isEmpty) {
      winner = player.name;
      message = '$winner wins!';
      return;
    }

    // Remember who must announce UNO.
    if (player.hand.length == 1) {
      unoPlayerIndex = playerIndex;
      unoCalled = false;
    }

    message = '${player.name} played ${card.label}';

    int steps = 1;

    switch (card.value) {
      case 'Skip':
        steps = 2;
        message += ' - next player skipped';
        break;

      case 'Reverse':
        direction *= -1;

        if (players.length == 2) {
          steps = 2;
        }

        message += ' - direction reversed';
        break;

      case '+2':
        final target = _nextIndex(currentPlayer);
        _drawForPlayer(target, 2);
        steps = 2;
        message += ' - ${players[target].name} draws 2';
        break;

      case '+4':
        final target = _nextIndex(currentPlayer);
        _drawForPlayer(target, 4);
        steps = 2;
        message += ' - ${players[target].name} draws 4';
        break;
    }

    for (var i = 0; i < steps; i++) {
      currentPlayer = _nextIndex(currentPlayer);
    }
  }

  int _nextIndex(int from) {
    return (from + direction + players.length) % players.length;
  }

  void _drawForPlayer(int index, int amount) {
    for (var i = 0; i < amount; i++) {
      try {
        players[index].hand.add(_drawFromPile());
      } catch (_) {
        break;
      }
    }
  }

  void _advanceTurn() {
    currentPlayer = _nextIndex(currentPlayer);
  }
}
