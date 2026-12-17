import 'dart:math';

import '../../../../core/game/game_model.dart';
import 'uno.dart';
import 'uno_rules.dart';

/// Stable, viewer-specific result milestone. The first winner is announced
/// immediately; subsequent placements are personal, not another winner event.
Map<String, dynamic>? unoResultNotice(
  List<TablePlayer> players,
  List<int> placements,
  int viewerIndex,
) {
  if (placements.isEmpty) return null;
  final place = placements.indexOf(viewerIndex) + 1;
  if (place > 1) {
    final last = place == players.length;
    return {
      'id': 'uno-place-$place',
      'message': last ? 'You placed #$place' : 'You finished #$place!',
      'emoji': last ? '🏁' : '🏅',
      'confetti': false,
    };
  }
  final won = place == 1;
  return {
    'id': 'uno-winner',
    'message': won ? 'You win!' : '${players[placements.first].name} wins!',
    'emoji': '🏆',
    'confetti': won,
  };
}

/// Adapter between the original UNO rules and LocalPlay's host-owned session.
class UnoTableGame extends TableGame {
  static const gameName = 'UNO';
  static const minPlayers = 2;
  static const maxPlayers = 10;
  static const _colors = [
    UnoColor.red,
    UnoColor.yellow,
    UnoColor.green,
    UnoColor.blue,
  ];

  late final UnoGame _game;

  RobotDifficulty _difficulty = RobotDifficulty.medium;

  /// Recent events, newest last.
  final List<String> _log = [];

  UnoTableGame(
    List<TablePlayer> players,
    Random random, {
    UnoRules rules = const UnoRules(),
  }) : super(players, random) {
    require(
      players.length >= minPlayers && players.length <= maxPlayers,
      'UNO requires $minPlayers–$maxPlayers players',
    );
    require(players.any((p) => !p.bot), 'At least one human is required');
    require(
      players.map((p) => p.id).toSet().length == players.length,
      'Duplicate player IDs',
    );
    _game = UnoGame(
      players.map((p) => p.name).toList(),
      random: random,
      continueAfterWin: true,
      rules: rules,
      botPlayers: {
        for (var i = 0; i < players.length; i++)
          if (players[i].bot) i,
      },
    );
    _record();
    // GameSession schedules each bot move on the host.
  }

  @override
  GameType get type => GameType.uno;

  @override
  String get title => gameName;

  @override
  bool get finished => _game.finished;

  @override
  bool canStillPlay(String playerId) => _game.isActive(_indexOf(playerId));

  bool get _pendingUno => _game.unoPlayerIndex != null && !_game.unoCalled;

  /// True when the next thing to happen is a bot move.
  bool get _botCanAct => !finished && !_pendingUno && _game.activePlayer.isBot;

  @override
  bool get hasAutomaticStep => _botCanAct;

  @override
  void automaticStep() {
    if (_botCanAct) _botMove();
  }

  void _record([String? text]) {
    _log.add(text ?? _game.message);
    if (_log.length > 6) _log.removeAt(0);
  }

  int _indexOf(String id) {
    final index = players.indexWhere((p) => p.id == id);
    require(index >= 0, 'Unknown player');
    return index;
  }

  String _difficultyLabel(RobotDifficulty d) {
    switch (d) {
      case RobotDifficulty.easy:
        return 'Easy';
      case RobotDifficulty.medium:
        return 'Medium';
      case RobotDifficulty.hard:
        return 'Hard';
    }
  }

  List<ActionView> _mainActions(int index) {
    if (_pendingUno) {
      return index == _game.unoPlayerIndex
          ? const [
              ActionView('call_uno', 'UNO!'),
              ActionView('miss_uno', 'Continue without UNO (+2)'),
            ]
          : const [ActionView('catch_uno', 'Catch UNO')];
    }
    if (index != _game.currentPlayer) {
      return _game.players[index].hand.any((c) => _game.canJumpIn(index, c))
          ? const [ActionView('jumpIn', 'Jump in', selection: true)]
          : const [];
    }
    final playable = _game.players[index].hand.where(_game.canPlay);
    return [
      if (playable.any((c) => !c.isWild))
        const ActionView('play', 'Play card', selection: true),
      if (playable.any((c) => c.isWild))
        for (final color in _colors)
          ActionView(
            'play_${color.name}',
            'Play wild: ${color.name}',
            selection: true,
          ),
      ActionView(
        'draw',
        _game.pendingDraw > 0
            ? 'Draw ${_game.pendingDraw} cards'
            : _game.canDraw
            ? 'Draw card'
            : 'Pass (empty pile)',
      ),
    ];
  }

  List<ActionView> _actions(int index) {
    if (!canStillPlay(players[index].id) || players[index].bot) return const [];

    final actions = <ActionView>[..._mainActions(index)];

    // Bot difficulty can be changed at any time.
    if (players.any((p) => p.bot)) {
      for (final d in RobotDifficulty.values) {
        actions.add(
          ActionView(
            'difficulty_${d.name}',
            '${d == _difficulty ? "● " : ""}${_difficultyLabel(d)}',
          ),
        );
      }
    }

    return actions;
  }

