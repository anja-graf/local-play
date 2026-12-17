import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

import '../../../../core/game/game_model.dart';
import '../../widgets/player_avatar.dart';
import '../../widgets/table_activity_layer.dart';

class LudoView extends StatelessWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;
  const LudoView({super.key, required this.view, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final data = view.gameData;
    final size = data['size'] as int? ?? 15;
    final cells = List<int>.from(data['cells'] as List? ?? []);
    final pieces = (data['pieces'] as List? ?? []).cast<Map>();
    final groups = <int, List<Map>>{};
    for (final p in pieces) {
      if (p['finished'] == true) continue;
      final key = (p['row'] as int) * size + (p['col'] as int);
      (groups[key] ??= []).add(p);
    }
    final actions = {for (final a in view.actions) a.id: a};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.gameText(view.status),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(context.gameText(view.info)),
        if (!ActivityAnchor.hasHeader(context))
          Wrap(
            spacing: 8,
            children: [
              for (final p in view.players)
                Chip(
                  avatar: PlayerAvatar(avatar: p.avatar, bot: p.bot),
                  label: Text(
                    '${p.turn ? '▶ ' : ''}${p.name}${p.id == view.you ? ' (${context.l10n.you})' : ''} · ${context.gameText(p.note)}',
                  ),
                ),
            ],
          ),
        const SizedBox(height: 12),
        if (cells.length == size * size)
          ActivityAnchor(
            name: 'board',
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = constraints.maxWidth / size;
                  return Stack(
                    children: [
                      for (var i = 0; i < cells.length; i++)
                        Positioned(
                          left: (i % size) * side,
                          top: (i ~/ size) * side,
                          width: side,
                          height: side,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(cells[i]),
                              border: Border.all(
                                color: const Color(0x33707070),
                                width: .5,
                              ),
                            ),
                          ),
                        ),
                      for (final entry in groups.entries)
                        Positioned(
                          left: (entry.key % size) * side,
                          top: (entry.key ~/ size) * side,
                          width: side,
                          height: side,
                          child: Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                for (final p in entry.value)
                                  GestureDetector(
                                    onTap:
                                        actions.containsKey('move_${p['id']}')
                                        ? () {
                                            onAction(
                                              TableAction('move_${p['id']}'),
                                            );
                                          }
                                        : null,
                                    child: Container(
                                      width:
                                          side /
                                          (entry.value.length == 1
                                              ? 1
                                              : (entry.value.length <= 4
                                                    ? 2
                                                    : 4)),
                                      height:
                                          side /
                                          (entry.value.length == 1
                                              ? 1
                                              : (entry.value.length <= 4
                                                    ? 2
                                                    : 4)),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Color(p['color'] as int),
                                        border: Border.all(
                                          color:
                                              actions.containsKey(
                                                'move_${p['id']}',
                                              )
                                              ? Colors.white
                                              : Colors.black54,
                                          width:
                                              actions.containsKey(
                                                'move_${p['id']}',
                                              )
                                              ? 2
                                              : .7,
                                        ),
                                      ),
                                      child: FittedBox(
                                        child: Text(
                                          '${p['number']}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        const SizedBox(height: 12),
        ActivityAnchor(
          name: 'dice',
          child: Center(
            child: OutlinedButton.icon(
              onPressed: actions.containsKey('roll')
                  ? () => onAction(const TableAction('roll'))
                  : null,
              icon: const Icon(Icons.casino),
              label: Text(
                context.gameText('Dice: ${data['dice'] ?? '–'}'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (final a in view.actions)
              FilledButton(
                onPressed: () {
                  onAction(a.toAction());
                },
                child: Text(context.gameText(a.label)),
              ),
          ],
        ),
      ],
    );
  }
}
