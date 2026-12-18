import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../core/game/game_model.dart';
import '../../core/game/game_definition.dart';
import '../../core/game/hosting_room.dart';
import '../play_game/game_registry.dart';
import '../play_game/game_preferences.dart';
import '../lobby/host_page.dart';
import '../lobby/widgets/reconnection_requests_button.dart';
import '../../core/services/app_settings.dart';
import 'widgets/game_gallery_card.dart';
import 'widgets/game_info_sheet.dart';
import 'widgets/gallery_page_route.dart';

class SelectGamePage extends StatefulWidget {
  const SelectGamePage({super.key});
  @override
  State<SelectGamePage> createState() => _SelectGamePageState();
}

class _SelectGamePageState extends State<SelectGamePage> {
  final room = HostingRoom(
    GameRegistry.forType(GameType.freePlay),
    hostName: AppSettings.instance.playerName,
    hostAvatar: AppSettings.instance.avatar,
  );
  bool busy = false;
  bool _confirmingStop = false;

  bool _openingGame = false;

  Future<void> _openGame(GameDefinition game) async {
    if (busy || _openingGame || _confirmingStop) {
      return;
    }
    _openingGame = true;
    try {
      final saved = await GamePreferences.load(game);
      if (!mounted) return;
      room.session.selectGame(saved);
      await Navigator.of(context).push(
        GalleryPageRoute<void>(
          builder: (_) => HostPage(room: room),
          reduceMotion: MediaQuery.disableAnimationsOf(context),
        ),
      );
    } finally {
      _openingGame = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _confirmStopServer({required bool leaveSelection}) async {
    if (busy || _confirmingStop || !room.isHosting) return;
    _confirmingStop = true;
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.l10n.stopServer),
          content: Text(ctx.l10n.stopServerDisconnectInfo),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.stopServer),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      setState(() => busy = true);
      try {
        await room.stopHosting();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.toString())));
        }
        return;
      } finally {
        if (mounted) setState(() => busy = false);
      }
      if (mounted && leaveSelection && !room.isHosting) {
        Navigator.of(context).pop();
      }
    } finally {
      _confirmingStop = false;
    }
  }

  Future<void> _closeRoom() async {
    try {
      await room.close();
    } catch (e) {
      debugPrint('Room cleanup failed: $e');
    }
  }

  @override
  void dispose() {
    unawaited(_closeRoom());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: !busy && !room.isHosting,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !busy && room.isHosting) {
        unawaited(_confirmStopServer(leaveSelection: true));
      }
    },
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Local Play'),
        actions: [
          if (room.isHosting && !busy)
            ReconnectionRequestsButton(session: room.session),
          if (busy)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (room.isHosting)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IconButton.filledTonal(
                tooltip:
                    '${context.l10n.serverRunning} · ${context.l10n.stopServer}',
                onPressed: () => _confirmStopServer(leaveSelection: false),
                icon: const Icon(Icons.wifi_rounded),
              ),
            ),
        ],
      ),
      body: StreamBuilder<void>(
        stream: room.session.changes,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final largeText = MediaQuery.textScalerOf(context).scale(16) > 20;
            final columns = largeText
                ? (width >= 760 ? 2 : 1)
                : width >= 1050
                ? 4
                : width >= 720
                ? 3
                : width >= 380
                ? 2
                : 1;
            const gap = 14.0;
            final tileWidth = (width - 32 - gap * (columns - 1)) / columns;
            final reduceMotion = MediaQuery.disableAnimationsOf(context);
            final games = GameRegistry.games;
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 28),
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 4,
                    bottom: 20,
                  ),
                  child: Text(
                    context.l10n.selectGame,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var index = 0; index < games.length; index++)
                      SizedBox(
                        key: ValueKey(games[index].type),
                        width: tileWidth,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) =>
                              Opacity(opacity: value, child: child),
                          child: GameGalleryCard(
                            game: games[index],
                            onOpen: busy ? null : () => _openGame(games[index]),
                            onInfo: () =>
                                showGameInfoSheet(context, games[index]),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
