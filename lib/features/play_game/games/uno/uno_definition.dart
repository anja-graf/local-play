import 'dart:math';

import '../../../../core/game/game_definition.dart';
import '../../../../core/game/game_model.dart';
import 'uno_table_game.dart';
import 'uno_rules.dart';
import 'uno.dart';

class UnoDefinition extends GameDefinition {
  const UnoDefinition({
    this.rules = const UnoRules(identicalNumbers: true),
    this.botDifficulty = RobotDifficulty.medium,
  });
  final RobotDifficulty botDifficulty;
  final UnoRules rules;

  @override
  GameType get type => GameType.uno;

  @override
  String get name => UnoTableGame.gameName;

  @override
  String get description => 'Match colours and numbers.';

  @override
  String get lobbyInfo => 'Bots fill the table up to two players.';

  @override
  String get symbol => '▣';

  @override
  int get minPlayers => UnoTableGame.minPlayers;

  @override
  int get maxPlayers => UnoTableGame.maxPlayers;

  @override
  bool get supportsBots => true;

  @override
  TableGame createGame(
    List<TablePlayer> players,
    Random random, {
    int initialHandSize = 5,
  }) {
    return UnoTableGame(
      players,
      random,
      rules: rules,
      botDifficulty: botDifficulty,
    );
  }
}
