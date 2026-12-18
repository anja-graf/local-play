import test from 'node:test';
import assert from 'node:assert/strict';
import {handDropAction, deckDropAction, tableDropAction} from '../../assets/web_client/animations.js';

const uno = {phase:'playing',gameType:'uno',you:'host',players:[{id:'host'},{id:'guest'}],hand:['R7_0','R7_1'],table:['R2_0'],gameData:{identicalNumbers:true,playableCards:['R7_0','R7_1']},actions:[{id:'play',selection:true}]};
const free = {phase:'playing',gameType:'freePlay',you:'host',players:uno.players,hand:['heart_ace'],table:['back'],gameData:{drawCount:1,tableSlots:[0]},actions:[{id:'draw'},{id:'drawGive:guest'},{id:'play',selection:true},{id:'returnDeck',selection:true},{id:'give:guest',selection:true},{id:'tableGive:0:guest'},{id:'tableDeck:0'},{id:'take:0'}]};

test('UNO flick over another player still plays to the discard pile',()=>{
  assert.deepEqual(handDropAction(uno,'R7_0',new Set(),{recipient:'guest',swiped:true}),{id:'play',cards:['R7_0']});
  assert.deepEqual(handDropAction(uno,'R7_0',new Set(uno.hand),{recipient:'guest',swiped:true}),{id:'play',cards:uno.hand});
  assert.equal(handDropAction(uno,'R7_0',new Set(),{recipient:'guest',swiped:false}),null);
});
test('deal to a valid player or return a card to an empty draw pile',()=>{
  assert.equal(deckDropAction(free,{x:0,y:0},null,null,'guest'),'drawGive:guest');
  assert.equal(deckDropAction({...free,gameData:{drawCount:0}},{x:0,y:0},null,null,'guest'),null);
  assert.equal(deckDropAction(free,{x:0,y:0},null,null,'host'),null);
  assert.deepEqual(handDropAction({...free,gameData:{drawCount:0}},'heart_ace',new Set(),{onDeck:true}),{id:'returnDeck',cards:['heart_ace']});
});
test('table card drop resolves only the authorized slot and destination',()=>{
  assert.deepEqual(tableDropAction(free,0,{recipient:'guest'}),{id:'tableGive:0:guest',cards:[]});
  assert.deepEqual(tableDropAction(free,0,{onDeck:true}),{id:'tableDeck:0',cards:[]});
  assert.deepEqual(tableDropAction(free,0,{onHand:true}),{id:'take:0',cards:[]});
  assert.equal(tableDropAction(free,1,{recipient:'guest'}),null);
  assert.equal(tableDropAction(free,0,{recipient:'unknown'}),null);
  assert.equal(tableDropAction({...free,phase:'finished'},0,{onDeck:true}),null);
});
