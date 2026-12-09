import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/game/game_model.dart';

class LudoView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;
  const LudoView({super.key, required this.view, required this.onAction});

  @override
  State<LudoView> createState() => _LudoViewState();
}

class _LudoViewState extends State<LudoView> with TickerProviderStateMixin {
  /// Pause before each bot move so every step can be followed.
  static const Duration _botDelay = Duration(milliseconds: 1200);

  /// Biggest the board may get, so it never fills the whole screen.
  static const double _maxBoard = 380;

  Timer? _botTimer;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  late final AnimationController _diceAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  // --------------------------------------------------
  // LIFECYCLE
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();
    _scheduleBotStep();
  }

  @override
  void didUpdateWidget(covariant LudoView oldWidget) {
    super.didUpdateWidget(oldWidget);

    final oldRolls = oldWidget.view.gameData['rolls'];
    final newRolls = widget.view.gameData['rolls'];

    if (newRolls != oldRolls) {
      HapticFeedback.selectionClick();
      _diceAnim.forward(from: 0);
    }

    if (oldWidget.view.version != widget.view.version ||
        _botTimer?.isActive != true) {
      _scheduleBotStep();
    }
  }

  @override
  void dispose() {
    _botTimer?.cancel();
    _pulse.dispose();
    _diceAnim.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // HELPERS
  // --------------------------------------------------

  bool get _finished => widget.view.phase == GamePhase.finished;

  ActionView? _action(String id) {
    for (final a in widget.view.actions) {
      if (a.id == id) return a;
    }
    return null;
  }

  ActionView? get _botStep => _action('bot_step');

  bool get _botThinking => !_finished && _botStep != null;

  void _scheduleBotStep() {
    _botTimer?.cancel();
    _botTimer = null;

    if (_finished || _botStep == null) return;

    _botTimer = Timer(_botDelay, () {
      if (!mounted) return;
      final step = _botStep;
      if (step == null) return;
      widget.onAction(step.toAction(const <String>[]));
    });
  }

  void _do(ActionView action) {
    widget.onAction(action.toAction(const <String>[]));
  }

  // --------------------------------------------------
  // DICE
  // --------------------------------------------------

  Widget _dice() {
    final data = widget.view.gameData;
    final value = data['dice'] as int?;
    final turn = data['turn'] as int? ?? 0;
    final players = widget.view.players;
    final roll = _action('roll');

    final tint = turn < players.length ? _colorOfTurn(turn) : Colors.white;

    return GestureDetector(
      onTap: roll == null ? null : () => _do(roll),
      child: AnimatedBuilder(
        animation: Listenable.merge([_diceAnim, _pulse]),
        builder: (context, _) {
          final rolling = _diceAnim.isAnimating;

          // While rolling, flick through random-looking faces.
          final shown = rolling
              ? ((_diceAnim.value * 12).floor() * 5 + 3) % 6 + 1
              : value;

          final glow = roll != null ? _pulse.value : 0.0;

          return Transform.rotate(
            angle: rolling ? sin(_diceAnim.value * pi * 6) * 0.35 : 0,
            child: Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tint, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withAlpha((60 + 160 * glow).round()),
                    blurRadius: roll != null ? 6 + 14 * glow : 3,
                    spreadRadius: roll != null ? 1 + 3 * glow : 0,
                  ),
                ],
              ),
              child: shown == null
                  ? const Center(
                      child: Text('?',
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                    )
                  : _pips(shown),
            ),
          );
        },
      ),
    );
  }

  Color _colorOfTurn(int turn) {
    // Colours of the pieces match the player order.
    final pieces = (widget.view.gameData['pieces'] as List? ?? []).cast<Map>();
    for (final p in pieces) {
      if ((p['id'] as int) ~/ 4 == turn) return Color(p['color'] as int);
    }
    return Colors.grey;
  }

  Widget _pips(int n) {
    // Positions on a 3x3 grid.
    const layouts = <int, List<int>>{
      1: [4],
      2: [0, 8],
      3: [0, 4, 8],
      4: [0, 2, 6, 8],
      5: [0, 2, 4, 6, 8],
      6: [0, 2, 3, 5, 6, 8],
    };
    final on = layouts[n] ?? const <int>[];

    return GridView.count(
      crossAxisCount: 3,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        for (var i = 0; i < 9; i++)
          Center(
            child: on.contains(i)
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.black87,
                      shape: BoxShape.circle,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  // --------------------------------------------------
  // BOARD
  // --------------------------------------------------

  Widget _board(double boardSide) {
    final data = widget.view.gameData;
    final size = data['size'] as int? ?? 15;
    final cells = List<int>.from(data['cells'] as List? ?? []);
    final pieces = (data['pieces'] as List? ?? []).cast<Map>();

    if (cells.length != size * size) return const SizedBox.shrink();

    final cell = boardSide / size;

    // Group pieces that share a cell so they can sit side by side.
    final groups = <int, List<Map>>{};
    for (final p in pieces) {
      if (p['finished'] == true) continue;
      final key = (p['row'] as int) * size + (p['col'] as int);
      (groups[key] ??= []).add(p);
    }

    final movable = {
      for (final a in widget.view.actions)
        if (a.id.startsWith('move_')) a.id: a,
    };

    final pieceWidgets = <Widget>[];

    for (final entry in groups.entries) {
      final row = entry.key ~/ size;
      final col = entry.key % size;
      final group = entry.value;
      final k = group.length == 1 ? 1 : (group.length <= 4 ? 2 : 3);
      final pieceSize = cell / k * (k == 1 ? 0.85 : 0.92);

      for (var idx = 0; idx < group.length; idx++) {
        final p = group[idx];
        final id = p['id'] as int;
        final action = movable['move_$id'];

        final left = col * cell +
            (cell - k * pieceSize) / 2 +
            (idx % k) * pieceSize;
        final top = row * cell +
            (cell - k * pieceSize) / 2 +
            (idx ~/ k) * pieceSize;

        pieceWidgets.add(
          AnimatedPositioned(
            key: ValueKey('piece_$id'),
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeInOut,
            left: left,
            top: top,
            width: pieceSize,
            height: pieceSize,
            child: GestureDetector(
              onTap: action == null ? null : () => _do(action),
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final glow = action != null ? _pulse.value : 0.0;
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(p['color'] as int),
                      border: Border.all(
                        color: action != null ? Colors.white : Colors.black54,
                        width: action != null ? 2 : 0.7,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: action != null
                              ? Colors.amber
                                  .withAlpha((90 + 165 * glow).round())
                              : Colors.black38,
                          blurRadius: action != null ? 4 + 8 * glow : 2,
                          spreadRadius: action != null ? 1 + 2 * glow : 0,
                          offset: action != null
                              ? Offset.zero
                              : const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Text(
                          '${p['number']}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      }
    }

    return Container(
      width: boardSide,
      height: boardSide,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          children: [
            for (var i = 0; i < cells.length; i++)
              Positioned(
                left: (i % size) * cell,
                top: (i ~/ size) * cell,
                width: cell,
                height: cell,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(cells[i]),
                    border: Border.all(
                      color: const Color(0x33707070),
                      width: .5,
                    ),
                  ),
                ),
              ),
            ...pieceWidgets,
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PLAYERS, LOG, BUTTONS
  // --------------------------------------------------

  Widget _players() {
    final view = widget.view;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        for (var i = 0; i < view.players.length; i++)
          Builder(builder: (context) {
            final p = view.players[i];
            final color = _colorOfTurn(i);

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.turn ? color.withAlpha(60) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: p.turn ? color : Colors.grey.shade400,
                  width: p.turn ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${p.turn ? '▶ ' : ''}${p.name}'
                    '${p.id == view.you ? ' (you)' : ''}'
                    '${p.bot ? ' 🤖' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: p.turn ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    p.note.split('·').last.trim(),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _logBox() {
    final log = (widget.view.gameData['log'] as List? ?? []).cast<String>();
    if (log.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < log.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Text(
                log[i],
                style: TextStyle(
                  fontSize: 12,
                  color: i == log.length - 1 ? null : Colors.grey,
                  fontWeight:
                      i == log.length - 1 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buttons() {
    final shown = [
      for (final a in widget.view.actions)
        if (a.id != 'bot_step') a,
    ];

    if (shown.isEmpty) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in shown)
          FilledButton(
            onPressed: () => _do(a),
            child: Text(a.label),
          ),
      ],
    );
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final screen = MediaQuery.of(context).size;

    return LayoutBuilder(
      builder: (context, constraints) {
        // The board is limited by width, by a maximum, and by screen height.
        final board = [
          constraints.maxWidth,
          _maxBoard,
          screen.height * 0.5,
        ].reduce(min);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_botThinking) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    view.status,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _players(),
            const SizedBox(height: 12),
            Center(child: _board(board)),
            const SizedBox(height: 14),
            Center(child: _dice()),
            if (_action('roll') != null)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Tap the dice to roll',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              )
            else if (view.actions.any((a) => a.id.startsWith('move_')))
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Tap a glowing piece to move it',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 10),
            _buttons(),
            const SizedBox(height: 10),
            _logBox(),
          ],
        );
      },
    );
  }
}