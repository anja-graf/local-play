import 'dart:async';
import 'dart:math';

import 'game_model.dart';
import 'game_definition.dart';

enum PlayerConnectionStatus { connected, reconnecting, disconnected }

enum ReconnectionDecision { pending, approved, denied }

class ReconnectionRequest {
  final String id;
  final String playerId;
  final DateTime expiresAt;
  ReconnectionDecision _decision = ReconnectionDecision.pending;
  String? _token;

  ReconnectionRequest._(this.id, this.playerId, this.expiresAt);
}

class GameSession {
  static const hostId = 'host';
  GameDefinition _definition;
  GameDefinition get definition => _definition;
  GameType get type => definition.type;

  // No explicit choice means the previous automatic minimum-player fill.
  // Once configured, the host may also choose zero bots. Humans have priority.
  final Map<GameType, int> _botPreferences = {};

  int maxBotsFor(GameDefinition game) =>
      game.supportsBots ? max(0, game.maxPlayers - _humans.length) : 0;

  int botsFor(GameDefinition game) => min(
    maxBotsFor(game),
    _botPreferences[game.type] ?? max(0, game.minPlayers - _humans.length),
  );

  /// A new hosting lobby starts with no bots. Keep explicit choices when the
  /// host returns to the same game within this room. Programmatic sessions
  /// retain the automatic minimum fill unless manual mode is requested.
  void prepareManualBots() {
    if (_closed ||
        started ||
        !definition.supportsBots ||
        _botPreferences.containsKey(type)) {
      return;
    }
    setBotCount(definition, 0);
  }

  // Compatibility with existing code/tests; now includes manually added bots.
  int get botsNeeded => botsFor(definition);
  int get maxInitialHandSize =>
      definition.initialHandLimit(humans.length + botsNeeded) ?? 0;

  void setBotCount(GameDefinition game, int count) {
    require(!_closed && !started, 'End the current game first');
    require(count >= 0 && count <= maxBotsFor(game), 'Invalid bot count');
    _botPreferences[game.type] = count;
    if (game.type == type) {
      _notify();
    } else {
      _changes.add(null);
    }
  }

  List<TablePlayer> get lobbyBots {
    final usedNames = _humans.values.map((p) => p.name.toLowerCase()).toSet();
    var nextName = 1;
    return List.generate(botsNeeded, (i) {
      String name;
      do {
        name = 'Bot ${nextName++}';
      } while (!usedNames.add(name.toLowerCase()));
      return TablePlayer('bot${i + 1}', name, bot: true);
    }, growable: false);
  }

  /// Switching games preserves existing players, even if the new game is full.
  /// The host can remove excess players before starting.
  String? get startBlockReason {
    if (_closed) return 'Session is closed';
    if (started) return 'Game already started';
    if (_humans.length > definition.maxPlayers) {
      return 'Too many players. Remove ${_humans.length - definition.maxPlayers} '
          'before starting (max ${definition.maxPlayers}).';
    }
    if (_humans.length + botsNeeded < definition.minPlayers) {
      return 'At least ${definition.minPlayers} players are required.';
    }
    return null;
  }

  bool get canStart => startBlockReason == null;
  final Random _random;
  final Random _secure = Random.secure();
  final _changes = StreamController<void>.broadcast();
  final Map<String, TablePlayer> _humans;
  final Map<String, String> _tokens = {};
  final Map<String, DateTime> _lastSeen = {};
  final Map<String, ReconnectionRequest> _reconnections = {};
  final _reconnectionChanges = StreamController<void>.broadcast();
  Stream<void> get reconnectionChanges => _reconnectionChanges.stream;
  final DateTime Function() _clock;

