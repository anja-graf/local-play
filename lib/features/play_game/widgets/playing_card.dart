import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PlayingCard extends StatelessWidget {
  final String assetPath;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double width;
  final double height;
  final bool animateIn;

  const PlayingCard({
    super.key,
    required this.assetPath,
    required this.label,
    this.selected = false,
    this.onTap,
    this.width = 72,
    this.height = 102,
    this.animateIn = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.22),
                  blurRadius: 9,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: SvgPicture.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.contain,
        semanticsLabel: label,
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        offset: selected ? const Offset(0, -0.10) : Offset.zero,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: selected ? 1.045 : 1,
          curve: Curves.easeOutCubic,
          child: animateIn
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, -24 * (1 - value)),
                        child: Transform.scale(
                          scale: 0.88 + (0.12 * value),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: card,
                )
              : card,
        ),
      ),
    );
  }
}
