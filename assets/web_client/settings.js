import { languageNames, messages } from './localizations.js';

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
