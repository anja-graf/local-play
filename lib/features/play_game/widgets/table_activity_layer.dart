import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_model.dart';
import 'callout_overlay.dart';
import 'player_avatar.dart';
import 'playing_card.dart';

// The layer is presentation only: it never submits a game action. All clients
// consume the same bounded, public events, independently of polling frequency.
class _ActivityAnchors extends InheritedWidget {
  const _ActivityAnchors({
    required this.anchors,
    this.hiddenCard,
    required super.child,
  });
  final String? hiddenCard;
  final _AnchorStore anchors;
  static _AnchorStore? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ActivityAnchors>()?.anchors;
  @override
  bool updateShouldNotify(_ActivityAnchors oldWidget) =>
      anchors != oldWidget.anchors || hiddenCard != oldWidget.hiddenCard;
}

class _PlayRelease {
  _PlayRelease(this.point, this.size, this.onHandoff);
  final Offset point;
  final Size? size;
  final VoidCallback? onHandoff;
  bool _done = false;
  void finish() {
    if (_done) return;
    _done = true;
    onHandoff?.call();
  }
}

class _AnchorStore {
  final keys = <String, GlobalKey>{};
  String Function(String)? cardAsset;
  _PlayRelease? playRelease;
  GlobalKey keyFor(String name) => keys.putIfAbsent(name, () => GlobalKey());
}

/// Opt-in destination for any game view. Standalone widget tests still work.
class ActivityAnchor extends StatelessWidget {
  const ActivityAnchor({
    super.key,
    required this.name,
    required this.child,
    this.assetFor,
    this.cardId,
  });
  static bool hasHeader(BuildContext context) =>
      _ActivityAnchors.of(context) != null;

  /// Coordinates in the same global space as pointer gestures.
  static Rect? tableRect(BuildContext context) => rectFor(context, 'table');

  static Rect? rectFor(BuildContext context, String name) {
    final box = _ActivityAnchors.of(context)?.keys[name]?.currentContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  static String? playerAt(BuildContext context, Offset point) {
    final keys = _ActivityAnchors.of(context)?.keys;
    if (keys == null) return null;
    for (final name in keys.keys.where((key) => key.startsWith('player:'))) {
      if (rectFor(context, name)?.inflate(18).contains(point) ?? false) {
        return name.substring(7);
      }
    }
    return null;
  }

  static VoidCallback rememberPlayOrigin(
    BuildContext context,
    Offset point, {
    Size? size,
    VoidCallback? onHandoff,
  }) {
    final store = _ActivityAnchors.of(context);
    final release = _PlayRelease(point, size, onHandoff);
    store?.playRelease?.finish();
    store?.playRelease = release;
    // If consumed by a public event, the activity layer owns cleanup.
    return () {
      if (store == null || identical(store.playRelease, release)) {
        if (store != null) store.playRelease = null;
        release.finish();
      }
    };
  }

  final String name;
  final String? cardId;
  final Widget child;
  final String Function(String)? assetFor;
  @override
  Widget build(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_ActivityAnchors>();
    final store = scope?.anchors;
    if (store == null) return child;
    if (assetFor != null) store.cardAsset = assetFor;
    final hide =
        name == 'discard' && cardId != null && scope?.hiddenCard == cardId;
    return KeyedSubtree(
      key: store.keyFor(name),
      child: hide ? Opacity(opacity: 0, child: child) : child,
    );
  }
}

/// A small, overlapping fan anchored at the front card's original position.
/// Faces are local hand widgets or explicitly public event cards only.
class CardFlightFan extends StatelessWidget {
  const CardFlightFan({super.key, required this.faces, this.count});
  final List<Widget> faces;
  final int? count;

