import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';
import 'package:flutter/services.dart';

import '../../core/game/game_session.dart';
import '../../core/game/game_definition.dart';
import '../play_game/game_preferences.dart';
import '../../core/game/hosting_room.dart';
import '../play_game/game_page.dart';
import '../play_game/game_registry.dart';
import '../../core/services/app_settings.dart';
import '../select_game/widgets/game_gallery_card.dart';
import '../select_game/widgets/game_artwork_hero.dart';
import 'widgets/invite_players_sheet.dart';
import 'widgets/lobby_player_list.dart';
import 'widgets/reconnection_requests_button.dart';
import 'widgets/server_status_card.dart';

// Keep the original public helper available for existing callers and tests.
export 'widgets/connection_qr_code.dart' show wifiQr;

class HostPage extends StatefulWidget {
  final HostingRoom room;
  const HostPage({super.key, required this.room});
  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> {
  HostingRoom get room => widget.room;
  GameSession get session => room.session;
  late final StreamSubscription<void> subscription;
  late final Timer presenceTimer;
  bool busy = false;
  String? error;
  int initialHandSize = 5;
  bool _handEdited = false;

  void _selectPreferences(GameDefinition definition) {
    session.selectGame(definition);
    unawaited(GamePreferences.save(definition));
  }

  Future<void> _restoreHand() async {
    if (!session.definition.configurableHandSize) return;
    final count = await GamePreferences.loadHand(session.type);
    if (!mounted || _handEdited || session.started) return;
    setState(
      () =>
          initialHandSize = count.clamp(0, session.maxInitialHandSize).toInt(),
    );
  }

  @override
  void initState() {
    super.initState();
    session.prepareManualBots();
    unawaited(_restoreHand());
    final handMax = session.maxInitialHandSize;
    if (session.definition.configurableHandSize && initialHandSize > handMax) {
      initialHandSize = handMax;
    }
    presenceTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && room.isHosting && !session.started) setState(() {});
    });
    subscription = session.changes.listen((_) {
      if (mounted) {
        setState(() {
          if (session.definition.configurableHandSize &&
              initialHandSize > session.maxInitialHandSize) {
            initialHandSize = session.maxInitialHandSize;
          }
        });
      }
    });
  }

  Future<void> start() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await room.startHosting();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> stop() async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await room.stopHosting();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> startGame() async {
    if (busy || !session.canStart) return;
    setState(() => error = null);
    try {
      _haptic();
      session.start(
        initialHandSize: session.definition.configurableHandSize
            ? initialHandSize.clamp(0, session.maxInitialHandSize).toInt()
            : initialHandSize,
      );
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => GamePage(session: session, room: room),
        ),
      );
      if (!mounted) return;
      // End only the round. The lobby and hosting room remain open.
      // The next back navigation can perform the artwork's reverse Hero flight.
      session.reset();
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  void _haptic() {
    if (AppSettings.instance.vibrationEnabled) {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _changeBots(int count) {
    if (busy || session.started) return;
    if (count < 0 || count > session.maxBotsFor(session.definition)) return;
    _haptic();
    session.setBotCount(session.definition, count);
  }

  void _invite() => unawaited(showInvitePlayersSheet(context, room));

  @override
  void dispose() {
    presenceTimer.cancel();
    unawaited(subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final count = session.humans.length + session.botsNeeded;
    final canAddBot =
        !busy &&
        !session.started &&
        session.definition.supportsBots &&
        session.botsNeeded < session.maxBotsFor(session.definition);
    final canRemoveBot = !busy && !session.started && session.botsNeeded > 0;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.lobbyTitle),
          actions: [
            if (room.isHosting) ReconnectionRequestsButton(session: session),
          ],
        ),
        body: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 12),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: AspectRatio(
                  aspectRatio: 3.2,
                  child: GameArtworkHero(type: session.type),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              galleryTitle(session.definition),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ServerStatusCard(
              running: room.isHosting,
              busy: busy,
              onToggle: room.isHosting ? stop : start,
              onInvite: _invite,
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.errorMessage(context.gameText(error!)),
                style: TextStyle(color: colors.error),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.lobbyPlayers,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: duration,
                  child: Text(
                    l10n.playersSingle(count),
                    key: ValueKey(count),
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LobbyPlayerList(
              session: session,
              showBots: true,
              onRemove: busy
                  ? null
                  : (id) {
                      if (!session.started &&
                          session.humans.any((p) => p.id == id)) {
                        session.leave(id);
                      }
                    },
              onRemoveBot: canRemoveBot
                  ? () => _changeBots(session.botsNeeded - 1)
                  : null,
              onAddBot: canAddBot
                  ? () => _changeBots(session.botsNeeded + 1)
                  : null,
            ),

            if (session.botsNeeded > 0)
              GameRegistry.buildBotSettings(
                session.definition,
                busy || session.started ? null : _selectPreferences,
              ),
            if (session.definition.configurableHandSize ||
                GameRegistry.hasLobbySettings(session.definition))
              ExpansionTile(
                key: PageStorageKey('preferences-${session.type.name}'),
                tilePadding: EdgeInsets.zero,
                title: Text(
                  l10n.gamePreferences,
                  style: theme.textTheme.titleMedium,
                ),
                children: [
                  GameRegistry.buildLobbySettings(
                    session.definition,
                    busy || session.started ? null : _selectPreferences,
                  ),
                  if (session.definition.configurableHandSize) ...[
                    const SizedBox(height: 12),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(l10n.startingCards(initialHandSize)),
                            Slider(
                              value: initialHandSize
                                  .clamp(0, session.maxInitialHandSize)
                                  .toDouble(),
                              min: 0,
                              max: session.maxInitialHandSize.toDouble(),
                              divisions: session.maxInitialHandSize > 0
                                  ? session.maxInitialHandSize
                                  : null,
                              label: '$initialHandSize',
                              onChanged: busy || session.maxInitialHandSize == 0
                                  ? null
                                  : (v) {
                                      _handEdited = true;
                                      setState(
                                        () => initialHandSize = v.round(),
                                      );
                                      unawaited(
                                        GamePreferences.saveHand(
                                          session.type,
                                          initialHandSize,
                                        ),
                                      );
                                    },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!session.started)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            session.canStart
                                ? Icons.check_circle_outline
                                : Icons.info_outline,
                            size: 18,
                            color: session.canStart
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              session.canStart
                                  ? l10n.lobbyReady
                                  : session.humans.length >
                                        session.definition.maxPlayers
                                  ? l10n.lobbyTooManyPlayers(
                                      session.definition.maxPlayers,
                                    )
                                  : l10n.lobbyNeedsPlayers(
                                      session.definition.minPlayers,
                                    ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 54),
                    ),
                    onPressed: busy || !session.canStart ? null : startGame,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.startGame),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
