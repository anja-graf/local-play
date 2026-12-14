// Run with Node.js 22+: node --test tools/test_web_profile.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { initProfile, avatarSymbol, avatars } from '../assets/web_client/profile.js';

function setup(initial = null, blocked = false) {
  let saved = initial;
  globalThis.localStorage = {
    getItem() { if (blocked) throw Error('disabled'); return saved; },
    setItem(key, value) { if (blocked) throw Error('disabled'); saved = value; },
  };
  function element() {
    return {
      value: '', options: [], listeners: {},
      append(option) { this.options.push(option); },
      addEventListener(event, fn) { this.listeners[event] = fn; },
      edit(value, event) { this.value = value; this.listeners[event](); },
    };
  }
  const elements = Object.fromEntries(['name', 'joinAvatar'].map(id => [id, element()]));
  globalThis.document = { getElementById: id => elements[id], createElement: element };
  return { elements, profile: initProfile(), saved: () => saved };
}

test('join form works without duplicate settings fields and persists on reload', () => {
  const { elements: e, saved } = setup();
  assert.equal(e.joinAvatar.options.length, avatars.length);
  e.name.edit('Anja', 'input');
  e.joinAvatar.edit('🦊', 'change');
  assert.equal(e.name.value, 'Anja');
  assert.equal(e.joinAvatar.value, '🦊');
  const { elements: next } = setup(saved());
  assert.equal(next.name.value, 'Anja');
  assert.equal(next.joinAvatar.value, '🦊');
});

test('join edits and autofill are reflected in the saved profile and payload', () => {
  const { elements: e, profile, saved } = setup();
  e.name.edit('Guest', 'input');
  e.joinAvatar.edit('🐱', 'change');
  assert.deepEqual(JSON.parse(saved()), { name: 'Guest', avatar: '🐱' });
  e.name.value = '  New name  ';
  assert.deepEqual(profile.joinPayload(), { name: 'New name', avatar: '🐱' });
  assert.deepEqual(JSON.parse(saved()), { name: 'New name', avatar: '🐱' });
});

test('malformed storage and unsupported avatars fall back safely', () => {
  assert.equal(setup('{bad').elements.name.value, '');
  assert.equal(setup(JSON.stringify({name: 42, avatar: '<script>'})).elements.joinAvatar.value, 'person');
  assert.equal(avatarSymbol('invalid'), '👤');
  const { profile, elements } = setup(null, true);
  elements.name.edit('Guest', 'input');
  assert.deepEqual(profile.joinPayload(), {name: 'Guest', avatar: 'person'});
});


test('a saved profile is editable and updates the next join payload', () => {
  const { elements: e, profile, saved } = setup(JSON.stringify({name: 'Old name', avatar: '🦊'}));
  e.name.edit('New name', 'input');
  e.joinAvatar.edit('😎', 'change');
  assert.deepEqual(profile.joinPayload(), {name: 'New name', avatar: '😎'});
  const { elements: next } = setup(saved());
  assert.equal(next.name.value, 'New name');
  assert.equal(next.joinAvatar.value, '😎');
});
