import '../core/game/game_definition.dart';
import '../core/game/models/game_type.dart';
import 'app_localizations.dart';
import '../features/play_game/games/poker/poker_localization.dart';

/// Keep localized UI metadata separate from the network and game rules.
extension LocalizedGameDefinition on GameDefinition {
  String localizedDescription(AppLocalizations l10n) => switch (type) {
    GameType.freePlay => l10n.freePlayDescription,
    GameType.president => l10n.presidentDescription,
    GameType.blackjack => l10n.blackjackDescription,
    GameType.werewolf => l10n.werewolfDescription,
    GameType.uno => l10n.unoDescription,
    GameType.ludo => l10n.ludoDescription,
    GameType.poker => pokerDescription(l10n.localeName),
    GameType.explodingKittens => l10n.kittensDescription,
  };

  String localizedLobbyInfo(AppLocalizations l10n) => switch (type) {
    GameType.freePlay => l10n.freePlayLobby,
    GameType.president => l10n.presidentLobby(minPlayers),
    GameType.blackjack => l10n.blackjackLobby,
    GameType.werewolf => l10n.werewolfLobby(minPlayers),
    GameType.uno => l10n.unoLobby,
    GameType.ludo => l10n.ludoLobby,
    GameType.poker => pokerLobbyInfo(l10n.localeName),
    GameType.explodingKittens => l10n.kittensLobby,
  };

  String localizedPlayerRange(AppLocalizations l10n) => minPlayers == maxPlayers
      ? l10n.playersSingle(minPlayers)
      : l10n.playersRange(minPlayers, maxPlayers);
}
