import 'package:flutter/material.dart';
import 'package:localplay/l10n/game_localization.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_definition.dart';
import '../gallery_details.dart';
import 'game_artwork.dart';
import 'game_gallery_card.dart';

Future<void> showGameInfoSheet(BuildContext context, GameDefinition game) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => GameInfoSheet(game: game),
    );

class GameInfoSheet extends StatelessWidget {
  const GameInfoSheet({super.key, required this.game});
  final GameDefinition game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final details = GalleryDetails.forType(game.type);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .84,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 2.15,
                  child: GameArtwork(type: game.type),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                galleryTitle(game),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                game.localizedDescription(l10n),
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.groups_outlined, size: 19),
                    label: Text(game.localizedPlayerRange(l10n)),
                  ),
                  if (game.supportsBots)
                    Chip(
                      avatar: const Icon(Icons.smart_toy_outlined, size: 19),
                      label: Text(l10n.galleryBots),
                    ),
                ],
              ),
              if (details.otherNames.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  l10n.galleryOtherNames,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  details.otherNames.join(' · '),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
              const SizedBox(height: 20),
              Text(
                '${l10n.howToPlay}${details.hasRulesFor(language) ? '' : ' (English)'}',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                details.rulesFor(language),
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.gotIt),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
