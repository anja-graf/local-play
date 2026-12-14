import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../core/game/game_model.dart';
import '../../core/game/game_definition.dart';
import '../../core/game/hosting_room.dart';
import '../play_game/game_registry.dart';
import '../lobby/host_page.dart';
import '../../core/services/app_settings.dart';
import 'widgets/game_gallery_card.dart';
import 'widgets/game_info_sheet.dart';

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

  Future<void> _openGame(GameDefinition game) async {
    if (busy) return;
    room.session.selectGame(game);
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => HostPage(room: room)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _stopServer() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await room.stopHosting();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => busy = false);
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
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Local Play')),
      body: StreamBuilder<void>(
        stream: room.session.changes,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final largeText = MediaQuery.textScalerOf(context).scale(16) > 20;
            final columns = largeText ? (width >= 760 ? 2 : 1)
                : width >= 1050 ? 4 : width >= 720 ? 3 : width >= 380 ? 2 : 1;
            const gap = 14.0;
            final tileWidth = (width - 32 - gap * (columns - 1)) / columns;
            final reduceMotion = MediaQuery.disableAnimationsOf(context);
            final games = GameRegistry.games;
            return ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 28),
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4, bottom: 20),
                  child: Text(context.l10n.selectGame,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700)),
                ),
                if (room.isHosting) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.wifi),
                      title: Text(context.l10n.serverRunning),
                      subtitle: Text(context.l10n.roomOpen),
                      trailing: TextButton(
                        onPressed: busy ? null : _stopServer,
                        child: Text(context.l10n.stopServer),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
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
                          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
                          curve: Interval(index * .055, 1, curve: Curves.easeOutCubic),
                          builder: (context, value, child) => Opacity(
                            opacity: value,
                            child: Transform.translate(offset: Offset(0, 16 * (1 - value)), child: child),
                          ),
                          child: GameGalleryCard(
                            game: games[index],
                            onOpen: busy ? null : () => _openGame(games[index]),
                            onInfo: () => showGameInfoSheet(context, games[index]),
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
