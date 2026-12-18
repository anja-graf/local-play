import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import 'free_play_definition.dart';
import 'free_play_options.dart';

class FreePlayLobbySettings extends StatelessWidget {
  const FreePlayLobbySettings({
    super.key,
    required this.definition,
    required this.onChanged,
  });
  final FreePlayDefinition definition;
  final ValueChanged<FreePlayDefinition>? onChanged;
  @override
  Widget build(BuildContext context) {
    final options = definition.options;
    void update({
      int? lowestRank,
      int? jokers,
      String? cardBack,
      String? cardSet,
      bool? stackedTable,
    }) {
      onChanged?.call(
        FreePlayDefinition(
          options: FreePlayOptions(
            lowestRank: lowestRank ?? options.lowestRank,
            jokers: jokers ?? options.jokers,
            cardBack: cardBack ?? options.cardBack,
            cardSet: cardSet ?? options.cardSet,
            stackedTable: stackedTable ?? options.stackedTable,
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
              context.gameText('Deck settings'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              context.gameText(
                '${options.deckSize} cards · Ace always included',
              ),
            ),
            const SizedBox(height: 8),
            _choice<int>(
              context,
              context.gameText('Lowest rank'),
              options.lowestRank,
              [for (var i = 2; i <= 10; i++) i],
              (v) => update(lowestRank: v),
            ),
            _choice<int>(
              context,
              context.gameText('Jokers'),
              options.jokers,
              const [0, 1, 2],
              (v) => update(jokers: v),
            ),
            _choice<String>(
              context,
              context.gameText('Card set'),
              options.cardSet,
              FreePlayOptions.sets,
              (v) => update(cardSet: v),
            ),
            _choice<String>(
              context,
              context.gameText('Card back'),
              options.cardBack,
              FreePlayOptions.backs,
              (v) => update(cardBack: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.gameText('Stack cards on table')),
              value: options.stackedTable,
              onChanged: onChanged == null
                  ? null
                  : (v) => update(stackedTable: v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice<T>(
    BuildContext context,
    String label,
    T value,
    List<T> choices,
    ValueChanged<T> change,
  ) => Row(
    children: [
      Expanded(child: Text(label)),
      Expanded(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          items: [
            for (final item in choices)
              DropdownMenuItem<T>(
                value: item,
                child: Text(context.gameText('$item')),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (v) {
                  if (v != null) change(v);
                },
        ),
      ),
    ],
  );
}
