import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';
import 'table_activity_layer.dart';

// ======================================================
// SWIPE UP TO PLAY
// ======================================================

class SwipeToPlay extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Future<bool> Function() onPlay;
  final VoidCallback? onTap;
  final double threshold;

  const SwipeToPlay({
    super.key,
    required this.child,
    required this.onPlay,
    this.enabled = true,
    this.onTap,
    this.threshold = 70,
  });

  @override
  State<SwipeToPlay> createState() => _SwipeToPlayState();
}

class _SwipeToPlayState extends State<SwipeToPlay> {
  OverlayEntry? _drag;
  Offset _offset = Offset.zero;
  Offset _origin = Offset.zero;
  Offset _pointerStart = Offset.zero;
  Size _size = Size.zero;
  bool _sending = false;
  bool _held = false;
  Future<bool> Function()? _playAtStart;

  void _begin({required Offset pointer, bool held = false}) {
    if (_sending || _drag != null || !widget.enabled) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject() as RenderBox;
    _held = held;
    _pointerStart = pointer;
    _playAtStart = widget.onPlay;
    _origin = box.localToGlobal(Offset.zero);
    _size = box.size;
    _offset = Offset.zero;
    final draggedChild = widget.child;
    _drag = OverlayEntry(
      builder: (_) {
        final position = overlayBox.globalToLocal(_origin + _offset);
        return Positioned(
          left: position.dx,
          top: position.dy,
          width: _size.width,
          height: _size.height,
          child: IgnorePointer(
            child: Material(
              type: MaterialType.transparency,
              child: draggedChild,
            ),
          ),
        );
      },
    );
    overlay.insert(_drag!);
    setState(() {});
  }

  void _move(Offset pointer) {
    if (_drag == null) return;
    _offset = pointer - _pointerStart;
    _drag!.markNeedsBuild();
  }

  void _removeDrag() {
    final drag = _drag;
    _drag = null;
    drag?.remove();
    drag?.dispose();
  }

  void _cancel() {
    _removeDrag();
    if (mounted) setState(() {});
  }

  Future<void> _end(Offset velocity) async {
    if (_drag == null || _sending) return;
    final center = _origin + _offset + _size.center(Offset.zero);
    final target = ActivityAnchor.tableRect(context);
    final hit =
        _offset.distance > 12 &&
        (target?.inflate(24).contains(center) ?? false);
    final swipe =
        _offset.dy <= -widget.threshold ||
        (velocity.dy < -700 && _offset.dy < -20);
    final play = _playAtStart ?? widget.onPlay;
    if (!widget.enabled || (!hit && !swipe)) {
      _cancel();
      return;
    }
    // Transfer ownership of the exact finger ghost to the accepted-event layer.
    // It remains visible through the version change (and wild-colour dialog).
    final ghost = _drag!;
    _drag = null;
    final clearOrigin = ActivityAnchor.rememberPlayOrigin(
      context,
      center,
      size: _size,
      onHandoff: () {
        ghost.remove();
        ghost.dispose();
      },
    );
    setState(() => _sending = true);
    HapticFeedback.mediumImpact();
    try {
      final ok = await play();
      if (!ok) {
        clearOrigin();
        HapticFeedback.vibrate();
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) => clearOrigin());
      }
    } catch (_) {
      clearOrigin();
      rethrow;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void didUpdateWidget(covariant SwipeToPlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _removeDrag();
  }

  @override
  void dispose() {
    _removeDrag();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: _sending ? null : widget.onTap,
    onVerticalDragStart: widget.enabled
        ? (d) => _begin(pointer: d.globalPosition)
        : null,
    onVerticalDragUpdate: widget.enabled
        ? (d) => _move(d.globalPosition)
        : null,
    onVerticalDragEnd: widget.enabled
        ? (d) => _end(d.velocity.pixelsPerSecond)
        : null,
    onVerticalDragCancel: widget.enabled
        ? () {
            if (!_held) _cancel();
          }
        : null,
    onLongPressStart: widget.enabled
        ? (d) => _begin(pointer: d.globalPosition, held: true)
        : null,
    onLongPressMoveUpdate: widget.enabled
        ? (d) {
            _offset = d.offsetFromOrigin;
            _drag?.markNeedsBuild();
          }
        : null,
    onLongPressEnd: widget.enabled ? (_) => _end(Offset.zero) : null,
    onLongPressCancel: widget.enabled
        ? () {
            if (_held) _cancel();
          }
        : null,
    child: Opacity(
      opacity: _drag != null || _sending ? .12 : 1,
      child: widget.child,
    ),
  );
}

