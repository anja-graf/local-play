import { test } from 'node:test';
import assert from 'node:assert/strict';
// Node 22+ detects ES module syntax in the browser module.
import { swipePlan, addedCards } from '../assets/web_client/animations.js';
const play = { id: 'play', selection: true };
const make = (gameType, hand, actions, phase = 'playing') => ({ gameType, hand, actions, phase });
test('swipe uses selected group only when the swiped card is selected', () => {
  const state = make('president', ['a', 'b', 'c'], [play]);
  assert.deepEqual(swipePlan(state, 'a', new Set(['a', 'b'])), { id: 'play', cards: ['a','b'] });
  assert.deepEqual(swipePlan(state, 'c', new Set(['a','b'])), { id: 'play', cards: ['c'] });
});
test('UNO uses exactly one card and requires a colour for wilds', () => {
  const choices = [{id:'play_red', selection:true}, {id:'play_blue', selection:true}];
  const state = make('uno', ['WC_2', 'R4_1'], [play, ...choices]);
  assert.deepEqual(swipePlan(state,'WC_2'), {choices, cards:['WC_2']});
  assert.deepEqual(swipePlan(state,'R4_1',new Set(state.hand)), {id:'play',cards:['R4_1']});
  assert.equal(swipePlan(make('uno',['WC_2'],[play]),'WC_2'),null);
});
test('Nope, Favor and exploding kittens follow explicit actions', () => {
  const state = make('explodingKittens',['nope_1','tacocat_2','exploding_kitten_3'],[{id:'nope',selection:false}]);
  assert.deepEqual(swipePlan(state,'nope_1'),{id:'nope',cards:[]});
  assert.equal(swipePlan(state,'tacocat_2'),null);
  assert.equal(swipePlan({...state,actions:[play]},'exploding_kitten_3'),null);
  assert.deepEqual(swipePlan({...state,actions:[{id:'give',selection:true}]},'tacocat_2'),{id:'give',cards:['tacocat_2']});
});
test('never guess an action or allow a swipe out of a playing state', () => {
  for(const actions of [[{id:'playHidden',selection:true}],[{id:'give:x',selection:true}],[]])
    assert.equal(swipePlan(make('freePlay',['a'],actions),'a'),null);
  assert.equal(swipePlan(make('president',['a'],[play],'finished'),'a'),null);
  assert.equal(swipePlan(make('president',['a'],[play]),'b'),null);
  assert.equal(swipePlan(make('werewolf',['a'],[play]),'a'),null);
});
test('hand entrance diff handles reorders and duplicates', () => {
  assert.deepEqual(addedCards(['a','b'],['b','c','a']),[false,true,false]);
  assert.deepEqual(addedCards(['a'],['a','a']),[false,true]);
  assert.deepEqual(addedCards(['a'],['a']),[false]);
});
