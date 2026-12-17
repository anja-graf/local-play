import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../core/game/game_model.dart';
import '../../core/game/game_session.dart';
import '../../core/game/hosting_room.dart';
import '../lobby/widgets/invite_players_sheet.dart';
import '../lobby/widgets/reconnection_requests_button.dart';
import 'game_registry.dart';
import 'widgets/game_animation.dart';
import 'widgets/table_activity_layer.dart';

class GamePage extends StatefulWidget {
  final GameSession session;
  final HostingRoom? room;
  const GamePage({super.key, required this.session, this.room});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final StreamSubscription<void> subscription;
  late GameViewState view;
  String? error;
  bool _confirmingExit = false;

  @override
  void initState() {
    super.initState();
    view = widget.session.viewState(GameSession.hostId);
    subscription = widget.session.changes.listen((_) {
      if (mounted) setState(refresh);
    });
  }

  void refresh() => view = widget.session.viewState(GameSession.hostId);

  bool perform(TableAction action, int version) {
    try {
      widget.session.apply(GameSession.hostId, action, version: version);
      setState(() {
        error = null;
        refresh();
      });
      return true;
    } catch (e) {
      setState(() {
        error = e.toString();
        refresh();
      });
      return false;
    }
  }

  Future<void> _returnToLobby() async {
    if (_confirmingExit || !mounted) return;
    _confirmingExit = true;
    try {
      // Query the authoritative session, not only the host's available moves.
      if (!widget.session.hasRemainingHumanPlayers) {
        Navigator.pop(context);
        return;
      }
      final answer = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(ctx.l10n.endGame),
          content: Text(ctx.l10n.endGameInfo),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.endRound),
            ),
          ],
        ),
      );
      if (answer == true && mounted) Navigator.pop(context);
    } finally {
      _confirmingExit = false;
    }
  }

  @override
  void dispose() {
    unawaited(subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = view;
    final finished = current.phase == GamePhase.finished;
    final winnerIds = current.gameData['winnerIds'];
    final won =
        finished && winnerIds is List && winnerIds.contains(current.you);
    final isUno = current.gameType == GameType.uno;
    final rawNotice = current.gameData['resultNotice'];
    final notice = rawNotice is Map ? rawNotice : const {};
    final noticeId = notice['id'] as String?;
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_returnToLobby());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(current.title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _returnToLobby,
          ),
          actions: [
            if (widget.room?.isHosting == true)
              ReconnectionRequestsButton(session: widget.session),
            if (widget.room?.isHosting == true)
              IconButton(
                tooltip: context.l10n.lobbyInvite,
                icon: const Icon(Icons.wifi_rounded),
                onPressed: () => showInvitePlayersSheet(context, widget.room!),
              ),
          ],
        ),
        body: WinCelebration(
          active: isUno ? noticeId != null : finished,
          eventId: isUno ? noticeId : null,
          message: isUno
              ? (notice['message'] as String? ?? '')
              : current.status,
          confetti: isUno ? notice['confetti'] == true : won,
          emoji: isUno
              ? (notice['emoji'] as String? ?? '🏁')
              : (won ? '🏆' : '🏁'),
          child: TableActivityLayer(
            view: current,
            onAction: (action) => perform(action, current.version),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (error != null) ...[
                  Text(
                    context.gameText(error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                GameRegistry.buildView(
                  type: current.gameType,
                  view: current,
                  onAction: (action) => perform(action, current.version),
                ),
                if (finished) ...[
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _returnToLobby,
                    child: Text(context.l10n.lobbyTitle),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
