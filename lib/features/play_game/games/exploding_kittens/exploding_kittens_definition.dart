
import 'dart:math';

import '../../../../core/game/game_definition.dart';
import '../../../../core/game/game_model.dart';
import 'exploding_kittens_table_game.dart';

class ExplodingKittensDefinition extends GameDefinition {
  const ExplodingKittensDefinition();

  @override
  GameType get type => GameType.explodingKittens;

  @override
  String get name => ExplodingKittensTableGame.gameName;

  @override
  String get description =>
      'Avoid the Exploding Kitten and be the last player alive.';

  @override
  String get lobbyInfo =>
      'Bots will be added automatically if needed.';

  @override
  String get symbol => '💣';

  @override
  int get minPlayers => 2;

  @override
  int get maxPlayers => 5;

  @override
  bool get supportsBots => true;

  @override
  TableGame createGame(
    List<TablePlayer> players,
    Random random, {
    int initialHandSize = 5,
  }) {
    return ExplodingKittensTableGame(players, random);
  }
}
