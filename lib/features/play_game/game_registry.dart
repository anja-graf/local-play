import 'package:flutter/material.dart';
import '../../core/game/game_definition.dart';
import '../../core/game/game_model.dart';
import 'games/free_play/free_play_definition.dart';
import 'games/president/president_definition.dart';
import 'games/blackjack/blackjack_definition.dart';
import 'games/werewolf/werewolf_definition.dart';
import 'games/werewolf/werewolf_view.dart';
import 'widgets/default_game_view.dart';
import 'games/uno/uno_definition.dart';
import 'games/uno/uno.dart';
import 'games/ludo/ludo_definition.dart';
import 'games/ludo/ludo_view.dart';
import 'games/exploding_kittens/exploding_kittens_definition.dart';

typedef GameViewBuilder = Widget Function(
  GameViewState view,
  bool Function(TableAction) onAction,
);

class _GameRegistration {
  final GameDefinition definition;
  final GameViewBuilder builder;
  const _GameRegistration(this.definition, this.builder);
}

/// Registers game logic and its UI together, outside the core layer.
class GameRegistry {
  static final _entries = <_GameRegistration>[
    _GameRegistration(const FreePlayDefinition(), _defaultView),
    _GameRegistration(const PresidentDefinition(), _defaultView),
    _GameRegistration(const BlackjackDefinition(), _defaultView),
    _GameRegistration(const WerewolfDefinition(), _werewolfView),
    _GameRegistration(const UnoDefinition(), _unoView),
    _GameRegistration(const LudoDefinition(), _ludoView),
    _GameRegistration(
      const ExplodingKittensDefinition(),
      _explodingKittensView,
    ),
  ];

  static List<GameDefinition> get games =>
      List.unmodifiable(_entries.map((entry) => entry.definition));

  static _GameRegistration _entryFor(GameType type) =>
      _entries.firstWhere((entry) => entry.definition.type == type);

  static GameDefinition forType(GameType type) => _entryFor(type).definition;

  static Widget buildView({
    required GameType type,
    required GameViewState view,
    required bool Function(TableAction) onAction,
  }) => _entryFor(type).builder(view, onAction);

  static Widget _defaultView(GameViewState view, bool Function(TableAction) onAction) =>
      DefaultGameView(key: ValueKey(view.gameType), view: view, onAction: onAction);

  static Widget _werewolfView(GameViewState view, bool Function(TableAction) onAction) =>
      WerewolfView(view: view, onAction: onAction);

  static Widget _ludoView(GameViewState view, bool Function(TableAction) onAction) =>
      LudoView(view: view, onAction: onAction);

  // UNO uses the shared view. Only its card art and wild cards are configured.
  static Widget _unoView(GameViewState view, bool Function(TableAction) onAction) =>
      DefaultGameView(
        key: ValueKey(view.gameType),
        view: view,
        onAction: onAction,
        assetFor: UnoCard.assetPathForId,
        isWild: (id) {
          final face = id.split('_').first;
          return face == 'WC' || face == 'W4';
        },
        background: const Color(0xFF125B37),
      );

  // Exploding Kittens uses the shared view too, with its own card art.
  static Widget _explodingKittensView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) =>
      DefaultGameView(
        key: ValueKey(view.gameType),
        view: view,
        onAction: onAction,
        assetFor: _kittenAsset,
        background: const Color(0xFF202020),
        rulesText: _kittenRules,
        showCardNames: true,
    
      );

  static String _kittenAsset(String card) {
    final i = card.lastIndexOf('_');
    final type = i == -1 ? card : card.substring(0, i);

    switch (type) {
      case 'attack':
        return 'assets/cards/exploding_kittens/AttackCard.png';
      case 'exploding_kitten':
        return 'assets/cards/exploding_kittens/BombCard.png';
      case 'defuse':
        return 'assets/cards/exploding_kittens/DefuseCard.png';
      case 'favor':
        return 'assets/cards/exploding_kittens/FavourCard.png';
      case 'shuffle':
        return 'assets/cards/exploding_kittens/ShuffleCard.png';
      case 'see_the_future':
        return 'assets/cards/exploding_kittens/FutureCard.png';
      case 'nope':
        return 'assets/cards/exploding_kittens/NopeCard.png';
      case 'skip':
        return 'assets/cards/exploding_kittens/SkipCard.png';
      case 'tacocat':
      case 'cattermelon':
      case 'hairy_potato_cat':
      case 'rainbow_ralphing_cat':
      case 'beard_cat':
        return 'assets/cards/exploding_kittens/CatCard.png';
      default:
        return '';
    }
  }
   
  static const _kittenRules =
      'Goal: avoid drawing an Exploding Kitten. Be the last player alive.\n\n'
      'Your turn: play any cards you like (swipe a card up, or tap several and press Play). '
      'Then tap the draw pile to draw and end your turn.\n\n'
      '💣 Exploding Kitten: you are out unless you have a Defuse.\n'
      '🛡 Defuse: saves you; you choose where the kitten goes back.\n'
      '⚔ Attack: end your turn; the next player takes two turns.\n'
      '⏭ Skip: end one turn without drawing.\n'
      '❤️ Favor: a player of your choice gives you a card.\n'
      '🔀 Shuffle: shuffle the draw pile.\n'
      '👀 See the Future: look at the top three cards.\n'
      '🐱 Two matching cats: steal a random card. Three: name a card to take.\n'
      '🃏 Five different cards: take any card from the discard pile.\n'
      '🚫 Nope: cancel another action. A Nope can be Noped.';
}