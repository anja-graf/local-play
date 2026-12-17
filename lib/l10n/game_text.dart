import 'game_messages.g.dart';

final _placeholder = RegExp(r'\{(\w+)\}');
const _numeric = {'count', 'number', 'min', 'max', 'current'};
const _translatedValues = {'color', 'role', 'result'};

class _DisplayTemplate {
  _DisplayTemplate(this.source, this.translation) {
    var offset = 0;
    final pattern = StringBuffer('^');
    for (final match in _placeholder.allMatches(source)) {
      pattern.write(RegExp.escape(source.substring(offset, match.start)));
      final name = match.group(1)!;
      names.add(name);
      pattern.write(_numeric.contains(name) ? r'(\d+)' : r'(.+?)');
      offset = match.end;
    }
    pattern.write(RegExp.escape(source.substring(offset)));
    pattern.write(r'$');
    regex = RegExp(pattern.toString());
  }
  final String source;
  final String translation;
  final names = <String>[];
  late final RegExp regex;
}

final _templates = <String, List<_DisplayTemplate>>{};

/// Translate display text only. Never pass the result back to a game, compare
/// it to an action ID, or use it for reconnect / animation decisions.
/// Legacy host messages remain English on the wire. Unknown text is preserved.
String translateGameText(String language, String value) {
  if (language == 'en' || value.isEmpty) return value;
  final catalogue = gameMessages[language];
  if (catalogue == null) return value;
  final templates = _templates.putIfAbsent(language, () {
    final entries =
        catalogue.entries.where((e) => _placeholder.hasMatch(e.key)).toList()
          ..sort(
            (a, b) => b.key
                .replaceAll(_placeholder, '')
                .length
                .compareTo(a.key.replaceAll(_placeholder, '').length),
          );
    return entries.map((e) => _DisplayTemplate(e.key, e.value)).toList();
  });
  String? match(String text) {
    final exact = catalogue[text];
    if (exact != null) return exact;
    for (final template in templates) {
      if (text.contains(' · ') && !template.source.contains(' · ')) continue;
      final m = template.regex.firstMatch(text);
      if (m == null) continue;
      final args = <String, String>{};
      for (var i = 0; i < template.names.length; i++) {
        final name = template.names[i];
        final raw = m.group(i + 1)!;
        args[name] = _translatedValues.contains(name)
            ? catalogue[raw] ?? raw
            : raw;
      }
      return template.translation.replaceAllMapped(
        _placeholder,
        (m) => args[m.group(1)] ?? m.group(0)!,
      );
    }
    return null;
  }

  // Match a complete known message first, then individual composite fields.
  // No substring replacement of arbitrary text or player names.
  return match(value) ??
      value
          .split('\n')
          .map((line) {
            return match(line) ??
                line
                    .split(' · ')
                    .map((part) => match(part) ?? part)
                    .join(' · ');
          })
          .join('\n');
}
