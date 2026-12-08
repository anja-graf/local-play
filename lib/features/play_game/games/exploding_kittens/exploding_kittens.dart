import 'dart:math';

import '../../../../core/game/game_model.dart';

enum EkStage {
  turn,
  chooseTarget,
  chooseName,
  nopeWindow,
  favorGive,
  reinsert,
  discardPick,
}

class ExplodingKittensGame {
  static const String explodingKitten = 'exploding_kitten';
  static const String defuse = 'defuse';
  static const String attack = 'attack';
  static const String skip = 'skip';
  static const String favor = 'favor';
  static const String shuffle = 'shuffle';
  static const String seeTheFuture = 'see_the_future';
  static const String nope = 'nope';

  static const String _pairKind = 'pair';
  static const String _tripleKind = 'triple';
  static const String _fiveKind = 'five';

  static const List<String> catCards = [
    'tacocat',
    'cattermelon',
    'hairy_potato_cat',
    'rainbow_ralphing_cat',
    'beard_cat',
  ];

  static const Map<String, String> typeLabels = {
    attack: 'Attack',
    skip: 'Skip',
    favor: 'Favor',
    shuffle: 'Shuffle',
    seeTheFuture: 'See the Future',
    nope: 'Nope',
    defuse: 'Defuse',
    explodingKitten: 'Exploding Kitten',
    'tacocat': 'Tacocat',
    'cattermelon': 'Cattermelon',
    'hairy_potato_cat': 'Hairy Potato Cat',
    'rainbow_ralphing_cat': 'Rainbow Ralphing Cat',
    'beard_cat': 'Beard Cat',
  };

  /// Card types a player may name when playing three matching cats.
  static const List<String> nameableTypes = [
    attack,
    skip,
    favor,
    shuffle,
    seeTheFuture,
    nope,
    defuse,
    'tacocat',
    'cattermelon',
    'hairy_potato_cat',
    'rainbow_ralphing_cat',
    'beard_cat',
  ];

  // Bots give away the least valuable cards first
  // (and pick the most valuable cards from the discard pile).
  static const List<String> _giftOrder = [
    'tacocat',
    'cattermelon',
    'hairy_potato_cat',
    'rainbow_ralphing_cat',
    'beard_cat',
    shuffle,
    seeTheFuture,
    favor,
    skip,
    nope,
    attack,
    defuse,
  ];

  final List<String> playerNames;
  final Random random;
  final Set<int> bots;

  final Map<int, List<String>> hands = {};
  final List<String> deck = [];
  final List<String> discardPile = [];

  final Set<int> eliminatedPlayers = {};

  /// Cards a player has peeked at (top of the pile first).
  /// Valid until the draw pile is shuffled or changed.
  final Map<int, List<String>> futureCards = {};

  /// Public event log, newest last.
  final List<String> log = [];

  int currentPlayer = 0;
  int turnsRemaining = 1;
  int? winner;

  EkStage stage = EkStage.turn;

  // Pending action (card that was played and may be Noped).
  String? _pendingKind;
  int _actor = 0;
  int? _target;
  String? _named;
  int _nopeCount = 0;
  int? _lastNoper;
  final Set<int> _passed = {};

  // Defuse reinsertion.
  int? reinsertPlayer;
  String? _heldKitten;

  int _cardSerial = 0;

  ExplodingKittensGame(
    this.playerNames, {
    Random? random,
    this.bots = const {},
  }) : random = random ?? Random() {
    _startGame();
  }

  // --------------------------------------------------
  // BASIC QUERIES
  // --------------------------------------------------

  bool get finished => winner != null;

  String get currentPlayerName => playerNames[currentPlayer];

  int get playerCount => playerNames.length;

  int get aliveCount => playerNames.length - eliminatedPlayers.length;

  bool isAlive(int player) => !eliminatedPlayers.contains(player);

  bool isBot(int player) => bots.contains(player);

  List<String> handOf(int player) => hands[player] ?? [];

  int get pendingActor => _actor;

  int? get pendingTarget => _target;

  String get pendingLabel => _kindLabel(_pendingKind);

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

  String typeLabel(String type) => typeLabels[type] ?? type;

  String friendlyName(String card) => typeLabel(cardType(card));

