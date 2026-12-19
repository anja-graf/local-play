import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedDice extends StatefulWidget {
  final int? value;
  final bool rolling;

  const AnimatedDice({super.key, required this.value, this.rolling = false});

  @override
  State<AnimatedDice> createState() => _AnimatedDiceState();
}

class _AnimatedDiceState extends State<AnimatedDice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late Animation<double> _x;
  late Animation<double> _y;
  late Animation<double> _z;

  static const Map<int, List<double>> _restingAngles = {
    1: [math.pi / 2, 0, 0],
    2: [0, 0, 0],
    3: [0, 0, -math.pi / 2],
    4: [0, 0, math.pi / 2],
    5: [math.pi, 0, 0],
    6: [-math.pi / 2, 0, 0],
  };

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _setRestingPosition(widget.value ?? 2);

    if (widget.rolling) {
      _animateRoll();
    }
  }

  void _setRestingPosition(int value) {
    final angle = _restingAngles[value] ?? _restingAngles[2]!;

    _x = AlwaysStoppedAnimation(angle[0]);
    _y = AlwaysStoppedAnimation(angle[1]);
    _z = AlwaysStoppedAnimation(angle[2]);
  }

  void _animateRoll() {
    final target = _restingAngles[widget.value] ?? _restingAngles[2]!;

    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _x = Tween<double>(
      begin: target[0] + math.pi * 6,
      end: target[0],
    ).animate(curve);

    _y = Tween<double>(
      begin: target[1] - math.pi * 8,
      end: target[1],
    ).animate(curve);

    _z = Tween<double>(
      begin: target[2] + math.pi * 4,
      end: target[2],
    ).animate(curve);

    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant AnimatedDice oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value != oldWidget.value ||
        widget.rolling != oldWidget.rolling) {
      if (widget.rolling || widget.value != oldWidget.value) {
        _animateRoll();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 170,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final bounce = _controller.isAnimating
              ? math.sin(_controller.value * math.pi) * 12
              : 0.0;

          return Transform.translate(
            offset: Offset(0, -bounce),
            child: CustomPaint(
              painter: _DicePainter(
                rotationX: _x.value,
                rotationY: _y.value,
                rotationZ: _z.value,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Point3 {
  final double x;
  final double y;
  final double z;

  const _Point3(this.x, this.y, this.z);

  _Point3 operator +(_Point3 other) =>
      _Point3(x + other.x, y + other.y, z + other.z);

  _Point3 operator -(_Point3 other) =>
      _Point3(x - other.x, y - other.y, z - other.z);

  _Point3 operator *(double value) => _Point3(x * value, y * value, z * value);

  double get length => math.sqrt(x * x + y * y + z * z);

  _Point3 normalized() {
    final l = length;
    return l == 0 ? this : this * (1 / l);
  }
}

class _FaceData {
  final int nx;
  final int ny;
  final int nz;
  final int value;

  const _FaceData(this.nx, this.ny, this.nz, this.value);
}

class _DicePainter extends CustomPainter {
  final double rotationX;
  final double rotationY;
  final double rotationZ;

  _DicePainter({
    required this.rotationX,
    required this.rotationY,
    required this.rotationZ,
  });

  static const double half = 1.0;
  static const double bevel = 0.19;
  static const int divisions = 12;

  static const Color ivory = Color(0xFFF4E8CE);
  static const Color pipColor = Color(0xFF17130E);

  static const List<_FaceData> faces = [
    _FaceData(0, 0, 1, 1),
    _FaceData(0, 0, -1, 6),
    _FaceData(1, 0, 0, 3),
    _FaceData(-1, 0, 0, 4),
    _FaceData(0, 1, 0, 2),
    _FaceData(0, -1, 0, 5),
  ];

  _Point3 _roundedPoint(_Point3 p) {
    final inner = half - bevel;

    final q = _Point3(
      p.x.clamp(-inner, inner).toDouble(),
      p.y.clamp(-inner, inner).toDouble(),
      p.z.clamp(-inner, inner).toDouble(),
    );

    final delta = p - q;

    return delta.length == 0 ? p : q + delta.normalized() * bevel;
  }

  _Point3 _rotate(_Point3 p) {
    final cx = math.cos(rotationX);
    final sx = math.sin(rotationX);
    final cy = math.cos(rotationY);
    final sy = math.sin(rotationY);
    final cz = math.cos(rotationZ);
    final sz = math.sin(rotationZ);

    final y1 = p.y * cx - p.z * sx;
    final z1 = p.y * sx + p.z * cx;

    final x2 = p.x * cy + z1 * sy;
    final z2 = -p.x * sy + z1 * cy;

    return _Point3(x2 * cz - y1 * sz, x2 * sz + y1 * cz, z2);
  }

  Offset _project(_Point3 point, Size size) {
    final p = _rotate(point);
    const camera = 5.0;
    const scale = 52.0;

    final perspective = camera / (camera - p.z);

    return Offset(
      size.width / 2 + p.x * scale * perspective,
      size.height / 2 - p.y * scale * perspective,
    );
  }

  _Point3 _facePoint(_FaceData face, double u, double v) {
    if (face.nx != 0) {
      return _roundedPoint(_Point3(face.nx * half, u, v));
    }

    if (face.ny != 0) {
      return _roundedPoint(_Point3(u, face.ny * half, v));
    }

    return _roundedPoint(_Point3(u, v, face.nz * half));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2 + 47),
        width: 100,
        height: 22,
      ),
      shadow,
    );

    final visibleFaces =
        faces
            .map((face) {
              final normal = _rotate(
                _Point3(
                  face.nx.toDouble(),
                  face.ny.toDouble(),
                  face.nz.toDouble(),
                ),
              );

              final center = _rotate(_facePoint(face, 0, 0));

              return (face: face, normal: normal, depth: center.z);
            })
            .where((item) => item.normal.z > 0)
            .toList()
          ..sort((a, b) => a.depth.compareTo(b.depth));

    for (final item in visibleFaces) {
      final face = item.face;
      final path = Path();

      bool hasStarted = false;

      void addPoint(double u, double v) {
        final point = _project(_facePoint(face, u, v), size);

        if (!hasStarted) {
          path.moveTo(point.dx, point.dy);
          hasStarted = true;
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }

      for (int i = 0; i <= divisions; i++) {
        final t = -half + 2 * half * i / divisions;
        addPoint(t, -half);
      }

      for (int i = 1; i <= divisions; i++) {
        final t = -half + 2 * half * i / divisions;
        addPoint(half, t);
      }

      for (int i = 1; i <= divisions; i++) {
        final t = half - 2 * half * i / divisions;
        addPoint(t, half);
      }

      for (int i = 1; i < divisions; i++) {
        final t = half - 2 * half * i / divisions;
        addPoint(-half, t);
      }

      path.close();

      final lighting = (0.72 + item.normal.z * 0.28).clamp(0.35, 1.0);

      canvas.drawPath(
        path,
        Paint()
          ..color = Color.lerp(const Color(0xFFBDAF91), ivory, lighting)!
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF17130E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true,
      );
    }

    for (final face in faces) {
      _drawPips(canvas, size, face);
    }
  }

  void _drawPips(Canvas canvas, Size size, _FaceData face) {
    const patterns = {
      1: [4],
      2: [0, 8],
      3: [0, 4, 8],
      4: [0, 2, 6, 8],
      5: [0, 2, 4, 6, 8],
      6: [0, 2, 3, 5, 6, 8],
    };

    final normal = _rotate(
      _Point3(face.nx.toDouble(), face.ny.toDouble(), face.nz.toDouble()),
    );

    if (normal.z <= 0.15) return;

    for (final index in patterns[face.value]!) {
      final column = index % 3;
      final row = index ~/ 3;

      final u = (column - 1) * 0.43;
      final v = (1 - row) * 0.43;

      final point = _facePoint(face, u, v);
      final position = _project(point, size);

      final light = (0.65 + 0.35 * normal.z).clamp(0.35, 1.0);

      canvas.drawCircle(
        position,
        5.2,
        Paint()..color = pipColor.withValues(alpha: light),
      );

      canvas.drawCircle(
        position.translate(-1.3, -1.4),
        1.4,
        Paint()..color = Colors.white.withValues(alpha: 0.18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DicePainter oldDelegate) {
    return rotationX != oldDelegate.rotationX ||
        rotationY != oldDelegate.rotationY ||
        rotationZ != oldDelegate.rotationZ;
  }
}
