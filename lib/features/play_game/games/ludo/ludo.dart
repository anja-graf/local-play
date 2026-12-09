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

  /// Recent events, newest last.
  final List<String> _log = [];

  /// Increases on every roll so the view can play the dice animation.
  int _rolls = 0;

  LudoGame(List<TablePlayer> players, Random random) : super(players, random) {
    require(players.length >= 2 && players.length <= 4, 'Ludo requires 2–4 players');
    require(players.any((p) => !p.bot), 'At least one human required');
    _state = ludo.LudoGameState.initial([
      for (var i = 0; i < players.length; i++)
        ludo.LudoPlayer(name: players[i].name, color: Color(colors[i])),
    ]);
    _record('The game begins. ${players[0].name} goes first.');
    // Bots are NOT run here. They act one step at a time through the
    // hidden 'bot_step' action so the UI can pause between moves.
  }

  @override GameType get type => GameType.ludo;
  @override String get title => gameName;
  // First player to finish all four pieces wins this round.
  @override bool get finished => _state.isFinished || _state.winners.isNotEmpty;
  bool get _canRoll => _state.phase == ludo.LudoTurnPhase.awaitingRoll;
  bool get _canMove => _state.phase == ludo.LudoTurnPhase.awaitingPieceSelection;
  int get _turn => _state.currentPlayerIndex;

  bool get _botCanAct => !finished && players[_turn].bot;

  /// The human whose view drives the bot timer.
  int get _driver => players.indexWhere((p) => !p.bot);

  void _record(String text) {
    _log.add(text);
    if (_log.length > 5) _log.removeAt(0);
  }

  int _indexOf(String id) {
    final i = players.indexWhere((p) => p.id == id);
    require(i >= 0, 'Unknown player');
    return i;
  }

  List<ActionView> _actions(int i) {
    if (finished || players[i].bot) return [];

    final actions = <ActionView>[];

    if (i == _turn) {
      if (_canRoll) {
        actions.add(const ActionView('roll', 'Roll dice'));
      } else if (_canMove) {
        for (final move in _state.legalMoves) {
          actions.add(
            ActionView('move_${move.pieceId}', 'Move piece ${move.pieceId % 4 + 1}'),
          );
        }
      }
    }

    // Hidden action: the view fires it after a short delay so each
    // bot move is visible.
    if (i == _driver && _botCanAct) {
      actions.add(const ActionView('bot_step', 'Continue'));
    }

    return actions;
  }

  @override void apply(String playerId, TableAction action) {
    final i = _indexOf(playerId);
    require(!finished, 'Round is finished');

    if (action.id == 'bot_step') {
      // Ignore stale or duplicate requests silently.
      if (i != _driver || !_botCanAct) return;
      _botMove();
      return;
    }

    require(action.cards.isEmpty, 'No cards expected');
    require(_actions(i).any((a) => a.id == action.id), 'Action not available');

    if (action.id == 'roll') {
      _doRoll();
    } else {
      _doMove(int.parse(action.id.substring(5)));
    }
  }

  // --------------------------------------------------
  // MOVES
  // --------------------------------------------------

  void _doRoll() {
    final player = _turn;
    final value = random.nextInt(6) + 1;

    _state = _engine.roll(_state, value).state;
    _rolls++;

    if (_canRoll) {
      // The roll gave no legal move, so the turn has already passed on.
      _record('${players[player].name} rolled $value – no move possible');
    } else {
      _record('${players[player].name} rolled $value');
    }
  }

  void _doMove(int pieceId) {
    final player = _turn;

    final homeBefore = {
      for (final p in _state.pieces)
        if (p.isHome) p.id,
    };

    final finishedBefore = _state.pieces.where(
      (p) => p.playerIndex == player && p.isFinished,
    ).length;

    _state = _engine.move(_state, pieceId).state;

    // A piece that was sent back home by this move was captured.
    final captured = _state.pieces.where(
      (p) => p.isHome && p.playerIndex != player && !homeBefore.contains(p.id),
    ).toList();

    final finishedAfter = _state.pieces.where(
      (p) => p.playerIndex == player && p.isFinished,
    ).length;

    final name = players[player].name;

    if (captured.isNotEmpty) {
      final victim = players[captured.first.playerIndex].name;
      _record('$name moved piece ${pieceId % 4 + 1} and captured a piece of $victim!');
    } else if (finishedAfter > finishedBefore) {
      _record('$name brought a piece home!');
    } else {
      _record('$name moved piece ${pieceId % 4 + 1}');
    }
  }

  /// One bot move per call.
  void _botMove() {
    if (_canRoll) {
      _doRoll();
    } else if (_canMove && _state.legalMoves.isNotEmpty) {
      final moves = _state.legalMoves;
      final move = moves[random.nextInt(moves.length)];
      _doMove(move.pieceId);
    }
  }

  // --------------------------------------------------
  // BOARD
  // --------------------------------------------------

  // Use the package's own board geometry so both clients draw the same board.
  List<int> _cell(ludo.LudoPiece piece) {
    if (piece.isHome) {
      final origin = ludo.kHomeBaseOrigins[piece.playerIndex];
      final slot = ludo.kHomeYardSlots[piece.id % 4];
      return [origin[0] + slot[0], origin[1] + slot[1]];
    }
    return ludo.gridCellFor(piece.playerIndex, piece.trackPosition) ?? ludo.kCenterCell;
  }

  List<int> _boardColors() {
    final size = ludo.kBoardGridSize;
    final cells = List<int>.filled(size * size, 0xffe6e9ed);
    void paint(List<int> cell, int color) { cells[cell[0] * size + cell[1]] = color; }
    for (var i = 0; i < 4; i++) {
      final origin = ludo.kHomeBaseOrigins[i];
      for (var r = 0; r < 6; r++) {
        for (var c = 0; c < 6; c++) {
          paint([origin[0] + r, origin[1] + c], i < players.length ? colors[i] : 0xffb7bec7);
        }
      }
      if (i < players.length) {
        for (final slot in ludo.kHomeYardSlots) {
          paint([origin[0] + slot[0], origin[1] + slot[1]], 0xfff9fafb);
        }
      }
    }
    for (final cell in ludo.kPathCells) { paint(cell, 0xfff9fafb); }
    for (final index in ludo.kSafeIndices) { paint(ludo.kPathCells[index], 0xffffe7a0); }
    for (var i = 0; i < players.length; i++) {
      paint(ludo.kPathCells[ludo.kStartIndices[i]], colors[i]);
      for (final cell in ludo.kHomeStretchCells[i]) { paint(cell, colors[i]); }
    }
    paint(ludo.kCenterCell, 0xff8793a1);
    return cells;
  }

  // --------------------------------------------------
  // VIEW
  // --------------------------------------------------

  @override GameViewState view(String playerId) {
    final i = _indexOf(playerId);
    final actions = _actions(i);

    final String status;
    if (finished) {
      status = _state.winners.isEmpty
          ? 'Game finished'
          : '${players[_state.winners.first].name} wins!';
    } else if (i == _turn) {
      status = _canRoll ? 'Your turn – roll the dice' : 'Your turn – choose a piece';
    } else if (players[_turn].bot) {
      status = '${players[_turn].name} is thinking…';
    } else {
      status = "${players[_turn].name}'s turn";
    }

    return GameViewState(
      gameType: type, phase: finished ? GamePhase.finished : GamePhase.playing,
      title: title, you: playerId,
      status: status,
      info: finished ? '' : _canRoll ? 'Roll the dice' : 'Choose a piece to move',
      players: [for (var j = 0; j < players.length; j++)
        PlayerView.fromPlayer(players[j], turn: !finished && j == _turn,
          note: '${colorNames[j]} · ${_state.pieces.where((p) => p.playerIndex == j && p.isFinished).length}/4 finished')],
      actions: actions,
      gameData: {
        'size': ludo.kBoardGridSize,
        'cells': _boardColors(),
        'dice': _state.diceValue ?? _state.lastRoll,
        'rolls': _rolls,
        'turn': _turn,
        'log': List<String>.from(_log),
        'pieces': [for (final p in _state.pieces) {
          'id': p.id, 'number': p.id % 4 + 1, 'color': colors[p.playerIndex],
          'row': _cell(p)[0], 'col': _cell(p)[1], 'finished': p.isFinished,
        }],
      },
    );
  }
}