
import 'dart:math';

import '../../../../core/game/game_model.dart';
import 'exploding_kittens.dart';

class ExplodingKittensTableGame extends TableGame {
  static const String gameName = 'Exploding Kittens';

  late final ExplodingKittensGame _game;

  ExplodingKittensTableGame(
    List<TablePlayer> players,
    Random random,
  ) : super(players, random) {
    require(
      players.length >= 2 && players.length <= 5,
      'Exploding Kittens supports 2–5 players.',
    );

    require(
      players.map((p) => p.id).toSet().length == players.length,
      'Player IDs must be unique.',
    );

    require(
      players.any((p) => !p.bot),
      'At least one human player is required.',
    );

    _game = ExplodingKittensGame(
      players.map((p) => p.name).toList(),
      random: random,
    );

    _runBots();
  }

  @override
  GameType get type => GameType.explodingKittens;

  @override
  String get title => gameName;

  @override
  bool get finished => _game.finished;

  int _indexOf(String playerId) {
    final index = players.indexWhere(
      (p) => p.id == playerId,
    );

    require(index >= 0, 'Unknown player.');

    return index;
  }

  @override
  void apply(String playerId, TableAction action) {
    final index = _indexOf(playerId);

    require(
      !players[index].bot,
      'Human players cannot control bots.',
    );

    _game.apply(index, action);

    // Automatically continue while bots have turns.
    _runBots();
  }

  void _runBots() {
    for (int safety = 0; safety < 100; safety++) {
      if (_game.finished) return;

      final currentIndex = _game.currentPlayer;

      if (currentIndex < 0 || currentIndex >= players.length) {
        return;
      }

      if (!players[currentIndex].bot) {
        return;
      }

      _game.playBotTurn(currentIndex);
    }
  }

  List<ActionView> _actions(int playerIndex) {
    if (_game.finished ||
        _game.currentPlayer != playerIndex ||
        players[playerIndex].bot) {
      return const [];
    }

    return [
      if (_game.handOf(playerIndex).isNotEmpty)
        actionButton(
          'play',
          'Play selected card',
          selection: true,
        ),
      if (_game.deck.isNotEmpty)
        actionButton(
          'draw',
          'Draw a card',
        ),
    ];
  }

  @override
  GameViewState view(String playerId) {
    final playerIndex = _indexOf(playerId);

    final isYourTurn =
        !_game.finished &&
        _game.currentPlayer == playerIndex;

    final futureCards = _game.futureFor(playerIndex);

    final privateText = futureCards.isEmpty
        ? ''
        : 'Next cards: ${futureCards.map(_friendlyName).join(', ')}';

    final publicPlayers = [
      for (int i = 0; i < players.length; i++)
        PlayerView.fromPlayer(
          players[i],
          count: _game.handOf(i).length,
          turn: !_game.finished && i == _game.currentPlayer,
          note: !_game.isAlive(i)
              ? 'Eliminated'
              : _game.finished && _game.winner == i
                  ? 'Winner'
                  : _game.currentPlayer == i
                      ? 'Playing'
                      : '',
        ),
    ];

    return projection(
      playerId: playerId,
      status: _game.finished
          ? '${_game.playerNames[_game.winner!]} wins!'
          : isYourTurn
              ? 'Your turn'
              : '${_game.currentPlayerName} is playing',
      hand: _game.handOf(playerIndex),
      table: _game.discardTop.isEmpty
          ? []
          : [_game.discardTop],
      tableLabel: 'Discard pile',
      privateText: privateText,
      info: 'Draw pile: ${_game.deck.length} cards'
          ' • Cards in your hand: ${_game.handOf(playerIndex).length}'
          ' • Turns remaining: ${isYourTurn ? _game.turnsRemaining : "-"}',
      actions: _actions(playerIndex),
      publicPlayers: publicPlayers,
    );
  }

  String _friendlyName(String card) {
    final type = _game.cardType(card);

    return type
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}