// ======================================================
// TAP THE DECK TO DRAW
// ======================================================

class TapToDraw extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final bool pulse;
  final bool Function() onDraw;
  final double flyDistance;
  final double radius;

  const TapToDraw({
    super.key,
    required this.child,
    required this.onDraw,
    this.enabled = true,
    this.pulse = true,
    this.flyDistance = 150,
    this.radius = 10,
  });

  @override
  State<TapToDraw> createState() => _TapToDrawState();
}

class _TapToDrawState extends State<TapToDraw> with TickerProviderStateMixin {
  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant TapToDraw oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    if (widget.enabled && widget.pulse) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _fly.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _tap() {
    if (!widget.enabled) return;

    if (!widget.onDraw()) {
      HapticFeedback.vibrate();
      return;
    }

    HapticFeedback.selectionClick();
    if (!ActivityAnchor.hasHeader(context)) _fly.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _tap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_fly, _pulse]),
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_fly.value);
          final press = 1 - 0.08 * sin(pi * t);
          final glow = widget.enabled && widget.pulse ? _pulse.value : 0.0;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (_fly.isAnimating)
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(0, widget.flyDistance * t),
                    child: Opacity(
                      opacity: 1 - t,
                      child: Transform.scale(
                        scale: 1 - 0.25 * t,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              Transform.scale(
                scale: press,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.radius),
                    boxShadow: [
                      if (glow > 0)
                        BoxShadow(
                          color: Colors.amber.withAlpha(
                            (40 + 150 * glow).round(),
                          ),
                          blurRadius: 6 + 14 * glow,
                          spreadRadius: 1 + 3 * glow,
                        ),
                    ],
                  ),
                  child: widget.child,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ======================================================
// CARD ENTRANCE (new cards slide in)
// ======================================================

class CardEntrance extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const CardEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 380),
  });

  @override
  Widget build(BuildContext context) {
    if (ActivityAnchor.hasHeader(context) ||
        MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * -60),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// ======================================================
// WIN CELEBRATION (confetti + banner)
// ======================================================

class WinCelebration extends StatefulWidget {
  final bool active;
  final String? eventId;
  final String message;
  final String emoji;
  final bool confetti;
  final Widget child;

  const WinCelebration({
    super.key,
    required this.active,
    this.eventId,
    required this.message,
    required this.child,
    this.emoji = '🏆',
    this.confetti = true,
  });

  @override
  State<WinCelebration> createState() => _WinCelebrationState();
}

class _WinCelebrationState extends State<WinCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  final List<_Particle> _particles = _makeParticles(90);

  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(covariant WinCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.active &&
        (!oldWidget.active || widget.eventId != oldWidget.eventId)) {
      _dismissed = false;
      _c.reset();
      _start();
    } else if (!widget.active && oldWidget.active) {
      _c.reset();
      _dismissed = false;
    }
  }

  void _start() {
    HapticFeedback.heavyImpact();
    if (widget.confetti) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _banner() {
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.eventId),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: GestureDetector(
        onTap: () => setState(() => _dismissed = true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 4),
              Text(
                context.gameText(widget.message),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.gameText('Tap to dismiss'),
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (widget.active && widget.confetti)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: _ConfettiPainter(_c.value, _particles),
                ),
              ),
            ),
          ),
        if (widget.active && !_dismissed)
          Positioned(
            top: 24,
            left: 16,
            right: 16,
            child: Center(child: _banner()),
          ),
      ],
    );
  }
}

