import 'package:flutter/material.dart';

import '../../../core/game/models/game_type.dart';
import 'game_artwork.dart';

/// The same clipped artwork is used at both ends of the flight. Its painter
/// receives the interpolated dimensions, so the motif never gets stretched.
class GameArtworkHero extends StatelessWidget {
  const GameArtworkHero({super.key, required this.type});

  final GameType type;
  static const radius = BorderRadius.all(Radius.circular(22));

  @override
  Widget build(BuildContext context) => HeroMode(
    enabled: !MediaQuery.disableAnimationsOf(context),
    child: Hero(
      tag: 'game-artwork-${type.name}',
      // A direct path keeps the artwork from swinging sideways on wide screens.
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      child: ClipRRect(
        borderRadius: radius,
        child: RepaintBoundary(child: GameArtwork(type: type)),
      ),
    ),
  );
}
