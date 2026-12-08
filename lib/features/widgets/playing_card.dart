
import 'package:flutter/material.dart';

class PlayingCard extends StatelessWidget {
  final String symbol;
  final Color color;
  final double rotation;

  const PlayingCard({
    super.key,
    required this.symbol,
    required this.color,
    this.rotation = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDark = theme.brightness == Brightness.dark;

    // Keep the original card colours in light mode.
    // Blend them with the dark surface in dark mode.
    final cardBackground = isDark
        ? Color.lerp(color, colors.surface, 0.65)!
        : color;

    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 100,
        height: 145,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colors.outline,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isDark ? 0.3 : 0.12,
              ),
              blurRadius: 5,
              offset: const Offset(3, 4),
            ),
          ],
        ),
        child: Text(
          symbol,
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
      ),
    );
  }
}
