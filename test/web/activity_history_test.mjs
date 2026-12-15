import { test } from 'node:test';
import assert from 'node:assert/strict';
import { historyCardName, activityHistoryText } from '../../assets/web_client/table_activity.js';
const state = {players:[{id:'a',name:'Alice'},{id:'b',name:'Bob'}], hand:['heart_ace']};
test('public card names remove physical serial numbers', () => {
  assert.equal(historyCardName('G7_24'), 'Green 7');
  assert.equal(historyCardName('RA2_5'), 'Red Draw Two');
  assert.equal(historyCardName('W4_4'), 'Wild Draw Four');
  assert.equal(historyCardName('heart_ace'), 'Ace of hearts');
  assert.equal(historyCardName('see_the_future_8'), 'See The Future');
});
test('history uses public cards and recipients, never private hand', () => {
  assert.equal(activityHistoryText(state,{actor:'a',kind:'play',label:'Played a card (chose green)',cards:['W4_4']}),'Alice Played a card (chose green): Wild Draw Four');
  assert.equal(activityHistoryText(state,{actor:'a',kind:'play',label:'Played face down',count:2}),'Alice Played 2 cards face down');
  assert.equal(activityHistoryText(state,{actor:'a',kind:'give',label:'Gave 1 card(s)',target:'b',count:1}),'Alice Gave 1 card to Bob');
  assert.equal(activityHistoryText(state,{actor:'a',kind:'draw',label:'Drew a card'}),'Alice Drew a card');
});
