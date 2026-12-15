import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/game/game_model.dart';

/// Obvious turn indicator for any game.
/// Green and pulsing on your turn, grey with the player's name otherwise.
class TurnBanner extends StatefulWidget {
  final GameViewState view;
  const TurnBanner({super.key, required this.view});

  /// True when this player has something to do right now.
  static bool isMine(GameViewState v) {
    if (v.phase != GamePhase.playing) return false;
    return v.actions.any((a) =>
        a.id != 'bot_step' &&
        a.id != 'catch_uno' &&
        !a.id.startsWith('difficulty_'));
  }

  @override
  State<TurnBanner> createState() => _TurnBannerState();
}

class _TurnBannerState extends State<TurnBanner>
    with SingleTickerProviderStateMixin {
  static const _green = Color(0xFF43A047);

  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// A few pulses, then it settles (so tests with pumpAndSettle finish).
  void _startPulse() => _pulse.repeat(reverse: true, count: 4);

  @override
  void initState() {
    super.initState();
    if (TurnBanner.isMine(widget.view)) _startPulse();
  }

  @override
  void didUpdateWidget(covariant TurnBanner old) {
    super.didUpdateWidget(old);
    if (!TurnBanner.isMine(old.view) && TurnBanner.isMine(widget.view)) {
      HapticFeedback.mediumImpact();
      _startPulse();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.view;
    final mine = TurnBanner.isMine(v);
    final finished = v.phase == GamePhase.finished;
    final bot = !finished &&
        (v.actions.any((a) => a.id == 'bot_step') ||
            v.gameData['botThinking'] == true);

    PlayerView? current;
    for (final p in v.players) {
      if (p.turn) current = p;
    }

    final String title;
    final List<Color> colors;
    if (finished) {
      title = '🏁 Game over';
      colors = const [Color(0xFFF9A825), Color(0xFFFFCA28)];
    } else if (mine) {
      title = '🎯 YOUR TURN';
      colors = const [Color(0xFF2E7D32), _green];
    } else {
      title = current != null && current.id != v.you
          ? '⏳ Waiting for ${current.name}'
          : '⏳ Waiting for other players';
      colors = const [Color(0xFF455A64), Color(0xFF607D8B)];
    }

    final status = v.status.trim();
    final sub = (mine && status.toLowerCase() == 'your turn')
        ? 'Play a card or use the buttons below'
        : status;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final glow = mine ? (_pulse.isAnimating ? _pulse.value : 0.4) : 0.0;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              if (mine)
                BoxShadow(
                  color: _green.withAlpha((70 + 130 * glow).round()),
                  blurRadius: 8 + 14 * glow,
                  spreadRadius: 1 + 2 * glow,
                ),
            ],
          ),
          child: Row(children: [
            if (bot) ...[
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Column(
                  key: ValueKey('$title|$sub'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5)),
                    if (sub.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(sub,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ),
                  ],
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}