import { test } from 'node:test';
import assert from 'node:assert/strict';
import { dropPlays } from '../../assets/web_client/animations.js';
import { rememberPlayOrigin, consumePlayOrigin } from '../../assets/web_client/table_activity.js';
const table = {left:20,top:60,right:180,bottom:175};
test('drag to the actual table supports diagonal and sideways drops', () => {
  assert.equal(dropPlays({x:260,y:300},{x:120,y:140},table,800),true);
  assert.equal(dropPlays({x:260,y:120},{x:120,y:120},table,800),true);
});
test('short taps and drops outside the table do not submit an action', () => {
  assert.equal(dropPlays({x:260,y:300},{x:262,y:298},table,80),false);
  assert.equal(dropPlays({x:260,y:300},{x:10,y:290},table,800),false);
});
test('upward flick still plays without touching the table', () => {
  assert.equal(dropPlays({x:260,y:400},{x:255,y:370},table,30),true);
  assert.equal(dropPlays({x:260,y:400},{x:255,y:370},table,800),false);
});
test('local drag origin is consumed exactly once', () => {
  rememberPlayOrigin({x:10,y:20});
  assert.deepEqual(consumePlayOrigin(),{x:10,y:20});
  assert.equal(consumePlayOrigin(),null);
});
