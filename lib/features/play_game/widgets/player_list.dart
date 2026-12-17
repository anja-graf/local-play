import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';
import 'table_activity_layer.dart';
import 'player_avatar.dart';

class PlayerList extends StatelessWidget {
  final List<PlayerView> players;
  final String you;

  const PlayerList({super.key, required this.players, required this.you});

  @override
  Widget build(BuildContext context) => ActivityAnchor.hasHeader(context)
      ? const SizedBox.shrink()
      : Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final p in players)
              Chip(
                avatar: PlayerAvatar(avatar: p.avatar, bot: p.bot),
                label: Text(
                  '${p.turn ? '▶ ' : ''}${p.name}'
                  '${p.id == you ? ' (${context.l10n.you})' : ''}'
                  '${p.count != null ? ' · ${context.l10n.cardsCount(p.count!)}' : ''}'
                  '${p.note.isNotEmpty ? ' · ${context.gameText(p.note)}' : ''}',
                ),
              ),
          ],
        );
}
