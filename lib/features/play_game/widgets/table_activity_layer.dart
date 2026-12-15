import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';
import 'player_avatar.dart';
import 'playing_card.dart';

// The layer is presentation only: it never submits a game action. All clients
// consume the same bounded, public events, independently of polling frequency.
class _ActivityAnchors extends InheritedWidget {
  const _ActivityAnchors({required this.anchors, required super.child});
  final _AnchorStore anchors;
  static _AnchorStore? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ActivityAnchors>()?.anchors;
  @override
  bool updateShouldNotify(_ActivityAnchors oldWidget) =>
      anchors != oldWidget.anchors;
}

class _AnchorStore {
  final keys = <String, GlobalKey>{};
  String Function(String)? cardAsset;
  GlobalKey keyFor(String name) => keys.putIfAbsent(name, () => GlobalKey());
}

/// Opt-in destination for any game view. Standalone widget tests still work.
class ActivityAnchor extends StatelessWidget {
  const ActivityAnchor({
    super.key,
    required this.name,
    required this.child,
    this.assetFor,
  });
  static bool hasHeader(BuildContext context) =>
      _ActivityAnchors.of(context) != null;
  final String name;
  final Widget child;
  final String Function(String)? assetFor;
  @override
  Widget build(BuildContext context) {
    final store = _ActivityAnchors.of(context);
    if (store == null) return child;
    if (assetFor != null) store.cardAsset = assetFor;
    return KeyedSubtree(key: store.keyFor(name), child: child);
  }
}

List<Map<String, dynamic>> tableEvents(GameViewState view) => [
  for (final item in (view.gameData['activity'] as List? ?? const []))
    if (item is Map && item['id'] is int) Map<String, dynamic>.from(item),
];

bool hasPlayableAction(GameViewState view) =>
    view.phase == GamePhase.playing &&
    view.actions.any(
      (a) => !a.id.startsWith('difficulty_') && a.id != 'bot_step',
    );

class TableActivityLayer extends StatefulWidget {
  const TableActivityLayer({
    super.key,
    required this.view,
    required this.child,
  });
  final GameViewState view;
  final Widget child;
  @override
  State<TableActivityLayer> createState() => _TableActivityLayerState();
}

