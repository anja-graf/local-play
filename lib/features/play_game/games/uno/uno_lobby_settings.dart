import 'package:flutter/material.dart';

import 'uno_definition.dart';
import 'uno_rules.dart';

class UnoLobbySettings extends StatelessWidget {
  const UnoLobbySettings({
    super.key,
    required this.definition,
    required this.onChanged,
  });
  final UnoDefinition definition;
  final ValueChanged<UnoDefinition>? onChanged;
  @override
  Widget build(BuildContext context) {
    final rules = definition.rules;
    void update({
      int? startingCards,
      bool? identicalNumbers,
      bool? stackDrawCards,
      bool? skipAfterPenalty,
      bool? jumpIn,
    }) {
      onChanged?.call(
        UnoDefinition(
          rules: UnoRules(
            startingCards: startingCards ?? rules.startingCards,
            identicalNumbers: identicalNumbers ?? rules.identicalNumbers,
            stackDrawCards: stackDrawCards ?? rules.stackDrawCards,
            skipAfterPenalty: skipAfterPenalty ?? rules.skipAfterPenalty,
            jumpIn: jumpIn ?? rules.jumpIn,
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('UNO rules', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Starting cards: ${rules.startingCards}'),
            Slider(
              min: 1,
              max: 15,
              divisions: 14,
              value: rules.startingCards.toDouble(),
              label: '${rules.startingCards}',
              onChanged: onChanged == null
                  ? null
                  : (v) => update(startingCards: v.round()),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Play identical cards together'),
              subtitle: const Text('Same number and colour, in one turn'),
              value: rules.identicalNumbers,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(identicalNumbers: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jump in'),
              subtitle: const Text(
                'Play an identical number and colour even outside your turn',
              ),
              value: rules.jumpIn,
              onChanged: onChanged == null ? null : (v) => update(jumpIn: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Stack draw cards'),
              subtitle: const Text(
                'Allow +2 and +4 in either order; penalties add up',
              ),
              value: rules.stackDrawCards,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(stackDrawCards: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Skip turn after draw penalty'),
              subtitle: const Text(
                'Standard UNO: the penalized player misses a turn',
              ),
              value: rules.skipAfterPenalty,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(skipAfterPenalty: v),
            ),
          ],
        ),
      ),
    );
  }
}
