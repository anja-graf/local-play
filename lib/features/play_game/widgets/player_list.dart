import 'package:flutter/material.dart';

import '../../../core/game/game_model.dart';

class PlayerList extends StatelessWidget {
  final List<PlayerView> players;
  final String you;

  const PlayerList({super.key, required this.players, required this.you});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final p in players)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.turn
                  ? colors.primaryContainer
                  : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: p.turn ? colors.primary : colors.outlineVariant,
                width: p.turn ? 1.5 : 0.7,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  p.bot ? Icons.smart_toy : Icons.person,
                  size: 18,
                  color: p.turn ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                if (p.turn) ...[
                  Icon(
                    Icons.play_arrow_rounded,
                    size: 17,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 2),
                ],
                Text(
                  '${p.name}'
                  '${p.id == you ? ' (you)' : ''}'
                  '${p.count != null ? ' · ${p.count} cards' : ''}'
                  '${p.note.isNotEmpty ? ' · ${p.note}' : ''}',
                  style: TextStyle(
                    fontWeight: p.turn ? FontWeight.bold : FontWeight.normal,
                    color: p.turn ? colors.onPrimaryContainer : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
