import 'package:flutter/material.dart';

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
    }) {
      onChanged?.call(
        FreePlayDefinition(
          options: FreePlayOptions(
            lowestRank: lowestRank ?? options.lowestRank,
            jokers: jokers ?? options.jokers,
            cardBack: cardBack ?? options.cardBack,
            cardSet: cardSet ?? options.cardSet,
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
              'Deck settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('${options.deckSize} cards · Ace always included'),
            const SizedBox(height: 8),
            _choice<int>('Lowest rank', options.lowestRank, [
              for (var i = 2; i <= 10; i++) i,
            ], (v) => update(lowestRank: v)),
            _choice<int>('Jokers', options.jokers, const [
              0,
              1,
              2,
            ], (v) => update(jokers: v)),
            _choice<String>(
              'Card set',
              options.cardSet,
              FreePlayOptions.sets,
              (v) => update(cardSet: v),
            ),
            _choice<String>(
              'Card back',
              options.cardBack,
              FreePlayOptions.backs,
              (v) => update(cardBack: v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice<T>(
    String label,
    T value,
    List<T> choices,
    ValueChanged<T> change,
  ) => Row(
    children: [
      Expanded(child: Text(label)),
      DropdownButton<T>(
        value: value,
        items: [
          for (final item in choices)
            DropdownMenuItem<T>(value: item, child: Text('$item')),
        ],
        onChanged: onChanged == null
            ? null
            : (v) {
                if (v != null) change(v);
              },
      ),
    ],
  );
}
