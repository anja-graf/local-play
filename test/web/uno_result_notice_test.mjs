import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createGameAnimations } from '../../assets/web_client/animations.js';

function setup() {
  const nodes = new Map();
  const element = () => ({
    hidden: true, textContent: '', children: [], animationCount: 0,
    replaceChildren() { this.children = []; },
    animate() { this.animationCount++; },
  });
  globalThis.document = {
    getElementById(id) {
      if (!nodes.has(id)) nodes.set(id, element());
      return nodes.get(id);
    },
    querySelectorAll: () => [],
  };
  const get = id => document.getElementById(id);
  const animations = createGameAnimations();
  const state = (phase, version, resultNotice) => ({
    phase, version, you: 'host', gameType: 'uno', hand: [], table: [],
    gameData: { resultNotice },
  });
  return { get, animations, state };
}

const winner = { id: 'uno-winner', message: 'Bot 1 wins!', emoji: '🏆', confetti: false };
const second = { id: 'uno-place-2', message: 'You finished #2!', emoji: '🏅', confetti: false };

test('winner appears during play, then personal placement replaces it once', () => {
  const { get, animations, state } = setup();
  animations.update(state('playing', 1));
  animations.update(state('playing', 2, winner));
  assert.equal(get('gameResult').hidden, false);
  assert.equal(get('resultMessage').textContent, winner.message);
  get('dismissResult').onclick();
  animations.update(state('playing', 3, winner));
  assert.equal(get('gameResult').hidden, true);
  animations.update(state('finished', 4, second));
  assert.equal(get('resultMessage').textContent, second.message);
  assert.equal(get('gameResult').hidden, false);
  get('dismissResult').onclick();
  animations.update(state('finished', 5, second));
  assert.equal(get('gameResult').hidden, true);
  assert.equal(get('gameResult').animationCount, 2);
});

test('round completion does not replay the same winner; lobby resets events', () => {
  const { get, animations, state } = setup();
  animations.update(state('playing', 1, winner));
  get('dismissResult').onclick();
  animations.update(state('finished', 2, winner));
  assert.equal(get('gameResult').hidden, true);
  animations.update(state('lobby', 3));
  animations.update(state('playing', 4, winner));
  assert.equal(get('gameResult').hidden, false);
  assert.equal(get('gameResult').animationCount, 2);
});
