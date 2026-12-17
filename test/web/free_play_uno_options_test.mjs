import { test } from 'node:test';
import assert from 'node:assert/strict';
import { freePlayAsset, freePlayBack } from '../../assets/web_client/games/free_play_assets.js';
import { swipePlan } from '../../assets/web_client/animations.js';
import { rememberPlayOrigin, consumePlayOrigin } from '../../assets/web_client/table_activity.js';

test('card set and backs use only known host paths', () => {
  assert.equal(freePlayAsset('heart_ace', {cardSet:'minimal'}), '/cards/free_play/heart_ace.svg');
  assert.equal(freePlayAsset('heart_ace', {cardSet:'classic'}), '/cards/heart_ace.svg');
  assert.equal(freePlayAsset('joker_red', {}), '/cards/free_play/joker_red.svg');
  assert.equal(freePlayAsset('back', {cardBack:'green'}), '/cards/free_play/back_green.svg');
  assert.equal(freePlayAsset('../secret', {}), null);
  assert.equal(freePlayBack({cardBack:'../secret'}), '/cards/back.svg');
});
test('identical number selection is sent together only when enabled', () => {
  const state = {phase:'playing',gameType:'uno',hand:['G7_1','G7_2'],actions:[{id:'play',selection:true}], gameData:{identicalNumbers:true,playableCards:['G7_1','G7_2']}};
  assert.deepEqual(swipePlan(state,'G7_1',new Set(state.hand)), {id:'play',cards:state.hand});
  state.gameData.identicalNumbers=false;
  assert.deepEqual(swipePlan(state,'G7_1',new Set(state.hand)), {id:'play',cards:['G7_1']});
});
test('jump-in swipe only submits a matching card', () => {
  const state={phase:'playing',gameType:'uno',table:['R5_0'],hand:['R5_1','G5_1'],actions:[{id:'jumpIn',selection:true}],gameData:{playableCards:['R5_1']}};
  assert.deepEqual(swipePlan(state,'R5_1'),{id:'jumpIn',cards:['R5_1']});
  assert.equal(swipePlan(state,'G5_1'),null);
});
test('cancelled origin removes its ghost; accepted event transfers ownership', () => {
  let removed=0;
  const origin={x:1,y:2,ghost:{remove(){removed++}}};
  rememberPlayOrigin(origin); consumePlayOrigin(); assert.equal(removed,1);
  rememberPlayOrigin(origin); assert.equal(consumePlayOrigin({keepGhost:true}),origin);
  assert.equal(removed,1);
  assert.equal(consumePlayOrigin(),null);
});
