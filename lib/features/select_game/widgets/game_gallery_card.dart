import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_definition.dart';
import '../../../core/game/models/game_type.dart';
import 'game_artwork.dart';

String galleryTitle(GameDefinition game) =>
    game.type == GameType.freePlay ? 'Free Play' : game.name;

/// Gallery navigation and the information button are independent.
/// Bot configuration belongs to the hosting lobby.
class GameGalleryCard extends StatelessWidget {
  const GameGalleryCard({
    super.key,
    required this.game,
    required this.onOpen,
    required this.onInfo,
  });

  final GameDefinition game;
  final VoidCallback? onOpen;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: BorderSide(color: colors.outlineVariant),
    );
    return Material(
      color: colors.surfaceContainerLow,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Semantics(
                button: true,
                label: galleryTitle(game),
                child: InkWell(
                  onTap: onOpen,
                  child: AspectRatio(
                    aspectRatio: 1.5,
                    child: Ink(
                      child: Hero(
                        tag: 'game-artwork-${game.type.name}',
                        child: GameArtwork(type: game.type),
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 8,
                end: 8,
                child: Material(
                  color: const Color(0xff172822).withValues(alpha: .72),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: context.l10n.howToPlayTooltip,
                    onPressed: onInfo,
                    color: Colors.white,
                    icon: const Icon(Icons.info_outline),
                  ),
                ),
              ),
            ],
          ),
          InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 10, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      galleryTitle(game),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
