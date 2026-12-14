import 'package:flutter/material.dart';

/// Keep the pages stationary while their shared artwork moves independently.
/// Unlike a slide/zoom page transition this does not compete with the Hero.
class GalleryPageRoute<T> extends PageRouteBuilder<T> {
  GalleryPageRoute({required WidgetBuilder builder, required bool reduceMotion})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 440),
        reverseTransitionDuration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 360),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          if (reduceMotion) {
            return child;
          }
          return FadeTransition(
            opacity: animation.drive(CurveTween(curve: Curves.easeInOutCubic)),
            child: child,
          );
        },
      );
}
