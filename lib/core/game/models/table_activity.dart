/// Public, presentation-only events. Never store private hand IDs, secret votes,
/// tokens or arbitrary action payloads here. Only explicitly public cards may
/// be supplied by the game which revealed them.
class TableActivity {
  static const limit = 16;
  int _sequence = 0;
  final _events = <Map<String, dynamic>>[];

  List<Map<String, dynamic>> get events => List.unmodifiable(_events);

  void add(
    String actor,
    String kind,
    String label, {
    int count = 1,
    String? target,
    List<String> publicCards = const [],
  }) {
    _events.add(
      Map<String, dynamic>.unmodifiable({
        'id': ++_sequence,
        'actor': actor,
        'kind': kind,
        'label': label,
        'count': count,
        if (target != null) 'target': target,
        if (publicCards.isNotEmpty) 'cards': List.unmodifiable(publicCards),
      }),
    );
    if (_events.length > limit) _events.removeAt(0);
  }
}
