import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import 'poker_definition.dart';

class PokerLobbySettings extends StatelessWidget {
  const PokerLobbySettings({
    super.key,
    required this.definition,
    required this.onChanged,
  });
  final PokerDefinition definition;
  final ValueChanged<PokerDefinition>? onChanged;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.gameText('Poker settings'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _choice(
            context.gameText('Starting chips'),
            definition.startingChips,
            [500, 1000, 2000],
            (n) => onChanged?.call(
              PokerDefinition(startingChips: n, bigBlind: definition.bigBlind),
            ),
          ),
          _choice(
            context.gameText('Big blind'),
            definition.bigBlind,
            [10, 20, 50],
            (n) => onChanged?.call(
              PokerDefinition(
                startingChips: definition.startingChips,
                bigBlind: n,
              ),
            ),
          ),
          Text(
            context.gameText(
              'Small blind: ${definition.bigBlind ~/ 2} · Virtual chips only',
            ),
          ),
        ],
      ),
    ),
  );

  Widget _choice(
    String label,
    int current,
    List<int> values,
    ValueChanged<int> update,
  ) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<int>(
        value: current,
        items: [
          for (final n in {...values, current})
            DropdownMenuItem(value: n, child: Text('$n')),
        ],
        onChanged: onChanged == null
            ? null
            : (n) {
                if (n != null) update(n);
              },
      ),
    ],
  );
}
