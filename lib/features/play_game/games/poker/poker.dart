import 'dart:math';

import '../../../../core/game/game_model.dart';
import 'poker_hand_evaluator.dart';
import 'poker_pots.dart';

/// Server-authoritative, virtual-chip no-limit Hold'em tournament.
/// Raise amounts denote the total commitment on the CURRENT betting street.
class Poker extends TableGame {
  Poker(
    super.players,
    super.random, {
    this.startingChips = 1000,
    this.bigBlind = 20,
  }) {
    require(
      players.length >= 2 && players.length <= 8,
      'Poker requires 2–8 players',
    );
    require(
      bigBlind >= 2 && bigBlind.isEven && startingChips >= bigBlind * 2,
      'Invalid poker settings',
    );
    for (final p in players) {
      _stacks[p.id] = startingChips;
    }
    _dealer = random.nextInt(players.length) - 1;
    _newHand();
  }

  final int startingChips;
  final int bigBlind;
  int get smallBlind => bigBlind ~/ 2;
  final _stacks = <String, int>{};
  final _hands = <String, List<String>>{};
  final _street = <String, int>{};
  final _total = <String, int>{};
  final _folded = <String>{};
  final _pending = <String>{};
  final _actedAt = <String, int>{};
  final _board = <String>[];
  final _deck = <String>[];
  final _resultHands = <String, String>{};
  final _bestCards = <String, List<String>>{};
  Map<String, int> _payouts = {};
  Map<String, int> _refunds = {};
  List<Map<String, dynamic>> _settledPots = [];
  int _dealer = -1;
  int _sb = -1;
  int _bb = -1;
  int _hand = 0;
  int _stage = 0;
  int _bet = 0;
  int _lastRaise = 0;
  int _epoch = 0;
  String? _turn;
  bool _handOver = false;
  bool _showdown = false;
  bool _finished = false;
  String _result = '';

  @override
  GameType get type => GameType.poker;
  @override
  String get title => "Texas Hold'em";
  @override
  bool get finished => _finished;
  @override
  int get actionEpoch => _epoch;
  @override
  bool canStillPlay(String playerId) =>
      !finished &&
      ((_stacks[playerId] ?? 0) > 0 ||
          (!_handOver && _live.contains(playerId)));

  Set<String> get _live =>
      _hands.keys.where((id) => !_folded.contains(id)).toSet();
  Set<String> get _able => _live.where((id) => _stacks[id]! > 0).toSet();
  int get _pot => _total.values.fold(0, (a, b) => a + b);
  List<String> get _funded =>
      players.where((p) => _stacks[p.id]! > 0).map((p) => p.id).toList();
  String _id(int seat) => players[seat].id;
  int _seat(String id) => players.indexWhere((p) => p.id == id);
  int _nextSeat(int after, Set<String> choices) {
    for (var i = 1; i <= players.length; i++) {
      final seat = (after + i) % players.length;
      if (choices.contains(_id(seat))) return seat;
    }
    throw StateError('No eligible seat');
  }

  void _pay(String id, int amount) {
    require(amount >= 0 && amount <= _stacks[id]!, 'Not enough chips');
    _stacks[id] = _stacks[id]! - amount;
    _street[id] = _street[id]! + amount;
    _total[id] = _total[id]! + amount;
  }

