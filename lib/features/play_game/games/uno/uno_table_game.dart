import 'dart:math';

import '../../../../core/game/game_model.dart';
import 'uno.dart';

/// Adapter between the original UNO rules and LocalPlay's host-owned session.
class UnoTableGame extends TableGame {
  static const gameName = 'UNO';
  static const _colors = [
    UnoColor.red, UnoColor.yellow, UnoColor.green, UnoColor.blue,
  ];
  late final UnoGame _game;

  UnoTableGame(List<TablePlayer> players, Random random)
      : super(players, random) {
    require(players.length >= 2 && players.length <= 4, 'UNO requires 2–4 players');
    require(players.any((p) => !p.bot), 'At least one human is required');
    require(players.map((p) => p.id).toSet().length == players.length, 'Duplicate player IDs');
    _game = UnoGame(
      players.map((p) => p.name).toList(),
      random: random,
      botPlayers: {
        for (var i = 0; i < players.length; i++)
          if (players[i].bot) i,
      },
    );
    _runBots();
  }

  @override
  GameType get type => GameType.uno;

  @override
  String get title => gameName;

  @override
  bool get finished => _game.winner != null;

  bool get _pendingUno => _game.unoPlayerIndex != null && !_game.unoCalled;

  int _indexOf(String id) {
    final index = players.indexWhere((p) => p.id == id);
    require(index >= 0, 'Unknown player');
    return index;
  }

  List<ActionView> _actions(int index) {
    if (finished || players[index].bot) return const [];
    if (_pendingUno) {
      return index == _game.unoPlayerIndex
          ? const [ActionView('call_uno', 'UNO!'), ActionView('miss_uno', 'Continue without UNO (+2)')]
          : const [ActionView('catch_uno', 'Catch UNO')];
    }
    if (index != _game.currentPlayer) return const [];
    final playable = _game.players[index].hand.where(_game.canPlay);
    return [
      if (playable.any((c) => !c.isWild))
        const ActionView('play', 'Play card', selection: true),
      if (playable.any((c) => c.isWild))
        for (final color in _colors)
          ActionView('play_${color.name}', 'Play wild: ${color.name}', selection: true),
      ActionView('draw', _game.canDraw ? 'Draw card' : 'Pass (empty pile)'),
    ];
  }

  @override
  void apply(String playerId, TableAction action) {
    final index = _indexOf(playerId);
    require(!finished, 'Round is finished');
    require(_actions(index).any((a) => a.id == action.id), 'Action not available');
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
      default:
        require(action.cards.length == 1, 'Select exactly one card');
        final matches = _game.players[index].hand.where((c) => c.id == action.cards.single);
        require(matches.isNotEmpty, 'You do not own this card');
        final card = matches.first;
        require(_game.canPlay(card), 'This card cannot be played');
        if (action.id == 'play') {
          require(!card.isWild, 'Choose a colour for a wild card');
          _game.playCard(card);
        } else {
          require(card.isWild, 'Only wild cards can choose a colour');
          final color = _colors.firstWhere((c) => action.id == 'play_${c.name}');
          _game.playCard(card, chosenColor: color);
        }
        break;
    }
    _runBots();
  }

  // Run bots synchronously on the host. This needs no UI timer or new session API.
  // A human's pending UNO announcement pauses the bot until it is resolved.
  void _runBots() {
    while (!finished) {
      if (_pendingUno) {
        final offender = _game.unoPlayerIndex!;
        if (!players[offender].bot) return;
        _game.callUno(offender);
      }
      if (!_game.activePlayer.isBot) return;
      final hand = _game.activePlayer.hand;
      final playable = hand.where(_game.canPlay).toList();
      if (playable.isEmpty) {
        _game.drawCard();
      } else {
        // Reuse the original medium bot's action-card preference.
        int score(UnoCard card) => switch (card.value) {
          '+4' => 6, '+2' => 5, 'Skip' => 4,
          'Reverse' => 3, 'Wild' => 2, _ => 1,
        };
        playable.shuffle(random);
        playable.sort((a, b) => score(b).compareTo(score(a)));
        final card = playable.first;
        final colors = [..._colors]..shuffle(random);
        colors.sort((a, b) => hand.where((c) => c.color == b).length
            .compareTo(hand.where((c) => c.color == a).length));
        _game.playCard(card, chosenColor: card.isWild ? colors.first : null);
      }
    }
  }

  @override
  GameViewState view(String playerId) {
    final index = _indexOf(playerId);
    final current = _game.currentPlayer;
    final status = finished
        ? '${_game.winner} wins!'
        : _pendingUno
            ? '${players[_game.unoPlayerIndex!].name} must call UNO!'
            : current == index ? 'Your turn' : '${players[current].name}\'s turn';
    return projection(
      playerId: playerId,
      status: status,
      info: '${_game.message}\nColour: ${_game.activeColor.name.toUpperCase()} · '
          'Draw pile: ${_game.drawPile.length} · '
          'Direction: ${_game.direction == 1 ? "clockwise" : "counterclockwise"}',
      hand: [for (final card in _game.players[index].hand) card.id],
      table: [_game.topCard.id],
      tableLabel: 'Discard pile',
      actions: _actions(index),
      publicPlayers: [
        for (var i = 0; i < players.length; i++)
          PlayerView.fromPlayer(players[i],
            turn: !finished && (_pendingUno ? i == _game.unoPlayerIndex : i == current),
            count: _game.players[i].hand.length,
          ),
      ],
    );
  }
}
