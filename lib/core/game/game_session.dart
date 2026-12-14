import 'dart:async';
import 'dart:math';
import 'game_model.dart';
import 'game_definition.dart';

enum PlayerConnectionStatus { connected, reconnecting, disconnected }

class GameSession {
  static const hostId = 'host';
  GameDefinition _definition;
  GameDefinition get definition => _definition;
  GameType get type => definition.type;

  // No explicit choice means the previous automatic minimum-player fill.
  // Once configured, the host may also choose zero bots. Humans have priority.
  final Map<GameType, int> _botPreferences = {};

  int maxBotsFor(GameDefinition game) => game.supportsBots
      ? max(0, game.maxPlayers - _humans.length)
      : 0;

  int botsFor(GameDefinition game) => min(
    maxBotsFor(game),
    _botPreferences[game.type] ?? max(0, game.minPlayers - _humans.length),
  );

  /// A new hosting lobby starts with no bots. Keep explicit choices when the
  /// host returns to the same game within this room. Programmatic sessions
  /// retain the automatic minimum fill unless manual mode is requested.
  void prepareManualBots() {
    if (_closed || started || !definition.supportsBots ||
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

  /// Presence is independent of the authoritative game state version.
  /// Missing heartbeats never remove players or change their cards/roles.
  PlayerConnectionStatus connectionStatus(String id, {DateTime? now}) {
    if (id == hostId) return PlayerConnectionStatus.connected;
    final seen = _lastSeen[id];
    if (seen == null) return PlayerConnectionStatus.disconnected;
    final elapsed = (now ?? DateTime.now()).difference(seen);
    if (elapsed < const Duration(seconds: 5)) return PlayerConnectionStatus.connected;
    if (elapsed < const Duration(seconds: 15)) return PlayerConnectionStatus.reconnecting;
    return PlayerConnectionStatus.disconnected;
  }

  TableGame? _game;
  int _nextId = 1;
  int _version = 0;
  int _phaseVersion = 0;
  final Map<String, int> _lastActionVersion = {};
  bool _closed = false;
  Timer? _automaticTimer;
  GameSession(
  this._definition, {
  Random? random,
  String hostName = 'Host',
  String hostAvatar = 'person',
})  : _random = random ?? Random(),
      _humans = {
        hostId: TablePlayer(
          hostId,
          hostName.trim().isEmpty ? 'Host' : hostName.trim(),
          avatar: TablePlayer.normalizeAvatar(hostAvatar),
        ),
      };
  Stream<void> get changes => _changes.stream;
  bool get started => _game != null;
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
    if (_closed || game == null || game.finished || !game.hasAutomaticStep) return;
    _automaticTimer = Timer(const Duration(milliseconds: 1500), () {
      if (_closed || !identical(game, _game) || game.finished || !game.hasAutomaticStep) return;
      final epoch = game.actionEpoch;
      game.automaticStep();
      _notify();
      if (game.actionEpoch != epoch) _phaseVersion = _version;
    });
  }
  String join(String name, {String avatar = 'person'}) {
    require(!_closed && !started, 'The lobby is closed for this round');
    require(_humans.length < definition.maxPlayers,
        'Lobby is full (max ${definition.maxPlayers} players)');
    name = name.trim();
    require(name.isNotEmpty && name.length <= 24, 'Choose a name with 1–24 characters');
    require(!_humans.values.any((p) => p.name.toLowerCase() == name.toLowerCase()), 'Name already in use');
    final id = 'player${_nextId++}';
    final token = List.generate(32, (_) => _secure.nextInt(256).toRadixString(16).padLeft(2,'0')).join();
    _humans[id] = TablePlayer(id, name, avatar: TablePlayer.normalizeAvatar(avatar));
    _tokens[token] = id;
    _lastSeen[id] = DateTime.now();
    _notify();
    return token;
  }
  String authenticate(String token) {
    final id = _tokens[token];
    require(id != null && _humans.containsKey(id), 'Session expired. Join again.');
    final playerId = id!;
    _lastSeen[playerId] = DateTime.now();
    return playerId;
  }
  void leave(String id) {
    require(!started && id != hostId && _humans.containsKey(id), 'Cannot leave during a round');
    _humans.remove(id); _tokens.removeWhere((_, v) => v == id);
    _lastSeen.remove(id);
    _notify();
  }
  void start({int initialHandSize = 5}) {
    final blocker = startBlockReason;
    require(blocker == null, blocker ?? 'Cannot start game');
    final players = [...humans, ...lobbyBots];
    final handMax = definition.initialHandLimit(players.length);
    if (handMax != null) {
      require(initialHandSize >= 0 && initialHandSize <= handMax,
          'Choose between 0 and $handMax starting cards');
    }
    _game = definition.createGame(players, _random, initialHandSize: initialHandSize);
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
    require(version >= minimum && version <= _version, 'State changed. Try again.');
    final epoch = currentGame.actionEpoch;
    currentGame.apply(id, action);
    _notify();
    _lastActionVersion[id] = _version;
    if (currentGame.actionEpoch != epoch) _phaseVersion = _version;
  }

  GameViewState viewState(String id) {
    require(_humans.containsKey(id), 'Unknown player');
    final game = _game;
    if (game != null) return game.view(id).withVersion(_version);
    return GameViewState(gameType: type, phase: GamePhase.lobby,
      title: definition.name, status: startBlockReason ?? 'Waiting for the host to start the game',
      you: id, version: _version,
      // The selected bots are previews; they join the actual game at start.
      info: '${humans.length + botsNeeded} players · $botsNeeded bots',
      players: [for (final p in [...humans, ...lobbyBots]) PlayerView.fromPlayer(p)],
      gameData: {'botCount': botsNeeded, 'humanCount': humans.length});
  }

  // Compatibility adapter: GameMessageHandler can keep its existing calls.
  Map<String, dynamic> view(String id) => viewState(id).toJson();
  Future<void> close() async {
    _closed = true;
    _automaticTimer?.cancel();
    _automaticTimer = null;
    await _changes.close();
  }
}
