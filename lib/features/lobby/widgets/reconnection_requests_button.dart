import 'dart:async';

import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../core/game/game_session.dart';
import '../../play_game/widgets/player_avatar.dart';

({String title, String info, String approve, String deny, String empty})
_labels(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'de' => (
        title: 'Wiederverbindungsanfragen',
        info: 'Bestätige die Anfrage nur, wenn du den Spieler wiedererkennst.',
        approve: 'Bestätigen',
        deny: 'Ablehnen',
        empty: 'Keine offenen Anfragen',
      ),
      'sv' => (
        title: 'Återanslutningsförfrågningar',
        info: 'Godkänn bara förfrågan om du känner igen spelaren.',
        approve: 'Godkänn',
        deny: 'Avvisa',
        empty: 'Inga väntande förfrågningar',
      ),
      _ => (
        title: 'Reconnection requests',
        info: 'Only approve if you recognize the player.',
        approve: 'Approve',
        deny: 'Decline',
        empty: 'No pending requests',
      ),
    };

/// Visible only while a request is pending. No navigation away from the game.
class ReconnectionRequestsButton extends StatefulWidget {
  const ReconnectionRequestsButton({super.key, required this.session});
  final GameSession session;

  @override
  State<ReconnectionRequestsButton> createState() =>
      _ReconnectionRequestsButtonState();
}

class _ReconnectionRequestsButtonState
    extends State<ReconnectionRequestsButton> {
  late final StreamSubscription<void> _subscription;
  late final Timer _timer;
  Set<String> _known = {};

  @override
  void initState() {
    super.initState();
    _known = widget.session.pendingReconnections.map((r) => r.id).toSet();
    _subscription = widget.session.reconnectionChanges.listen((_) {
      if (!mounted) return;
      final next = widget.session.pendingReconnections.map((r) => r.id).toSet();
      final newRequest = next.difference(_known).isNotEmpty;
      _known = next;
      setState(() {});
      if (newRequest && ModalRoute.of(context)?.isCurrent == true) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        messenger?.showSnackBar(
          SnackBar(
            content: Text(_labels(context).title),
            action: SnackBarAction(
              label: context.l10n.lobbyReconnecting,
              onPressed: () {
                if (mounted && ModalRoute.of(context)?.isCurrent == true) {
                  _open();
                }
              },
            ),
          ),
        );
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    unawaited(_subscription.cancel());
    super.dispose();
  }

  Future<void> _open() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ReconnectionSheet(session: widget.session),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.session.pendingReconnections.length;
    if (count == 0) return const SizedBox.shrink();
    return IconButton.filledTonal(
      tooltip: '${_labels(context).title} ($count)',
      icon: Badge(
        label: Text('$count'),
        child: const Icon(Icons.person_add_alt_1),
      ),
      onPressed: _open,
    );
  }
}

class _ReconnectionSheet extends StatefulWidget {
  const _ReconnectionSheet({required this.session});
  final GameSession session;
  @override
  State<_ReconnectionSheet> createState() => _ReconnectionSheetState();
}

class _ReconnectionSheetState extends State<_ReconnectionSheet> {
  late final StreamSubscription<void> _subscription;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _subscription = widget.session.reconnectionChanges.listen((_) {
      if (mounted) setState(() {});
    });
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    unawaited(_subscription.cancel());
    super.dispose();
  }

  void _resolve(String id, bool approve) {
    widget.session.resolveReconnection(id, approve: approve);
    if (widget.session.pendingReconnections.isEmpty) {
      Navigator.pop(context);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    final session = widget.session;
    final players = {for (final p in session.humans) p.id: p};
    final requests = session.pendingReconnections;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    labels.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.close,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(labels.info),
            if (requests.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(labels.empty),
              ),
            for (final request in requests)
              if (players.containsKey(request.playerId))
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            child: PlayerAvatar(
                              avatar: players[request.playerId]!.avatar,
                            ),
                          ),
                          title: Text(players[request.playerId]!.name),
                          subtitle: Text(context.l10n.lobbyDisconnected),
                        ),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: () => _resolve(request.id, false),
                              child: Text(labels.deny),
                            ),
                            FilledButton(
                              onPressed: () => _resolve(request.id, true),
                              child: Text(labels.approve),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
