import 'dart:math';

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

  bool get isAction =>
      ['Skip', 'Reverse', '+2', '+4'].contains(value);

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

    final valueCode = {
      'Skip': 'S',
      'Reverse': 'R',
      '+2': 'A2',
    }[value] ?? value;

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

  UnoPlayer(
    this.name, {
    List<UnoCard>? cards,
    this.isBot = false,
  }) : hand = cards ?? [];
}

class UnoGame {
  final Random random;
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
    Random? random,
  }) : random = random ?? Random(),
       players = playerNames.asMap().entries.map((entry) {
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

  // Another participant can catch an unannounced UNO.
  void catchUno(int catcherIndex) {
    if (catcherIndex < 0 || catcherIndex >= players.length ||
        catcherIndex == unoPlayerIndex) {
      return;
    }
    penalizeUno();
  }

  // Also used when the offender explicitly continues without calling UNO.
  void penalizeUno() {
    final offender = unoPlayerIndex;
    if (offender == null || unoCalled || winner != null) return;
    final count = _drawForPlayer(offender, 2);
    message = '${players[offender].name} forgot UNO and draws $count cards';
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

    if (canDraw) {
      activePlayer.hand.add(_drawFromPile());
      message = '${activePlayer.name} drew a card';
    } else {
      message = '${activePlayer.name} passes (no cards available)';
    }
    _advanceTurn();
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
        final count = _drawForPlayer(target, 2);
        steps = 2;
        message += ' - ${players[target].name} draws $count';
        break;

      case '+4':
        final targetFour = _nextIndex(currentPlayer);
        final countFour = _drawForPlayer(targetFour, 4);
        steps = 2;
        message += ' - ${players[targetFour].name} draws $countFour';
        break;
    }

    for (var i = 0; i < steps; i++) {
      currentPlayer = _nextIndex(currentPlayer);
    }
  }

  int _nextIndex(int from) {
    return (from + direction + players.length) % players.length;
  }

  int _drawForPlayer(int index, int amount) {
    var drawn = 0;
    while (drawn < amount && canDraw) {
      players[index].hand.add(_drawFromPile());
      drawn++;
    }
    return drawn;
  }

  void _advanceTurn() {
    currentPlayer = _nextIndex(currentPlayer);
  }
}
