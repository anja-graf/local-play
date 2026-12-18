import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_session.dart';
import '../../../core/game/models/table_player.dart';
import '../../play_game/widgets/player_avatar.dart';

class LobbyPlayerList extends StatelessWidget {
  const LobbyPlayerList({
    super.key,
    required this.session,
    this.showBots = false,
    this.onRemove,
    this.onRemoveBot,
    this.onAddBot,
  });
  final GameSession session;
  final bool showBots;
  final ValueChanged<String>? onRemove;
  final VoidCallback? onRemoveBot;
  final VoidCallback? onAddBot;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final players = [...session.humans, if (showBots) ...session.lobbyBots];
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < players.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _PlayerTile(
              key: ValueKey(players[i].id),
              player: players[i],
              status: session.connectionStatus(players[i].id),
              onRemove: players[i].bot
                  ? (i == players.length - 1 ? onRemoveBot : null)
                  : players[i].id == GameSession.hostId || onRemove == null
                  ? null
                  : () => onRemove!(players[i].id),
            ),
          ],
          if (onAddBot != null) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onAddBot,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.galleryAddBot),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({
    super.key,
    required this.player,
    required this.status,
    this.onRemove,
  });
  final TablePlayer player;
  final PlayerConnectionStatus status;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final host = player.id == GameSession.hostId;
    final statusLabel = switch (status) {
      PlayerConnectionStatus.connected => l10n.lobbyConnected,
      PlayerConnectionStatus.reconnecting => l10n.lobbyReconnecting,
      PlayerConnectionStatus.disconnected => l10n.lobbyDisconnected,
    };
    final statusColor = switch (status) {
      PlayerConnectionStatus.connected => colors.primary,
      PlayerConnectionStatus.reconnecting => colors.tertiary,
      PlayerConnectionStatus.disconnected => colors.error,
    };
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 0),
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: player.bot
            ? colors.surfaceContainerHighest
            : colors.primaryContainer,
        foregroundColor: player.bot
            ? colors.onSurfaceVariant
            : colors.onPrimaryContainer,
        child: PlayerAvatar(avatar: player.avatar, bot: player.bot, size: 22),
      ),
      title: Text(
        player.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: host
          ? Text(l10n.youHost)
          : player.bot
          ? Text(l10n.galleryBots)
          : Row(
              children: [
                Icon(Icons.circle, size: 8, color: statusColor),
                const SizedBox(width: 6),
                Flexible(child: Text(statusLabel)),
              ],
            ),
      trailing: host
          ? Icon(Icons.star_rounded, color: colors.tertiary)
          : onRemove == null
          ? null
          : IconButton(
              onPressed: onRemove,
              tooltip: player.bot ? l10n.galleryRemoveBot : l10n.removePlayer,
              icon: Icon(
                player.bot
                    ? Icons.remove_circle_outline
                    : Icons.person_remove_outlined,
              ),
            ),
    );
  }
}
