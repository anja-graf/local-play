import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/game/models/game_type.dart';
import '../gallery_details.dart';

/// Original, game-inspired vector illustrations drawn on-device.
/// No external artwork, network requests or additional assets are required.
class GameArtwork extends StatelessWidget {
  const GameArtwork({super.key, required this.type});
  final GameType type;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _GameArtworkPainter(type),
      child: const SizedBox.expand(),
    ),
  );
}

class _GameArtworkPainter extends CustomPainter {
  _GameArtworkPainter(this.type);
  final GameType type;

  static const ivory = Color(0xfffff5df);
  static const ink = Color(0xff273b36);

  // One size-independent display list per game. GalleryDetails uses fixed
  // colours, so the same motif can be reused by the gallery and the lobby.
  // The cache is bounded by the number of GameType values.
  static final _motifs = <GameType, ui.Picture>{};

  ui.Picture _recordMotif() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paintMotif(canvas);
    return recorder.endRecording();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final details = GalleryDetails.forType(type);
    final bounds = Offset.zero & size;
    final backgroundColors = type == GameType.explodingKittens
        ? const [Color(0xff762921), Color(0xffc64a2c), Color(0xff8e2b23)]
        : [details.background, details.secondary, details.background];
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: backgroundColors,
        ).createShader(bounds),
    );
    canvas.save();
    canvas.clipRect(bounds);
    // Scale a centered, symmetric illustration without stretching it.
    final scale = math.min(size.width / 245, size.height / 142);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.drawPicture(_motifs.putIfAbsent(type, _recordMotif));
    canvas.restore();
  }

  void _paintMotif(Canvas canvas) {
    final details = GalleryDetails.forType(type);
    final wash = Paint()
      ..color = details.accent.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final radius in [51.0, 68.0, 87.0, 109.0]) {
      canvas.drawCircle(Offset.zero, radius, wash);
    }
    for (final side in [-1, 1]) {
      for (var i = 0; i < 3; i++) {
        final x = side * (91.0 + 17 * i);
        _diamond(
          canvas,
          Offset(x, i.isEven ? -27 : 26),
          3 + i.toDouble(),
          details.accent.withValues(alpha: .33),
        );
      }
    }
    switch (type) {
      case GameType.freePlay:
        // Four classic suits in a symmetric card fan.
        canvas.save();
        canvas.scale(.95);
        _card(canvas, -67.5, 5, -.27, ivory, '♣', ink);
        _card(canvas, 67.5, 5, .27, ivory, '♥', const Color(0xffb64e52));
        _card(canvas, -22.5, -5, -.09, ivory, '♦', const Color(0xffb64e52));
        _card(canvas, 22.5, -5, .09, ivory, '♠', ink);
        canvas.restore();
        break;
      case GameType.president:
        // A pair of twos: the highest pair in our President rules.
        canvas.save();
        canvas.translate(0, -33);
        canvas.scale(.60);
        _crown(canvas, details.accent);
        canvas.restore();

        canvas.save();
        canvas.translate(0, 23);
        canvas.scale(.80);
        _card(canvas, -38, 0, -.18, ivory, '2', ink, suit: '♠');
        _card(
          canvas,
          38,
          0,
          .18,
          ivory,
          '2',
          const Color(0xffb64e52),
          suit: '♥',
        );
        canvas.restore();
        break;
      case GameType.blackjack:
        _card(canvas, -28, 0, -.22, ivory, 'A', ink, suit: '♠');
        _card(canvas, 28, 0, .22, ivory, 'K', ink, suit: '♣');
        canvas.drawCircle(
          const Offset(0, 38),
          22,
          Paint()..color = details.accent,
        );
        canvas.drawCircle(
          const Offset(0, 38),
          17,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = ink,
        );
        _text(canvas, '21', const Offset(0, 38), 18, ink);
        break;

      case GameType.poker:
        // Royal flush in hearts, with the original chips in front.
        const heartRed = Color(0xffb64e52);
        _card(canvas, -76, -8, -.24, ivory, '10', heartRed, suit: '♥');
        _card(canvas, -38, -15, -.12, ivory, 'J', heartRed, suit: '♥');
        _card(canvas, 0, -18, 0, ivory, 'Q', heartRed, suit: '♥');
        _card(canvas, 38, -15, .12, ivory, 'K', heartRed, suit: '♥');
        _card(canvas, 76, -8, .24, ivory, 'A', heartRed, suit: '♥');
        for (final (x, y, color) in <(double, double, Color)>[
          (-29, 34, const Color(0xffb64e52)),
          (29, 34, const Color(0xff397bad)),
          (0, 42, details.accent),
        ]) {
          final at = Offset(x, y);
          canvas.drawCircle(
            at + const Offset(1, 3),
            20,
            Paint()..color = Colors.black38,
          );
          canvas.drawCircle(at, 20, Paint()..color = color);
          canvas.drawCircle(
            at,
            15,
            Paint()
              ..color = ivory
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );
          for (var i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            final v = Offset(math.cos(a), math.sin(a));
            canvas.drawLine(
              at + v * 16,
              at + v * 20,
              Paint()
                ..color = ivory
                ..strokeWidth = 3.5,
            );
          }
        }
        break;
      case GameType.werewolf:
        _wolf(canvas, details.accent);
        break;
      case GameType.uno:
        _uno(canvas);
        break;
      case GameType.ludo:
        _ludo(canvas);
        break;
      case GameType.explodingKittens:
        _cat(canvas, details.accent);
        break;
    }
  }

  void _text(Canvas c, String text, Offset at, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(c, at - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  void _diamond(Canvas c, Offset at, double r, Color color) {
    final p = Path()
      ..moveTo(at.dx, at.dy - r)
      ..lineTo(at.dx + r, at.dy)
      ..lineTo(at.dx, at.dy + r)
      ..lineTo(at.dx - r, at.dy)
      ..close();
    c.drawPath(p, Paint()..color = color);
  }

  void _card(
    Canvas c,
    double x,
    double y,
    double angle,
    Color bg,
    String label,
    Color fg, {
    String? suit,
  }) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-26, -39, 52, 78),
      const Radius.circular(9),
    );
    // Soft ambient shadow
    c.drawRRect(
      card.shift(const Offset(1, 4)),
      Paint()
        ..color = Colors.black.withValues(alpha: .25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Contact shadow
    c.drawRRect(
      card.shift(const Offset(1, 1.5)),
      Paint()
        ..color = Colors.black.withValues(alpha: .20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );
    c.drawRRect(card, Paint()..color = bg);
    c.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ivory.withValues(alpha: .8),
    );
    _text(c, label, Offset(0, suit == null ? 0 : -5), 33, fg);
    if (suit != null) _text(c, suit, const Offset(0, 20), 15, fg);
    c.restore();
  }

  void _crown(Canvas c, Color color) {
    final p = Path()
      ..moveTo(-39, -25)
      ..lineTo(-18, -12)
      ..lineTo(0, -42)
      ..lineTo(18, -12)
      ..lineTo(39, -25)
      ..lineTo(29, 17)
      ..lineTo(-29, 17)
      ..close();
    c.drawPath(p.shift(const Offset(1, 4)), Paint()..color = Colors.black38);
    c.drawPath(p, Paint()..color = color);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-29, 21, 58, 8),
        const Radius.circular(3),
      ),
      Paint()..color = color,
    );
    _diamond(c, const Offset(0, -7), 7, const Color(0xff784c65));
  }

  // The familiar red, yellow and black wordmark treatment, combined with
  // the existing card-fan motif rather than a photograph of the game box.
  void _uno(Canvas c) {
    const red = Color(0xffd72e36);
    const yellow = Color(0xffffd641);
    const black = Color(0xff202126);
    _card(c, -54, 6, -.36, const Color(0xff31965c), '', ivory);
    _card(c, 54, 6, .36, const Color(0xff307fc2), '', ivory);
    _card(c, -18, -5, -.12, yellow, '', black);
    _card(c, 18, -5, .12, red, '', ivory);
    c.save();
    c.rotate(-.27);
    final oval = Rect.fromCenter(center: Offset.zero, width: 148, height: 67);
    c.drawOval(oval.shift(const Offset(2, 5)), Paint()..color = Colors.black38);
    c.drawOval(oval, Paint()..color = black);
    c.drawOval(oval.deflate(4), Paint()..color = red);
    c.drawOval(
      oval,
      Paint()
        ..color = ivory
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    const style = TextStyle(
      fontSize: 41,
      fontWeight: FontWeight.w900,
      fontStyle: FontStyle.italic,
      letterSpacing: -1.5,
      height: 1,
    );
    void lettering(TextStyle textStyle, Offset offset) {
      final painter = TextPainter(
        text: TextSpan(text: 'UNO', style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(c, offset - Offset(painter.width / 2, painter.height / 2));
      painter.dispose();
    }

    lettering(style.copyWith(color: black), const Offset(2, 3));
    lettering(
      style.copyWith(
        foreground: Paint()
          ..color = ivory
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeJoin = StrokeJoin.round,
      ),
      Offset.zero,
    );
    lettering(
      style.copyWith(
        foreground: Paint()
          ..color = black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      ),
      Offset.zero,
    );
    lettering(style.copyWith(color: yellow), Offset.zero);
    c.restore();
  }

  // A circular, four-limbed werewolf emblem: the curved silhouette and
  // warm red/black palette evoke the familiar social-deduction game motif.
  void _wolf(Canvas c, Color moon) {
    const shadow = Color(0xff17242b);
    const red = Color(0xffb6473d);
    c.drawCircle(
      Offset.zero,
      56,
      Paint()..color = shadow.withValues(alpha: .38),
    );
    c.drawCircle(Offset.zero, 52, Paint()..color = red);
    c.drawCircle(
      Offset.zero,
      52,
      Paint()
        ..color = moon.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    // Four curved, clawed limbs form a rotationally symmetric silhouette.
    final limb = Path()
      ..moveTo(-9, -19)
      ..cubicTo(5, -34, 24, -45, 37, -43)
      ..quadraticBezierTo(44, -43, 48, -39)
      ..lineTo(35, -37)
      ..lineTo(46, -33)
      ..lineTo(32, -31)
      ..lineTo(43, -26)
      ..lineTo(28, -26)
      ..lineTo(37, -19)
      ..lineTo(22, -21)
      ..quadraticBezierTo(17, -8, 24, 5)
      ..quadraticBezierTo(5, 1, -9, -19)
      ..close();
    for (var i = 0; i < 4; i++) {
      c.save();
      c.rotate(i * math.pi / 2);
      c.drawPath(limb, Paint()..color = shadow);
      c.restore();
    }
    c.drawOval(const Rect.fromLTWH(-30, -29, 60, 58), Paint()..color = shadow);
    // Original angular profile, with a long muzzle and small red eye.
    final head = Path()
      ..moveTo(18, -24)
      ..lineTo(7, -15)
      ..lineTo(-4, -29)
      ..lineTo(-7, -10)
      ..quadraticBezierTo(-16, -4, -21, 1)
      ..lineTo(-34, 8)
      ..lineTo(-31, 14)
      ..lineTo(-14, 11)
      ..lineTo(-27, 21)
      ..quadraticBezierTo(-14, 26, 4, 14)
      ..quadraticBezierTo(21, 4, 18, -24)
      ..close();
    c.drawPath(head, Paint()..color = moon);
    c.drawPath(
      Path()
        ..moveTo(-32, 8)
        ..lineTo(-27, 6)
        ..lineTo(-26, 10)
        ..lineTo(-31, 12)
        ..close(),
      Paint()..color = shadow,
    );
    for (var i = 0; i < 4; i++) {
      final x = -24.0 + i * 4;
      final y = 12.0 - i * .8;
      c.drawPath(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + 3, y - .5)
          ..lineTo(x + 1.5, y + 3)
          ..close(),
        Paint()..color = shadow,
      );
    }
    c.save();
    c.translate(0, -5);
    c.rotate(-.40);
    c.drawOval(const Rect.fromLTWH(-8, -4, 16, 8), Paint()..color = shadow);
    c.drawOval(const Rect.fromLTWH(-5, -2, 10, 4), Paint()..color = red);
    c.drawCircle(Offset.zero, 1.6, Paint()..color = shadow);
    c.restore();
  }

  // Recognisable four-colour board, cross-shaped track and a central die.
  void _ludo(Canvas c) {
    const red = Color(0xffd94e54);
    const green = Color(0xff75b84a);
    const blue = Color(0xff3a94ce);
    const yellow = Color(0xffedba38);
    const palette = [green, yellow, red, blue];
    final board = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-56, -56, 112, 112),
      const Radius.circular(12),
    );
    c.drawRRect(
      board.shift(const Offset(2, 4)),
      Paint()..color = Colors.black38,
    );
    c.save();
    c.clipRRect(board);
    c.drawRRect(board, Paint()..color = ivory);
    const cell = 7.0;
    const origin = -52.5;
    final lines = Paint()
      ..color = ink.withValues(alpha: .30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .55;
    // Standard 15-by-15 layout: 6-by-6 homes and 3-cell-wide tracks.
    for (var row = 0; row < 15; row++) {
      for (var col = 0; col < 15; col++) {
        final cross = (row >= 6 && row <= 8) || (col >= 6 && col <= 8);
        if (!cross || (row >= 6 && row <= 8 && col >= 6 && col <= 8)) continue;
        final rect = Rect.fromLTWH(
          origin + col * cell,
          origin + row * cell,
          cell,
          cell,
        );
        Color? fill;
        if (row == 7 && col >= 1 && col <= 5) fill = red;
        if (row == 7 && col >= 9 && col <= 13) fill = yellow;
        if (col == 7 && row >= 1 && row <= 5) fill = green;
        if (col == 7 && row >= 9 && row <= 13) fill = blue;
        if (fill != null) c.drawRect(rect, Paint()..color = fill);
        c.drawRect(rect, lines);
      }
    }
    for (var i = 0; i < 4; i++) {
      final x = i.isEven ? -52.5 : 10.5;
      final y = i < 2 ? -52.5 : 10.5;
      final color = palette[i];
      c.drawRect(Rect.fromLTWH(x, y, 42, 42), Paint()..color = color);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 5, y + 5, 32, 32),
          const Radius.circular(6),
        ),
        Paint()..color = ivory,
      );
      for (final dx in [13.0, 29.0]) {
        for (final dy in [13.0, 29.0]) {
          final at = Offset(x + dx, y + dy);
          c.drawOval(
            Rect.fromCenter(
              center: at + const Offset(0, 3),
              width: 10,
              height: 5,
            ),
            Paint()..color = color,
          );
          c.drawCircle(at - const Offset(0, 2), 3.8, Paint()..color = color);
          c.drawCircle(
            at - const Offset(1, 3),
            1.25,
            Paint()..color = Colors.white.withValues(alpha: .65),
          );
        }
      }
    }
    const corners = [
      Offset(-10.5, -10.5),
      Offset(10.5, -10.5),
      Offset(10.5, 10.5),
      Offset(-10.5, 10.5),
    ];
    const centerColors = [green, yellow, blue, red];
    for (var i = 0; i < 4; i++) {
      c.drawPath(
        Path()
          ..moveTo(corners[i].dx, corners[i].dy)
          ..lineTo(corners[(i + 1) % 4].dx, corners[(i + 1) % 4].dy)
          ..lineTo(0, 0)
          ..close(),
        Paint()..color = centerColors[i],
      );
    }
    c.restore();
    c.drawRRect(
      board,
      Paint()
        ..color = const Color(0xff698ba6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    c.save();
    c.rotate(-.25);
    final die = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -18, 36, 36),
      const Radius.circular(7),
    );
    c.drawRRect(die.shift(const Offset(2, 4)), Paint()..color = Colors.black38);
    c.drawRRect(die, Paint()..color = ivory);
    c.drawRRect(
      die,
      Paint()
        ..color = ink.withValues(alpha: .25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    for (final point in [
      const Offset(-10, -10),
      const Offset(10, -10),
      const Offset(-10, 0),
      const Offset(10, 0),
      const Offset(-10, 10),
      const Offset(10, 10),
    ]) {
      c.drawCircle(point, 3.1, Paint()..color = ink);
    }
    c.restore();
  }

  void _cat(Canvas c, Color accent) {
    const catBlack = Color(0xff211d24);
    const fireRed = Color(0xffed532b);
    const fireOrange = Color(0xffff9635);
    const fireYellow = Color(0xffffd65b);

    // Soft glow, without obscuring the shared background pattern.
    c.drawCircle(
      Offset.zero,
      68,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x55ffb347), Color(0x00ffb347)],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 68)),
    );

    // Mirrored flames frame the kitten without covering its face.
    for (final side in [-1, 1]) {
      c.save();
      c.scale(side.toDouble(), 1);
      final outer = Path()
        ..moveTo(30, 43)
        ..cubicTo(18, 30, 39, 15, 40, -2)
        ..quadraticBezierTo(50, 5, 49, 17)
        ..cubicTo(65, 4, 67, -16, 61, -32)
        ..cubicTo(87, -17, 81, 3, 80, 10)
        ..quadraticBezierTo(89, 3, 91, -6)
        ..cubicTo(105, 18, 85, 47, 68, 51)
        ..quadraticBezierTo(45, 59, 30, 43)
        ..close();
      c.drawPath(
        outer,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [fireRed, fireOrange, fireYellow],
          ).createShader(const Rect.fromLTWH(25, -32, 75, 88)),
      );
      final inner = Path()
        ..moveTo(47, 45)
        ..cubicTo(37, 34, 57, 25, 57, 13)
        ..quadraticBezierTo(65, 20, 64, 30)
        ..quadraticBezierTo(80, 18, 76, 5)
        ..cubicTo(94, 29, 77, 48, 65, 50)
        ..quadraticBezierTo(54, 53, 47, 45)
        ..close();
      c.drawPath(inner, Paint()..color = fireYellow);
      _diamond(c, const Offset(87, -25), 3.5, fireYellow);
      c.drawCircle(const Offset(52, -38), 2.3, Paint()..color = accent);
      c.drawCircle(const Offset(99, 13), 2, Paint()..color = fireOrange);
      c.restore();
    }

    // A genuinely round head, with small symmetrical pointed ears.
    const headCenter = Offset(0, 7);
    const headRadius = 38.0;
    final headPaint = Paint()..color = catBlack;
    c.drawCircle(
      headCenter + const Offset(0, 3),
      headRadius,
      Paint()..color = Colors.black26,
    );
    for (final side in [-1, 1]) {
      c.save();
      c.scale(side.toDouble(), 1);
      final ear = Path()
        ..moveTo(8, -25)
        ..lineTo(29, -48)
        ..quadraticBezierTo(32, -51, 33, -46)
        ..lineTo(36, -10)
        ..close();
      c.drawPath(ear, headPaint);
      final innerEar = Path()
        ..moveTo(17, -25)
        ..lineTo(27, -39)
        ..lineTo(29, -18)
        ..close();
      c.drawPath(innerEar, Paint()..color = const Color(0xffa45a52));
      c.restore();
    }
    c.drawCircle(headCenter, headRadius, headPaint);

    // Wide eyes, tiny nose and a friendly, symmetric expression.
    final whiskerPaint = Paint()
      ..color = ivory.withValues(alpha: .88)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final side in [-1, 1]) {
      final eye = Offset(side * 15.0, 1);
      c.drawCircle(eye, 10, Paint()..color = fireYellow);
      c.drawCircle(eye, 5.2, headPaint);
      c.drawCircle(eye + const Offset(-2, -2), 1.8, Paint()..color = ivory);
      c.drawLine(
        Offset(side * 24.0, 17),
        Offset(side * 38.0, 13),
        whiskerPaint,
      );
      c.drawLine(
        Offset(side * 24.0, 21),
        Offset(side * 38.0, 24),
        whiskerPaint,
      );
    }
    _diamond(c, const Offset(0, 13), 4, const Color(0xffee927e));
    c.drawPath(
      Path()
        ..moveTo(0, 17)
        ..quadraticBezierTo(-3, 25, -9, 21)
        ..moveTo(0, 17)
        ..quadraticBezierTo(3, 25, 9, 21),
      whiskerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GameArtworkPainter oldDelegate) =>
      oldDelegate.type != type;
}