  void _newHand() {
    final funded = _funded.toSet();
    if (funded.length < 2) {
      _finished = true;
      return;
    }
    final previousBigBlind = _bb;
    _hand++;
    announce('', 'nextHand', 'Hand $_hand');
    _epoch++;
    _handOver = false;
    _showdown = false;
    _stage = 0;
    _result = '';
    _resultHands.clear();
    _bestCards.clear();
    _payouts = {};
    _refunds = {};
    _settledPots = [];
    _hands.clear();
    _street.clear();
    _total.clear();
    _folded.clear();
    _board.clear();
    _actedAt.clear();
    _deck
      ..clear()
      ..addAll(standardDeck(random));
    // Heads-up: the big blind advances, and the dealer is the small blind.
    if (funded.length == 2 && previousBigBlind >= 0) {
      _bb = _nextSeat(previousBigBlind, funded);
      _dealer = _nextSeat(_bb, funded);
      _sb = _dealer;
    } else {
      _dealer = _nextSeat(_dealer, funded);
      _sb = funded.length == 2 ? _dealer : _nextSeat(_dealer, funded);
      _bb = _nextSeat(_sb, funded);
    }
    for (final id in funded) {
      _hands[id] = [];
      _street[id] = 0;
      _total[id] = 0;
    }
    for (var round = 0; round < 2; round++) {
      var seat = _dealer;
      for (var i = 0; i < funded.length; i++) {
        seat = _nextSeat(seat, funded);
        _hands[_id(seat)]!.add(_deck.removeLast());
      }
    }
    _pay(_id(_sb), min(smallBlind, _stacks[_id(_sb)]!));
    _pay(_id(_bb), min(bigBlind, _stacks[_id(_bb)]!));
    _bet = bigBlind;
    _lastRaise = bigBlind;
    _pending
      ..clear()
      ..addAll(_able);
    _advance(_bb);
  }

  int get _price {
    // When no one else can bet, only matched actual commitments are needed.
    if (_able.length <= 1) {
      return _live.map((p) => _street[p]!).fold<int>(0, max);
    }
    return _bet;
  }

  int _toCall(String id) => max(0, _price - _street[id]!);
  int _maxRaise(String id) => _street[id]! + _stacks[id]!;
  int get _minRaise => _bet + _lastRaise;
  bool _canRaise(String id) =>
      _able.length >= 2 &&
      _maxRaise(id) > _bet &&
      (!_actedAt.containsKey(id) || _bet - _actedAt[id]! >= _lastRaise);

  List<ActionView> _actions(String id) {
    if (finished) return [];
    if (_handOver) {
      return !isBot(id) && _funded.contains(id)
          ? [actionButton('nextHand', 'Next hand')]
          : [];
    }
    if (_turn != id) return [];
    final call = _toCall(id);
    return [
      if (call == 0)
        actionButton('check', 'Check')
      else
        actionButton('call', 'Call ${min(call, _stacks[id]!)}'),
      actionButton('fold', 'Fold'),
      if (_canRaise(id) && _maxRaise(id) >= _minRaise)
        actionButton('raise', _bet == 0 ? 'Bet' : 'Raise'),
      if (_maxRaise(id) <= _price || _canRaise(id))
        actionButton('allIn', 'All-in ${_stacks[id]}'),
    ];
  }

  @override
  void apply(String playerId, TableAction action) {
    require(
      !finished && _stacks.containsKey(playerId),
      'Game is finished or player is unknown',
    );
    require(action.cards.isEmpty, 'Poker actions do not select cards');
    if (_handOver) {
      require(
        action.id == 'nextHand' &&
            _funded.contains(playerId) &&
            !isBot(playerId),
        'Wait for the next hand',
      );
      _newHand();
      return;
    }
    require(playerId == _turn && _able.contains(playerId), 'Not your turn');
    final id = playerId;
    final stackBefore = _stacks[id]!;
    final call = _toCall(id);
    final target = action.id.startsWith('raise:')
        ? int.tryParse(action.id.substring(6))
        : null;
    if (action.id == 'fold') {
      _folded.add(id);
    } else if (action.id == 'check') {
      require(call == 0, 'Call or fold first');
    } else if (action.id == 'call') {
      require(call > 0, 'Nothing to call');
      _pay(id, min(call, _stacks[id]!));
    } else if (action.id == 'allIn' || target != null) {
      final allIn = action.id == 'allIn';
      final to = allIn ? _maxRaise(id) : target!;
      require(to <= _maxRaise(id) && to > _street[id]!, 'Invalid bet amount');
      if (to <= _price) {
        require(allIn, 'Use call to match the bet');
        _pay(id, to - _street[id]!);
      } else {
        require(
          _canRaise(id),
          'Betting has not reopened or no opponent can call',
        );
        require(to >= _minRaise || allIn, 'Minimum raise to $_minRaise');
        final increase = to - _bet;
        _pay(id, to - _street[id]!);
        if (increase >= _lastRaise) {
          _lastRaise = increase;
          _actedAt.clear();
        }
        _bet = to;
        _pending.addAll(_able.where((p) => _street[p]! < _bet));
      }
    } else {
      throw const RuleError('Unknown poker action');
    }
    final paid = stackBefore - _stacks[id]!;
    final label = switch (action.id) {
      'fold' => 'Folded',
      'check' => 'Checked',
      'call' => 'Called $paid',
      'allIn' => 'All-in $paid',
      _ => 'Raised to $target',
    };
    announce(
      id,
      paid > 0 ? 'chips' : 'notice',
      label,
      count: paid > 0 ? paid : 1,
    );
    _actedAt[id] = _bet;
    _pending.remove(id);
    _advance(_seat(id));
  }

