import { languageNames, messages, gameMessages } from './localizations.js';

const STORAGE_KEY = 'localplay-settings-v1';
const defaults = Object.freeze({ language: 'system', theme: 'system', textSize: 100, highContrast: false });
const validLanguage = value => value === 'system' || Object.hasOwn(languageNames, value);
const validTheme = value => ['system', 'light', 'dark'].includes(value);
const validSize = value => Number.isInteger(value) && value >= 80 && value <= 150 && value % 5 === 0;
function readSettings() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY)) || {};
    return {
      language: validLanguage(saved.language) ? saved.language : defaults.language,
      theme: validTheme(saved.theme) ? saved.theme : defaults.theme,
      textSize: validSize(saved.textSize) ? saved.textSize : defaults.textSize,
      highContrast: saved.highContrast === true,
    };
  } catch { return { ...defaults }; }
}
let settings = readSettings();
function systemLanguage() {
  if (typeof navigator === "undefined") return "en";
  for (const tag of navigator.languages?.length ? navigator.languages : [navigator.language]) {
    const code = (tag || '').toLowerCase().split('-')[0];
    const normalized = ({ no: 'nb', nn: 'nb', iw: 'he', in: 'id' })[code] || code;
    if (Object.hasOwn(languageNames, normalized)) return normalized;
  }
  return 'en';
}
export function currentLanguage() {
  return settings.language === 'system' ? systemLanguage() : settings.language;
}
export function t(key, args = {}) {
  const value = messages[currentLanguage()]?.[key] ?? messages.en[key] ?? key;
  return value.replace(/\{(\w+)\}/g, (match, name) => Object.hasOwn(args, name) ? String(args[name]) : match);
}
function save(patch) {
  settings = { ...settings, ...patch };
  try { localStorage.setItem(STORAGE_KEY, JSON.stringify(settings)); }
  catch { /* Browser storage may be disabled; settings still apply in this tab. */ }
}
function apply() {
  const root = document.documentElement;
  root.lang = currentLanguage();
  root.dir = root.lang === 'ar' ? 'rtl' : 'ltr';
  root.dataset.theme = settings.theme;
  root.dataset.highContrast = String(settings.highContrast);
  root.style.setProperty('--text-scale', `${settings.textSize}%`);
  for (const element of document.querySelectorAll('[data-i18n]')) {
    element.textContent = t(element.dataset.i18n);
  }
  for (const element of document.querySelectorAll('[data-i18n-placeholder]')) {
    element.placeholder = t(element.dataset.i18nPlaceholder);
  }
  for (const element of document.querySelectorAll('[data-i18n-aria-label]')) {
    element.setAttribute('aria-label', t(element.dataset.i18nAriaLabel));
  }
  for (const element of document.querySelectorAll('[data-i18n-title]')) {
    element.title = t(element.dataset.i18nTitle);
  }
  for (const element of document.querySelectorAll('[data-i18n-alt]')) {
    element.alt = t(element.dataset.i18nAlt);
  }
}
export function initSettings(onChange) {
  const language = document.getElementById('settingsLanguage');
  const theme = document.getElementById('settingsTheme');
  const size = document.getElementById('settingsTextSize');
  const contrast = document.getElementById('settingsHighContrast');
  for (const [code, name] of Object.entries(languageNames)) {
    const option = document.createElement('option');
    option.value = code;
    option.textContent = name;
    option.lang = code;
    language.append(option);
  }
  language.value = settings.language;
  theme.value = settings.theme;
  const sizeValue = document.getElementById('settingsTextSizeValue');
  const updateSizeDisplay = () => {
    const label = `${settings.textSize}%`;
    sizeValue.value = label;
    size.setAttribute('aria-valuetext', label);
  };
  size.value = String(settings.textSize);
  updateSizeDisplay();
  contrast.checked = settings.highContrast;
  const update = patch => { save(patch); apply(); onChange(); };
  language.addEventListener('change', () => { if (validLanguage(language.value)) update({ language: language.value }); });
  theme.addEventListener('change', () => { if (validTheme(theme.value)) update({ theme: theme.value }); });
  size.addEventListener('input', () => {
    const value = Number(size.value);
    if (!validSize(value)) return;
    save({ textSize: value });
    document.documentElement.style.setProperty('--text-scale', `${value}%`);
    updateSizeDisplay();
  });
  contrast.addEventListener('change', () => update({ highContrast: contrast.checked }));
  window.addEventListener('languagechange', () => { if (settings.language === 'system') { apply(); onChange(); } });
  apply();
}

// Translate display text only; the raw host state remains unchanged.
const gamePlaceholder = /\{(\w+)\}/g;
const gameNumeric = new Set(['count', 'number', 'min', 'max', 'current']);
const gameNested = new Set(['color', 'role', 'result']);
const templateCache = new Map();
const escapeRegex = s => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
export function translateGameText(language, value) {
  if (typeof value !== 'string' || !value || language === 'en') return value;
  const catalogue = gameMessages[language];
  if (!catalogue) return value;
  if (!templateCache.has(language)) {
    const templates = Object.entries(catalogue).filter(([key]) => /\{\w+\}/.test(key))
      .sort(([a],[b]) => b.replace(gamePlaceholder,'').length - a.replace(gamePlaceholder,'').length)
      .map(([source, translated]) => {
        const names = []; let offset = 0, regex = '^';
        for (const m of source.matchAll(gamePlaceholder)) {
          regex += escapeRegex(source.slice(offset, m.index)); names.push(m[1]);
          regex += gameNumeric.has(m[1]) ? '(\\d+)' : '(.+?)'; offset = m.index + m[0].length;
        }
        return {source, names, translated, regex: new RegExp(regex + escapeRegex(source.slice(offset)) + '$')};
      });
    templateCache.set(language, templates);
  }
  const exact = text => Object.hasOwn(catalogue, text) ? catalogue[text] : undefined;
  const match = text => {
    const found = exact(text); if (found !== undefined) return found;
    for (const template of templateCache.get(language)) {
      if (text.includes(' · ') && !template.source.includes(' · ')) continue;
      const m = template.regex.exec(text); if (!m) continue;
      const args = Object.fromEntries(template.names.map((name,i) => [name, gameNested.has(name) ? exact(m[i+1]) ?? m[i+1] : m[i+1]]));
      return template.translated.replace(gamePlaceholder, (part,name) => args[name] ?? part);
    }
  };
  return match(value) ?? value.split('\n').map(line => match(line) ?? line.split(' · ').map(part => match(part) ?? part).join(' · ')).join('\n');
}
export const gameText = value => translateGameText(currentLanguage(), value);
