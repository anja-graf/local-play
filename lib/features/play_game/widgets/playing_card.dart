import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Shared card face for standard cards, UNO, and PNG-based games.
class PlayingCard extends StatelessWidget {
  final String assetPath;
  final String label;
  final bool selected;
  final bool showLabel;
  final VoidCallback? onTap;
  final double width;
  final double height;

  const PlayingCard({
    super.key,
    required this.assetPath,
    required this.label,
    this.selected = false,
    this.showLabel = false,
    this.onTap,
    this.width = 72,
    this.height = 102,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = Center(child: Text(label, textAlign: TextAlign.center));
    final Widget face;
    if (assetPath.isEmpty) {
      face = fallback;
    } else if (assetPath.toLowerCase().endsWith('.svg')) {
      face = SvgPicture.asset(
        assetPath,
        fit: BoxFit.contain,
        semanticsLabel: label,
      );
    } else {
      face = Image.asset(
        assetPath,
        fit: BoxFit.contain,
        semanticLabel: label,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? colors.primary : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: SizedBox(
          width: width,
          height:
              height +
              (showLabel
                  ? 22.0 * MediaQuery.textScalerOf(context).scale(1)
                  : 0.0),
          child: Column(
            children: [
              Expanded(child: face),
              if (showLabel)
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