  String _kindLabel(String? kind) {
    switch (kind) {
      case null:
        return '';
      case _pairKind:
        return 'cat pair';
      case _tripleKind:
        return 'cat triple';
      case _fiveKind:
        return 'five different cards';
      default:
        return typeLabel(kind);
    }
  }

  String _newCard(String type) {
    _cardSerial++;
    return '${type}_$_cardSerial';
  }

  void _say(String message) {
    log.add(message);
    if (log.length > 40) log.removeAt(0);
  }

  String _n(int player) => playerNames[player];

  // --------------------------------------------------
  // SETUP
  // --------------------------------------------------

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

    addCards(attack, 4);
    addCards(skip, 4);
    addCards(favor, 4);
    addCards(shuffle, 4);
    addCards(seeTheFuture, 5);
    addCards(nope, 5);

    for (final cat in catCards) {
      addCards(cat, 4);
    }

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

    // Seven regular cards and one Defuse per player.
    for (int i = 0; i < playerNames.length; i++) {
      for (int j = 0; j < 7; j++) {
        hands[i]!.add(cards.removeLast());
      }

      hands[i]!.add(defuses.removeLast());
    }

    deck.addAll(cards);
    deck.addAll(defuses);
    deck.addAll(kittens);
    deck.shuffle(random);

    currentPlayer = 0;
    turnsRemaining = 1;
    stage = EkStage.turn;

