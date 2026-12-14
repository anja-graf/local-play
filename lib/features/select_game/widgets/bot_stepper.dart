import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

/// The host is the only client that may configure bot seats.
class BotStepper extends StatelessWidget {
  const BotStepper({
    super.key,
    required this.count,
    required this.maximum,
    required this.onChanged,
  });
  final int count;
  final int maximum;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final label = Row(
      children: [
        Icon(
          Icons.smart_toy_outlined,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(l10n.galleryBots, style: theme.textTheme.labelLarge),
        ),
      ],
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: l10n.galleryRemoveBot,
          onPressed: count > 0 && onChanged != null
              ? () => onChanged!(count - 1)
              : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        AnimatedSwitcher(
          duration: duration,
          child: Text(
            '$count',
            key: ValueKey(count),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.galleryAddBot,
          onPressed: count < maximum && onChanged != null
              ? () => onChanged!(count + 1)
              : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 280) {
          return Row(
            children: [
              Expanded(child: label),
              controls,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 0),
              child: label,
            ),
            Center(child: controls),
          ],
        );
      },
    );
  }
}
