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
      bots: {
        for (int i = 0; i < players.length; i++)
          if (players[i].bot) i,
      },
    );

    // Bots are NOT run here. They act one step at a time via the
    // hidden 'bot_step' action so the UI can pause between moves.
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

  /// The human whose view drives the bot timer.
  int get _driver => players.indexWhere((p) => !p.bot);

  @override
  void apply(String playerId, TableAction action) {
    final index = _indexOf(playerId);

    require(
      !players[index].bot,
      'Human players cannot control bots.',
    );

    if (action.id == 'bot_step') {
      // Ignore stale or duplicate requests silently.
      if (index != _driver || _game.botToAct == null) return;

      _game.botStep();
      return;
    }

    _game.apply(index, action);
  }

  List<ActionView> _actions(int i) {
    if (_game.finished || players[i].bot) return const [];

    final actions = <ActionView>[];

    switch (_game.stage) {
      case EkStage.turn:
        if (_game.currentPlayer == i) {
          if (_game.handOf(i).isNotEmpty) {
            actions.add(
              actionButton(
                'play',
                'Play selected card(s)',
                selection: true,
              ),
            );
          }

          if (_game.deck.isNotEmpty) {
            actions.add(actionButton('draw', 'Draw a card'));
          }
        }
        break;

      case EkStage.chooseTarget:
        if (_game.pendingActor == i) {
          for (final t in _game.targetOptions(i)) {
            actions.add(
              actionButton(
                'target_$t',
                '${_game.playerNames[t]} (${_game.handOf(t).length} cards)',
              ),
            );
          }
        }
        break;

      case EkStage.chooseName:
        if (_game.pendingActor == i) {
          for (final type in ExplodingKittensGame.nameableTypes) {
            actions.add(
              actionButton('name_$type', _game.typeLabel(type)),
            );
          }
        }
        break;

      case EkStage.nopeWindow:
        if (_game.nopeResponders.contains(i)) {
          actions.add(actionButton('nope', 'Nope!'));
          actions.add(actionButton('pass', 'Let it happen'));
        }
        break;

      case EkStage.favorGive:
        if (_game.pendingTarget == i) {
          actions.add(
            actionButton(
              'give',
              'Give selected card',
              selection: true,
            ),
          );
        }
        break;

      case EkStage.reinsert:
        if (_game.reinsertPlayer == i) {
          actions.addAll([
            actionButton('pos_top', 'Top of pile'),
            actionButton('pos_2', '2nd from top'),
            actionButton('pos_3', '3rd from top'),
            actionButton('pos_random', 'Random spot'),
            actionButton('pos_bottom', 'Bottom'),
          ]);
        }
        break;

      case EkStage.discardPick:
        if (_game.pendingActor == i) {
          for (final type in _game.discardPickTypes) {
            final count = _game.discardCount(type);

            actions.add(
              actionButton(
                'pick_$type',
                count > 1
                    ? '${_game.typeLabel(type)} (x$count)'
                    : _game.typeLabel(type),
              ),
            );
          }
        }
        break;
    }

    // Hidden action: the view fires it after a short delay so each
    // bot move is visible.
    if (i == _driver && _game.botToAct != null) {
      actions.add(actionButton('bot_step', 'Continue'));
    }

    return actions;
  }

  String _statusFor(int me) {
    if (_game.finished) {
      return '${_game.playerNames[_game.winner!]} wins!';
    }

    final names = _game.playerNames;
    final actor = names[_game.pendingActor];

    switch (_game.stage) {
      case EkStage.turn:
        if (_game.currentPlayer == me) {
          return _game.turnsRemaining > 1
              ? 'Your turn (${_game.turnsRemaining} turns to take)'
              : 'Your turn';
        }

        return players[_game.currentPlayer].bot
            ? '${_game.currentPlayerName} is thinking…'
            : '${_game.currentPlayerName} is playing';

      case EkStage.chooseTarget:
        return _game.pendingActor == me
            ? 'Choose a player to target'
            : '$actor is choosing a target…';

      case EkStage.chooseName:
        return _game.pendingActor == me
            ? 'Name the card you want'
            : '$actor is naming a card…';

      case EkStage.nopeWindow:
        if (_game.nopeResponders.contains(me)) {
          return '$actor played ${_game.pendingLabel}. Play a Nope?';
        }

        return '$actor played ${_game.pendingLabel}. Waiting for reactions…';

      case EkStage.favorGive:
        final giver = names[_game.pendingTarget!];

        return _game.pendingTarget == me
            ? 'Select a card to give $actor'
            : '$giver must give $actor a card…';

      case EkStage.reinsert:
        final p = _game.reinsertPlayer!;

        return p == me
            ? 'Defused! Choose where to hide the Exploding Kitten'
            : '${names[p]} is hiding the Exploding Kitten…';

      case EkStage.discardPick:
        return _game.pendingActor == me
            ? 'Choose a card from the discard pile'
            : '$actor is choosing from the discard pile…';
    }
  }

  @override
  GameViewState view(String playerId) {
    final playerIndex = _indexOf(playerId);

    final futureCards = _game.futureFor(playerIndex);

    final privateText = futureCards.isEmpty
        ? ''
        : 'You saw the top cards: '
            '${futureCards.map(_game.friendlyName).join(', ')}';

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
                      ? (_game.turnsRemaining > 1
                          ? 'Playing x${_game.turnsRemaining}'
                          : 'Playing')
                      : '',
        ),
    ];

    // First line: stats. Following lines: recent events (newest last).
    final recentLog = _game.log.length > 6
        ? _game.log.sublist(_game.log.length - 6)
        : _game.log;

    final info = [
      'Draw pile: ${_game.deck.length} cards'
          ' • Your hand: ${_game.handOf(playerIndex).length}',
      ...recentLog,
    ].join('\n');

    return projection(
      playerId: playerId,
      status: _statusFor(playerIndex),
      hand: _game.handOf(playerIndex),
      table: _game.discardTop.isEmpty ? [] : [_game.discardTop],
      tableLabel: 'Discard pile',
      privateText: privateText,
      info: info,
      actions: _actions(playerIndex),
      publicPlayers: publicPlayers,
    );
  }
}