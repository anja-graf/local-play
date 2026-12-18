import 'package:flutter/material.dart';

import '../../core/game/game_definition.dart';
import '../../core/game/game_model.dart';
import 'games/free_play/free_play_definition.dart';
import 'games/free_play/free_play_lobby_settings.dart';
import 'games/free_play/free_play_options.dart';
import 'games/president/president_definition.dart';
import 'games/blackjack/blackjack_definition.dart';
import 'games/werewolf/werewolf_definition.dart';
import 'games/werewolf/werewolf_view.dart';
import 'widgets/default_game_view.dart';
import 'games/uno/uno_definition.dart';
import 'games/uno/uno_lobby_settings.dart';
import 'games/uno/uno_view.dart';
import 'games/ludo/ludo_definition.dart';
import 'games/ludo/ludo_view.dart';
import 'games/exploding_kittens/exploding_kittens_definition.dart';
import 'games/exploding_kittens/exploding_kittens_view.dart';
import 'games/poker/poker_definition.dart';
import 'games/poker/poker_lobby_settings.dart';
import 'games/poker/poker_view.dart';

typedef GameViewBuilder = Widget Function(
  GameViewState view,
  bool Function(TableAction) onAction,
);

typedef LobbySettingsBuilder = Widget Function(
  GameDefinition,
  ValueChanged<GameDefinition>?,
);

class _GameRegistration {
  final GameDefinition definition;
  final GameViewBuilder builder;
  final LobbySettingsBuilder? lobbySettings;
  final LobbySettingsBuilder? botSettings;
  const _GameRegistration(
    this.definition,
    this.builder, {
    this.lobbySettings,
    this.botSettings,
  });
}

/// Registers game logic and its UI together, outside the core layer.
class GameRegistry {
  static final _entries = <_GameRegistration>[
    _GameRegistration(
      const UnoDefinition(),
      _unoView,
      lobbySettings: _unoSettings,
      botSettings: _unoBotSettings,
    ),
    _GameRegistration(
      const PokerDefinition(),
      _pokerView,
      lobbySettings: _pokerSettings,
    ),
    _GameRegistration(const BlackjackDefinition(), _blackjackView),
    _GameRegistration(const PresidentDefinition(), _defaultView),
    _GameRegistration(
      const ExplodingKittensDefinition(),
      _explodingKittensView,
    ),
    _GameRegistration(const WerewolfDefinition(), _werewolfView),
    _GameRegistration(const LudoDefinition(), _ludoView),
    _GameRegistration(
      const FreePlayDefinition(),
      _freePlayView,
      lobbySettings: _freePlaySettings,
    ),
  ];

  static List<GameDefinition> get games =>
      List.unmodifiable(_entries.map((entry) => entry.definition));

  static _GameRegistration _entryFor(GameType type) =>
      _entries.firstWhere((entry) => entry.definition.type == type);

  static GameDefinition forType(GameType type) => _entryFor(type).definition;

  static bool hasLobbySettings(GameDefinition definition) =>
      _entryFor(definition.type).lobbySettings != null;

  static Widget buildBotSettings(
    GameDefinition definition,
    ValueChanged<GameDefinition>? onChanged,
  ) =>
      _entryFor(definition.type).botSettings?.call(definition, onChanged) ??
      const SizedBox.shrink();

  static Widget _unoBotSettings(
    GameDefinition definition,
    ValueChanged<GameDefinition>? onChanged,
  ) => UnoBotSettings(
    definition: definition as UnoDefinition,
    onChanged: onChanged,
  );

  static Widget buildLobbySettings(
    GameDefinition definition,
    ValueChanged<GameDefinition>? onChanged,
  ) =>
      _entryFor(definition.type).lobbySettings?.call(definition, onChanged) ??
      const SizedBox.shrink();

  static Widget _freePlaySettings(
    GameDefinition definition,
    ValueChanged<GameDefinition>? onChanged,
  ) => FreePlayLobbySettings(
    definition: definition as FreePlayDefinition,
    onChanged: onChanged,
  );
  static Widget _unoSettings(
    GameDefinition definition,
    ValueChanged<GameDefinition>? onChanged,
  ) => UnoLobbySettings(
    definition: definition as UnoDefinition,
    onChanged: onChanged,
  );
  static Widget _pokerSettings(
    GameDefinition definition,
    ValueChanged<GameDefinition>? onChanged,
  ) => PokerLobbySettings(
    definition: definition as PokerDefinition,
    onChanged: onChanged,
  );

  static Widget buildView({
    required GameType type,
    required GameViewState view,
    required bool Function(TableAction) onAction,
  }) => _entryFor(type).builder(view, onAction);

  static Widget _defaultView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => DefaultGameView(
    key: ValueKey(view.gameType),
    view: view,
    onAction: onAction,
  );

  static Widget _freePlayView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) {
    final options = FreePlayOptions(
      cardBack: view.gameData['cardBack'] as String? ?? 'classic',
      cardSet: view.gameData['cardSet'] as String? ?? 'classic',
    );
    return DefaultGameView(
      key: ValueKey(view.gameType),
      view: view,
      onAction: onAction,
      assetFor: options.asset,
      deckAsset: options.asset('back'),
      showDrawPile: true,
    );
  }

  static Widget _blackjackView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => DefaultGameView(
    key: ValueKey(view.gameType),
    view: view,
    onAction: onAction,
    showDrawPile: true,
    drawActionId: 'hit',
  );

  static Widget _werewolfView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => WerewolfView(view: view, onAction: onAction);

  static Widget _unoView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => UnoView(view: view, onAction: onAction);
  static Widget _ludoView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => LudoView(view: view, onAction: onAction);
  static Widget _pokerView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => PokerView(view: view, onAction: onAction);
  static Widget _explodingKittensView(
    GameViewState view,
    bool Function(TableAction) onAction,
  ) => ExplodingKittensView(view: view, onAction: onAction);
}
