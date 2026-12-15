import 'dart:math';
import 'dart:ui' show Color;

import 'package:flutter_ludo/flutter_ludo.dart' as ludo;

import '../../../../core/game/game_model.dart';

/// The session owns this game; neither UI owns a LudoController.
class LudoGame extends TableGame {
  static const gameName = 'Ludo';
  static const colors = [0xffd64545, 0xff2878c8, 0xff28945a, 0xffd5a223];
  static const colorNames = ['Red', 'Blue', 'Green', 'Yellow'];
  final _engine = const ludo.LudoEngine(ludo.LudoDiceRules());
  late ludo.LudoGameState _state;

  LudoGame(List<TablePlayer> players, Random random) : super(players, random) {
    require(
      players.length >= 2 && players.length <= 4,
      'Ludo requires 2–4 players',
    );
    require(players.any((p) => !p.bot), 'At least one human required');
    _state = ludo.LudoGameState.initial([
      for (var i = 0; i < players.length; i++)
        ludo.LudoPlayer(name: players[i].name, color: Color(colors[i])),
    ]);
    _runBots();
  }
  @override
  GameType get type => GameType.ludo;
  @override
  String get title => gameName;
  // First player to finish all four pieces wins this round.
  @override
  bool get finished => _state.isFinished || _state.winners.isNotEmpty;
  bool get _canRoll => _state.phase == ludo.LudoTurnPhase.awaitingRoll;
  bool get _canMove =>
      _state.phase == ludo.LudoTurnPhase.awaitingPieceSelection;
  int get _turn => _state.currentPlayerIndex;

  int _indexOf(String id) {
    final i = players.indexWhere((p) => p.id == id);
    require(i >= 0, 'Unknown player');
    return i;
  }

  List<ActionView> _actions(int i) {
    if (finished || i != _turn || players[i].bot) return [];
    if (_canRoll) return [const ActionView('roll', 'Roll dice')];
    if (_canMove) {
      return [
        for (final move in _state.legalMoves)
          ActionView(
            'move_${move.pieceId}',
            'Move piece ${move.pieceId % 4 + 1}',
          ),
      ];
    }
    return [];
  }

  @override
  void apply(String playerId, TableAction action) {
    final i = _indexOf(playerId);
    require(!finished, 'Round is finished');
    require(action.cards.isEmpty, 'No cards expected');
    require(_actions(i).any((a) => a.id == action.id), 'Action not available');
    if (action.id == 'roll') {
      _rollPublic();
    } else {
      final id = int.parse(action.id.substring(5));
      _movePublic(id);
    }
    _runBots();
  }

  void _rollPublic() {
    final actor = players[_turn].id;
    final value = random.nextInt(6) + 1;
    _state = _engine.roll(_state, value).state;
    announce(actor, 'roll', 'Rolled $value', count: value);
  }

  void _movePublic(int pieceId) {
    final actor = players[_turn].id;
    _state = _engine.move(_state, pieceId).state;
    announce(actor, 'move', 'Moved piece ${pieceId % 4 + 1}');
  }

  void _runBots() {
    while (!finished && players[_turn].bot) {
      if (_canRoll) {
        _rollPublic();
      } else if (_canMove && _state.legalMoves.isNotEmpty) {
        final moves = _state.legalMoves;
        final move = moves[random.nextInt(moves.length)];
        _movePublic(move.pieceId);
      } else {
        throw StateError('Unexpected Ludo bot phase');
      }
    }
  }

  // Use the package's own board geometry so both clients draw the same board.
  List<int> _cell(ludo.LudoPiece piece) {
    if (piece.isHome) {
      final origin = ludo.kHomeBaseOrigins[piece.playerIndex];
      final slot = ludo.kHomeYardSlots[piece.id % 4];
      return [origin[0] + slot[0], origin[1] + slot[1]];
    }
    return ludo.gridCellFor(piece.playerIndex, piece.trackPosition) ??
        ludo.kCenterCell;
  }

  List<int> _boardColors() {
    final size = ludo.kBoardGridSize;
    final cells = List<int>.filled(size * size, 0xffe6e9ed);
    void paint(List<int> cell, int color) {
      cells[cell[0] * size + cell[1]] = color;
    }

    for (var i = 0; i < 4; i++) {
      final origin = ludo.kHomeBaseOrigins[i];
      for (var r = 0; r < 6; r++) {
        for (var c = 0; c < 6; c++) {
          paint([
            origin[0] + r,
            origin[1] + c,
          ], i < players.length ? colors[i] : 0xffb7bec7);
        }
      }
      if (i < players.length) {
        for (final slot in ludo.kHomeYardSlots) {
          paint([origin[0] + slot[0], origin[1] + slot[1]], 0xfff9fafb);
        }
      }
    }
    for (final cell in ludo.kPathCells) {
      paint(cell, 0xfff9fafb);
    }
    for (final index in ludo.kSafeIndices) {
      paint(ludo.kPathCells[index], 0xffffe7a0);
    }
    for (var i = 0; i < players.length; i++) {
      paint(ludo.kPathCells[ludo.kStartIndices[i]], colors[i]);
      for (final cell in ludo.kHomeStretchCells[i]) {
        paint(cell, colors[i]);
      }
    }
    paint(ludo.kCenterCell, 0xff8793a1);
    return cells;
  }

  @override
  GameViewState view(String playerId) {
    final i = _indexOf(playerId);
    final actions = _actions(i);
    return GameViewState(
      gameType: type,
      phase: finished ? GamePhase.finished : GamePhase.playing,
      title: title,
      you: playerId,
      status: finished
          ? (_state.winners.isEmpty
                ? 'Game finished'
                : '${players[_state.winners.first].name} wins!')
          : i == _turn
          ? 'Your turn'
          : "${players[_turn].name}'s turn",
      info: finished
          ? ''
          : _canRoll
          ? 'Roll the dice'
          : 'Choose a piece to move',
      players: [
        for (var j = 0; j < players.length; j++)
          PlayerView.fromPlayer(
            players[j],
            turn: !finished && j == _turn,
            note:
                '${colorNames[j]} · ${_state.pieces.where((p) => p.playerIndex == j && p.isFinished).length}/4 finished',
          ),
      ],
      actions: actions,
      gameData: {
        if (finished)
          'winnerIds': [for (final i in _state.winners) players[i].id],
        'size': ludo.kBoardGridSize,
        'cells': _boardColors(),
        'dice': _state.diceValue ?? _state.lastRoll,
        'pieces': [
          for (final p in _state.pieces)
            {
              'id': p.id,
              'number': p.id % 4 + 1,
              'color': colors[p.playerIndex],
              'row': _cell(p)[0],
              'col': _cell(p)[1],
              'finished': p.isFinished,
            },
        ],
      },
    );
  }
}
