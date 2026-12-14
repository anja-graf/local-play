import 'package:flutter/material.dart';

import '../../../core/game/models/table_player.dart';

/// Shared avatar presentation for the host lobby and game player lists.
class PlayerAvatar extends StatelessWidget {
  final String avatar;
  final bool bot;
  final double size;

  const PlayerAvatar({
    super.key,
    required this.avatar,
    this.bot = false,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    final value = TablePlayer.normalizeAvatar(avatar);
    if (bot || value == 'person') {
      return Icon(bot ? Icons.smart_toy : Icons.person, size: size);
    }
    return Text(value, style: TextStyle(fontSize: size));
  }
}
