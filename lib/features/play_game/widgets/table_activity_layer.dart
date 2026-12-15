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
  Offset? playOrigin;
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

  /// Coordinates in the same global space as pointer gestures.
  static Rect? tableRect(BuildContext context) {
    final box = _ActivityAnchors.of(context)?.keys['table']?.currentContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  static VoidCallback rememberPlayOrigin(BuildContext context, Offset point) {
    final store = _ActivityAnchors.of(context);
    store?.playOrigin = point;
    return () {
      if (store?.playOrigin == point) store?.playOrigin = null;
    };
  }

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

// Format only explicitly public card IDs, never a private hand.
String historyCardName(String id) {
  const suits = {
    'heart': 'hearts',
    'diamond': 'diamonds',
    'club': 'clubs',
    'spade': 'spades',
  };
  final parts = id.split('_');
  if (parts.length == 2 &&
      parts.last.isNotEmpty &&
      suits.containsKey(parts.first)) {
    final rank = parts.last;
    return '${rank[0].toUpperCase()}${rank.substring(1)} of ${suits[parts.first]}';
  }
  final face = parts.first;
  if (face == 'WC') return 'Wild';
  if (face == 'W4') return 'Wild Draw Four';
  final uno = RegExp(r'^([RYGB])([0-9]|A2|S|R)$').firstMatch(face);
  if (uno != null) {
    const colors = {'R': 'Red', 'Y': 'Yellow', 'G': 'Green', 'B': 'Blue'};
    const values = {'A2': 'Draw Two', 'S': 'Skip', 'R': 'Reverse'};
    final value = uno.group(2)!;
    return '${colors[uno.group(1)]} ${values[value] ?? value}';
  }
  final words = id.replaceFirst(RegExp(r'_\d+$'), '').split('_');
  return words
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

String activityHistoryText(GameViewState view, Map<String, dynamic> event) {
  String name(Object? id) =>
      view.players.where((p) => p.id == id).firstOrNull?.name ?? '';
  final actor = name(event['actor']);
  var label = event['label']?.toString() ?? '';
  final count = event['count'];
  if (count is int) {
    label = label.replaceAll('card(s)', count == 1 ? 'card' : 'cards');
  }
  final cards = (event['cards'] as List? ?? const [])
      .whereType<String>()
      .toList();
  if (cards.isNotEmpty) {
    label = '$label: ${cards.map(historyCardName).join(', ')}';
  } else if (event['kind'] == 'play' &&
      event['count'] is int &&
      label == 'Played face down') {
    label = 'Played $count ${count == 1 ? 'card' : 'cards'} face down';
  }
  final target = name(event['target']);
  if (target.isNotEmpty) label = '$label to $target';
  return '$actor $label'.trim();
}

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
    this.onAction,
  });
  final GameViewState view;
  final Widget child;
  final bool Function(TableAction)? onAction;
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
      _anchors.playOrigin = null;
      _seen = events.isEmpty ? 0 : events.last['id'] as int;
      return;
    }
    for (final event in events) {
      final id = event['id'] as int;
      if (id > _seen) {
        _seen = id;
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
          if (event['kind'] == 'play' && event['actor'] == widget.view.you) {
            event['_localOrigin'] = _anchors.playOrigin;
            _anchors.playOrigin = null;
          }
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
        _anchors.playOrigin = null;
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
      final origin = event['_localOrigin'] as Offset?;
      final root = _root.currentContext?.findRenderObject();
      final localOrigin = origin != null && root is RenderBox
          ? root.globalToLocal(origin)
          : null;
      final start =
          localOrigin ??
          _point(source) ??
          _point(actor) ??
          (event['actor'] == widget.view.you ? _point('center') : null);
      // Do not fly to the status banner when the real destination is offscreen.
      final end = destination == 'table'
          ? _point('discard') ?? _point('table')
          : _point(destination);
      if (start == null || end == null) {
        _schedule();
        return;
      }
      setState(() {
        _from = start;
        _to = end;
        _flight = event;
      });
      _animation.forward(from: 0);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Offset? _point(String name) {
    final root = _root.currentContext?.findRenderObject();
    final targetContext = _anchors.keys[name]?.currentContext;
    final target = targetContext?.findRenderObject();
    if (root is! RenderBox ||
        target is! RenderBox ||
        !root.hasSize ||
        !target.hasSize) {
      return null;
    }
    final globalPoint = target.localToGlobal(target.size.center(Offset.zero));
    var visible = true;
    targetContext?.visitAncestorElements((element) {
      if (element.widget is Scrollable) {
        final viewport = element.findRenderObject();
        if (viewport is RenderBox &&
            viewport.hasSize &&
            !(Offset.zero & viewport.size).contains(
              viewport.globalToLocal(globalPoint),
            )) {
          visible = false;
          return false;
        }
      }
      return true;
    });
    if (!visible) return null;
    final point = root.globalToLocal(globalPoint);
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
                  child: _ActivityHeader(
                    view: widget.view,
                    onAction: widget.onAction,
                  ),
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
                left: p.dx,
                top: p.dy,
                child: FractionalTranslation(
                  translation: const Offset(-.5, -.5),
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: t > .90 ? (1 - t) / .10 : 1,
                        child: Transform.rotate(
                          angle: .18 * math.sin(t * math.pi),
                          child: _flightFace(_flight!),
                        ),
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

/// A small, overlapping fan. Only the public card count is used.
class OpponentHand extends StatelessWidget {
  const OpponentHand({super.key, required this.count});
  final int count;
  @override
  Widget build(BuildContext context) {
    final visible = math.min(count, 7);
    if (visible <= 0) return const SizedBox(height: 27);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: context.l10n.cardsCount(count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 17 + (visible - 1) * 7.0,
              height: 27,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  for (var i = 0; i < visible; i++)
                    Positioned(
                      left: i * 7.0,
                      child: Transform.rotate(
                        angle: (i - (visible - 1) / 2) * .035,
                        child: Container(
                          width: 17,
                          height: 24,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: colors.onPrimary,
                              width: 1,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 2,
                                offset: Offset(1, 1),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.diamond_outlined,
                            size: 9,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (count > visible)
              Text(
                '+${count - visible}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityHeader extends StatelessWidget {
  const _ActivityHeader({required this.view, this.onAction});
  final GameViewState view;
  final bool Function(TableAction)? onAction;

  Future<void> _difficulty(
    BuildContext context,
    List<ActionView> actions,
  ) async {
    final choice = await showModalBottomSheet<ActionView>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(context.l10n.botDifficulty),
              subtitle: const Text('Applies to all bots'),
            ),
            for (final action in actions)
              ListTile(
                leading: Icon(
                  action.id == 'difficulty_${view.gameData['botDifficulty']}'
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(action.label.replaceFirst('● ', '')),
                onTap: () => Navigator.pop(context, action),
              ),
          ],
        ),
      ),
    );
    if (choice != null && context.mounted) onAction?.call(choice.toAction());
  }

  void _history(BuildContext context, List<Map<String, dynamic>> events) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Recent actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (events.isEmpty) const ListTile(title: Text('No actions yet')),
            for (final event in events.reversed)
              ListTile(
                dense: true,
                title: Text(activityHistoryText(view, event)),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ready = hasPlayableAction(view);
    final turns = view.players.where((p) => p.turn).toList();
    final events = tableEvents(view);
    final difficulty = view.actions
        .where((a) => a.id.startsWith('difficulty_'))
        .toList();
    final headline = view.gameData['activityHeadline'] is String
        ? view.gameData['activityHeadline'] as String
        : view.phase == GamePhase.finished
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
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ActivityAnchor(
                      name: 'center',
                      child: Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: ready
                                ? colors.primaryContainer
                                : colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                ready
                                    ? Icons.touch_app_rounded
                                    : Icons.hourglass_bottom_rounded,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  headline,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Recent actions',
                    onPressed: () => _history(context, events),
                    icon: const Icon(Icons.history),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              LayoutBuilder(
                builder: (context, constraints) {
                  final seats = view.players;
                  final columns = math.max(
                    1,
                    math.min(seats.length, constraints.maxWidth ~/ 82),
                  );
                  final width = constraints.maxWidth / columns;
                  return Wrap(
                    alignment: WrapAlignment.center,
                    runSpacing: 7,
                    children: [
                      for (final p in seats)
                        SizedBox(
                          width: width,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ActivityAnchor(
                                name: 'player:${p.id}',
                                child: Semantics(
                                  button:
                                      p.bot &&
                                      difficulty.isNotEmpty &&
                                      onAction != null,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(32),
                                    onTap:
                                        p.bot &&
                                            difficulty.isNotEmpty &&
                                            onAction != null
                                        ? () => _difficulty(context, difficulty)
                                        : null,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: p.turn
                                                  ? colors.primary
                                                  : colors.outlineVariant,
                                              width: p.turn ? 3 : 1,
                                            ),
                                            color: p.turn
                                                ? colors.primaryContainer
                                                : colors.surface,
                                          ),
                                          child: PlayerAvatar(
                                            avatar: p.avatar,
                                            bot: p.bot,
                                            size: 32,
                                          ),
                                        ),
                                        if (p.bot &&
                                            difficulty.isNotEmpty &&
                                            onAction != null)
                                          Positioned(
                                            right: -3,
                                            bottom: -3,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: colors.primaryContainer,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Padding(
                                                padding: EdgeInsets.all(2),
                                                child: Icon(
                                                  Icons.settings,
                                                  size: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                p.id == view.you
                                    ? '${p.name} (${context.l10n.you})'
                                    : p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelLarge,
                              ),
                              if (p.id != view.you && p.count != null)
                                OpponentHand(count: p.count!),
                              if (p.note.isNotEmpty)
                                Text(
                                  p.note,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall,
                                ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