class _TableActivityLayerState extends State<TableActivityLayer>
    with SingleTickerProviderStateMixin {
  final _anchors = _AnchorStore();
  final _root = GlobalKey();
  final _queue = <Map<String, dynamic>>[];
  late final AnimationController _animation;
  Map<String, dynamic>? _flight;
  Offset _from = Offset.zero, _to = Offset.zero;
  int _seen = 0;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    final events = tableEvents(widget.view);
    _seen = events.isEmpty ? 0 : events.last['id'] as int;
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 540),
    );
    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _flight = null);
        _schedule();
      }
    });
  }

  @override
  void didUpdateWidget(covariant TableActivityLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final events = tableEvents(widget.view);
    if (oldWidget.view.gameData['activityRound'] !=
            widget.view.gameData['activityRound'] ||
        oldWidget.view.you != widget.view.you ||
        oldWidget.view.gameType != widget.view.gameType) {
      _queue.clear();
      _animation.stop();
      _flight = null;
      _anchors.cardAsset = null;
      _seen = events.isEmpty ? 0 : events.last['id'] as int;
      return;
    }
    for (final event in events) {
      final id = event['id'] as int;
      if (id > _seen) {
        _seen = id;
        // Own draws already have the deck/hand animation; plays also support tap menus.
        if (event['actor'] == widget.view.you && event['kind'] == 'draw')
          continue;
        if ([
          'play',
          'draw',
          'give',
          'take',
          'chips',
          'payout',
          'roll',
          'move',
        ].contains(event['kind'])) {
          _queue.add(event);
        }
      }
    }
    if (_queue.length > 8) _queue.removeRange(0, _queue.length - 8);
    _schedule();
  }

  void _schedule() {
    if (!mounted || _scheduled || _queue.isEmpty || _flight != null) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || _queue.isEmpty || _flight != null) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _queue.clear();
        return;
      }
      final event = _queue.removeAt(0);
      final actor = 'player:${event['actor']}';
      final player = event['actor'] == widget.view.you ? 'hand' : actor;
      final target = event['target'] == widget.view.you
          ? 'hand'
          : 'player:${event['target']}';
      final kind = event['kind'];
      final (source, destination) = switch (kind) {
        'draw' => ('deck', player),
        'take' => ('table', player),
        'give' => (player, target),
        'chips' => (actor, 'pot'),
        'payout' => ('pot', actor),
        'roll' => (actor, 'dice'),
        'move' => (actor, 'board'),
        _ => (player, 'table'),
      };
      final start = _point(source) ?? _point(actor) ?? _point('center');
      final end = _point(destination) ?? _point('center');
      if (start == null || end == null) {
        _queue.clear();
        return;
      }
      setState(() {
        _from = start;
        _to = end;
        _flight = event;
      });
      _animation.forward(from: 0);
    });
  }

  Offset? _point(String name) {
    final root = _root.currentContext?.findRenderObject();
    final target = _anchors.keys[name]?.currentContext?.findRenderObject();
    if (root is! RenderBox ||
        target is! RenderBox ||
        !root.hasSize ||
        !target.hasSize)
      return null;
    final point = root.globalToLocal(
      target.localToGlobal(target.size.center(Offset.zero)),
    );
    if (!(Offset.zero & root.size).contains(point)) return null;
    return point;
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  Widget _flightFace(Map<String, dynamic> event) {
    final kind = event['kind'];
    final cards = event['cards'];
    final asset = _anchors.cardAsset;
    if (kind == 'play' &&
        cards is List &&
        cards.isNotEmpty &&
        cards.last is String &&
        asset != null) {
      final id = cards.last as String;
      return PlayingCard(
        assetPath: asset(id),
        label: id,
        width: 42,
        height: 58,
      );
    }
    final chips = kind == 'chips' || kind == 'payout';
    final roll = kind == 'roll';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: chips ? Colors.amber.shade700 : const Color(0xff30443c),
        border: Border.all(color: Colors.white, width: 2),
        borderRadius: BorderRadius.circular(chips ? 30 : 8),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: SizedBox(
        width: chips ? 52 : 42,
        height: chips ? 52 : 58,
        child: Center(
          child: chips || roll
              ? Text(
                  '${event['count']}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                )
              : Icon(
                  kind == 'move' ? Icons.circle : Icons.style,
                  color: Colors.white,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _ActivityAnchors(
    anchors: _anchors,
    child: Stack(
      key: _root,
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * .44,
                ),
                child: SingleChildScrollView(
                  primary: false,
                  child: _ActivityHeader(view: widget.view),
                ),
              ),
              Expanded(child: widget.child),
            ],
          ),
        ),
        if (_flight != null)
          AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final t = Curves.easeInOutCubic.transform(_animation.value);
              final p =
                  Offset.lerp(_from, _to, t)! +
                  Offset(0, -36 * math.sin(t * math.pi));
              return Positioned(
                left: p.dx - 26,
                top: p.dy - 32,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Opacity(
                      opacity: t > .82 ? (1 - t) / .18 : 1,
                      child: Transform.rotate(
                        angle: .18 * math.sin(t * math.pi),
                        child: _flightFace(_flight!),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    ),
  );
}

class _ActivityHeader extends StatelessWidget {
  const _ActivityHeader({required this.view});
  final GameViewState view;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ready = hasPlayableAction(view);
    final turns = view.players.where((p) => p.turn).toList();
    final events = tableEvents(view);
    final recent = <String, String>{};
    for (final event in events) {
      if (event['kind'] == 'nextHand') recent.clear();
      if (event['actor'] case final String actor) {
        recent[actor] = event['label'] as String? ?? '';
      }
    }
    final latest = events.isEmpty ? null : events.last;
    final name = latest == null
        ? ''
        : view.players
                  .where((p) => p.id == latest['actor'])
                  .firstOrNull
                  ?.name ??
              '';
    final headline = view.phase == GamePhase.finished
        ? view.status
        : ready
        ? (turns.any((p) => p.id == view.you) ? 'Your turn' : 'You can act')
        : turns.isEmpty
        ? context.l10n.waitingPlayers
        : turns.length == 1
        ? '${turns.single.name}’s turn'
        : 'Waiting for players';
    return Material(
      color: colors.surface,
      elevation: 2,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                liveRegion: true,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: ready
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        ready
                            ? Icons.touch_app_rounded
                            : Icons.hourglass_bottom_rounded,
                        color: ready
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          headline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: ready
                                ? colors.onPrimaryContainer
                                : colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in view.players)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActivityAnchor(
                          name: 'player:${p.id}',
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 102,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: p.turn || (p.id == view.you && ready)
                                  ? colors.primaryContainer
                                  : colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: p.turn || (p.id == view.you && ready)
                                    ? colors.primary
                                    : colors.outlineVariant,
                                width: p.turn || (p.id == view.you && ready)
                                    ? 2
                                    : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    PlayerAvatar(
                                      avatar: p.avatar,
                                      bot: p.bot,
                                      size: 23,
                                    ),
                                    if (p.id != view.you &&
                                        p.count != null &&
                                        p.count! > 0) ...[
                                      const SizedBox(width: 3),
                                      Icon(
                                        Icons.style,
                                        size: 16,
                                        color: colors.primary,
                                      ),
                                      Text(
                                        '${p.count}',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  p.id == view.you
                                      ? '${p.name} (${context.l10n.you})'
                                      : p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge,
                                ),
                                if (p.note.isNotEmpty)
                                  Text(
                                    p.note,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                Text(
                                  recent[p.id] ?? (p.turn ? 'Playing' : ' '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ActivityAnchor(
                      name: 'center',
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          latest == null
                              ? view.status
                              : '$name ${latest['label']}'.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (events.isNotEmpty)
                    IconButton(
                      tooltip: 'Recent actions',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (context) => SafeArea(
                          child: ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              Text(
                                'Recent actions',
                                style: theme.textTheme.titleLarge,
                              ),
                              for (final event in events.reversed)
                                ListTile(
                                  dense: true,
                                  title: Text(
                                    '${view.players.where((p) => p.id == event['actor']).firstOrNull?.name ?? ''} ${event['label']}'
                                        .trim(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.history, size: 20),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
