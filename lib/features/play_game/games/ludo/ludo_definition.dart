import 'dart:math';

import '../../../../core/game/game_definition.dart';
import '../../../../core/game/game_model.dart';
import 'ludo.dart';

class LudoDefinition extends GameDefinition {
  const LudoDefinition();
  @override
  GameType get type => GameType.ludo;
  @override
  String get name => LudoGame.gameName;
  @override
  String get description => 'Roll the dice and race to the finish.';
  @override
  String get lobbyInfo => 'Bots fill the board up to two players.';
  @override
  String get symbol => '⚄';
  @override
  int get minPlayers => 2;
  @override
  int get maxPlayers => 4;
  @override
  bool get supportsBots => true;
  @override
  TableGame createGame(
    List<TablePlayer> players,
    Random random, {
    int initialHandSize = 5,
  }) => LudoGame(players, random);
}
