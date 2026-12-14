import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

// Import the browser's ES module without requiring package.json in the app.
const source = await readFile(new URL('../../assets/web_client/networking.js', import.meta.url), 'utf8');
const { ClientApi } = await import('data:text/javascript;base64,' + Buffer.from(source).toString('base64'));
const storage = () => {
  const data = new Map();
  return {
    getItem: key => data.get(key) ?? null,
    setItem: (key, value) => data.set(key, value),
    removeItem: key => data.delete(key),
  };
};
globalThis.sessionStorage = storage();
globalThis.localStorage = storage();
const key = 'localplay-token';
// Upgrade an existing browser tab and simulate closing/reopening it.
sessionStorage.setItem(key, 'old-token');
const existing = new ClientApi();
assert.equal(existing.token, 'old-token');
assert.equal(localStorage.getItem(key), 'old-token');
globalThis.sessionStorage = storage();
const reopened = new ClientApi();
assert.equal(reopened.token, 'old-token');
reopened.setToken('');
assert.equal(new ClientApi().token, '');
// Explicit joining persists the token; another tab's stale reset must not
// delete the newer player's token from shared localStorage.
existing.setToken('new-token');
const other = new ClientApi();
other.setToken('newer-token');
existing.setToken('');
assert.equal(localStorage.getItem(key), 'newer-token');
// Private browsing may disable storage access entirely.
globalThis.sessionStorage = globalThis.localStorage = {
  getItem() { throw new Error('disabled'); },
  setItem() { throw new Error('disabled'); },
  removeItem() { throw new Error('disabled'); },
};
const privateClient = new ClientApi();
privateClient.setToken('memory-only');
assert.equal(privateClient.token, 'memory-only');
console.log('Browser token tests passed');
