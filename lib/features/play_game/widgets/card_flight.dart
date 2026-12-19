import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

typedef CardAssetPathBuilder = String Function(String cardId);

class CardFlightOverlay {
  static Rect? captureRect(GlobalKey key) {
    final context = key.currentContext;
    if (context == null) return null;

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }

    return renderObject.localToGlobal(Offset.zero) & renderObject.size;
  }

  static Offset? captureCenter(GlobalKey key) {
    return captureRect(key)?.center;
  }

  static void fly({
    required BuildContext context,
    required Offset? from,
    Rect? fromRect,
    required GlobalKey to,
    required List<String> cards,
    bool faceDown = false,
    List<Rect>? targetRects,
    CardAssetPathBuilder? assetPathForCard,
    VoidCallback? onFinished,
  }) {
    if ((from == null && fromRect == null) || cards.isEmpty) return;

    final targetRect = captureRect(to);
    if (targetRect == null) return;

    final overlay = Overlay.of(context);
    final overlayObject = overlay.context.findRenderObject();

    if (overlayObject is! RenderBox) return;

    final sourceRect =
        fromRect ?? Rect.fromCenter(center: from!, width: 72, height: 102);

    Rect toOverlay(Rect rect) {
      final topLeft = overlayObject.globalToLocal(rect.topLeft);
      final bottomRight = overlayObject.globalToLocal(rect.bottomRight);
      return Rect.fromPoints(topLeft, bottomRight);
    }

    final start = toOverlay(sourceRect);
    final end = toOverlay(targetRect);

    final convertedTargets = targetRects
        ?.map(toOverlay)
        .toList(growable: false);

    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _FlyingCards(
        start: start,
        end: end,
        cards: cards,
        faceDown: faceDown,
        targetRects: convertedTargets,
        assetPathForCard:
            assetPathForCard ?? (id) => 'assets/cards/standard/$id.svg',
        onFinished: () {
          entry.remove();
          onFinished?.call();
        },
      ),
    );

    overlay.insert(entry);
  }
}

class _FlyingCards extends StatefulWidget {
  final Rect start;
  final Rect end;
  final List<String> cards;
  final bool faceDown;
  final List<Rect>? targetRects;
  final CardAssetPathBuilder assetPathForCard;
  final VoidCallback onFinished;

  const _FlyingCards({
    required this.start,
    required this.end,
    required this.cards,
    required this.faceDown,
    required this.assetPathForCard,
    required this.onFinished,
    this.targetRects,
  });

  @override
  State<_FlyingCards> createState() => _FlyingCardsState();
}

class _FlyingCardsState extends State<_FlyingCards>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: 600 + (widget.cards.length - 1).clamp(0, 10) * 90,
      ),
    );

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onFinished();
      }
    });

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            return Stack(
              children: [
                for (var i = 0; i < widget.cards.length && i < 12; i++)
                  _buildCard(i, controller.value),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(int index, double rawProgress) {
    final delay = index * 0.045;
    final progress = ((rawProgress - delay) / (1 - delay)).clamp(0.0, 1.0);

    final eased = Curves.easeInOutCubic.transform(progress);

    final start = widget.start;
    final end = widget.targetRects != null && index < widget.targetRects!.length
        ? widget.targetRects![index]
        : widget.end;

    final center = Offset.lerp(start.center, end.center, eased)!;

    // A small arc gives the movement a natural dealing motion.
    final arc = -24 * 4 * eased * (1 - eased);

    final width = start.width + (end.width - start.width) * eased;
    final height = start.height + (end.height - start.height) * eased;

    final rotation = (1 - eased) * (index.isEven ? 0.10 : -0.10);

    final cardId = widget.faceDown ? 'back' : widget.cards[index];

    final opacity = rawProgress > 0.96 ? (1 - rawProgress) / 0.04 : 1.0;

    return Positioned(
      left: center.dx - width / 2,
      top: center.dy - height / 2 + arc,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: rotation,
          child: Material(
            elevation: 8 * (1 - eased),
            borderRadius: BorderRadius.circular(8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SvgPicture.asset(
                widget.assetPathForCard(cardId),
                width: width,
                height: height,
                fit: BoxFit.fill,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
