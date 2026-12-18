import 'dart:math';

import 'models/game_type.dart';
import 'models/table_player.dart';
import 'models/table_action.dart';
import 'models/game_view_state.dart';
import 'models/table_activity.dart';

abstract class TableGame {
  final List<TablePlayer> players;
  final Random random;
  TableGame(List<TablePlayer> players, this.random)
    : players = List.unmodifiable(players);
  final activity = TableActivity();

  /// Only call after a successful, publicly observable action.
  void announce(
    String actor,
    String kind,
    String label, {
    int count = 1,
    String? target,
    List<String> publicCards = const [],
  }) => activity.add(
    actor,
    kind,
    label,
    count: count,
    target: target,
    publicCards: publicCards,
  );

  GameType get type;
  String get title;
  bool get finished;

  /// Whether this player can still take part later in the round. This is
  /// deliberately independent of the current turn and connection status.
  bool canStillPlay(String playerId) => !finished;

  /// Opt in only if another player's action cannot invalidate the meaning of
  /// a pending action in the same epoch. The game still validates every action.
  bool get allowsConcurrentActions => false;

  /// Change whenever pending actions from the old phase must be invalidated.
  int get actionEpoch => 0;

  /// Optional host-driven automatic step (e.g. a delayed bot move).
  bool get hasAutomaticStep => false;
  Duration get automaticStepDelay => const Duration(milliseconds: 1500);
  void automaticStep() {}

  void apply(String playerId, TableAction action);
  GameViewState view(String playerId);
  String nameOf(String id) => players.firstWhere((p) => p.id == id).name;
  bool isBot(String id) => players.firstWhere((p) => p.id == id).bot;

  GameViewState projection({
    required String playerId,
    required String status,
    List<String> hand = const [],
    List<String> table = const [],
    String tableLabel = 'Table',
    String privateText = '',
    String? privateCard,
    String info = '',
    List<ActionView> actions = const [],
    Map<String, dynamic> gameData = const {},
    required List<PlayerView> publicPlayers,
  }) => GameViewState(
    gameType: type,
    phase: finished ? GamePhase.finished : GamePhase.playing,
    title: title,
    status: status,
    you: playerId,
    hand: hand,
    table: table,
    tableLabel: tableLabel,
    privateText: privateText,
    privateCard: privateCard,
    info: info,
    actions: actions,
    players: publicPlayers,
    gameData: gameData,
  );
}