  @override
  Widget build(BuildContext context) {
    if (faces.isEmpty) return const SizedBox.shrink();
    if ((count ?? faces.length) <= 1) return faces.last;
    final visible = faces.length > 5 ? faces.sublist(faces.length - 5) : faces;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < visible.length; i++)
          FractionalTranslation(
            translation: Offset(
              -.16 * (visible.length - 1 - i),
              -.045 * (visible.length - 1 - i),
            ),
            child: visible[i],
          ),
        Positioned(
          top: -8,
          right: -8,
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Text(
                  '${count ?? faces.length}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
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

String activityHistoryText(
  GameViewState view,
  Map<String, dynamic> event, {
  String Function(String)? translate,
}) {
  final tr = translate ?? ((String value) => value);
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
    label =
        '${tr(label)}: ${cards.map((id) => tr(historyCardName(id))).join(', ')}';
  } else if (event['kind'] == 'play' &&
      event['count'] is int &&
      label == 'Played face down') {
    label = 'Played $count ${count == 1 ? 'card' : 'cards'} face down';
  }
  if (cards.isEmpty) label = tr(label);
  final target = name(event['target']);
  if (target.isNotEmpty) label = '$label ${tr('to $target')}';
  return '$actor $label'.trim();
}

bool hasPlayableAction(GameViewState view) =>
    view.phase == GamePhase.playing &&
    view.actions.any(
      (a) => !a.id.startsWith('difficulty_') && a.id != 'bot_step',
    );

/// Keep contrast and action hit targets intact; only the table surface changes.
Color tableSurface(BuildContext context, GameViewState view) {
  final colors = Theme.of(context).colorScheme;
  if (view.phase != GamePhase.playing) return colors.surface;
  return Color.alphaBlend(
    (hasPlayableAction(view) ? colors.primary : colors.onSurface).withAlpha(
      hasPlayableAction(view) ? 18 : 10,
    ),
    colors.surface,
  );
}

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
  Size _fromSize = const Size(82, 112), _toSize = const Size(82, 112);
  String? _hiddenCard;
  int? _hiddenEvent;

  void _clearQueue() {
    for (final event in _queue) {
      (event['_release'] as _PlayRelease?)?.finish();
    }
    _queue.clear();
    _anchors.playRelease?.finish();
    _anchors.playRelease = null;
  }

  void _finishLanding(Map<String, dynamic>? event) {
    if (event != null && event['id'] == _hiddenEvent) {
      _hiddenCard = null;
      _hiddenEvent = null;
    }
  }

  int _seen = 0;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    final events = tableEvents(widget.view);
    _seen = events.isEmpty ? 0 : events.last['id'] as int;
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _animation.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _finishLanding(_flight);
          _flight = null;
        });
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
      _clearQueue();
      (_flight?['_release'] as _PlayRelease?)?.finish();
      _animation.stop();
      _flight = null;
      _hiddenCard = null;
      _hiddenEvent = null;
      _anchors.cardAsset = null;
      _seen = events.isEmpty ? 0 : events.last['id'] as int;
      return;
    }
    if (oldWidget.view.table.lastOrNull != widget.view.table.lastOrNull) {
      _hiddenCard = null;
      _hiddenEvent = null;
    }
    final latest = events.lastOrNull;
    if (latest != null &&
        latest['id'] is int &&
        (latest['id'] as int) > _seen) {
      // A penalty draw may follow a play in the same version. Hide only the
      // latest actually visible destination, not a stale card in the queue.
      final arrivals = events
          .where(
            (e) =>
                (e['id'] as int) > _seen &&
                (e['kind'] == 'play' || e['kind'] == 'drawTable'),
          )
          .toList();
      if (arrivals.isNotEmpty && widget.view.table.isNotEmpty) {
        final arrival = arrivals.last;
        final cards = (arrival['cards'] as List? ?? const []);
        final visible = widget.view.table.last;
        if (cards.lastOrNull == visible ||
            (cards.isEmpty && visible == 'back')) {
          _hiddenCard = visible;
          _hiddenEvent = arrival['id'] as int;
        }
      }
    }
    for (final event in events) {
      final id = event['id'] as int;
      if (id > _seen) {
        _seen = id;
        if ([
          'play',
          'draw',
          'drawTable',
          'drawGive',
          'tableGive',
          'tableDeck',
          'returnDeck',
          'give',
          'take',
          'chips',
          'payout',
        ].contains(event['kind'])) {
          if (['play', 'give', 'returnDeck'].contains(event['kind']) &&
              event['actor'] == widget.view.you) {
            event['_release'] = _anchors.playRelease;
            _anchors.playRelease = null;
          }
          _queue.add(event);
        }
      }
    }
    while (_queue.length > 8) {
      final discarded = _queue.removeAt(0);
      (discarded['_release'] as _PlayRelease?)?.finish();
      _finishLanding(discarded);
    }
    _schedule();
  }

  void _schedule() {
    if (!mounted || _scheduled || _queue.isEmpty || _flight != null) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || _queue.isEmpty || _flight != null) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _clearQueue();
        setState(() {
          _hiddenCard = null;
          _hiddenEvent = null;
        });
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
        'drawTable' => ('deck', 'table'),
        'take' => ('table', player),
        'give' => (player, target),
        'drawGive' => ('deck', target),
        'tableGive' => ('table', target),
        'tableDeck' => ('table', 'deck'),
        'returnDeck' => (player, 'deck'),
        'chips' => (actor, 'pot'),
        'payout' => ('pot', actor),
        'roll' => (actor, 'dice'),
        'move' => (actor, 'board'),
        _ => (player, 'table'),
      };
      final release = event['_release'] as _PlayRelease?;
      final origin = release?.point;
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
        release?.finish();
        setState(() => _finishLanding(event));
        _schedule();
        return;
      }
      final baseSize = const Size(82, 112);
      final isCard = [
        'play',
        'draw',
        'drawTable',
        'drawGive',
        'tableGive',
        'tableDeck',
        'returnDeck',
        'take',
        'give',
      ].contains(kind);
      final actualSource = _anchorSize(source);
      final actualTarget = _anchorSize(
        destination == 'table' ? 'discard' : destination,
      );
      setState(() {
        _from = start;
        _to = end;
        _flight = event;
        _fromSize = !isCard
            ? baseSize
            : release?.size ??
                  (source == 'deck'
                      ? actualSource ?? baseSize
                      : const Size(48, 65));
        _toSize = !isCard
            ? baseSize
            : destination == 'table'
            ? actualTarget ?? baseSize
            : const Size(48, 65);
      });
      // The first flight frame replaces the finger's ghost, without a gap.
      WidgetsBinding.instance.addPostFrameCallback((_) => release?.finish());
      _animation.forward(from: 0);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Size? _anchorSize(String name) {
    final box = _anchors.keys[name]?.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box.size : null;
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
    _clearQueue();
    (_flight?['_release'] as _PlayRelease?)?.finish();
    _animation.dispose();
    super.dispose();
  }

  Widget _flightFace(Map<String, dynamic> event) {
    final kind = event['kind'];
    final publicCards = (event['cards'] as List? ?? const [])
        .whereType<String>()
        .toList();
    final kindIsPublic = ['play', 'drawTable', 'take'].contains(kind);
    final count = kindIsPublic && publicCards.isNotEmpty
        ? publicCards.length
        : (['play', 'give', 'returnDeck'].contains(kind) &&
                  event['count'] is int
              ? event['count'] as int
              : 1);
    if (count > 1) {
      return CardFlightFan(
        count: count,
        faces: [
          for (var i = math.max(0, count - 5); i < count; i++)
            _singleFlightFace(
              event,
              kindIsPublic && i < publicCards.length ? publicCards[i] : null,
            ),
        ],
      );
    }
    return _singleFlightFace(
      event,
      kindIsPublic ? publicCards.lastOrNull : null,
    );
  }

  Widget _singleFlightFace(Map<String, dynamic> event, String? id) {
    final kind = event['kind'];
    final asset = _anchors.cardAsset;
    if (id != null && asset != null) {
      return PlayingCard(
        assetPath: asset(id),
        label: id,
        width: 72,
        height: 102,
      );
    }
    if ([
          'play',
          'draw',
          'take',
          'give',
          'drawGive',
          'tableGive',
          'tableDeck',
          'returnDeck',
        ].contains(kind) &&
        widget.view.gameData['cardBack'] != null &&
        asset != null) {
      return PlayingCard(
        assetPath: asset('back'),
        label: context.gameText('Card back'),
        width: 72,
        height: 102,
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
        width: chips ? 52 : 72,
        height: chips ? 52 : 102,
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
  Widget build(BuildContext context) =>
      CalloutOverlay(view: widget.view, child: _buildTable());

  Widget _buildTable() => _ActivityAnchors(
    anchors: _anchors,
    hiddenCard: _hiddenCard,
    child: Stack(
      key: _root,
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 240),
            color: tableSurface(context, widget.view),
          ),
        ),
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
            builder: (context, child) {
              final local = _flight?['_release'] != null;
              final t = (local ? Curves.easeOutCubic : Curves.easeInOutCubic)
                  .transform(_animation.value);
              final arc = local
                  ? 0.0
                  : math.min(20.0, (_to - _from).distance * .08);
              final p =
                  Offset.lerp(_from, _to, t)! +
                  Offset(0, -arc * math.sin(t * math.pi));
              final size = Size.lerp(_fromSize, _toSize, t)!;
              return Positioned(
                left: p.dx - size.width / 2,
                top: p.dy - size.height / 2,
                width: size.width,
                height: size.height,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: 82,
                        height: 112,
                        child: Center(child: child),
                      ),
                    ),
                  ),
                ),
              );
            },
            child: _flightFace(_flight!),
          ),
      ],
    ),
  );
}

