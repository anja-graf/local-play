import 'dart:math';

import '../../../../core/game/game_model.dart';
import 'exploding_kittens.dart';

class ExplodingKittensTableGame extends TableGame {
  static const String gameName = 'Exploding Kittens';

  late final ExplodingKittensGame _game;

  ExplodingKittensTableGame(List<TablePlayer> players, Random random)
    : super(players, random) {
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

    // GameSession schedules bot steps on the host.
  }

  @override
  GameType get type => GameType.explodingKittens;

  @override
  String get title => gameName;

  @override
  bool get finished => _game.finished;

  @override
  bool canStillPlay(String playerId) =>
      !finished && _game.isAlive(_indexOf(playerId));

  int _indexOf(String playerId) {
    final index = players.indexWhere((p) => p.id == playerId);

    require(index >= 0, 'Unknown player.');

    return index;
  }

  @override
  bool get hasAutomaticStep => _game.botToAct != null;

  @override
  void automaticStep() {
    final actor = _game.botToAct;
    if (actor == null) return;
    final before = _game.handOf(actor).length;
    final discard = _game.discardTop;
    final target = _game.stage == EkStage.favorGive
        ? players[_game.pendingActor].id
        : null;
    _game.botStep();
    _announceMove(
      actor,
      before,
      discard,
      target == null ? null : 'give',
      target,
    );
  }

  void _announceMove(
    int actor,
    int before,
    String discard, [
    String? action,
    String? target,
  ]) {
    final delta = _game.handOf(actor).length - before;
    final top = _game.discardTop;
    final id = players[actor].id;
    if (action == 'give') {
      announce(id, 'give', 'Gave a card', count: 1, target: target);
    } else if (top.isNotEmpty && top != discard) {
      announce(id, 'play', 'Played a card', publicCards: [top]);
    } else if (delta > 0 || action == 'draw') {
      announce(id, 'draw', 'Drew a card', count: delta > 0 ? delta : 1);
    } else if (action == 'pass') {
      announce(id, 'pass', 'Passed');
    } else {
      // A target, a reinsert position and a seen future card are not public
      // payloads. Do not copy the raw action or the player's hand here.
      announce(id, 'notice', 'Action completed');
    }
  }

  @override
  void apply(String playerId, TableAction action) {
    final index = _indexOf(playerId);

    require(!players[index].bot, 'Human players cannot control bots.');

    final before = _game.handOf(index).length;
    final discard = _game.discardTop;
    final target = action.id == 'give' && _game.stage == EkStage.favorGive
        ? players[_game.pendingActor].id
        : null;
    _game.apply(index, action);
    _announceMove(index, before, discard, action.id, target);
  }

  List<ActionView> _actions(int i) {
    if (_game.finished || players[i].bot) return const [];

    final actions = <ActionView>[];

    switch (_game.stage) {
      case EkStage.turn:
        if (_game.currentPlayer == i) {
          if (_game.handOf(i).isNotEmpty) {
            actions.add(
              actionButton('play', 'Play selected card(s)', selection: true),
            );
          }

          actions.add(actionButton('draw', 'Draw a card'));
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
            actions.add(actionButton('name_$type', _game.typeLabel(type)));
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
            actionButton('give', 'Give selected card', selection: true),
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
    final thinkingBot = _game.botToAct;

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
      gameData: {
        if (_game.finished) 'winnerIds': [players[_game.winner!].id],
        'botThinking': thinkingBot != null,
        if (thinkingBot != null) 'botThinkingPlayer': players[thinkingBot].id,
        if (!_game.finished && _game.stage != EkStage.turn)
          'decisionPrompt': true,
        'drawCount': _game.deck.length,
        if (_game.stage == EkStage.favorGive &&
            _game.pendingTarget == playerIndex)
          'giveTargetId': players[_game.pendingActor].id,
      },
      publicPlayers: publicPlayers,
    );
  }
}
