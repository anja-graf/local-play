// A profile is a client-local preference, not an authenticated player identity.
const STORAGE_KEY = 'localplay-profile-v1';
export const avatars = Object.freeze(['person', '😀', '😎', '🐱', '🐼', '🦊', '🌟']);
const normalizeAvatar = value => avatars.includes(value) ? value : 'person';
export const avatarSymbol = value => {
  const avatar = normalizeAvatar(value);
  return avatar === 'person' ? '👤' : avatar;
};
const normalizeName = value => typeof value === 'string' ? value.slice(0, 24) : '';

function readProfile() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY)) || {};
    return { name: normalizeName(saved.name), avatar: normalizeAvatar(saved.avatar) };
  } catch { return { name: '', avatar: 'person' }; }
}

export function initProfile() {
  let profile = readProfile();
  const names = ['name', 'profileName'].map(id => document.getElementById(id));
  const selectors = ['joinAvatar', 'profileAvatar'].map(id => document.getElementById(id));
  const update = (patch, source) => {
    profile = { ...profile, ...patch };
    for (const input of names) if (input !== source) input.value = profile.name;
    for (const select of selectors) if (select !== source) select.value = profile.avatar;
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(profile)); }
    catch { /* Still usable when browser storage is unavailable. */ }
  };
  for (const input of names) {
    input.value = profile.name;
    input.addEventListener('input', () => update({ name: normalizeName(input.value) }, input));
    input.addEventListener('change', () => update({ name: normalizeName(input.value) }, input));
  }
  for (const select of selectors) {
    for (const avatar of avatars) {
      const option = document.createElement('option');
      option.value = avatar;
      option.textContent = avatarSymbol(avatar);
      select.append(option);
    }
    select.value = profile.avatar;
    select.addEventListener('change', () => update({ avatar: normalizeAvatar(select.value) }, select));
  }
  return {
    joinPayload() {
      // Read the actual join form (including browser autofill) at submission.
      const payload = {
        name: normalizeName(names[0].value).trim(),
        avatar: normalizeAvatar(selectors[0].value),
      };
      update(payload);
      return payload;
    },
  };
}
