import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/game/game_model.dart';
import '../../widgets/game_animation.dart';
import 'uno.dart';

/// Only renders the authenticated player's projection and emits TableActions.
/// GamePage owns the Scaffold, navigation and session subscription.
class UnoView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const UnoView({super.key, required this.view, required this.onAction});

  @override
  State<UnoView> createState() => _UnoViewState();
}

class _UnoViewState extends State<UnoView> {
  /// Pause before each bot move so every step can be followed.
  static const Duration _botDelay = Duration(milliseconds: 1500);

  String? selected;
  Timer? _botTimer;

  // --------------------------------------------------
  // LIFECYCLE / BOT TIMER
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();
    _scheduleBotStep();
  }

  @override
  void didUpdateWidget(covariant UnoView oldWidget) {
    super.didUpdateWidget(oldWidget);

    final versionChanged = oldWidget.view.version != widget.view.version;

    if (versionChanged ||
        !widget.view.hand.contains(selected) ||
        widget.view.phase != GamePhase.playing) {
      selected = null;
    }

    if (versionChanged || _botTimer?.isActive != true) {
      _scheduleBotStep();
    }
  }

  @override
  void dispose() {
    _botTimer?.cancel();
    super.dispose();
  }

  ActionView? get _botStepAction {
    for (final action in widget.view.actions) {
      if (action.id == 'bot_step') return action;
    }
    return null;
  }

  bool get _finished => widget.view.phase == GamePhase.finished;

  bool get _botIsThinking => !_finished && _botStepAction != null;

  void _scheduleBotStep() {
    _botTimer?.cancel();
    _botTimer = null;

    if (_finished || _botStepAction == null) return;

    _botTimer = Timer(_botDelay, () {
      if (!mounted) return;

      final step = _botStepAction;
      if (step == null) return;

      widget.onAction(step.toAction(const <String>[]));
    });
  }

  // --------------------------------------------------
  // ACTION HELPERS
  // --------------------------------------------------

  /// Game actions shown as buttons (no hidden or difficulty actions).
  List<ActionView> get _gameActions => [
        for (final a in widget.view.actions)
          if (a.id != 'bot_step' && !a.id.startsWith('difficulty_')) a,
      ];

  List<ActionView> get _difficultyActions => [
        for (final a in widget.view.actions)
          if (a.id.startsWith('difficulty_')) a,
      ];

  ActionView? _findAction(String id) {
    for (final a in widget.view.actions) {
      if (a.id == id) return a;
    }
    return null;
  }

  void _perform(ActionView action) {
    final card = selected;
    if (action.selection && card == null) return;
    if (widget.onAction(action.toAction(card == null ? const <String>[] : [card]))) {
      if (mounted) setState(() => selected = null);
    }
  }

  bool _enabled(ActionView action) {
    if (!action.selection) return true;
    final card = selected;
    if (card == null) return false;
    final face = card.split('_').first;
    final wild = face == 'WC' || face == 'W4';
    return action.id == 'play' ? !wild : wild;
  }

  bool _isWild(String id) {
    final face = id.split('_').first;
    return face == 'WC' || face == 'W4';
  }

  Future<String?> _pickColor() {
    const options = <String, Color>{
      'red': Colors.red,
      'yellow': Colors.amber,
      'green': Colors.green,
      'blue': Colors.blue,
    };

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose a colour'),
        content: Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final entry in options.entries)
              GestureDetector(
                onTap: () => Navigator.pop(ctx, entry.key),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: entry.value,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black38, blurRadius: 4),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Called when a card is swiped up.
  Future<bool> _swipePlay(String id) async {
    ActionView? action;

    if (_isWild(id)) {
      final color = await _pickColor();
      if (color == null || !mounted) return false;
      action = _findAction('play_$color');
    } else {
      action = _findAction('play');
    }

    if (action == null) return false;

    final ok = widget.onAction(action.toAction([id]));

    if (ok && mounted) setState(() => selected = null);

    return ok;
  }

  // --------------------------------------------------
  // WIDGETS
  // --------------------------------------------------

  Widget _cardFace(String id) {
    final active = selected == id;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: active ? Colors.amber : Colors.transparent, width: 2),
      ),
      child: SvgPicture.asset(
        UnoCard.assetPathForId(id), width: 72, height: 108,
        fit: BoxFit.contain,
        semanticsLabel: id.split('_').first,
      ),
    );
  }

  Widget _handCard(String id, {required bool canPlay}) {
    return CardEntrance(
      key: ValueKey(id),
      child: SwipeToPlay(
        enabled: canPlay,
        onTap: canPlay
            ? () => setState(() => selected = selected == id ? null : id)
            : null,
        onPlay: () => _swipePlay(id),
        child: _cardFace(id),
      ),
    );
  }

  Widget _discard() {
    final table = widget.view.table;

    if (table.isEmpty) {
      return const SizedBox(width: 72, height: 108);
    }

    final top = table.last;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: KeyedSubtree(
        key: ValueKey(top),
        child: _cardFace(top),
      ),
    );
  }

  /// info = first line stats, remaining lines = event log.
  Widget _infoAndLog() {
    final lines = widget.view.info.split('\n');
    final stats = lines.first;
    final log = lines.skip(1).toList();

    return Column(
      children: [
        Text(stats, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70)),
        if (log.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < log.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Text(
                      log[i],
                      style: TextStyle(
                        color: i == log.length - 1 ? Colors.white : Colors.white54,
                        fontSize: 12,
                        fontWeight: i == log.length - 1
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _difficultySelector() {
    final actions = _difficultyActions;
    if (actions.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        const Text('Bot difficulty',
          style: TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final action in actions)
              ChoiceChip(
                label: Text(action.label.replaceFirst('● ', '')),
                selected: action.label.startsWith('●'),
                onSelected: (_) => _perform(action),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final gameActions = _gameActions;
    final canSelect = gameActions.any((a) => a.selection);
    final drawActions = gameActions.where((a) => a.id == 'draw');
    final draw = drawActions.isEmpty ? null : drawActions.first;

    return WinCelebration(
      active: false,
      message: view.status,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF125B37), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              for (final player in view.players)
                Chip(
                  backgroundColor: player.turn ? Colors.amber : Colors.white,
                  label: Text('${player.name}${player.id == view.you ? " (you)" : ""}'
                      '${player.bot ? " 🤖" : ""} · ${player.count ?? 0}',
                      style: const TextStyle(color: Colors.black87)),
                ),
            ]),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_botIsThinking) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.amber),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(view.status, textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _infoAndLog(),
            const SizedBox(height: 20),
            Wrap(alignment: WrapAlignment.center, spacing: 24, runSpacing: 12, children: [
              Column(children: [
                const Text('Draw pile', style: TextStyle(color: Colors.white)),
                const SizedBox(height: 6),
                TapToDraw(
                  enabled: draw != null,
                  pulse: draw != null,
                  flyDistance: 170,
                  onDraw: () =>
                      draw != null &&
                      widget.onAction(draw.toAction(const <String>[])),
                  child: Container(
                    width: 72, height: 108,
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 2)),
                    alignment: Alignment.center,
                    child: const Text('UNO', style: TextStyle(color: Colors.red, fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
              Column(children: [
                Text(view.tableLabel, style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 6),
                _discard(),
              ]),
            ]),
            const SizedBox(height: 24),
            const Text('Your cards', textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, children: [
              for (final id in view.hand) _handCard(id, canPlay: canSelect),
            ]),
            const SizedBox(height: 6),
            const Text(
              'Swipe a card up to play it · Tap the draw pile to draw',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 10),
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              for (final action in gameActions)
                FilledButton(onPressed: _enabled(action) ? () => _perform(action) : null,
                  child: Text(action.label)),
            ]),
            const SizedBox(height: 16),
            _difficultySelector(),
          ],
        ),
      ),
    );
  }
}