  @override
  void apply(String playerId, TableAction action) {
    final index = _indexOf(playerId);
    require(!finished, 'Round is finished');
    require(!players[index].bot, 'Human players cannot control bots');

    require(
      _actions(index).any((a) => a.id == action.id),
      'Action not available',
    );

    if (action.id.startsWith('difficulty_')) {
      require(action.cards.isEmpty, 'No card selection expected');
      final name = action.id.substring('difficulty_'.length);
      final matches = RobotDifficulty.values.where((d) => d.name == name);
      require(matches.isNotEmpty, 'Unknown difficulty');
      if (_difficulty == matches.first) return;
      _difficulty = matches.first;
      _record('Bot difficulty set to ${_difficultyLabel(_difficulty)}');
      return;
    }

    final beforeCount = _game.players[index].hand.length;
    final beforeHands = [for (final p in _game.players) p.hand.length];
    switch (action.id) {
      case 'call_uno':
        require(action.cards.isEmpty, 'No card selection expected');
        _game.callUno(index);
        break;
      case 'miss_uno':
        require(action.cards.isEmpty, 'No card selection expected');
        _game.penalizeUno();
        break;
      case 'catch_uno':
        require(action.cards.isEmpty, 'No card selection expected');
        _game.catchUno(index);
        break;
      case 'draw':
        require(action.cards.isEmpty, 'No card selection expected');
        _game.drawCard();
        break;
      case 'jumpIn':
        require(action.cards.length == 1, 'Select one identical card');
        final matching = _game.players[index].hand.where(
          (c) => c.id == action.cards.single,
        );
        require(
          matching.isNotEmpty && _game.canJumpIn(index, matching.first),
          'Cannot jump in with this card',
        );
        _game.jumpIn(index, matching.first);
        break;
      default:
        final hand = _game.players[index].hand;
        require(
          action.cards.isNotEmpty &&
              action.cards.toSet().length == action.cards.length,
          'Select unique cards',
        );
        require(
          action.cards.every((id) => hand.any((c) => c.id == id)),
          'You do not own these cards',
        );
        final cards = [
          for (final id in action.cards) hand.firstWhere((c) => c.id == id),
        ];
        require(
          _game.canPlayCards(cards),
          'Select one playable card or identical number cards',
        );
        if (action.id == 'play') {
          require(
            cards.every((c) => !c.isWild),
            'Choose a colour for a wild card',
          );
          _game.playCards(cards);
        } else {
          require(
            cards.length == 1 && cards.single.isWild,
            'Only one wild card can choose a colour',
          );
          final color = _colors.firstWhere(
            (c) => action.id == 'play_${c.name}',
          );
          _game.playCards(cards, chosenColor: color);
        }
        break;
    }

    if (action.id == 'draw') {
      final count = _game.players[index].hand.length - beforeCount;
      announce(
        playerId,
        count > 0 ? 'draw' : 'pass',
        count > 0 ? 'Drew $count card(s)' : 'Passed',
        count: count > 0 ? count : 1,
      );
    } else if (action.id == 'play' ||
        action.id == 'jumpIn' ||
        action.id.startsWith('play_')) {
      announce(
        playerId,
        'play',
        action.id.startsWith('play_')
            ? 'Played a card (chose ${_game.activeColor.name})'
            : action.id == 'jumpIn'
            ? 'Jumped in'
            : 'Played a card',
        count: action.cards.length,
        publicCards: action.cards,
      );
      _announcePenaltyDraws(index, beforeHands);
    } else {
      announce(
        playerId,
        'notice',
        action.id == 'call_uno'
            ? 'UNO!'
            : action.id == 'catch_uno'
            ? 'Caught UNO!'
            : 'UNO penalty',
      );
    }
    _record();
  }

  // --------------------------------------------------
  // BOT (one move per call)
  // --------------------------------------------------

  int _colorCount(List<UnoCard> hand, UnoColor color) =>
      hand.where((c) => c.color == color).length;

  UnoColor _bestColor(List<UnoCard> hand) {
    final colors = [..._colors]..shuffle(random);
    colors.sort((a, b) => _colorCount(hand, b).compareTo(_colorCount(hand, a)));
    return colors.first;
  }

  UnoCard _chooseCard(List<UnoCard> hand, List<UnoCard> playable) {
    playable.shuffle(random);

    switch (_difficulty) {
      case RobotDifficulty.easy:
        return playable.first;

      case RobotDifficulty.medium:
        int score(UnoCard card) => switch (card.value) {
          '+4' => 6,
          '+2' => 5,
          'Skip' => 4,
          'Reverse' => 3,
          'Wild' => 2,
          _ => 1,
        };
        playable.sort((a, b) => score(b).compareTo(score(a)));
        return playable.first;

      case RobotDifficulty.hard:
        final next = _nextPlayerIndex();
        final attackMode = _game.players[next].hand.length <= 2;

        double score(UnoCard card) {
          if (card.isWild) {
            // Save wilds, unless an attack is worthwhile.
            return card.value == '+4' && attackMode ? 10 : -5;
          }

          var value = 0.0;

          if (card.isAction) {
            value += attackMode ? 8 : 2;
          }

          // Keep playing the colour we hold the most of.
          value += _colorCount(hand, card.color) * 0.5;

          return value;
        }

        playable.sort((a, b) => score(b).compareTo(score(a)));
        return playable.first;
    }
  }

