import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/hosting_room.dart';
import 'connection_qr_code.dart';
import 'lobby_player_list.dart';

/// A modal overlay, not a game-navigation destination. Dismissing it only
/// pops this sheet; the room and the current game remain untouched.
Future<void> showInvitePlayersSheet(
  BuildContext context,
  HostingRoom room,
) async {
  if (!room.isHosting) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => InvitePlayersSheet(room: room),
  );
}

class InvitePlayersSheet extends StatefulWidget {
  const InvitePlayersSheet({super.key, required this.room});
  final HostingRoom room;

  @override
  State<InvitePlayersSheet> createState() => _InvitePlayersSheetState();
}

class _InvitePlayersSheetState extends State<InvitePlayersSheet> {
  int step = 0;
  bool details = false;
  bool passwordVisible = false;
  bool useHostname = false;
  late final Timer timer;
  late final StreamSubscription<void> subscription;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() {});
    });
    subscription = widget.room.session.changes.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    timer.cancel();
    unawaited(subscription.cancel());
    super.dispose();
  }

  void _selectStep(int value) {
    if (step == value) return;
    setState(() {
      step = value;
      passwordVisible = false;
    });
  }

  Future<void> copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(context.l10n.lobbyCopied),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget valueRow(
    String label,
    String value, {
    bool visible = true,
    bool password = false,
  }) => Row(
    children: [
      Expanded(child: visible ? SelectableText(label) : Text(label)),
      if (password)
        IconButton(
          tooltip: passwordVisible
              ? context.l10n.lobbyHidePassword
              : context.l10n.lobbyShowPassword,
          onPressed: () => setState(() => passwordVisible = !passwordVisible),
          icon: Icon(
            passwordVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      if (visible)
        IconButton(
          tooltip: MaterialLocalizations.of(context).copyButtonLabel,
          onPressed: () => copy(value),
          icon: const Icon(Icons.copy_rounded, size: 20),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final info = widget.room.info;
    if (info == null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.lobbyServerOffline),
        ),
      );
    }
    final address = info.hotspot.address;
    final directUrl = address == null ? null : 'http://$address/';
    final hostnameUrl = info.mdnsStarted ? 'http://game.local/' : null;
    // Match the old website QR's IP address by default, preserving the
    // browser's origin and its existing session token on reconnect.
    final url = useHostname
        ? (hostnameUrl ?? directUrl)
        : (directUrl ?? hostnameUrl);
    final qrData = step == 0
        ? wifiQr(info.hotspot.ssid, info.hotspot.password)
        : url;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .80,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.lobbyInvite,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: const Text('1 · Wi-Fi'),
                    selected: step == 0,
                    onSelected: (_) => _selectStep(0),
                  ),
                  ChoiceChip(
                    label: Text('2 · ${l10n.websiteQr}'),
                    selected: step == 1,
                    onSelected: (_) => _selectStep(1),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                step == 0 ? l10n.scanWifi : l10n.openBrowser,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              if (qrData != null)
                AnimatedSwitcher(
                  duration: duration,
                  child: ConnectionQrCode(key: ValueKey(qrData), data: qrData),
                )
              else
                Text(l10n.lobbyAddressUnavailable, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              if (step == 0)
                Text(
                  l10n.noInternet,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                )
              else if (url != null) ...[
                Text(
                  l10n.lobbySameAddress,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 12),
              if (step == 0)
                FilledButton.icon(
                  onPressed: () => _selectStep(1),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(l10n.openBrowser),
                ),
              const SizedBox(height: 8),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.tune_rounded),
                title: Text(l10n.lobbyConnectionDetails),
                trailing: Icon(details ? Icons.expand_less : Icons.expand_more),
                onTap: () => setState(() {
                  details = !details;
                  passwordVisible = false;
                }),
              ),
              if (details && step == 0) ...[
                valueRow(
                  l10n.networkName(info.hotspot.ssid),
                  info.hotspot.ssid,
                ),
                valueRow(
                  l10n.networkPassword(
                    passwordVisible ? info.hotspot.password : '••••••••',
                  ),
                  info.hotspot.password,
                  visible: passwordVisible,
                  password: true,
                ),
              ],
              if (details && step == 1) ...[
                if (directUrl != null)
                  valueRow(l10n.ipFallback(directUrl), directUrl),
                if (hostnameUrl != null) valueRow(hostnameUrl, hostnameUrl),
                if (directUrl != null && hostnameUrl != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('game.local'),
                    subtitle: Text(l10n.websiteQr),
                    value: useHostname,
                    onChanged: (value) => setState(() => useHostname = value),
                  ),
                if (!info.mdnsStarted && directUrl != null)
                  Text(l10n.mdnsError, style: theme.textTheme.bodySmall),
              ],
              if (widget.room.session.started) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.galleryHumanPlayers,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LobbyPlayerList(session: widget.room.session),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
