import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';

/// Shows a pop-up for about three seconds when a public TableActivity
/// notice is received, without another network payload.
class CalloutOverlay extends StatefulWidget {
  final GameViewState view;
  final Widget child;
  const CalloutOverlay({super.key, required this.view, required this.child});

  @override
  State<CalloutOverlay> createState() => _CalloutOverlayState();
}

class _CalloutOverlayState extends State<CalloutOverlay> {
  OverlayEntry? _entry;
  Object? _seen;

  Map<String, dynamic>? _data(GameViewState v) {
    final events = v.gameData['activity'];
    if (events is! List) return null;
    for (final event in events.reversed) {
      if (event is! Map || event['kind'] != 'notice') continue;
      final label = event['label'];
      if (label != 'UNO!' && label != 'Caught UNO!') continue;
      var name = '';
      for (final player in v.players) {
        if (player.id == event['actor']) name = player.name;
      }
      return {
        'id': event['id'],
        'title': label,
        'subtitle': label == 'UNO!'
            ? '$name has one card left'
            : '$name caught UNO',
      };
    }
    return null;
  }

  bool _sameRound(GameViewState a, GameViewState b) =>
      a.gameType == b.gameType &&
      a.you == b.you &&
      a.gameData['activityRound'] == b.gameData['activityRound'];

  @override
  void initState() {
    super.initState();
    // Do not replay a pop-up that was already there when the screen opened.
    _seen = _data(widget.view)?['id'];
  }

  @override
  void didUpdateWidget(covariant CalloutOverlay old) {
    super.didUpdateWidget(old);
    final data = _data(widget.view);
    final id = data?['id'];
    if (!_sameRound(old.view, widget.view)) {
      _seen = id;
      _hide();
      return;
    }
    if (data == null || id is! int || (_seen is int && id <= (_seen as int))) {
      return;
    }
    _seen = id;
    final view = widget.view;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _sameRound(view, widget.view) && _seen == id) {
        _show(data);
      }
    });
  }

  void _hide() {
    final entry = _entry;
    _entry = null;
    entry?.remove();
    entry?.dispose();
  }

  void _show(Map data) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _hide();
    HapticFeedback.mediumImpact();

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _CalloutPopup(
        title: context.gameText('${data['title'] ?? ''}'),
        subtitle: context.gameText('${data['subtitle'] ?? ''}'),
        reduceMotion: reduceMotion,
        onDone: () {
          if (identical(_entry, entry)) _hide();
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _CalloutPopup extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback onDone;
  final bool reduceMotion;
  const _CalloutPopup({
    required this.title,
    required this.subtitle,
    required this.onDone,
    required this.reduceMotion,
  });

  @override
  State<_CalloutPopup> createState() => _CalloutPopupState();
}

class _CalloutPopupState extends State<_CalloutPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    // About 3 seconds: pop in, hold, fade out.
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 10),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 77),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 13),
    ]).animate(_c);

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.5,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 14,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 86),
    ]).animate(_c);

    _c.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: FadeTransition(
            opacity: widget.reduceMotion
                ? const AlwaysStoppedAnimation(1.0)
                : _opacity,
            child: ScaleTransition(
              scale: widget.reduceMotion
                  ? const AlwaysStoppedAnimation(1.0)
                  : _scale,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 22,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD32F2F), Color(0xFFFF7043)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 54,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        shadows: [Shadow(color: Colors.black45, blurRadius: 8)],
                      ),
                    ),
                    if (widget.subtitle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          widget.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
