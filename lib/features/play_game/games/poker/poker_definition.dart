import 'dart:math';

import '../../../../core/game/game_definition.dart';
import '../../../../core/game/game_model.dart';
import 'poker.dart';

class PokerDefinition extends GameDefinition {
  const PokerDefinition({this.startingChips = 1000, this.bigBlind = 20});
  final int startingChips;
  final int bigBlind;
  @override
  GameType get type => GameType.poker;
  @override
  String get name => 'Poker';
  @override
  String get description => "No-limit Texas Hold'em";
  @override
  String get lobbyInfo => 'Virtual chips · 2 private cards · 5 community cards';
  @override
  String get symbol => '♠';
  @override
  int get minPlayers => 2;
  @override
  int get maxPlayers => 8;
  @override
  bool get supportsBots => true;
  @override
  TableGame createGame(
    List<TablePlayer> players,
    Random random, {
    int initialHandSize = 5,
  }) =>
      Poker(players, random, startingChips: startingChips, bigBlind: bigBlind);
}
