import { test } from 'node:test';
import assert from 'node:assert/strict';
import { freshEvents, turnPresentation } from '../../assets/web_client/table_activity.js';
const event = (id, actor = 'b') => ({ id, actor, kind: 'play', label: 'Played a card' });
const state = (events, round = 5, actions = []) => ({ you: 'a', gameType: 'uno', phase: 'playing',
  players: [{id:'a',name:'A'}, {id:'b',name:'B',turn:true}], actions,
  gameData: {activity:events, activityRound:round} });
test('initial snapshot does not replay; skipped polls deliver all retained events once', () => {
  const first = freshEvents(state([event(1)]), {key:null,id:0});
  assert.deepEqual(first.events, []);
  const next = freshEvents(state([event(1),event(2),event(3)]), first.cursor);
  assert.deepEqual(next.events.map(e => e.id), [2,3]);
  assert.deepEqual(freshEvents(state([event(1),event(2),event(3)]),next.cursor).events, []);
});
test('new round and reconnect establish a fresh cursor', () => {
  const previous = freshEvents(state([event(9)]), {key:null,id:0});
  assert.deepEqual(freshEvents(state([event(1)],6),previous.cursor).events, []);
  assert.deepEqual(freshEvents(null,previous.cursor).cursor,{key:null,id:0});
});
test('actual playable actions drive your-turn prompt, not difficulty settings', () => {
  assert.deepEqual(turnPresentation(state([],5,[{id:'difficulty_easy'}])), {ready:false,text:'B’s turn'});
  assert.deepEqual(turnPresentation(state([],5,[{id:'catch_uno'}])), {ready:true,text:'You can act'});
  const own = state([],5,[{id:'draw'}]); own.players[0].turn = true; own.players[1].turn=false;
  assert.deepEqual(turnPresentation(own),{ready:true,text:'Your turn'});
});