class _Particle {
  final double x;
  final double delay;
  final double speed;
  final double drift;
  final double size;
  final double spin;
  final Color color;
  final bool round;

  const _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.drift,
    required this.size,
    required this.spin,
    required this.color,
    required this.round,
  });
}

List<_Particle> _makeParticles(int count) {
  final random = Random();

  const palette = [
    Colors.redAccent,
    Colors.amber,
    Colors.lightGreenAccent,
    Colors.lightBlueAccent,
    Colors.pinkAccent,
    Colors.orangeAccent,
    Colors.white,
  ];

  return List.generate(count, (_) {
    return _Particle(
      x: random.nextDouble(),
      delay: random.nextDouble() * 0.35,
      speed: 0.6 + random.nextDouble() * 0.5,
      drift: random.nextDouble() * 0.3 - 0.15,
      size: 6 + random.nextDouble() * 6,
      spin: random.nextDouble() * pi * 2,
      color: palette[random.nextInt(palette.length)],
      round: random.nextBool(),
    );
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_Particle> particles;

  _ConfettiPainter(this.progress, this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      if (progress < p.delay) continue;

      final t = ((progress - p.delay) / (1 - p.delay))
          .clamp(0.0, 1.0)
          .toDouble();

      final y = -20 + (size.height + 60) * t * p.speed;
      final x =
          p.x * size.width +
          sin(t * 8 + p.spin) * 18 +
          p.drift * size.width * t;

      final fade = t > 0.8 ? 1 - (t - 0.8) / 0.2 : 1.0;

      final paint = Paint()..color = p.color.withAlpha((255 * fade).round());

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin + t * 10);

      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.55,
          ),
          paint,
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}

// ======================================================
// SHARED HELPERS FOR EVERY CARD GAME
// ======================================================

extension GameViewActions on GameViewState {
  /// The action with this id, or null if it isn't available right now.
  ActionView? actionById(String id) {
    for (final a in actions) {
      if (a.id == id) return a;
    }
    return null;
  }
}

/// A whole hand with deal-in and swipe-to-play already wired up.
class AnimatedHand extends StatelessWidget {
  final List<String> cards;
  final Widget Function(String card) cardBuilder;
  final bool Function(String card) canPlay;
  final Future<bool> Function(String card) onPlay;
  final void Function(String card)? onTap;
  final bool scroll;

  const AnimatedHand({
    super.key,
    required this.cards,
    required this.cardBuilder,
    required this.canPlay,
    required this.onPlay,
    this.onTap,
    this.scroll = false,
  });

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final card in cards)
        CardEntrance(
          key: ValueKey(card),
          child: SwipeToPlay(
            enabled: canPlay(card),
            onTap: onTap == null ? null : () => onTap!(card),
            onPlay: () => onPlay(card),
            child: cardBuilder(card),
          ),
        ),
    ];

    if (scroll) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(children: children),
      );
    }

    return Wrap(alignment: WrapAlignment.center, children: children);
  }
}

/// A draw pile with card back, pulse, bounce and fly-out built in.
/// [actionId] is the id of your draw / hit action (e.g. 'draw' or 'hit').
class DeckPile extends StatelessWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;
  final String actionId;
  final double width;
  final double height;
  final Widget? back;

  const DeckPile({
    super.key,
    required this.view,
    required this.onAction,
    this.actionId = 'draw',
    this.width = 64,
    this.height = 92,
    this.back,
  });

  @override
  Widget build(BuildContext context) {
    final draw = view.actionById(actionId);

    return TapToDraw(
      enabled: draw != null,
      pulse: draw != null,
      flyDistance: 150,
      radius: 8,
      onDraw: () => draw != null && onAction(draw.toAction(const <String>[])),
      child:
          back ??
          Container(
            width: width,
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white70, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 3,
                  offset: Offset(1, 2),
                ),
              ],
            ),
            child: const Text('🂠', style: TextStyle(fontSize: 34)),
          ),
    );
  }
}
