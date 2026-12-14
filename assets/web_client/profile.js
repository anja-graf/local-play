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
  const name = document.getElementById('name');
  const selector = document.getElementById('joinAvatar');
  const update = patch => {
    profile = { ...profile, ...patch };
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(profile)); }
    catch { /* Still usable when browser storage is unavailable. */ }
  };
  name.value = profile.name;
  const saveName = () => update({ name: normalizeName(name.value) });
  name.addEventListener('input', saveName);
  name.addEventListener('change', saveName);
  for (const avatar of avatars) {
    const option = document.createElement('option');
    option.value = avatar;
    option.textContent = avatarSymbol(avatar);
    selector.append(option);
  }
  selector.value = profile.avatar;
  selector.addEventListener('change', () => update({ avatar: normalizeAvatar(selector.value) }));
  return {
    joinPayload() {
      // Read the actual join form (including browser autofill) at submission.
      const payload = {
        name: normalizeName(name.value).trim(),
        avatar: normalizeAvatar(selector.value),
      };
      update(payload);
      name.value = payload.name;
      selector.value = payload.avatar;
      return payload;
    },
  };
}
