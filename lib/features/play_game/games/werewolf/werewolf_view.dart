import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../../core/game/game_model.dart';
import '../../widgets/action_buttons.dart';
import '../../widgets/player_list.dart';
import '../../widgets/private_info.dart';

class WerewolfView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const WerewolfView({super.key, required this.view, required this.onAction});

  @override
  State<WerewolfView> createState() => _WerewolfViewState();
}

class _WerewolfViewState extends State<WerewolfView>
    with TickerProviderStateMixin {
  /// Finite ambient motion on entering the scene or changing phase.
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  bool _reduceMotion = false;
  bool _started = false;

  void _animateScene() {
    _loop.stop();
    _loop.value = 0;
    if (!_reduceMotion) {
      _loop.animateTo(1 / 3, duration: const Duration(seconds: 8));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (!_started || reduce != _reduceMotion) {
      _started = true;
      _reduceMotion = reduce;
      if (reduce) {
        _night.value = _target;
        _flash.value = 1;
      }
      _animateScene();
    }
  }

  /// 0 = full day, 1 = full night.
  late final _night = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
    value: _target,
  );

  /// Red flash when a player is eliminated (1 = idle, runs 0 -> 1).
  late final _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
    value: 1,
  );

  Map<String, dynamic> get _d => widget.view.gameData;
  String get _phase => _d['phase'] as String? ?? 'night';
  int get _round => _d['round'] as int? ?? 1;
  String get _announcement => _d['announcement'] as String? ?? '';
  String get _winner => _d['winner'] as String? ?? '';

  double get _target {
    if (_phase == 'ended') return _winner == 'wolves' ? 1 : 0;
    return _phase == 'night' ? 1 : 0;
  }

  @override
  void didUpdateWidget(covariant WerewolfView old) {
    super.didUpdateWidget(old);

    final oldPhase = old.view.gameData['phase'];
    final oldText = old.view.gameData['announcement'];

    final phaseChanged =
        _phase != oldPhase ||
        _round != old.view.gameData['round'] ||
        _winner != old.view.gameData['winner'];
    if (_reduceMotion) {
      _night.value = _target;
      _flash.value = 1;
      return;
    }
    if (phaseChanged) _animateScene();

    if (_announcement != oldText && _announcement.contains('was eliminated')) {
      HapticFeedback.heavyImpact();
      _flash.forward(from: 0);
    } else if (phaseChanged) {
      HapticFeedback.mediumImpact();
    }

    if (phaseChanged && (_night.value - _target).abs() > 0.01) {
      _night.animateTo(
        _target,
        duration: const Duration(milliseconds: 2400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _night.dispose();
    _flash.dispose();
    super.dispose();
  }

  Widget _pop(Widget child, Animation<double> a) => FadeTransition(
    opacity: a,
    child: ScaleTransition(
      scale: Tween(begin: 0.7, end: 1.0).animate(a),
      child: child,
    ),
  );

  Widget _scene() {
    final title = _phase == 'ended'
        ? (_winner == 'village'
              ? '🏆 Village wins!'
              : _winner == 'wolves'
              ? '🐺 Werewolves win!'
              : 'Draw')
        : _phase == 'night'
        ? '🌙 Night $_round'
        : '☀️ Day $_round';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 240,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([_loop, _night, _flash]),
                builder: (context, _) => CustomPaint(
                  painter: _ScenePainter(
                    _night.value,
                    _loop.value,
                    1 - _flash.value,
                    _phase == 'ended' && _winner == 'wolves',
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedSwitcher(
                  duration: _reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 600),
                  transitionBuilder: _pop,
                  child: Text(
                    context.gameText(title),
                    key: ValueKey(title),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _scene(),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: _reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 500),
          child: Text(
            context.gameText(
              _phase == 'ended' && _winner.isEmpty
                  ? view.status
                  : _announcement,
            ),
            key: ValueKey(
              _phase == 'ended' && _winner.isEmpty
                  ? view.status
                  : _announcement,
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 6),
        Text(context.gameText(view.info), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        PrivateInfo(text: view.privateText, assetPath: view.privateCard),
        const SizedBox(height: 16),
        Text(
          context.gameText('Village'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        PlayerList(players: view.players, you: view.you),
        const SizedBox(height: 16),
        ActionButtons(
          actions: view.actions,
          waiting: view.phase == GamePhase.playing,
          onAction: (action) {
            HapticFeedback.selectionClick();
            widget.onAction(action.toAction());
          },
        ),
      ],
    );
  }
}

// ======================================================
// THE SCENE
// ======================================================

class _ScenePainter extends CustomPainter {
  final double night; // 0 day .. 1 night
  final double time; // 0..1, loops every 24 s
  final double flash; // red flash, 1 -> 0
  final bool redMoon;

  _ScenePainter(this.night, this.time, this.flash, this.redMoon);

  // x, y, phase, speed, size
  static final List<List<double>> _stars = List.generate(70, (i) {
    final r = Random(i * 7 + 3);
    return [
      r.nextDouble(),
      r.nextDouble() * 0.6,
      r.nextDouble() * 2 * pi,
      (2 + i % 3).toDouble(),
      0.6 + r.nextDouble() * 1.4,
    ];
  });

  // x, y of each firefly
  static final List<List<double>> _flies = List.generate(14, (i) {
    final r = Random(i * 13 + 5);
    return [r.nextDouble(), r.nextDouble()];
  });

  Color _mix(int day, int dark) => Color.lerp(Color(day), Color(dark), night)!;

  Color _a(Color c, double a) => c.withAlpha((255 * a.clamp(0.0, 1.0)).round());

  Paint _fill(Color c) => Paint()..color = c;

  Paint _blur(Color c, double sigma) => Paint()
    ..color = c
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizon = h * 0.72;
    final rect = Offset.zero & size;
    final twoPi = 2 * pi;
    final glow = sin(pi * night); // strongest while the sun sets or rises

    // y of the front hill at a given x
    double frontY(double x) {
      final t = x / w;
      return h * (0.86 - 0.2 * t * (1 - t));
    }

    // ---------------- Sky ----------------
    final skyTop = _mix(0xFF2E86DE, 0xFF03061A);
    final skyMid = Color.lerp(
      _mix(0xFF74B9FF, 0xFF0B1240),
      const Color(0xFFB5527A),
      glow * 0.45,
    )!;
    final skyLow = Color.lerp(
      _mix(0xFFCDEBFF, 0xFF1F2A66),
      const Color(0xFFFF7A45),
      glow * 0.75,
    )!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skyTop, skyMid, skyLow],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );

    // ---------------- Stars ----------------
    for (final s in _stars) {
      final a = night * night * (0.5 + 0.5 * sin(time * twoPi * s[3] + s[2]));
      final p = Offset(s[0] * w, s[1] * h);
      if (s[4] > 1.5) {
        canvas.drawCircle(p, s[4] * 3, _blur(_a(Colors.white, a * 0.5), 3));
      }
      canvas.drawCircle(p, s[4], _fill(_a(Colors.white, a)));
    }

    // Shooting star (about every 8 seconds, at night).
    final cycle = time * 3;
    final k = cycle.floor();
    final t0 = cycle - k;
    if (night > 0.6 && t0 < 0.14) {
      final r = Random(k + 11);
      final start = Offset(
        w * (0.15 + r.nextDouble() * 0.5),
        h * (0.05 + r.nextDouble() * 0.15),
      );
      final u = t0 / 0.14;
      final head = start + Offset(w * 0.25 * u, h * 0.16 * u);
      final tail = head - Offset(w * 0.08, h * 0.05);
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [Colors.transparent, _a(Colors.white, (1 - u) * night)],
          ).createShader(Rect.fromPoints(tail, head)),
      );
    }

    // ---------------- Sun ----------------
    final rx = w * 0.38, ry = h * 0.5, cx = w / 2;
    final sunA = (pi / 2 + 0.25) * (1 - night) - 0.25;
    final sun = Offset(cx + cos(sunA) * rx, horizon - sin(sunA) * ry);
    final sunColor = Color.lerp(
      const Color(0xFFFFD54F),
      const Color(0xFFFF7043),
      glow,
    )!;

    if (night < 0.98) {
      final vis = 1 - night;
      canvas.drawCircle(sun, 60, _blur(_a(sunColor, 0.35 * vis), 26));

      final ray = Paint()
        ..color = _a(sunColor, 0.22 * vis)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 14; i++) {
        final ang = time * twoPi + i * twoPi / 14;
        final dir = Offset(cos(ang), sin(ang));
        canvas.drawLine(
          sun + dir * 24,
          sun + dir * (36 + 5 * sin(time * twoPi * 8 + i)),
          ray,
        );
      }

      canvas.drawCircle(
        sun,
        18,
        Paint()
          ..shader = RadialGradient(colors: [const Color(0xFFFFFFE0), sunColor])
              .createShader(Rect.fromCircle(center: sun, radius: 18)),
      );
    }

    // ---------------- Moon ----------------
    final moonA = pi + 0.25 - (pi / 2 + 0.25) * night;
    final moon = Offset(cx + cos(moonA) * rx, horizon - sin(moonA) * ry);

    if (night > 0.02) {
      final mc = redMoon ? const Color(0xFFE53935) : const Color(0xFFF4F1D0);
      canvas.drawCircle(moon, 70, _blur(_a(mc, 0.28 * night), 30));
      canvas.drawCircle(moon, 36, _blur(_a(mc, 0.35 * night), 12));
      canvas.drawCircle(
        moon,
        18,
        Paint()
          ..shader = RadialGradient(
            colors: [Color.lerp(mc, Colors.white, 0.6)!, mc],
          ).createShader(Rect.fromCircle(center: moon, radius: 18)),
      );
      final crater = _fill(Colors.black.withAlpha(30));
      canvas.drawCircle(moon + const Offset(-6, -4), 3.6, crater);
      canvas.drawCircle(moon + const Offset(5, 5), 2.6, crater);
      canvas.drawCircle(moon + const Offset(6, -6), 1.8, crater);
    }

    // ---------------- Clouds ----------------
    void cloud(double x, double y, double s, double alpha) {
      final c = Color.lerp(Colors.white, const Color(0xFF7A86B8), night)!;
      final p = _blur(_a(c, alpha * (1 - 0.75 * night)), 3.5 * s);
      canvas.drawCircle(Offset(x, y), 13 * s, p);
      canvas.drawCircle(Offset(x + 15 * s, y + 4 * s), 10 * s, p);
      canvas.drawCircle(Offset(x - 15 * s, y + 5 * s), 9 * s, p);
      canvas.drawCircle(Offset(x + 3 * s, y - 8 * s), 11 * s, p);
      canvas.drawCircle(Offset(x + 28 * s, y + 7 * s), 7 * s, p);
    }

    for (var i = 0; i < 4; i++) {
      final speed = i.isEven ? 1 : 2;
      final x = ((time * speed + i / 4) % 1) * (w + 200) - 100;
      cloud(x, h * (0.16 + 0.07 * i), 1.15 - 0.15 * i, 0.9 - 0.1 * i);
    }

    // ---------------- Birds (day) ----------------
    if (night < 0.7) {
      final bp = Paint()
        ..color = _a(const Color(0xFF26323F), 0.8 * (1 - night))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final bx = ((time * 2 + i * 0.27) % 1) * (w + 60) - 30;
        final by = h * (0.22 + 0.06 * i) + sin(time * twoPi * 8 + i) * 4;
        final flap = sin(time * twoPi * 40 + i * 2) * 4;
        canvas.drawPath(
          Path()
            ..moveTo(bx - 7, by - flap)
            ..quadraticBezierTo(bx - 3, by - 3 + flap * 0.3, bx, by)
            ..quadraticBezierTo(bx + 3, by - 3 + flap * 0.3, bx + 7, by - flap),
          bp,
        );
      }
    }

    // ---------------- Far mountains ----------------
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.64)
        ..lineTo(w * 0.12, h * 0.50)
        ..lineTo(w * 0.22, h * 0.62)
        ..lineTo(w * 0.36, h * 0.44)
        ..lineTo(w * 0.50, h * 0.63)
        ..lineTo(w * 0.64, h * 0.52)
        ..lineTo(w * 0.78, h * 0.64)
        ..lineTo(w * 0.90, h * 0.50)
        ..lineTo(w, h * 0.62)
        ..lineTo(w, h)
        ..close(),
      _fill(
        Color.lerp(
          _mix(0xFF9CB9DA, 0xFF151C45),
          const Color(0xFFD98C7A),
          glow * 0.35,
        )!,
      ),
    );

    // ---------------- Middle hill ----------------
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.72)
        ..cubicTo(w * 0.2, h * 0.64, w * 0.4, h * 0.76, w * 0.62, h * 0.70)
        ..quadraticBezierTo(w * 0.82, h * 0.64, w, h * 0.72)
        ..lineTo(w, h)
        ..close(),
      _fill(_mix(0xFF5FAE5A, 0xFF0E1530)),
    );

    // Pine trees (they sway a little in the wind).
    void tree(double x, double y, double s) {
      final sway = sin(time * twoPi * 3 + x) * 1.4 * s;
      canvas.drawRect(
        Rect.fromLTWH(x - 1.5 * s, y - 5 * s, 3 * s, 5 * s),
        _fill(_mix(0xFF5D4037, 0xFF1A1210)),
      );
      final leaf = _fill(_mix(0xFF2E7D45, 0xFF07101A));
      for (var i = 0; i < 3; i++) {
        final b = y - 5 * s - i * 9 * s;
        final hw = (11 - i * 2.5) * s;
        canvas.drawPath(
          Path()
            ..moveTo(x + sway * (1 + i * 0.3), b - 16 * s)
            ..lineTo(x - hw, b)
            ..lineTo(x + hw, b)
            ..close(),
          leaf,
        );
      }
    }

    tree(w * 0.62, h * 0.705, 0.5);
    tree(w * 0.70, h * 0.685, 0.45);

    // ---------------- Wolf (night) ----------------
    if (night > 0.05) {
      final fill = _fill(_a(const Color(0xFF04050C), night));
      canvas.save();
      canvas.translate(w * 0.12, h * 0.70);
      canvas.scale(0.85);

      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(-2, -8, 0, -16, 6, -20)
          ..cubicTo(12, -24, 16, -24, 20, -28)
          ..cubicTo(22, -32, 24, -36, 28, -40)
          ..lineTo(38, -48)
          ..lineTo(39, -45)
          ..lineTo(33, -40)
          ..cubicTo(31, -36, 29, -32, 28, -28)
          ..cubicTo(26, -22, 26, -10, 25, 0)
          ..close(),
        fill,
      );
      // ear
      canvas.drawPath(
        Path()
          ..moveTo(27, -40)
          ..lineTo(28, -47)
          ..lineTo(32, -41)
          ..close(),
        fill,
      );
      // tail
      canvas.drawPath(
        Path()
          ..moveTo(1, -8)
          ..quadraticBezierTo(-10, -12, -12, -2)
          ..quadraticBezierTo(-6, -6, 2, -3)
          ..close(),
        fill,
      );
      // glowing eye
      final eye = redMoon ? const Color(0xFFFF5252) : const Color(0xFFFFEB3B);
      canvas.drawCircle(
        const Offset(32, -42),
        3,
        _blur(_a(eye, 0.6 * night), 2),
      );
      canvas.drawCircle(const Offset(32, -42), 1.2, _fill(_a(eye, night)));
      // howl rings
      for (var i = 0; i < 2; i++) {
        final t = (time * 6 + i * 0.5) % 1;
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(38, -46), radius: 6 + t * 18),
          -pi * 0.9,
          pi * 0.5,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = _a(Colors.white, (1 - t) * 0.5 * night),
        );
      }
      canvas.restore();
    }

    // ---------------- Mist ----------------
    for (var i = 0; i < 3; i++) {
      final x = ((time + i / 3) % 1) * (w + 300) - 150;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, horizon + 4 + i * 7),
          width: 240,
          height: 26,
        ),
        _blur(_a(Colors.white, 0.04 + 0.14 * night), 11),
      );
    }

    // ---------------- Front hill + trees ----------------
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..lineTo(0, h * 0.86)
        ..quadraticBezierTo(w * 0.5, h * 0.76, w, h * 0.86)
        ..lineTo(w, h)
        ..close(),
      _fill(_mix(0xFF4C9A3F, 0xFF080E1C)),
    );

    tree(w * 0.04, frontY(w * 0.04) + 2, 1.1);
    tree(w * 0.10, frontY(w * 0.10) + 2, 0.8);
    tree(w * 0.90, frontY(w * 0.90) + 2, 1.0);
    tree(w * 0.96, frontY(w * 0.96) + 2, 0.75);

    // ---------------- Village ----------------
    void house(double x) {
      final base = frontY(x + 13) + 2;
      const wallW = 26.0, wallH = 17.0;

      canvas.drawRect(
        Rect.fromLTWH(x, base - wallH, wallW, wallH),
        _fill(_mix(0xFFC8955F, 0xFF1A1E36)),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 18, base - wallH - 15, 4, 9),
        _fill(_mix(0xFF7A4B3A, 0xFF0E1020)),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 4, base - wallH)
          ..lineTo(x + 13, base - wallH - 14)
          ..lineTo(x + wallW + 4, base - wallH)
          ..close(),
        _fill(_mix(0xFF9B3D2E, 0xFF10131F)),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 4, base - 9, 5, 9),
        _fill(_mix(0xFF6B4423, 0xFF090B14)),
      );

      // Window: warm light at night, with a slight flicker.
      final win = Rect.fromLTWH(x + 14, base - 13, 7, 7);
      final flicker = 0.85 + 0.15 * sin(time * twoPi * 30 + x);
      if (night > 0.15) {
        canvas.drawRect(
          win.inflate(5),
          _blur(_a(const Color(0xFFFFB74D), 0.55 * night * flicker), 6),
        );
      }
      canvas.drawRect(
        win,
        _fill(
          Color.lerp(const Color(0xFFA9C4D6), const Color(0xFFFFD27A), night)!,
        ),
      );

      // Chimney smoke.
      for (var i = 0; i < 4; i++) {
        final t = (time * 6 + i / 4) % 1;
        final c = Offset(
          x + 20 + sin(t * 6 + x) * 3 + t * 9,
          base - wallH - 17 - t * 28,
        );
        final smoke = Color.lerp(
          const Color(0xFFE0E0E0),
          const Color(0xFF9AA3C0),
          night,
        )!;
        canvas.drawCircle(
          c,
          2 + t * 5,
          _blur(_a(smoke, (1 - t) * (0.35 + 0.3 * night)), 2),
        );
      }
    }

    house(w * 0.20);
    house(w * 0.38);
    house(w * 0.60);
    house(w * 0.76);

    // ---------------- Campfire ----------------
    final fire = Offset(w * 0.5, frontY(w * 0.5) + 1);

    if (night > 0.1) {
      canvas.drawCircle(
        fire + const Offset(0, -6),
        34,
        _blur(_a(const Color(0xFFFF8F00), 0.45 * night), 16),
      );
      for (var i = 0; i < 3; i++) {
        final f = 1 + 0.25 * sin(time * twoPi * (18 + i * 4) + i * 2);
        final fh = (11 - i * 2) * f * night;
        final fx = fire.dx + (i - 1) * 3.5;
        canvas.drawPath(
          Path()
            ..moveTo(fx - 3, fire.dy)
            ..quadraticBezierTo(fx - 3, fire.dy - fh * 0.6, fx, fire.dy - fh)
            ..quadraticBezierTo(fx + 3, fire.dy - fh * 0.6, fx + 3, fire.dy)
            ..close(),
          _fill(i == 1 ? const Color(0xFFFFEE58) : const Color(0xFFFF9800)),
        );
      }
      for (var i = 0; i < 5; i++) {
        final t = (time * 8 + i / 5) % 1;
        canvas.drawCircle(
          Offset(fire.dx + sin(t * 8 + i) * 5, fire.dy - 6 - t * 30),
          1,
          _fill(_a(const Color(0xFFFFCC80), (1 - t) * night)),
        );
      }
    }

    final log = Paint()
      ..color = _mix(0xFF5D4037, 0xFF2A1A12)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      fire + const Offset(-6, 0),
      fire + const Offset(6, -2),
      log,
    );
    canvas.drawLine(
      fire + const Offset(-6, -2),
      fire + const Offset(6, 0),
      log,
    );

    // ---------------- Fireflies (night) ----------------
    if (night > 0.3) {
      for (var i = 0; i < _flies.length; i++) {
        final f = _flies[i];
        final p = Offset(
          f[0] * w + sin(time * twoPi * (1 + i % 3) + i) * 14,
          h * (0.78 + 0.18 * f[1]) + cos(time * twoPi * (2 + i % 2) + i) * 7,
        );
        final a = night * (0.5 + 0.5 * sin(time * twoPi * (3 + i % 4) + i));
        canvas.drawCircle(p, 6, _blur(_a(const Color(0xFFCCFF66), a * 0.6), 4));
        canvas.drawCircle(p, 1.6, _fill(_a(const Color(0xFFEEFF99), a)));
      }
    }

    // ---------------- Bats (night) ----------------
    if (night > 0.4) {
      final bp = _fill(_a(Colors.black, 0.75 * night));
      for (var i = 0; i < 2; i++) {
        final bx = w - ((time * 2 + i * 0.5) % 1) * (w + 80) + 40;
        final by = h * (0.38 + 0.08 * i) + sin(time * twoPi * 6 + i * 2) * 10;
        final flap = sin(time * twoPi * 50 + i) * 5;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(bx, by), width: 6, height: 4),
          bp,
        );
        canvas.drawPath(
          Path()
            ..moveTo(bx - 2, by)
            ..quadraticBezierTo(bx - 8, by - 6 - flap, bx - 13, by - flap * 0.5)
            ..quadraticBezierTo(bx - 8, by - 1, bx - 2, by + 1)
            ..moveTo(bx + 2, by)
            ..quadraticBezierTo(bx + 8, by - 6 - flap, bx + 13, by - flap * 0.5)
            ..quadraticBezierTo(bx + 8, by - 1, bx + 2, by + 1),
          bp,
        );
      }
    }

    // ---------------- Vignette + elimination flash ----------------
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 0.95,
          colors: [Colors.transparent, Colors.black.withAlpha(95)],
          stops: const [0.55, 1],
        ).createShader(rect),
    );

    if (flash > 0) {
      canvas.drawRect(rect, _fill(_a(const Color(0xFFD32F2F), flash * 0.45)));
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => true;
}