  void _advance(int after) {
    while (true) {
      if (_live.length == 1) {
        _finishHand(showdown: false);
        return;
      }
      final able = _able;
      _pending.removeWhere((id) => !able.contains(id));
      if (able.length == 1) {
        final only = able.single;
        _pending.clear();
        if (_toCall(only) > 0) _pending.add(only);
      }
      if (_pending.isNotEmpty) {
        _turn = _id(_nextSeat(after, _pending));
        return;
      }
      if (_stage == 3) {
        _finishHand(showdown: true);
        return;
      }
      _stage++;
      _epoch++;
      _deck.removeLast(); // burn
      for (var i = 0; i < (_stage == 1 ? 3 : 1); i++) {
        _board.add(_deck.removeLast());
      }
      for (final id in _street.keys.toList()) {
        _street[id] = 0;
      }
      _bet = 0;
      _lastRaise = bigBlind;
      _actedAt.clear();
      _pending
        ..clear()
        ..addAll(able);
      after = _dealer;
    }
  }

  void _finishHand({required bool showdown}) {
    final live = _live;
    _showdown = showdown;
    final scores = <String, int>{};
    for (final id in live) {
      scores[id] = showdown
          ? PokerHandEvaluator.best([..._hands[id]!, ..._board])
          : 0;
      if (showdown) {
        _resultHands[id] = PokerHandEvaluator.label(scores[id]!);
        _bestCards[id] = PokerHandEvaluator.bestCards([
          ..._hands[id]!,
          ..._board,
        ]);
      }
    }
    final order = [
      for (var i = 1; i <= players.length; i++)
        _id((_dealer + i) % players.length),
    ];
    final settlement = settlePokerPots(
      contributions: _total,
      live: live,
      scores: scores,
      oddChipOrder: order,
    );
    _payouts = settlement.payouts;
    _refunds = settlement.refunds;
    _settledPots = settlement.pots;
    for (final entry in [..._payouts.entries, ..._refunds.entries]) {
      _stacks[entry.key] = _stacks[entry.key]! + entry.value;
    }
    for (final entry in _payouts.entries) {
      announce(
        entry.key,
        'payout',
        'Won ${entry.value} chips',
        count: entry.value,
      );
    }
    _result = _payouts.entries
        .map((e) => '${nameOf(e.key)} wins ${e.value}')
        .join(' · ');
    if (_result.isEmpty && live.length == 1) {
      _result = '${nameOf(live.single)} wins the hand';
    }
    _turn = null;
    _handOver = true;
    _epoch++;
    _finished = _funded.length == 1;
  }