  int _nextPlayerIndex() {
    return _game.nextActiveIndex(_game.currentPlayer);
  }

  void _announcePenaltyDraws(int actor, List<int> before) {
    for (var i = 0; i < before.length; i++) {
      final count = _game.players[i].hand.length - before[i];
      if (i != actor && count > 0) {
        announce(
          players[i].id,
          'draw',
          'Drew $count card(s) (penalty)',
          count: count,
        );
      }
    }
  }

  void _botMove() {
    final index = _game.currentPlayer;
    final hand = _game.activePlayer.hand;
    final playable = hand.where(_game.canPlay).toList();

    if (playable.isEmpty) {
      final before = hand.length;
      _game.drawCard();
      final count = _game.players[index].hand.length - before;
      announce(
        players[index].id,
        count > 0 ? 'draw' : 'pass',
        count > 0 ? 'Drew $count card(s)' : 'Passed',
        count: count > 0 ? count : 1,
      );
      _record();
      return;
    }

    final card = _chooseCard(hand, playable);

    UnoColor? chosen;

    if (card.isWild) {
      final rest = hand.where((c) => c != card).toList();
      chosen = _difficulty == RobotDifficulty.easy
          ? _colors[random.nextInt(_colors.length)]
          : _bestColor(rest);
    }

    final beforeHands = [for (final p in _game.players) p.hand.length];
    _game.playCard(card, chosenColor: chosen);
    announce(
      players[index].id,
      'play',
      chosen != null ? 'Played a card (chose ${chosen.name})' : 'Played a card',
      publicCards: [card.id],
    );
    _announcePenaltyDraws(index, beforeHands);
    _record();

    // Bots never forget to call UNO.
    if (!finished && _game.unoPlayerIndex == index && !_game.unoCalled) {
      _game.callUno(index);
      announce(players[index].id, 'notice', 'UNO!');
      _record();
    }
  }

  // --------------------------------------------------
  // VIEW
  // --------------------------------------------------

  @override
  GameViewState view(String playerId) {
    final index = _indexOf(playerId);
    final current = _game.currentPlayer;

    final turnStatus = finished
        ? 'Round finished'
        : _pendingUno
        ? '${players[_game.unoPlayerIndex!].name} must call UNO!'
        : current == index
        ? 'Your turn'
        : players[current].bot
        ? '${players[current].name} is thinking…'
        : '${players[current].name}\'s turn';

    final place = _game.placements.indexOf(index) + 1;
    final status = [
      if (place > 0) 'Place #$place',
      if (_game.winner != null) 'Winner: ${_game.winner}',
      turnStatus,
    ].join(' · ');
    final resultNotice = unoResultNotice(players, _game.placements, index);

    // First line: stats. Following lines: recent events (newest last).
    final info = [
      'Colour: ${_game.activeColor.name.toUpperCase()} · '
          'Draw pile: ${_game.drawPile.length} · '
          'Direction: ${_game.direction == 1 ? "clockwise" : "counterclockwise"}',
      ..._log,
    ].join('\n');

    return projection(
      playerId: playerId,
      status: status,
      info: info,
      hand: [for (final card in _game.players[index].hand) card.id],
      table: [_game.topCard.id],
      tableLabel:
          'Discard pile${_game.topCard.isWild ? ' · ${_game.activeColor.name.toUpperCase()}' : ''} ${_game.direction == 1 ? '↻' : '↺'}${_game.pendingDraw > 0 ? ' · Draw ${_game.pendingDraw} or stack' : ''}',
      actions: _actions(index),
      gameData: {
        'compactTableStatus': true,
        'drawCount': _game.drawPile.length,
        if (!finished && _pendingUno) 'activityHeadline': turnStatus,
        if (_game.placements.isNotEmpty)
          'winnerIds': [players[_game.placements.first].id],
        'resultNotice': ?resultNotice,
        'placements': [for (final i in _game.placements) players[i].id],
        'identicalNumbers': _game.rules.identicalNumbers,
        'pendingDraw': _game.pendingDraw,
        'playableCards': [
          if (!finished && !_pendingUno && _game.isActive(index))
            for (final card in _game.players[index].hand)
              if (index == current
                  ? _game.canPlay(card)
                  : _game.canJumpIn(index, card))
                card.id,
        ],
        'botThinking': _botCanAct,
        if (players.any((p) => p.bot)) 'botDifficulty': _difficulty.name,
        'eventLog': List<String>.unmodifiable(_log),
      },
      publicPlayers: [
        for (var i = 0; i < players.length; i++)
          PlayerView.fromPlayer(
            players[i],
            turn:
                !finished &&
                (_pendingUno ? i == _game.unoPlayerIndex : i == current),
            count: _game.players[i].hand.length,
            note: _game.placements.contains(i)
                ? '#${_game.placements.indexOf(i) + 1}'
                : '',
          ),
      ],
    );
  }
}
