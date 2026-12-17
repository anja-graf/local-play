import 'game_model.dart';
import 'cards/exploding_kittens_cards.dart';
import 'game_session.dart';

import 'package:localplay/core/networking/communication/network_message.dart';

/// Game-specific dispatch. No HTTP server, sockets, ports or mDNS here.
class GameMessageHandler {
  final GameSession session;
  GameMessageHandler(this.session);

  // Only expose known assets, never arbitrary bundle paths from a URL.
  static Map<String, String> get cardAssets => {
    '/cards/back.svg': 'assets/cards/standard/back.svg',
    for (final back in ['blue', 'red', 'green'])
      '/cards/free_play/back_$back.svg':
          'assets/cards/free_play/back_$back.svg',
    for (final joker in ['joker_red', 'joker_black'])
      '/cards/free_play/$joker.svg': 'assets/cards/free_play/$joker.svg',
    for (final suit in suits)
      for (final rank in ranks)
        '/cards/free_play/${suit}_$rank.svg':
            'assets/cards/free_play/${suit}_$rank.svg',
    for (final suit in suits)
      for (final rank in ranks)
        '/cards/${suit}_$rank.svg': 'assets/cards/standard/${suit}_$rank.svg',
    for (final role in ['werewolf', 'seer', 'villager'])
      '/assets/cards/werewolf/$role.svg': 'assets/cards/werewolf/$role.svg',
    for (final color in ['R', 'G', 'B', 'Y'])
      for (final value in [...List.generate(10, (i) => '$i'), 'S', 'R', 'A2'])
        '/cards/uno/$color$value.svg': 'assets/cards/uno/$color$value.svg',

    '/cards/uno/W4.svg': 'assets/cards/uno/W4.svg',
    '/cards/uno/WC.svg': 'assets/cards/uno/WC.svg',
    '/cards/uno/BLANK.svg': 'assets/cards/uno/BLANK.svg',
    for (final file in {...explodingKittensCardFiles.values, 'Back1.png'})
      '/cards/exploding_kittens/$file': '$explodingKittensAssetDirectory/$file',
  };

  String _player(String? token) {
    if (token == null || token.isEmpty) {
      throw const NetworkMessageException('Join first', 401);
    }
    try {
      return session.authenticate(token);
    } on RuleError catch (e) {
      throw NetworkMessageException(e.message, 401);
    }
  }

  Map<String, dynamic> handle(NetworkMessage message, String? token) {
    try {
      final payload = message.payload;
      switch (message.type) {
        case 'reconnectPlayers':
          return {
            'started': session.started,
            'players': [
              for (final p in session.reconnectablePlayers)
                {'id': p.id, 'name': p.name, 'avatar': p.avatar},
            ],
          };
        case 'requestReconnect':
          require(payload['playerId'] is String, 'Invalid player');
          return {
            'requestId': session.requestReconnection(
              payload['playerId'] as String,
            ),
          };
        case 'reconnectStatus':
          require(payload['requestId'] is String, 'Invalid request');
          return session.reconnectionStatus(payload['requestId'] as String);
        case 'cancelReconnect':
          require(payload['requestId'] is String, 'Invalid request');
          return {
            'ok': session.cancelReconnection(payload['requestId'] as String),
          };
        case 'join':
          require(payload['name'] is String, 'Invalid name');
          return {
            'token': session.join(
              payload['name'] as String,
              avatar: TablePlayer.normalizeAvatar(payload['avatar']),
            ),
          };
        case 'state':
          return session.view(_player(token));
        case 'action':
          final id = _player(token);
          require(payload['version'] is int, 'Missing state version');
          session.apply(
            id,
            TableAction.fromJson(payload),
            version: payload['version'] as int,
          );
          return session.view(id);
        case 'leave':
          session.leave(_player(token));
          return {'ok': true};
        default:
          throw const NetworkMessageException('Unknown message type');
      }
    } on RuleError catch (e) {
      throw NetworkMessageException(e.message);
    }
  }
}