  String _newSecret() => List.generate(
    32,
    (_) => _secure.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  void _pruneReconnections() {
    final now = _clock();
    _reconnections.removeWhere(
      (_, request) =>
          !request.expiresAt.isAfter(now) ||
          !_humans.containsKey(request.playerId),
    );
  }

  List<TablePlayer> get reconnectablePlayers => List.unmodifiable(
    _humans.values.where(
      (p) =>
          !_closed &&
          p.id != hostId &&
          connectionStatus(p.id) == PlayerConnectionStatus.disconnected,
    ),
  );

  List<ReconnectionRequest> get pendingReconnections {
    _pruneReconnections();
    return List.unmodifiable(
      _reconnections.values.where(
        (r) => r._decision == ReconnectionDecision.pending,
      ),
    );
  }

  /// A request ID is a private, unguessable capability. Only the requester
  /// receives it. No authentication token is issued until host approval.
  String requestReconnection(String playerId) {
    require(
      !_closed && reconnectablePlayers.any((p) => p.id == playerId),
      'Player is not disconnected',
    );
    _pruneReconnections();
    require(_reconnections.length < 64, 'Too many requests. Try again later.');
    require(
      !_reconnections.values.any(
        (r) =>
            r.playerId == playerId &&
            r._decision != ReconnectionDecision.denied,
      ),
      'A reconnection request already exists for this player',
    );
    final request = ReconnectionRequest._(
      _newSecret(),
      playerId,
      _clock().add(const Duration(minutes: 2)),
    );
    _reconnections[request.id] = request;
    _reconnectionChanges.add(null);
    return request.id;
  }

  /// Called only by the native host UI, never by the HTTP message handler.
  bool resolveReconnection(String requestId, {required bool approve}) {
    _pruneReconnections();
    final request = _reconnections[requestId];
    if (_closed ||
        request == null ||
        request._decision != ReconnectionDecision.pending) {
      return false;
    }
    final allowed =
        approve && reconnectablePlayers.any((p) => p.id == request.playerId);
    request._decision = allowed
        ? ReconnectionDecision.approved
        : ReconnectionDecision.denied;
    _reconnectionChanges.add(null);
    return allowed;
  }

  Map<String, dynamic> reconnectionStatus(String requestId) {
    _pruneReconnections();
    final request = _reconnections[requestId];
    if (_closed || request == null) return {'status': 'expired'};
    if (request._decision == ReconnectionDecision.approved) {
      var token = request._token;
      if (token == null) {
        if (connectionStatus(request.playerId) !=
            PlayerConnectionStatus.disconnected) {
          request._decision = ReconnectionDecision.denied;
          return {'status': 'denied'};
        }
        // Preserve the TablePlayer, cards, roles and game version.
        _tokens.removeWhere((_, id) => id == request.playerId);
        token = _newSecret();
        _tokens[token] = request.playerId;
        request._token = token;
      }
      if (_tokens[token] == request.playerId) {
        return {'status': 'approved', 'token': token};
      }
      return {'status': 'expired'};
    }
    return {'status': request._decision.name};
  }

  bool cancelReconnection(String requestId) {
    _pruneReconnections();
    final request = _reconnections[requestId];
    if (request == null) return true;
    // A concurrent status request may already have rotated the token. In that
    // case the browser must collect it rather than discard its request ID.
    if (request._token != null) return false;
    _reconnections.remove(requestId);
    _reconnectionChanges.add(null);
    return true;
  }

  /// Presence is independent of the authoritative game state version.
  /// Missing heartbeats never remove players or change their cards/roles.
  PlayerConnectionStatus connectionStatus(String id, {DateTime? now}) {
    if (id == hostId) return PlayerConnectionStatus.connected;
    final seen = _lastSeen[id];
    if (seen == null) return PlayerConnectionStatus.disconnected;
    final elapsed = (now ?? _clock()).difference(seen);
    if (elapsed < const Duration(seconds: 5)) {
      return PlayerConnectionStatus.connected;
    }
    if (elapsed < const Duration(seconds: 15)) {
      return PlayerConnectionStatus.reconnecting;
    }
    return PlayerConnectionStatus.disconnected;
  }

  TableGame? _game;
  int _nextId = 1;
  int _activityRound = 0;
  int _version = 0;
  int _phaseVersion = 0;
  final Map<String, int> _lastActionVersion = {};
  bool _closed = false;
  Timer? _automaticTimer;
  GameSession(
    this._definition, {
    Random? random,
    DateTime Function()? clock,
    String hostName = 'Host',
    String hostAvatar = 'person',
  }) : _random = random ?? Random(),
       _clock = clock ?? DateTime.now,
       _humans = {
         hostId: TablePlayer(
           hostId,
           hostName.trim().isEmpty ? 'Host' : hostName.trim(),
           avatar: TablePlayer.normalizeAvatar(hostAvatar),
         ),
       };
  Stream<void> get changes => _changes.stream;
  bool get started => _game != null;

  /// True even if the remaining human is waiting for a turn or reconnecting.
  bool get hasRemainingHumanPlayers {
    final game = _game;
    return !_closed &&
        game != null &&
        !game.finished &&
        _humans.keys.any(game.canStillPlay);
  }

  List<TablePlayer> get humans => List.unmodifiable(_humans.values);
  void _notify() {
    _version++;
    if (!_closed) {
      _changes.add(null);
      _scheduleAutomaticStep();
    }
  }

  void _scheduleAutomaticStep() {
    _automaticTimer?.cancel();
    _automaticTimer = null;
    final game = _game;
    if (_closed || game == null || game.finished || !game.hasAutomaticStep) {
      return;
    }
    _automaticTimer = Timer(const Duration(milliseconds: 1500), () {
      if (_closed ||
          !identical(game, _game) ||
          game.finished ||
          !game.hasAutomaticStep) {
        return;
      }
      final epoch = game.actionEpoch;
      game.automaticStep();
      _notify();
      if (game.actionEpoch != epoch) _phaseVersion = _version;
    });
  }

  String join(String name, {String avatar = 'person'}) {
    require(!_closed && !started, 'The lobby is closed for this round');
    require(
      _humans.length < definition.maxPlayers,
      'Lobby is full (max ${definition.maxPlayers} players)',
    );
    name = name.trim();
    require(
      name.isNotEmpty && name.length <= 24,
      'Choose a name with 1–24 characters',
    );
    require(
      !_humans.values.any((p) => p.name.toLowerCase() == name.toLowerCase()),
      'Name already in use',
    );
    final id = 'player${_nextId++}';
    final token = _newSecret();
    _humans[id] = TablePlayer(
      id,
      name,
      avatar: TablePlayer.normalizeAvatar(avatar),
    );
    _tokens[token] = id;
    _lastSeen[id] = _clock();
    _notify();
    return token;
  }

  String authenticate(String token) {
    final id = _tokens[token];
    require(
      !_closed && id != null && _humans.containsKey(id),
      'Session expired. Join again.',
    );
    final playerId = id!;
    _lastSeen[playerId] = _clock();
    // If the original client has returned, an outstanding request must not
    // be able to take over that now-connected seat.
    var changed = false;
    for (final request in _reconnections.values) {
      if (request.playerId == playerId &&
          request._token == null &&
          request._decision != ReconnectionDecision.denied) {
        request._decision = ReconnectionDecision.denied;
        changed = true;
      }
    }
    // A replacement token was received and used: the request no longer
    // needs to retain it, and another recovery can be requested later.
    _reconnections.removeWhere((_, request) => request._token == token);
    if (changed) _reconnectionChanges.add(null);
    return playerId;
  }

  void leave(String id) {
    require(
      !started && id != hostId && _humans.containsKey(id),
      'Cannot leave during a round',
    );
    _humans.remove(id);
    _tokens.removeWhere((_, v) => v == id);
    _lastSeen.remove(id);
    _reconnections.removeWhere((_, request) => request.playerId == id);
    _reconnectionChanges.add(null);
    _notify();
  }

  void start({int initialHandSize = 5}) {
    final blocker = startBlockReason;
    require(blocker == null, blocker ?? 'Cannot start game');
    final players = [...humans, ...lobbyBots];
    final handMax = definition.initialHandLimit(players.length);
    if (handMax != null) {
      require(
        initialHandSize >= 0 && initialHandSize <= handMax,
        'Choose between 0 and $handMax starting cards',
      );
    }
    _game = definition.createGame(
      players,
      _random,
      initialHandSize: initialHandSize,
    );
    _activityRound = _version + 1;
    _notify();
    _phaseVersion = _version;
    _lastActionVersion.clear();
  }

  // Switch games without replacing the room or invalidating player tokens.
  void selectGame(GameDefinition definition) {
    require(!_closed && !started, 'End the current game first');
    if (identical(_definition, definition)) return;
    _definition = definition;
    _notify();
  }

  void reset() {
    _game = null;
    _lastActionVersion.clear();
    _notify();
    _phaseVersion = _version;
  }

  void apply(String id, TableAction action, {required int version}) {
    require(!_closed && _humans.containsKey(id), 'Unknown player');
    final game = _game;
    require(game != null, 'Wait for the host to start');
    final currentGame = game!;
    require(!currentGame.finished, 'Round is finished');
    // Strict by default. Concurrent games accept a view from this phase,
    // provided the same player has not already submitted a newer action.
    final minimum = currentGame.allowsConcurrentActions
        ? max(_phaseVersion, _lastActionVersion[id] ?? _phaseVersion)
        : _version;
    require(
      version >= minimum && version <= _version,
      'State changed. Try again.',
    );
    final epoch = currentGame.actionEpoch;
    currentGame.apply(id, action);
    _notify();
    _lastActionVersion[id] = _version;
    if (currentGame.actionEpoch != epoch) _phaseVersion = _version;
  }

  GameViewState viewState(String id) {
    require(_humans.containsKey(id), 'Unknown player');
    final game = _game;
    if (game != null) {
      return game
          .view(id)
          .withVersion(
            _version,
            activity: game.activity.events,
            activityRound: _activityRound,
          );
    }
    return GameViewState(
      gameType: type,
      phase: GamePhase.lobby,
      title: definition.name,
      status: startBlockReason ?? 'Waiting for the host to start the game',
      you: id,
      version: _version,
      // The selected bots are previews; they join the actual game at start.
      info: '${humans.length + botsNeeded} players · $botsNeeded bots',
      players: [
        for (final p in [...humans, ...lobbyBots]) PlayerView.fromPlayer(p),
      ],
      gameData: {'botCount': botsNeeded, 'humanCount': humans.length},
    );
  }

  // Compatibility adapter: GameMessageHandler can keep its existing calls.
  Map<String, dynamic> view(String id) => viewState(id).toJson();
  Future<void> close() async {
    _closed = true;
    _automaticTimer?.cancel();
    _automaticTimer = null;
    _reconnections.clear();
    await _reconnectionChanges.close();
    await _changes.close();
  }
}