    _say('The game begins. ${_n(0)} goes first.');
  }

  // --------------------------------------------------
  // HUMAN ACTIONS
  // --------------------------------------------------

  void apply(int player, TableAction action) {
    require(!finished, 'The game is already finished.');
    require(isAlive(player), 'This player has been eliminated.');

    final id = action.id;

    switch (stage) {
      case EkStage.turn:
        require(player == currentPlayer, 'It is not your turn.');

        if (id == 'draw') {
          _drawCard(player);
        } else if (id == 'play') {
          _playCards(player, action.cards);
        } else {
          throw const RuleError('Unknown action.');
        }
        break;

      case EkStage.chooseTarget:
        require(player == _actor, 'Another player is choosing a target.');
        require(id.startsWith('target_'), 'Choose a target first.');

        final target = int.tryParse(id.substring('target_'.length));
        require(target != null, 'Unknown target.');

        _chooseTarget(player, target!);
        break;

      case EkStage.chooseName:
        require(player == _actor, 'Another player is naming a card.');
        require(id.startsWith('name_'), 'Name a card first.');

        _chooseName(player, id.substring('name_'.length));
        break;

      case EkStage.nopeWindow:
        require(
          nopeResponders.contains(player),
          'You cannot react right now.',
        );

        if (id == 'nope') {
          _playNope(player);
        } else if (id == 'pass') {
          _passed.add(player);
        } else {
          throw const RuleError('Unknown action.');
        }
        break;

      case EkStage.favorGive:
        require(player == _target, 'Another player must give a card.');
        require(id == 'give', 'Choose a card to give.');
        require(
          action.cards.length == 1 &&
              handOf(player).contains(action.cards.first),
          'Select exactly one card to give.',
        );

        _giveCard(player, action.cards.first);
        break;

      case EkStage.reinsert:
        require(
          player == reinsertPlayer,
          'Another player is hiding the Exploding Kitten.',
        );
        require(id.startsWith('pos_'), 'Choose where to put the kitten.');

        _finishReinsert(player, id.substring('pos_'.length));
        break;

      case EkStage.discardPick:
        require(
          player == _actor,
          'Another player is choosing from the discard pile.',
        );
        require(id.startsWith('pick_'), 'Choose a card from the discard pile.');

        _pickFromDiscard(player, id.substring('pick_'.length));
        break;
    }

    _settle();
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

    // Five different cards: take any card from the discard pile.
    if (selectedCards.length == 5) {
      final types = selectedCards.map(cardType).toSet();

      require(
        types.length == 5 && !types.contains(explodingKitten),
        'Select five cards with five different names.',
      );

      _removeAndDiscard(player, selectedCards);
      _beginPending(player, _fiveKind);

      _say('${_n(player)} plays five different cards.');

      _openNopeWindow();
      return;
    }

    // Pair or triple of matching cat cards.
    if (selectedCards.length == 2 || selectedCards.length == 3) {
      final firstType = cardType(selectedCards.first);

      require(
        catCards.contains(firstType) &&
            selectedCards.every((c) => cardType(c) == firstType),
        selectedCards.length == 2
            ? 'Select two matching cat cards.'
            : 'Select three matching cat cards.',
      );

      require(
        targetOptions(player).isNotEmpty,
        'No other player has any cards to take.',
      );

      _removeAndDiscard(player, selectedCards);

      final isPair = selectedCards.length == 2;

      _beginPending(player, isPair ? _pairKind : _tripleKind);

      _say(
        '${_n(player)} plays ${isPair ? "two" : "three"} '
        '${typeLabel(firstType)} cards.',
      );

      _askTarget();
      return;
    }

    require(
      selectedCards.length == 1,
      'Select one card, a matching pair, three matching cats '
      'or five different cards.',
    );

    final card = selectedCards.first;
    final type = cardType(card);

    require(
      type != explodingKitten && type != defuse,
      'You cannot play this card.',
    );

    require(
      !catCards.contains(type),
      'Cat cards must be played in matching pairs or triples.',
    );

    require(
      type != nope,
      'Nope can only be played to cancel another action.',
    );

    if (type == favor) {
      require(
        targetOptions(player).isNotEmpty,
        'No other player has any cards to ask for.',
      );
    }

    _removeAndDiscard(player, selectedCards);
    _beginPending(player, type);

    _say('${_n(player)} plays ${typeLabel(type)}.');

    if (type == favor) {
      _askTarget();
    } else {
      _openNopeWindow();
    }
  }

  void _removeAndDiscard(int player, List<String> cards) {
    for (final card in cards) {
      handOf(player).remove(card);
      discardPile.add(card);
    }
  }

  void _beginPending(int player, String kind) {
    _actor = player;
    _pendingKind = kind;
    _target = null;
    _named = null;
    _nopeCount = 0;
    _lastNoper = null;
    _passed.clear();
  }

  // --------------------------------------------------
  // TARGETS
  // --------------------------------------------------

  List<int> targetOptions(int player) {
    return [
      for (int i = 0; i < playerCount; i++)
        if (i != player && isAlive(i) && handOf(i).isNotEmpty) i,
    ];
  }

  void _askTarget() {
    stage = EkStage.chooseTarget;

    final options = targetOptions(_actor);

    // Only one possible target: choose automatically.
    if (options.length == 1) {
      _chooseTarget(_actor, options.first);
    }
  }

  void _chooseTarget(int player, int target) {
    require(
      targetOptions(player).contains(target),
      'Choose a player who has cards.',
    );

    _target = target;

    _say('${_n(player)} targets ${_n(target)}.');

    if (_pendingKind == _tripleKind) {
      stage = EkStage.chooseName;
    } else {
      _openNopeWindow();
    }
  }

  void _chooseName(int player, String type) {
    require(nameableTypes.contains(type), 'You cannot name that card.');

    _named = type;

    _say('${_n(player)} asks for a ${typeLabel(type)}.');

    _openNopeWindow();
  }

  // --------------------------------------------------
  // NOPE WINDOW
  // --------------------------------------------------

  void _openNopeWindow() {
    stage = EkStage.nopeWindow;
    _nopeCount = 0;
    _lastNoper = null;
    _passed.clear();
  }

  /// Players who can still react with a Nope right now.
  List<int> get nopeResponders {
    if (stage != EkStage.nopeWindow) return const [];

    // You cannot Nope your own action, or a Nope you just played.
    final excluded = _nopeCount == 0 ? _actor : _lastNoper;

    return [
      for (int i = 0; i < playerCount; i++)
        if (isAlive(i) &&
            i != excluded &&
            !_passed.contains(i) &&
            handOf(i).any((c) => cardType(c) == nope))
          i,
    ];
  }

  void _playNope(int player) {
    final card = handOf(player).firstWhere((c) => cardType(c) == nope);

    handOf(player).remove(card);
    discardPile.add(card);

    _nopeCount++;
    _lastNoper = player;
    _passed.clear();

    _say('${_n(player)} plays Nope!');
  }

  /// Resolves the pending action once nobody can or wants to react.
  void _settle() {
    while (!finished &&
        stage == EkStage.nopeWindow &&
        nopeResponders.isEmpty) {
      _resolvePending();
    }
  }

  void _resolvePending() {
    final kind = _pendingKind;
    final actor = _actor;
    final target = _target;
    final named = _named;
    final cancelled = _nopeCount.isOdd;

    stage = EkStage.turn;
    _pendingKind = null;
    _nopeCount = 0;
    _lastNoper = null;
    _passed.clear();

    if (kind == null) return;

    if (cancelled) {
      _say('The ${_kindLabel(kind)} was cancelled by a Nope.');
      return;
    }

    switch (kind) {
      case attack:
        _executeAttack(actor);
        break;

      case skip:
        _say('${_n(actor)} skips their draw.');
        _endOneTurn();
        break;

      case shuffle:
        deck.shuffle(random);
        futureCards.clear();
        _say('The draw pile was shuffled.');
        break;

      case seeTheFuture:
        futureCards[actor] = deck.reversed.take(3).toList();
        _say('${_n(actor)} peeks at the top of the draw pile.');
        break;

      case favor:
        if (target == null || handOf(target).isEmpty) {
          _say('${_n(target ?? actor)} has no cards to give.');
        } else {
          _target = target;
          stage = EkStage.favorGive;
          _say('${_n(target)} must give ${_n(actor)} a card.');
        }
        break;

      case _pairKind:
        if (target != null) _stealRandomCard(actor, target);
        break;

      case _tripleKind:
        if (target != null && named != null) {
          _takeNamedCard(actor, target, named);
        }
        break;

      case _fiveKind:
        if (discardPickTypes.isEmpty) {
          _say('There is nothing to take from the discard pile.');
        } else {
          stage = EkStage.discardPick;
          _say('${_n(actor)} looks through the discard pile…');
        }
        break;
    }
  }

  // --------------------------------------------------
  // EFFECTS
  // --------------------------------------------------

  void _executeAttack(int player) {
    final previousTurns = turnsRemaining;
    final next = _nextAlivePlayer(player);

    if (next == null) return;

    currentPlayer = next;

    // Normally the next player takes 2 turns. If the attacker was
    // already owing extra turns, those are added on top.
    turnsRemaining = previousTurns <= 1 ? 2 : previousTurns + 2;

    _say(
      '${_n(player)} attacks! ${_n(next)} must take '
      '$turnsRemaining turns.',
    );
  }

  void _stealRandomCard(int player, int target) {
    final targetHand = handOf(target);

    if (targetHand.isEmpty) {
      _say('${_n(target)} has no cards to steal.');
      return;
    }

    final stolen = targetHand.removeAt(random.nextInt(targetHand.length));
    handOf(player).add(stolen);

    _say('${_n(player)} steals a random card from ${_n(target)}.');
  }

  void _takeNamedCard(int player, int target, String type) {
    final card = handOf(target)
        .where((c) => cardType(c) == type)
        .firstOrNull;

    if (card == null) {
      _say('${_n(target)} does not have a ${typeLabel(type)}.');
      return;
    }

    handOf(target).remove(card);
    handOf(player).add(card);

    _say('${_n(player)} takes a ${typeLabel(type)} from ${_n(target)}.');
  }

  void _giveCard(int giver, String card) {
    final receiver = _actor;

    handOf(giver).remove(card);
    handOf(receiver).add(card);

    stage = EkStage.turn;

    _say('${_n(giver)} gives ${_n(receiver)} a card.');
  }

  // --------------------------------------------------
  // DISCARD PILE (five different cards)
  // --------------------------------------------------

  /// Distinct card types currently in the discard pile that
  /// can be taken (Exploding Kittens cannot).
  List<String> get discardPickTypes {
    final types = <String>[];

    for (final card in discardPile) {
      final type = cardType(card);

      if (type != explodingKitten && !types.contains(type)) {
        types.add(type);
      }
    }

    return types;
  }

  int discardCount(String type) =>
      discardPile.where((c) => cardType(c) == type).length;

  void _pickFromDiscard(int player, String type) {
    require(
      discardPickTypes.contains(type),
      'That card is not in the discard pile.',
    );

    final index = discardPile.lastIndexWhere((c) => cardType(c) == type);
    final card = discardPile.removeAt(index);

    handOf(player).add(card);

    stage = EkStage.turn;

    _say('${_n(player)} takes a ${typeLabel(type)} from the discard pile.');
  }

  // --------------------------------------------------
  // DRAWING CARDS
  // --------------------------------------------------

  void _drawCard(int player) {
    if (deck.isEmpty) {
      _say('The draw pile is empty.');
      _endOneTurn();
      return;
    }

    final card = deck.removeLast();

    // Peeked cards shift by one now that the top card is gone.
    futureCards.updateAll(
      (_, cards) => cards.length <= 1 ? <String>[] : cards.sublist(1),
    );

    if (cardType(card) == explodingKitten) {
      _handleExplodingKitten(player, card);
      return;
    }

    handOf(player).add(card);

    _say('${_n(player)} draws a card.');

    _endOneTurn();
  }

  void _handleExplodingKitten(int player, String card) {
    final defuseCard = handOf(player)
        .where((c) => cardType(c) == defuse)
        .firstOrNull;

    if (defuseCard != null) {
      handOf(player).remove(defuseCard);
      discardPile.add(defuseCard);

      _heldKitten = card;
      reinsertPlayer = player;
      stage = EkStage.reinsert;

      _say(
        '${_n(player)} drew an Exploding Kitten and used a Defuse!',
      );
      return;
    }

    // No Defuse: eliminated.
    _say('${_n(player)} drew an Exploding Kitten and exploded!');

    discardPile.addAll(handOf(player));
    discardPile.add(card);

    hands[player]!.clear();
    eliminatedPlayers.add(player);
    futureCards.remove(player);

    if (aliveCount == 1) {
      winner = List.generate(playerCount, (i) => i).firstWhere(isAlive);
      _say('${_n(winner!)} is the last player alive!');
      return;
    }

    _advancePlayer();
  }

  void _finishReinsert(int player, String position) {
    final card = _heldKitten;

    require(card != null, 'There is no kitten to place.');

    final length = deck.length;
    int index;

    switch (position) {
      case 'top':
        index = length;
        break;
      case '2':
        index = max(0, length - 1);
        break;
      case '3':
        index = max(0, length - 2);
        break;
      case 'bottom':
        index = 0;
        break;
      case 'random':
        index = random.nextInt(length + 1);
        break;
      default:
        throw const RuleError('Unknown position.');
    }

    deck.insert(index, card!);

    // The pile changed, so any peeked knowledge is now wrong.
    futureCards.clear();

    _heldKitten = null;
    reinsertPlayer = null;
    stage = EkStage.turn;

    _say('${_n(player)} secretly puts the Exploding Kitten back.');

    _endOneTurn();
  }

  // --------------------------------------------------
  // TURN MANAGEMENT
  // --------------------------------------------------

  int? _nextAlivePlayer(int from) {
    for (int step = 1; step <= playerCount; step++) {
      final index = (from + step) % playerCount;

      if (isAlive(index)) return index;
    }

    return null;
  }

  void _endOneTurn() {
    turnsRemaining--;

    if (turnsRemaining <= 0) {
      _advancePlayer();
    }
  }

  void _advancePlayer() {
    if (finished) return;

    final next = _nextAlivePlayer(currentPlayer);

    if (next == null) return;

    currentPlayer = next;
    turnsRemaining = 1;

    _say("— ${_n(next)}'s turn —");
  }

  // --------------------------------------------------
  // BOTS (one small step at a time)
  // --------------------------------------------------

  /// The bot that should act next, or null if the game is waiting
  /// for a human (or is finished).
  int? get botToAct {
    if (finished) return null;

    switch (stage) {
      case EkStage.turn:
        return isBot(currentPlayer) ? currentPlayer : null;

      case EkStage.chooseTarget:
      case EkStage.chooseName:
      case EkStage.discardPick:
        return isBot(_actor) ? _actor : null;

      case EkStage.nopeWindow:
        return nopeResponders.where(isBot).firstOrNull;

      case EkStage.favorGive:
        final giver = _target;
        return giver != null && isBot(giver) ? giver : null;

      case EkStage.reinsert:
        final p = reinsertPlayer;
        return p != null && isBot(p) ? p : null;
    }
  }

  void botStep() {
    final bot = botToAct;

    if (bot == null) return;

    switch (stage) {
      case EkStage.turn:
        _botTurn(bot);
        break;

      case EkStage.chooseTarget:
        _chooseTarget(bot, _botPickTarget(bot));
        break;

      case EkStage.chooseName:
        const wanted = [defuse, nope, attack, skip, seeTheFuture];
        _chooseName(bot, wanted[random.nextInt(wanted.length)]);
        break;

      case EkStage.nopeWindow:
        _botReact(bot);
        break;

      case EkStage.favorGive:
        _giveCard(bot, _botPickGift(bot));
        break;

      case EkStage.reinsert:
        final options = ['top', 'top', '2', '3', 'random', 'bottom'];
        _finishReinsert(bot, options[random.nextInt(options.length)]);
        break;

      case EkStage.discardPick:
        _pickFromDiscard(bot, _botPickDiscardType());
        break;
    }

    _settle();
  }

  /// One card of each cat type, or null if the hand lacks one.
  List<String>? _fiveDifferentCats(List<String> hand) {
    final picked = <String>[];

    for (final cat in catCards) {
      final card = hand.where((c) => cardType(c) == cat).firstOrNull;

      if (card == null) return null;

      picked.add(card);
    }

    return picked;
  }

  void _botTurn(int player) {
    final hand = handOf(player);
    final known = futureFor(player);

    final dangerAhead =
        known.isNotEmpty && cardType(known.first) == explodingKitten;

    final hasDefuse = hand.any((c) => cardType(c) == defuse);

    bool play(String type) {
      final card = hand.where((c) => cardType(c) == type).firstOrNull;

      if (card == null) return false;

      _playCards(player, [card]);
      return true;
    }

    // Known kitten on top and no Defuse: dodge it.
    if (dangerAhead && !hasDefuse) {
      for (final type in const [skip, attack, shuffle]) {
        if (play(type)) return;
      }
    }

    if (!dangerAhead) {
      // Peek at the pile.
      if (known.isEmpty && random.nextDouble() < 0.5 && play(seeTheFuture)) {
        return;
      }

      // One of each cat: take the best card from the discard pile.
      if (discardPickTypes.isNotEmpty && random.nextDouble() < 0.6) {
        final five = _fiveDifferentCats(hand);

        if (five != null) {
          _playCards(player, five);
          return;
        }
      }

      final canTarget = targetOptions(player).isNotEmpty;

      // Steal with a matching pair.
      if (canTarget && random.nextDouble() < 0.5) {
        for (final cat in catCards) {
          final matches =
              hand.where((c) => cardType(c) == cat).toList();

          if (matches.length >= 2) {
            _playCards(player, matches.take(2).toList());
            return;
          }
        }
      }

      if (canTarget && random.nextDouble() < 0.35 && play(favor)) return;

      // Avoid drawing when the risk is high.
      final risk = (aliveCount - 1) / max(1, deck.length);

      if (known.isEmpty && risk > 0.2 && random.nextDouble() < 0.5) {
        for (final type in const [skip, attack, shuffle]) {
          if (play(type)) return;
        }
      }
    }

    _drawCard(player);
  }

  void _botReact(int bot) {
    final harmful = _target == bot ||
        (_pendingKind == attack && _nextAlivePlayer(_actor) == bot);

    final mine = _actor == bot;

    final double chance;

    if (_nopeCount.isEven) {
      // The action will go through.
      chance = harmful ? 0.8 : 0.1;
    } else {
      // The action is currently cancelled.
      chance = mine ? 0.7 : 0.05;
    }

    if (random.nextDouble() < chance) {
      _playNope(bot);
    } else {
      _passed.add(bot);
    }
  }

  int _botPickTarget(int bot) {
    final options = targetOptions(bot)..shuffle(random);

    options.sort(
      (a, b) => handOf(b).length.compareTo(handOf(a).length),
    );

    return options.first;
  }

  String _botPickGift(int bot) {
    final hand = [...handOf(bot)];

    int rank(String card) {
      final index = _giftOrder.indexOf(cardType(card));
      return index == -1 ? _giftOrder.length : index;
    }

    hand.shuffle(random);
    hand.sort((a, b) => rank(a).compareTo(rank(b)));

    return hand.first;
  }

  /// Bots take the most valuable card type available.
  String _botPickDiscardType() {
    final types = [...discardPickTypes];

    int rank(String type) => _giftOrder.indexOf(type);

    types.sort((a, b) => rank(b).compareTo(rank(a)));

    return types.first;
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