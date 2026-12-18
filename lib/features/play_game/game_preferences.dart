import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/game/game_definition.dart';
import '../../core/game/game_model.dart';
import 'games/free_play/free_play_definition.dart';
import 'games/free_play/free_play_options.dart';
import 'games/poker/poker_definition.dart';
import 'games/uno/uno.dart';
import 'games/uno/uno_definition.dart';
import 'games/uno/uno_rules.dart';

/// Save host preferences, not active games or private player data.
class GamePreferences {
  static String _key(GameDefinition definition) =>
      'localplay.game.${definition.type.name}.v1';

  static Map<String, dynamic> encode(GameDefinition definition) =>
      switch (definition) {
        UnoDefinition d => {
          'startingCards': d.rules.startingCards,
          'identicalNumbers': d.rules.identicalNumbers,
          'stackDrawCards': d.rules.stackDrawCards,
          'skipAfterPenalty': d.rules.skipAfterPenalty,
          'jumpIn': d.rules.jumpIn,
          'playAfterDraw': d.rules.playAfterDraw,
          'botDifficulty': d.botDifficulty.name,
        },
        FreePlayDefinition d => {
          'lowestRank': d.options.lowestRank,
          'jokers': d.options.jokers,
          'cardBack': d.options.cardBack,
          'cardSet': d.options.cardSet,
          'stackedTable': d.options.stackedTable,
        },
        PokerDefinition d => {
          'startingChips': d.startingChips,
          'bigBlind': d.bigBlind,
        },
        _ => {},
      };

  static GameDefinition decode(
    GameDefinition fallback,
    Map<String, dynamic> data,
  ) {
    int number(String key, int fallback, int low, int high) {
      final value = data[key];
      return value is int && value >= low && value <= high ? value : fallback;
    }

    bool flag(String key, bool fallback) =>
        data[key] is bool ? data[key] as bool : fallback;
    String choice(String key, String fallback, List<String> choices) =>
        choices.contains(data[key]) ? data[key] as String : fallback;
    if (fallback is UnoDefinition) {
      return UnoDefinition(
        rules: UnoRules(
          startingCards: number(
            'startingCards',
            fallback.rules.startingCards,
            1,
            15,
          ),
          identicalNumbers: flag(
            'identicalNumbers',
            fallback.rules.identicalNumbers,
          ),
          stackDrawCards: flag('stackDrawCards', fallback.rules.stackDrawCards),
          skipAfterPenalty: flag(
            'skipAfterPenalty',
            fallback.rules.skipAfterPenalty,
          ),
          jumpIn: flag('jumpIn', fallback.rules.jumpIn),
          playAfterDraw: flag('playAfterDraw', fallback.rules.playAfterDraw),
        ),
        botDifficulty: RobotDifficulty.values.firstWhere(
          (v) => v.name == data['botDifficulty'],
          orElse: () => fallback.botDifficulty,
        ),
      );
    }
    if (fallback is FreePlayDefinition) {
      final o = fallback.options;
      return FreePlayDefinition(
        options: FreePlayOptions(
          lowestRank: number('lowestRank', o.lowestRank, 2, 10),
          jokers: number('jokers', o.jokers, 0, 2),
          cardBack: choice('cardBack', o.cardBack, FreePlayOptions.backs),
          cardSet: choice('cardSet', o.cardSet, FreePlayOptions.sets),
          stackedTable: flag('stackedTable', o.stackedTable),
        ),
      );
    }
    if (fallback is PokerDefinition) {
      final chips = data['startingChips'];
      final blind = data['bigBlind'];
      return PokerDefinition(
        startingChips: chips is int && [500, 1000, 2000].contains(chips)
            ? chips
            : fallback.startingChips,
        bigBlind: blind is int && [10, 20, 50].contains(blind)
            ? blind
            : fallback.bigBlind,
      );
    }
    return fallback;
  }

  static Future<GameDefinition> load(GameDefinition fallback) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(fallback));
      if (raw != null) {
        final data = jsonDecode(raw);
        if (data is Map<String, dynamic>) return decode(fallback, data);
      }
    } catch (_) {
      // A damaged or unavailable preference must not prevent a game opening.
    }
    return fallback;
  }

  static Future<void> save(GameDefinition definition) async {
    final data = encode(definition);
    if (data.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(definition), jsonEncode(data));
    } catch (_) {
      // The selected options still apply to this room if storage is unavailable.
    }
  }

  static Future<int> loadHand(GameType type) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getInt('localplay.game.${type.name}.hand') ?? 5)
          .clamp(0, 54)
          .toInt();
    } catch (_) {
      return 5;
    }
  }

  static Future<void> saveHand(GameType type, int count) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('localplay.game.${type.name}.hand', count);
    } catch (_) {
      /* Keep the current lobby value. */
    }
  }
}
