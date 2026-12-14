import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/core/game/game_model.dart';
import 'package:localplay/features/play_game/game_registry.dart';

void main() {
  test('Every game type is registered exactly once', () {
    final games = GameRegistry.games;
    expect(games.map((g) => g.type), unorderedEquals(GameType.values));
    for (final game in games) {
      expect(GameRegistry.forType(game.type), same(game));
      expect(game.name, isNotEmpty);
      expect(game.description, isNotEmpty);
      expect(game.minPlayers, greaterThanOrEqualTo(1));
      expect(game.maxPlayers, greaterThanOrEqualTo(game.minPlayers));
    }
  });
}
