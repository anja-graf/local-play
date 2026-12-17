import test from 'node:test';
import assert from 'node:assert/strict';
import { translateGameText as tr } from '../../assets/web_client/settings.js';
import { gameMessages, languageNames } from '../../assets/web_client/localizations.js';
import { activityHistoryText, turnPresentation } from '../../assets/web_client/table_activity.js';

test('all 48 locales have the shared game labels', () => {
  assert.deepEqual(Object.keys(gameMessages).sort(), Object.keys(languageNames).sort());
  assert.equal(Object.keys(gameMessages).length, 48);
  for (const [locale, catalogue] of Object.entries(gameMessages)) {
    for (const label of ['UNO rules','Jump in','Deck settings','Starting chips','Your turn','Recent actions','Draw card','Roll dice','Same number and colour, in one turn','Play an identical number and colour even outside your turn','Allow +2 and +4 in either order; penalties add up','Standard UNO: the penalized player misses a turn','{count} cards · Ace always included','Small blind: {count} · Virtual chips only']) {
      assert.ok(catalogue[label], `${locale}: ${label}`);
    }
  }
});
test('localized dynamic messages preserve player names and counts', () => {
  assert.equal(tr('de','Blue must call UNO!'), 'Blue muss UNO sagen!');
  assert.equal(tr('de','Draw 6 cards'), '6 Karten ziehen');
  assert.equal(tr('sv','Colour: RED · Draw pile: 7 · Direction: clockwise'), 'Färg: RÖD · Draghög: 7 · Riktning: medurs');
  assert.equal(tr('de','Your role: WEREWOLF · eliminated'), 'Deine Rolle: WERWOLF · eliminiert');
  assert.equal(tr('de','Ace of hearts'), 'Herz-Ass');
});
test('history translation does not modify the event or the player name', () => {
  const state = {you:'host', phase:'playing', players:[{id:'host',name:'Blue',turn:true}], actions:[{id:'play'}]};
  const event = {id:1,actor:'host',kind:'play',label:'Played a card',cards:['heart_ace']};
  const before = JSON.stringify({state,event});
  assert.equal(activityHistoryText(state,event), 'Blue Played a card: Ace of hearts');
  assert.equal(activityHistoryText(state,event,s=>tr('de',s)), 'Blue hat eine Karte gespielt: Herz-Ass');
  assert.equal(turnPresentation(state).text, 'Your turn');
  assert.equal(tr('sv',turnPresentation(state).text), 'Din tur');
  assert.equal(JSON.stringify({state,event}), before);
});
test('English, unknown locale, untranslated strings and prototype-like names remain unchanged', () => {
  assert.equal(tr('en','Draw 6 cards'),'Draw 6 cards');
  assert.equal(tr('zz','UNO rules'),'UNO rules');
  assert.equal(tr('fr','Unrecognized host message'),'Unrecognized host message');
  assert.equal(tr('de','constructor'),'constructor');
  assert.equal(tr('de','__proto__ must call UNO!'),'__proto__ muss UNO sagen!');
});
