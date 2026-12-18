import test from 'node:test';
import assert from 'node:assert/strict';
import { givePlan, deckDropAction, addHeldSelection, swipePlan } from '../../assets/web_client/animations.js';
import { gameMessages } from '../../assets/web_client/localizations.js';
const player = id => ({id});
const base = {phase:'playing',gameType:'freePlay',you:'host',players:[player('host'),player('guest'),player('other')],hand:['heart_ace','spade_ace','club_two'],table:['heart_two'],gameData:{drawCount:40},actions:[{id:'draw'},{id:'drawTable'},{id:'play',selection:true},{id:'give:guest',selection:true}]};
const hand = {left:20,top:200,right:320,bottom:400}, table={left:180,top:20,right:320,bottom:170};
test('deck drops choose only supported host actions at the actual destination',()=>{
  assert.equal(deckDropAction(base,{x:100,y:260},hand,table),'draw');
  assert.equal(deckDropAction(base,{x:260,y:80},hand,table),'drawTable');
  assert.equal(deckDropAction(base,{x:5,y:5},hand,table),null);
  assert.equal(deckDropAction({...base,phase:'finished'},{x:100,y:260},hand,table),null);
  assert.equal(deckDropAction({...base,gameData:{drawCount:0}},{x:100,y:260},hand,table),null);
  assert.equal(deckDropAction({...base,gameType:'blackjack',actions:[{id:'hit'}]},{x:100,y:260},hand,table),'hit');
});
test('free play gives only to an authorized other player, with selected cards',()=>{
  assert.deepEqual(givePlan(base,'heart_ace','guest',new Set(['heart_ace','spade_ace'])),{id:'give:guest',cards:['heart_ace','spade_ace']});
  assert.equal(givePlan(base,'heart_ace','host'),null);
  assert.equal(givePlan(base,'heart_ace','other'),null);
  assert.equal(givePlan(base,'unknown','guest'),null);
});
test('Exploding Kittens Favor only accepts one card and the actual recipient',()=>{
  const state={...base,gameType:'explodingKittens',hand:['attack_0','skip_0'],gameData:{giveTargetId:'other'},actions:[{id:'give',selection:true}]};
  assert.deepEqual(givePlan(state,'attack_0','other',new Set(state.hand)),{id:'give',cards:['attack_0']});
  assert.equal(givePlan(state,'attack_0','guest'),null);
  assert.equal(givePlan({...state,gameData:{}},'attack_0','other'),null);
  assert.equal(addHeldSelection(state,'attack_0','skip_0',new Set()),false);
});
test('second touch adds held and tapped cards; releasing sends both',()=>{
  const selected=new Set(['club_two']);
  assert.equal(addHeldSelection(base,'heart_ace','spade_ace',selected),true);
  assert.deepEqual([...selected],['heart_ace','spade_ace']);
  assert.deepEqual(swipePlan(base,'heart_ace',selected),{id:'play',cards:['heart_ace','spade_ace']});
  assert.equal(addHeldSelection(base,'heart_ace','spade_ace',selected),true);
  assert.deepEqual([...selected],['heart_ace']);
});
test('UNO multitouch respects identical-number rule, playable cards, and single wild',()=>{
  const state={...base,gameType:'uno',hand:['R7_0','R7_1','B7_0','WC_0'],gameData:{identicalNumbers:true,playableCards:['R7_0','R7_1','WC_0']},actions:[{id:'play',selection:true},{id:'play_red',selection:true}]};
  const selected=new Set();
  assert.equal(addHeldSelection(state,'R7_0','R7_1',selected),true);
  assert.equal(addHeldSelection(state,'R7_0','B7_0',selected),false);
  assert.equal(addHeldSelection(state,'R7_0','WC_0',selected),false);
  assert.equal(addHeldSelection({...state,gameData:{identicalNumbers:false}},'R7_0','R7_1',selected),false);
  assert.deepEqual(swipePlan(state,'R7_0',selected),{id:'play',cards:['R7_0','R7_1']});
  assert.ok(swipePlan(state,'WC_0').choices.length);
});
test('all 48 languages have difficulty choices',()=>{
  assert.equal(Object.keys(gameMessages).length,48);
  for(const [lang,catalogue] of Object.entries(gameMessages)) for(const key of ['Easy','Normal','Hard']) assert.ok(catalogue[key],`${lang}: ${key}`);
});
