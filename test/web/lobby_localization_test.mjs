import test from 'node:test';
import assert from 'node:assert/strict';
import { translateGameText as tr } from '../../assets/web_client/settings.js';
import { gameMessages } from '../../assets/web_client/localizations.js';

const waiting = 'Waiting for the host to start the game';
test('all supported locales translate actual lobby messages and preserve counts', () => {
  assert.equal(Object.keys(gameMessages).length, 48);
  for (const [locale, catalogue] of Object.entries(gameMessages)) {
    for (const source of [waiting, 'Wait for the host to start', 'Session is closed', 'Game already started', '{count} bots', '{count} players', 'At least {count} players are required.', 'Too many players. Remove {count} before starting (max {max}).']) {
      assert.ok(catalogue[source], `${locale}: ${source}`);
    }
    if (locale !== 'en') {
      assert.notEqual(tr(locale, waiting), waiting, locale);
      assert.notEqual(tr(locale, '4 players · 2 bots'), '4 players · 2 bots', locale);
    }
    const info = tr(locale, '4 players · 2 bots');
    assert.match(info, /4.*2/u, locale);
    const blocker = tr(locale, 'Too many players. Remove 3 before starting (max 5).');
    assert.match(blocker, /3/u, locale);
    assert.match(blocker, /5/u, locale);
    assert.ok(!blocker.includes('{'), locale);
  }
});
test('German and Swedish lobby status matches the host payload exactly', () => {
  assert.equal(tr('de', waiting), 'Warte darauf, dass der Host das Spiel startet.');
  assert.equal(tr('sv', waiting), 'Väntar på att värden ska starta spelet.');
  assert.equal(tr('de', '4 players · 2 bots'), '4 Spieler · Bots: 2');
  assert.equal(tr('sv', 'At least 3 players are required.'), 'Minst 3 spelare krävs.');
  assert.equal(tr('en', waiting), waiting);
});