  @override
  bool get hasAutomaticStep =>
      !finished &&
      (_handOver
          ? !_funded.any((id) => !isBot(id))
          : _turn != null && isBot(_turn!));
  @override
  void automaticStep() {
    if (!hasAutomaticStep) return;
    if (_handOver) {
      _newHand();
      return;
    }
    final id = _turn!;
    final call = _toCall(id);
    final stack = _stacks[id]!;
    final cards = _hands[id]!;
    final strong = _board.length >= 3
        ? PokerHandEvaluator.best([...cards, ..._board]) ~/ 759375 >= 2
        : rankOf(cards[0]) == rankOf(cards[1]);
    final roll = random.nextDouble();
    if (_canRaise(id) &&
        _maxRaise(id) >= _minRaise &&
        (strong ? roll < .35 : roll < .08)) {
      apply(id, TableAction('raise:$_minRaise'));
    } else if (call > 0 &&
        !strong &&
        call > max(bigBlind, stack ~/ 5) &&
        roll < .55) {
      apply(id, const TableAction('fold'));
    } else {
      apply(id, TableAction(call == 0 ? 'check' : 'call'));
    }
  }

  @override
  GameViewState view(String playerId) {
    final actions = _actions(playerId);
    final canBet = actions.any((a) => a.id == 'raise');
    final hand = _hands[playerId] ?? const <String>[];
    final status = finished
        ? '${nameOf(_funded.single)} wins the tournament!'
        : _handOver
        ? _result
        : '${nameOf(_turn!)} to act';
    final pots = _handOver
        ? _settledPots
        : pokerPots(_total, _live)
              .map((p) => {'amount': p.amount, 'eligibleIds': p.eligible})
              .toList();
    return projection(
      playerId: playerId,
      status: status,
      hand: hand,
      table: _board,
      tableLabel: 'Community cards',
      privateText: hand.length == 2 && _board.length >= 3
          ? PokerHandEvaluator.label(
              PokerHandEvaluator.best([...hand, ..._board]),
            )
          : '',
      info: 'Hand $_hand · Blinds $smallBlind/$bigBlind',
      actions: actions,
      publicPlayers: [
        for (final p in players)
          PlayerView.fromPlayer(
            p,
            turn: _turn == p.id,
            count: _hands[p.id]?.length ?? 0,
            note:
                '${_stacks[p.id]} chips'
                '${p.id == _id(_dealer) ? ' · D' : ''}'
                '${p.id == _id(_sb) ? ' · SB' : ''}'
                '${p.id == _id(_bb) ? ' · BB' : ''}'
                '${_folded.contains(p.id)
                    ? ' · Folded'
                    : !_hands.containsKey(p.id)
                    ? ' · Out'
                    : !_handOver && _stacks[p.id] == 0
                    ? ' · All-in'
                    : ''}',
          ),
      ],
      gameData: {
        'handNumber': _hand,
        'street': _handOver
            ? 'Hand complete'
            : ['Preflop', 'Flop', 'Turn', 'River'][_stage],
        'handOver': _handOver,
        'pot': _handOver
            ? _settledPots.fold<int>(0, (n, p) => n + (p['amount'] as int))
            : _pot,
        'pots': pots,
        'stacks': Map<String, int>.of(_stacks),
        'streetBets': _handOver
            ? <String, int>{}
            : Map<String, int>.of(_street),
        'toCall': _turn == playerId
            ? min(_toCall(playerId), _stacks[playerId]!)
            : 0,
        'minRaiseTo': canBet ? _minRaise : 0,
        'maxRaiseTo': canBet ? _maxRaise(playerId) : 0,
        'yourStreetBet': _handOver ? 0 : _street[playerId] ?? 0,
        'betLabel': _bet == 0 ? 'Bet' : 'Raise',
        'payouts': Map<String, int>.of(_payouts),
        'refunds': Map<String, int>.of(_refunds),
        'resultHands': Map<String, String>.of(_resultHands),
        'bestCards': {
          for (final e in _bestCards.entries) e.key: List<String>.of(e.value),
        },
        'revealedHands': _showdown
            ? {for (final id in _live) id: List<String>.of(_hands[id]!)}
            : <String, List<String>>{},
        'winnerIds': finished ? _funded : <String>[],
        'botThinking': hasAutomaticStep,
      },
    );
  }
}
