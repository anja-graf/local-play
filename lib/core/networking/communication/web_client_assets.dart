import 'dart:io';

const Map<String, String> webClientAssets = {
  '/web/style.css': 'assets/web_client/style.css',
  '/web/app.js': 'assets/web_client/app.js',
  '/web/networking.js': 'assets/web_client/networking.js',
  '/web/widgets.js': 'assets/web_client/widgets.js',
  '/web/table_activity.js': 'assets/web_client/table_activity.js',
  '/web/animations.js': 'assets/web_client/animations.js',
  '/web/settings.js': 'assets/web_client/settings.js',
  '/web/profile.js': 'assets/web_client/profile.js',
  '/web/localizations.js': 'assets/web_client/localizations.js',

  '/web/games/default_game.js': 'assets/web_client/games/default_game.js',
  '/web/games/free_play_assets.js':
      'assets/web_client/games/free_play_assets.js',

  '/web/games/werewolf.js': 'assets/web_client/games/werewolf.js',
  '/web/games/uno.js': 'assets/web_client/games/uno.js',

  '/web/games/ludo.js': 'assets/web_client/games/ludo.js',

  '/web/games/poker.js': 'assets/web_client/games/poker.js',
  '/web/games/exploding_kittens.js':
      'assets/web_client/games/exploding_kittens.js',
};

ContentType staticAssetContentType(String path) {
  if (path.endsWith('.png')) {
    return ContentType('image', 'png');
  }

  if (path.endsWith('.svg')) {
    return ContentType('image', 'svg+xml');
  }

  if (path.endsWith('.js')) {
    return ContentType('text', 'javascript', charset: 'utf-8');
  }

  if (path.endsWith('.css')) {
    return ContentType('text', 'css', charset: 'utf-8');
  }

  if (path.endsWith('.html')) {
    return ContentType.html;
  }

  return ContentType.binary;
}
