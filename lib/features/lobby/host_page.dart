import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localplay/l10n/game_localization.dart';
import 'package:localplay/l10n/localization.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/networking/communication/host_service.dart';
import '../../core/game/game_session.dart';
import '../../core/game/hosting_room.dart';
import '../play_game/game_page.dart';
import '../play_game/widgets/player_avatar.dart';
import '../select_game/widgets/bot_stepper.dart';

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
  HostingInfo? get info => room.info;
  bool busy = false;
  String? error;
  int initialHandSize = 5;

  @override
  void initState() {
    super.initState();
    session.prepareManualBots();
    final handMax = session.maxInitialHandSize;
    if (session.definition.configurableHandSize && initialHandSize > handMax) {
      initialHandSize = handMax;
    }
    subscription = session.changes.listen((_) {
      if (mounted) setState(() {
        if (session.definition.configurableHandSize &&
            initialHandSize > session.maxInitialHandSize) {
          initialHandSize = session.maxInitialHandSize;
        }
      });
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
      session.start(initialHandSize: session.definition.configurableHandSize
          ? initialHandSize.clamp(0, session.maxInitialHandSize).toInt()
          : initialHandSize);
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => GamePage(session: session)),
      );
      if (!mounted) return;
      session.reset();

      if (room.isHosting) {
        final stopServer = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Text(ctx.l10n.keepServerQuestion),
            content: Text(
              ctx.l10n.keepServerInfo,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(ctx.l10n.stopServer),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(ctx.l10n.keepServer),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (stopServer == true) {
          await stop();
          if (!mounted || room.isHosting) return;
        }
        // Dismissing via system back keeps the connection.
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  String get _gameUrl => 'http://${info?.hotspot.address ?? 'game.local'}/';

  void _showWebsiteQr() {
    final url = _gameUrl;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.joinLocalPlay),
        content: SizedBox(
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 220, height: 220, child: QrImageView(data: url)),
              const SizedBox(height: 12),
              SelectableText(url),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(title: Text(session.definition.name)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton(
            onPressed: busy ? null : (info == null ? start : stop),
            child: Text(
              busy
                  ? context.l10n.pleaseWait
                  : info == null
                  ? context.l10n.startServer
                  : context.l10n.stopServer,
            ),
          ),
          if (error != null)
            Text(
              context.l10n.errorMessage(error!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (info != null) ...[
            const SizedBox(height: 20),
            Text(
              context.l10n.scanWifi,
              style: const TextStyle(fontSize: 18),
            ),
            Center(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: QrImageView(
                  data: wifiQr(info!.hotspot.ssid, info!.hotspot.password),
                  version: QrVersions.auto,
                  size: 220,
                ),
              ),
            ),
            SelectableText(context.l10n.networkName(info!.hotspot.ssid)),
            SelectableText(context.l10n.networkPassword(info!.hotspot.password)),
            const SizedBox(height: 24),
            Text(
              context.l10n.openBrowser,
              style: const TextStyle(fontSize: 18),
            ),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    info!.mdnsStarted ? 'http://game.local' : _gameUrl,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.qr_code),
                  tooltip: context.l10n.websiteQr,
                  onPressed: _showWebsiteQr,
                ),
              ],
            ),
            if (info!.hotspot.address != null)
              SelectableText(context.l10n.ipFallback(_gameUrl)),
            if (!info!.mdnsStarted)
              Text(context.l10n.mdnsError),
            Text(context.l10n.noInternet),
          ],
          const SizedBox(height: 20),
          Text(
            context.l10n.playersSingle(session.humans.length + session.botsNeeded),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final p in session.humans)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: PlayerAvatar(avatar: p.avatar, bot: p.bot, size: 28),
              title: Text(p.name),
              subtitle: p.id == GameSession.hostId
                  ? Text(
                      context.l10n.youHost,
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  : null,
              trailing: p.id == GameSession.hostId
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.person_remove),
                      tooltip: context.l10n.removePlayer,
                      onPressed: busy ? null : () => session.leave(p.id),
                    ),
            ),
          if (session.definition.supportsBots) ...[
            for (final bot in session.lobbyBots)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: PlayerAvatar(avatar: bot.avatar, bot: true, size: 28),
                title: Text(bot.name),
              ),
            const SizedBox(height: 12),
            Card(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: BotStepper(
                count: session.botsNeeded,
                maximum: session.maxBotsFor(session.definition),
                onChanged: busy ? null : (count) => session.setBotCount(
                  session.definition, count.clamp(0, session.maxBotsFor(session.definition)).toInt()),
              ),
            )),
          ] else ...[
            const SizedBox(height: 12),
            Text(session.definition.localizedLobbyInfo(context.l10n)),
          ],
          if (session.definition.configurableHandSize) ...[
            const SizedBox(height: 12),
            Text(context.l10n.startingCards(initialHandSize)),
            Slider(
              value: initialHandSize.clamp(0, session.maxInitialHandSize).toDouble(),
              min: 0,
              max: session.maxInitialHandSize.toDouble(),
              divisions: session.maxInitialHandSize > 0
                  ? session.maxInitialHandSize
                  : null,
              label: '$initialHandSize',
              onChanged: busy || session.maxInitialHandSize == 0
                  ? null
                  : (v) => setState(() => initialHandSize = v.round()),
            ),
          ],
          if (session.startBlockReason != null && !session.started)
            Text(
              session.startBlockReason!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton.icon(
            onPressed: busy || !session.canStart ? null : startGame,
            icon: const Icon(Icons.play_arrow),
            label: Text(context.l10n.startGame),
          ),
        ),
      ),
    ),
  );
}

String wifiQr(String ssid, String password) {
  String escape(String s) => s
      .replaceAll('\\', '\\\\')
      .replaceAll(';', r'\;')
      .replaceAll(':', r'\:')
      .replaceAll(',', r'\,')
      .replaceAll('"', r'\"');
  return 'WIFI:T:WPA;S:${escape(ssid)};P:${escape(password)};;';
}
