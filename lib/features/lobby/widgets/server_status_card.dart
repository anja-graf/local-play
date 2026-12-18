import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

class ServerStatusCard extends StatelessWidget {
  const ServerStatusCard({
    super.key,
    required this.running,
    required this.busy,
    required this.onToggle,
    required this.onInvite,
  });
  final bool running;
  final bool busy;
  final VoidCallback onToggle;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: duration,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: running
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Icon(
                            running
                                ? Icons.wifi_rounded
                                : Icons.wifi_off_rounded,
                            color: running
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: duration,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [...previous, ?current],
                    ),
                    child: Text(
                      busy
                          ? l10n.pleaseWait
                          : running
                          ? l10n.serverRunning
                          : l10n.lobbyServerOffline,
                      key: ValueKey((busy, running)),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (running) ...[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: busy ? null : onInvite,
                    icon: const Icon(Icons.qr_code_rounded),
                    label: Text(l10n.lobbyInvite),
                  ),
                  TextButton(
                    onPressed: busy ? null : onToggle,
                    child: Text(l10n.stopServer),
                  ),
                ],
              ),
            ] else
              FilledButton.icon(
                onPressed: busy ? null : onToggle,
                icon: const Icon(Icons.wifi_rounded),
                label: Text(l10n.startServer),
              ),
          ],
        ),
      ),
    );
  }
}
