# Game display localization

The existing `lib/l10n/app_*.arb` files continue to be the source for app UI messages. `lib/l10n/game_messages.json` contains additional display templates (English source strings and per-language translations). Do not edit the generated `game_messages.g.dart` or the generated game-message section of `assets/web_client/localizations.js` by hand.

After editing the catalogues:

```sh
python3 tools/generate_game_messages.py
node --test test/web/localization_game_text_test.mjs
flutter test test/l10n/game_text_test.dart
```

If you regenerate the existing browser catalogue with its original generator, run `generate_game_messages.py` afterwards as well.

Use `context.gameText(...)` for legacy game display strings in Flutter, `gameText(...)` for browser rendering. Keep action IDs, game data, card IDs, host messages and error comparisons unchanged. Do not send translated display strings back to the host. Player names are parameters, not translation keys. Unknown messages intentionally fall back to their original text. This compatibility layer is not a full migration to semantic message IDs. New protocol messages should eventually use typed message keys and arguments.

Coverage: the new UNO, Free Play and Poker lobby controls and shared essential labels are supplied in all 48 locales. German and Swedish additionally have extensive game status, actions, event history, popup and error templates. Other locales still fall back to English for many detailed game messages. The gallery rule descriptions remain in their existing languages; the longer Exploding Kittens in-game instructions are additionally covered in German and Swedish. Translation quality, layout and right-to-left rendering require native-speaker and device checks. No Flutter SDK was available in the patch authoring environment.
