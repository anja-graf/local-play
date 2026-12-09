import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ludo/flutter_ludo.dart' as ludo;
import '../../../../core/game/game_model.dart';

class LudoView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;
  const LudoView({super.key, required this.view, required this.onAction});

  @override
  State<LudoView> createState() => _LudoViewState();
}

class _LudoViewState extends State<LudoView> with TickerProviderStateMixin {
  Timer? _timer;

  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800))
    ..repeat(reverse: true);

  late final _spin = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 700));

  GameViewState get _v => widget.view;

  ActionView? _action(String id) {
    for (final a in _v.actions) {
      if (a.id == id) return a;
    }
    return null;
  }

  void _do(ActionView a) {
    HapticFeedback.selectionClick();
    widget.onAction(a.toAction(const <String>[]));
  }

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant LudoView old) {
    super.didUpdateWidget(old);
    _feedback(old.view);
    if (old.view.version != _v.version || _timer?.isActive != true) _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  /// Dice animation and haptics when something new happened.
  void _feedback(GameViewState old) {
    if (old.gameData['rolls'] != _v.gameData['rolls']) {
      _spin.forward(from: 0);
    }

    final oldLog = (old.gameData['log'] as List? ?? []);
    final log = (_v.gameData['log'] as List? ?? []);
    if (log.isEmpty || (oldLog.isNotEmpty && oldLog.last == log.last)) return;

    final text = '${log.last}';
    if (text.contains('captured')) {
      HapticFeedback.heavyImpact();
    } else if (text.contains('home')) {
      HapticFeedback.mediumImpact();
    } else if (text.contains('rolled')) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  /// Bots move one step at a time, with a pause so you can follow.
  void _schedule() {
    _timer?.cancel();
    if (_v.phase == GamePhase.finished || _action('bot_step') == null) return;
    _timer = Timer(const Duration(milliseconds: 1200), () {
      final step = mounted ? _action('bot_step') : null;
      if (step != null) widget.onAction(step.toAction(const <String>[]));
    });
  }

  Color _colorOf(int player) {
    for (final p in (_v.gameData['pieces'] as List? ?? []).cast<Map>()) {
      if ((p['id'] as int) ~/ 4 == player) return Color(p['color'] as int);
    }
    return Colors.grey;
  }

  Widget _board(double side) {
    final d = _v.gameData;
    final n = d['size'] as int? ?? 15;
    final cells = List<int>.from(d['cells'] as List? ?? []);
    if (cells.length != n * n) return const SizedBox.shrink();

    final c = side / n;
    final moves = {
      for (final a in _v.actions)
        if (a.id.startsWith('move_')) a.id: a,
    };

    // Pieces on the same cell are shifted a little so all stay visible.
    final seen = <int, int>{};
    final tokens = <Widget>[];
    for (final p in (d['pieces'] as List? ?? []).cast<Map>()) {
      if (p['finished'] == true) continue;
      final row = p['row'] as int, col = p['col'] as int;
      final key = row * n + col;
      final k = seen[key] ?? 0;
      seen[key] = k + 1;
      final move = moves['move_${p['id']}'];

      tokens.add(AnimatedPositioned(
        key: ValueKey(p['id']),
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        left: col * c + k * c * 0.2,
        top: row * c + k * c * 0.2,
        width: c,
        height: c,
        child: GestureDetector(
          onTap: move == null ? null : () => _do(move),
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final glow = move != null ? _pulse.value : 0.0;
              return Transform.scale(
                scale: 1 + 0.12 * glow,
                child: Container(
                  margin: EdgeInsets.all(c * 0.08),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(p['color'] as int),
                    border: Border.all(
                      color: move != null ? Colors.amber : Colors.black54,
                      width: move != null ? 3 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: move != null
                            ? Colors.amber.withAlpha((80 + 170 * glow).round())
                            : Colors.black38,
                        blurRadius: move != null ? 4 + 8 * glow : 2,
                        spreadRadius: move != null ? 1 + 2 * glow : 0,
                      ),
                    ],
                  ),
                  child: FittedBox(
                    child: Text('${p['number']}',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            },
          ),
        ),
      ));
    }

    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 8)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(children: [
          for (var i = 0; i < cells.length; i++)
            Positioned(
              left: i % n * c,
              top: i ~/ n * c,
              width: c,
              height: c,
              child: ColoredBox(color: Color(cells[i])),
            ),
          ...tokens,
        ]),
      ),
    );
  }

  Widget _dice() {
    final d = _v.gameData;
    final roll = _action('roll');

    return GestureDetector(
      onTap: roll == null ? null : () => _do(roll),
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _pulse]),
        builder: (context, _) {
          final rolling = _spin.isAnimating;
          final t = _spin.value;

          // Tumble through random faces, then land with a small bounce.
          final shown = rolling
              ? ((t * 14).floor() * 5 + 3) % 6 + 1
              : d['dice'] as int?;
          final glow = roll != null ? _pulse.value : 0.0;

          return Transform.rotate(
            angle: rolling ? sin(t * pi * 6) * 0.5 * (1 - t) : 0,
            child: Transform.scale(
              scale: rolling ? 1 + 0.25 * sin(t * pi) : 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber
                          .withAlpha(roll != null ? (60 + 170 * glow).round() : 0),
                      blurRadius: 6 + 16 * glow,
                      spreadRadius: 1 + 3 * glow,
                    ),
                  ],
                ),
                child: ludo.LudoDiceFace(
                  value: shown,
                  color: _colorOf(d['turn'] as int? ?? 0),
                  size: 64,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final side = min(min(screen.width - 32, 360.0), screen.height * 0.5);
    final roll = _action('roll');
    final bot = _action('bot_step') != null;
    final log = (_v.gameData['log'] as List? ?? []).cast<String>();
    final buttons = [for (final a in _v.actions) if (a.id != 'bot_step') a];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (bot) ...[
          const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(_v.status,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
        ),
      ]),
      const SizedBox(height: 8),
      Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
        for (var i = 0; i < _v.players.length; i++)
          Chip(
            avatar: CircleAvatar(backgroundColor: _colorOf(i)),
            label: Text('${_v.players[i].turn ? '▶ ' : ''}${_v.players[i].name}'
                '${_v.players[i].id == _v.you ? ' (you)' : ''}'
                ' · ${_v.players[i].note.split('·').last.trim()}'),
          ),
      ]),
      const SizedBox(height: 12),
      Center(child: _board(side)),
      const SizedBox(height: 14),
      Center(child: _dice()),
      if (roll != null)
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text('Tap the dice to roll',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey)),
        ),
      const SizedBox(height: 8),
      Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
        for (final a in buttons)
          FilledButton(onPressed: () => _do(a), child: Text(a.label)),
      ]),
      const SizedBox(height: 8),
      for (final line in log.reversed.take(3))
        Text(line,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
    ]);
  }
}