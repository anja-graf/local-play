import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import 'uno_definition.dart';
import 'uno_rules.dart';
import 'uno.dart';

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
      bool? playAfterDraw,
    }) {
      onChanged?.call(
        UnoDefinition(
          botDifficulty: definition.botDifficulty,
          rules: UnoRules(
            startingCards: startingCards ?? rules.startingCards,
            identicalNumbers: identicalNumbers ?? rules.identicalNumbers,
            stackDrawCards: stackDrawCards ?? rules.stackDrawCards,
            skipAfterPenalty: skipAfterPenalty ?? rules.skipAfterPenalty,
            jumpIn: jumpIn ?? rules.jumpIn,
            playAfterDraw: playAfterDraw ?? rules.playAfterDraw,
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
            Text(
              context.gameText('UNO rules'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(context.gameText('Starting cards: ${rules.startingCards}')),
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
              title: Text(context.gameText('Play identical cards together')),
              subtitle: Text(
                context.gameText('Same number and colour, in one turn'),
              ),
              value: rules.identicalNumbers,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(identicalNumbers: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.gameText('Play the drawn card or pass')),
              value: rules.playAfterDraw,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(playAfterDraw: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.gameText('Jump in')),
              subtitle: Text(
                context.gameText(
                  'Play an identical number and colour even outside your turn',
                ),
              ),
              value: rules.jumpIn,
              onChanged: onChanged == null ? null : (v) => update(jumpIn: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.gameText('Stack draw cards')),
              subtitle: Text(
                context.gameText(
                  'Allow +2 and +4 in either order; penalties add up',
                ),
              ),
              value: rules.stackDrawCards,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(stackDrawCards: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.gameText('Skip turn after draw penalty')),
              subtitle: Text(
                context.gameText(
                  'Standard UNO: the penalized player misses a turn',
                ),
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

/// Difficulty is a lobby option, never an action inside an active game.
class UnoBotSettings extends StatelessWidget {
  const UnoBotSettings({
    super.key,
    required this.definition,
    required this.onChanged,
  });
  final UnoDefinition definition;
  final ValueChanged<UnoDefinition>? onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(context.l10n.botDifficulty),
    trailing: DropdownButton<RobotDifficulty>(
      value: definition.botDifficulty,
      items: [
        for (final d in RobotDifficulty.values)
          DropdownMenuItem(
            value: d,
            child: Text(
              context.gameText(switch (d) {
                RobotDifficulty.easy => 'Easy',
                RobotDifficulty.medium => 'Normal',
                RobotDifficulty.hard => 'Hard',
              }),
            ),
          ),
      ],
      onChanged: onChanged == null
          ? null
          : (value) {
              if (value != null) {
                onChanged?.call(
                  UnoDefinition(rules: definition.rules, botDifficulty: value),
                );
              }
            },
    ),
  );
}
