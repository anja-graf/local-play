import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../../core/game/game_model.dart';
import '../../widgets/playing_card.dart';
import '../../widgets/player_list.dart';
import '../../widgets/table_activity_layer.dart';

class PokerView extends StatefulWidget {
  const PokerView({super.key, required this.view, required this.onAction});
  final GameViewState view;
  final bool Function(TableAction) onAction;
  @override
  State<PokerView> createState() => _PokerViewState();
}

class _PokerViewState extends State<PokerView> {
  int? _target;
  @override
  void didUpdateWidget(covariant PokerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.view.version != widget.view.version) _target = null;
  }

  Widget _card(
    String id, {
    double width = 54,
    double height = 76,
    bool highlight = false,
  }) => PlayingCard(
    selected: highlight,
    assetPath: 'assets/cards/standard/$id.svg',
    label: id.replaceAll('_', ' '),
    width: width,
    height: height,
  );

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final data = view.gameData;
    final theme = Theme.of(context);
    final min = data['minRaiseTo'] as int? ?? 0;
    final max = data['maxRaiseTo'] as int? ?? 0;
    final target = (_target ?? min).clamp(min, max).toInt();
    final committed = data['yourStreetBet'] as int? ?? 0;
    final stacks = Map<String, dynamic>.from(data['stacks'] as Map? ?? {});
    final bets = Map<String, dynamic>.from(data['streetBets'] as Map? ?? {});
    final payouts = Map<String, dynamic>.from(data['payouts'] as Map? ?? {});
    final refunds = Map<String, dynamic>.from(data['refunds'] as Map? ?? {});
    final shown = Map<String, dynamic>.from(
      data['revealedHands'] as Map? ?? {},
    );
    final resultHands = Map<String, dynamic>.from(
      data['resultHands'] as Map? ?? {},
    );
    final pots = data['pots'] as List? ?? const [];
    final bestCards = Map<String, dynamic>.from(
      data['bestCards'] as Map? ?? {},
    );
    final winningCards = <String>{
      for (final id in payouts.keys)
        for (final card in (bestCards[id] as List? ?? const []))
          if (card is String) card,
    };
    final handOver = data['handOver'] == true;
    final canRaise = view.actions.any((a) => a.id == 'raise');
    final betLabel = data['betLabel'] as String? ?? 'Raise';
    String name(String id) => view.players.firstWhere((p) => p.id == id).name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.gameText(view.info),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        PlayerList(players: view.players, you: view.you),
        if (bets.values.any((n) => n is int && n > 0))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              bets.entries
                  .where((e) => e.value is int && (e.value as int) > 0)
                  .map((e) => '${name(e.key)}: ${e.value}')
                  .join(' · '),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 12),
        Card(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Text(
                  context.gameText('${data['street'] ?? ''}'),
                  style: theme.textTheme.labelLarge,
                ),
                ActivityAnchor(
                  name: 'pot',
                  child: Text(
                    context.gameText('Pot: ${data['pot'] ?? 0} chips'),
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (pots.length > 1)
                  Text(
                    [
                      for (var i = 0; i < pots.length; i++)
                        context.gameText(
                          '${i == 0 ? 'Main' : 'Side $i'}: ${(pots[i] as Map)['amount']}',
                        ),
                    ].join(' · '),
                  ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 5; i++)
                        if (i < view.table.length)
                          _card(
                            view.table[i],
                            highlight: winningCards.contains(view.table[i]),
                          )
                        else
                          Container(
                            width: 64,
                            height: 86,
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
                Text(
                  context.gameText(view.status),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        if (handOver) ...[
          const SizedBox(height: 8),
          for (final e in payouts.entries)
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Text(
                      context.gameText('${name(e.key)} wins ${e.value} chips'),
                      style: theme.textTheme.titleMedium,
                    ),
                    if (resultHands[e.key] != null)
                      Text(context.gameText('${resultHands[e.key]}')),
                    if (bestCards[e.key] is List)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            for (final id
                                in (bestCards[e.key] as List).cast<String>())
                              _card(id, highlight: true),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          for (final e in refunds.entries)
            Text(
              context.gameText(
                '${name(e.key)}: ${e.value} uncalled chips returned',
              ),
            ),
          for (final e in shown.entries)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${name(e.key)}\n${context.gameText('${resultHands[e.key] ?? ''}')}',
                      ),
                    ),
                    for (final id in (e.value as List).cast<String>())
                      _card(id, width: 36, height: 51),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 14),
        Text(
          context.gameText('Your chips: ${stacks[view.you] ?? 0}'),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (view.hand.isNotEmpty)
          ActivityAnchor(
            name: 'hand',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final id in view.hand)
                  _card(
                    id,
                    width: 70,
                    height: 99,
                    highlight:
                        winningCards.contains(id) &&
                        payouts.containsKey(view.you),
                  ),
              ],
            ),
          ),
        if (view.privateText.isNotEmpty)
          Text(context.gameText(view.privateText), textAlign: TextAlign.center),
        if (canRaise) ...[
          const SizedBox(height: 12),
          Text(
            context.gameText(
              '$betLabel to $target · ${target - committed} additional chips',
            ),
          ),
          if (max > min)
            Slider(
              value: target.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              label: '$target',
              semanticFormatterCallback: (v) => '${v.round()} chips',
              onChanged: (v) => setState(() => _target = v.round()),
            ),
          Row(
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _target = min),
                child: const Text('Min'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => setState(() => _target = max),
                child: const Text('Max'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      widget.onAction(TableAction('raise:$target')),
                  child: Text(context.gameText('$betLabel $target')),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final action in view.actions.where((a) => a.id != 'raise'))
              if (action.id == 'nextHand')
                FilledButton(
                  onPressed: () => widget.onAction(action.toAction()),
                  child: Text(context.gameText(action.label)),
                )
              else
                OutlinedButton(
                  onPressed: () => widget.onAction(action.toAction()),
                  child: Text(context.gameText(action.label)),
                ),
          ],
        ),
        if (view.actions.isEmpty && view.phase == GamePhase.playing)
          Text(
            context.gameText(
              handOver ? 'Waiting for the next hand' : 'Waiting for players',
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