/// A small, overlapping fan. Only the public card count is used.
class OpponentHand extends StatelessWidget {
  const OpponentHand({super.key, required this.count, this.backAsset});
  final int count;
  final String? backAsset;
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
                          child: backAsset == null
                              ? Icon(
                                  Icons.diamond_outlined,
                                  size: 9,
                                  color: colors.onPrimary,
                                )
                              : SvgPicture.asset(backAsset!, fit: BoxFit.fill),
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
  const _ActivityHeader({required this.view});
  final GameViewState view;

  void _history(BuildContext context, List<Map<String, dynamic>> events) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              context.gameText('Recent actions'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (events.isEmpty)
              ListTile(title: Text(context.gameText('No actions yet'))),
            for (final event in events.reversed)
              ListTile(
                dense: true,
                title: Text(
                  activityHistoryText(view, event, translate: context.gameText),
                ),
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
      color: Colors.transparent,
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
                        label: context.gameText(headline),
                        child: const SizedBox(height: 1),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.gameText('Recent actions'),
                    onPressed: () => _history(context, events),
                    icon: const Icon(Icons.history),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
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
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    AnimatedContainer(
                                      width: 46,
                                      height: 46,
                                      alignment: Alignment.center,
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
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
                                        (view.gameData['botThinkingPlayer'] ==
                                                null
                                            ? p.turn
                                            : view.gameData['botThinkingPlayer'] ==
                                                  p.id) &&
                                        view.gameData['botThinking'] == true &&
                                        view.phase == GamePhase.playing)
                                      Positioned.fill(
                                        child: IgnorePointer(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            value:
                                                MediaQuery.disableAnimationsOf(
                                                  context,
                                                )
                                                ? .75
                                                : null,
                                            color: colors.primary,
                                            semanticsLabel: context.gameText(
                                              '${p.name} is thinking…',
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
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
                                OpponentHand(
                                  count: p.count!,
                                  backAsset:
                                      view.gameData['cardBackAsset'] as String?,
                                ),
                              if (p.note.isNotEmpty)
                                Text(
                                  context.gameText(p.note),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium,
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
