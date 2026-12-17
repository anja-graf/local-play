import 'package:flutter_test/flutter_test.dart';
import 'package:localplay/l10n/game_messages.g.dart';
import 'package:localplay/l10n/game_text.dart';

void main() {
  test('game labels exist for all supported languages', () {
    expect(gameMessages.length, 48);
    for (final entry in gameMessages.entries) {
      for (final label in [
        'UNO rules',
        'Jump in',
        'Deck settings',
        'Starting chips',
        'Your turn',
        'Recent actions',
        'Draw card',
        'Roll dice',
        'Same number and colour, in one turn',
        'Play an identical number and colour even outside your turn',
        'Allow +2 and +4 in either order; penalties add up',
        'Standard UNO: the penalized player misses a turn',
        '{count} cards · Ace always included',
        'Small blind: {count} · Virtual chips only',
      ]) {
        expect(entry.value[label], isNotEmpty, reason: '${entry.key}: $label');
      }
    }
  });
  test('translated messages preserve names and counts', () {
    expect(
      translateGameText('de', 'Blue must call UNO!'),
      'Blue muss UNO sagen!',
    );
    expect(translateGameText('de', 'Draw 6 cards'), '6 Karten ziehen');
    expect(
      translateGameText(
        'sv',
        'Colour: RED · Draw pile: 7 · Direction: clockwise',
      ),
      'Färg: RÖD · Draghög: 7 · Riktning: medurs',
    );
    expect(
      translateGameText('de', 'Your role: WEREWOLF · eliminated'),
      'Deine Rolle: WERWOLF · eliminiert',
    );
    expect(translateGameText('de', 'Ace of hearts'), 'Herz-Ass');
  });
  test('English and unsupported messages are unchanged', () {
    expect(translateGameText('en', 'Draw 6 cards'), 'Draw 6 cards');
    expect(
      translateGameText('fr', 'Unrecognized host message'),
      'Unrecognized host message',
    );
    expect(translateGameText('zz', 'UNO rules'), 'UNO rules');
  });
}
