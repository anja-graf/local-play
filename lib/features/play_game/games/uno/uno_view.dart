import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/game/game_model.dart';
import 'uno.dart';

/// Only renders the authenticated player's projection and emits TableActions.
/// GamePage owns the Scaffold, navigation and session subscription.
class UnoView extends StatefulWidget {
  final GameViewState view;
  final bool Function(TableAction) onAction;

  const UnoView({super.key, required this.view, required this.onAction});

  @override
  State<UnoView> createState() => _UnoViewState();
}

class _UnoViewState extends State<UnoView> {
  String? selected;

  @override
  void didUpdateWidget(covariant UnoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.view.version != widget.view.version ||
        !widget.view.hand.contains(selected) ||
        widget.view.phase != GamePhase.playing) {
      selected = null;
    }
  }

  void _perform(ActionView action) {
    final card = selected;
    if (action.selection && card == null) return;
    if (widget.onAction(action.toAction(card == null ? const <String>[] : [card]))) {
      if (mounted) setState(() => selected = null);
    }
  }

  bool _enabled(ActionView action) {
    if (!action.selection) return true;
    final card = selected;
    if (card == null) return false;
    final face = card.split('_').first;
    final wild = face == 'WC' || face == 'W4';
    return action.id == 'play' ? !wild : wild;
  }

  Widget _card(String id, {bool interactive = false}) {
    final active = selected == id;
    return GestureDetector(
      onTap: interactive ? () => setState(() => selected = active ? null : id) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: active ? Colors.amber : Colors.transparent, width: 2),
        ),
        child: SvgPicture.asset(
          UnoCard.assetPathForId(id), width: 72, height: 108,
          fit: BoxFit.contain,
          semanticsLabel: id.split('_').first,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final canSelect = view.actions.any((a) => a.selection);
    final drawActions = view.actions.where((a) => a.id == 'draw');
    final draw = drawActions.isEmpty ? null : drawActions.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF125B37), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final player in view.players)
              Chip(
                backgroundColor: player.turn ? Colors.amber : Colors.white,
                label: Text('${player.name}${player.id == view.you ? " (you)" : ""}'
                    '${player.bot ? " 🤖" : ""} · ${player.count ?? 0}',
                    style: const TextStyle(color: Colors.black87)),
              ),
          ]),
          const SizedBox(height: 16),
          Text(view.status, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 8),
          Text(view.info, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          Wrap(alignment: WrapAlignment.center, spacing: 24, runSpacing: 12, children: [
            Column(children: [
              const Text('Draw pile', style: TextStyle(color: Colors.white)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: draw == null ? null : () => _perform(draw),
                child: Container(
                  width: 72, height: 108,
                  decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 2)),
                  alignment: Alignment.center,
                  child: const Text('UNO', style: TextStyle(color: Colors.red, fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
            Column(children: [
              Text(view.tableLabel, style: const TextStyle(color: Colors.white)),
              for (final id in view.table) _card(id),
            ]),
          ]),
          const SizedBox(height: 24),
          const Text('Your cards', textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.center, children: [
            for (final id in view.hand) _card(id, interactive: canSelect),
          ]),
          const SizedBox(height: 16),
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final action in view.actions)
              FilledButton(onPressed: _enabled(action) ? () => _perform(action) : null,
                child: Text(action.label)),
          ]),
        ],
      ),
    );
  }
}
