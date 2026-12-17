// 官网（docs/）脚本：语言切换、深浅主题、下载链接。
//
// 纯静态实现，不依赖任何外部 CDN。所有可见文案放在 assets/i18n/<语言>.json，
// 通过 [data-i18n] / [data-i18n-attr="属性:键,属性:键"] 替换。
'use strict';

// 发版时改这里的版本号（与 pubspec.yaml / lib/core/app_version.dart 保持一致）。
const APP_VERSION = '1.0.0';

const REPO = 'https://github.com/freewu/develop-assistant';
const RELEASE_BASE = `${REPO}/releases/download/v${APP_VERSION}`;

const LANGS = [
  { code: 'zh-CN', names: ['zh-CN', 'zh-Hans', 'zh'] },
  { code: 'zh-TW', names: ['zh-TW', 'zh-Hant', 'zh-HK', 'zh-MO'] },
  { code: 'en', names: ['en'] },
  { code: 'ja', names: ['ja'] },
  { code: 'es', names: ['es'] },
];
const DEFAULT_LANG = 'zh-CN';

/** 各平台的产物文件名（与 .github/workflows/release.yml 里一致）。 */
const ASSETS = {
  windows: `develop-assistant-v${APP_VERSION}-windows-x64.zip`,
  linux: `develop-assistant-v${APP_VERSION}-linux-x64.tar.gz`,
  macos: `develop-assistant-v${APP_VERSION}-macos.zip`,
  android: `develop-assistant-v${APP_VERSION}-android.apk`,
  ios: `develop-assistant-v${APP_VERSION}-ios-unsigned.zip`,
};

const LANG_KEY = 'da-site-lang';
const THEME_KEY = 'da-site-theme';

function readStorage(key) {
  try {
    return localStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

function writeStorage(key, value) {
  try {
    localStorage.setItem(key, value);
  } catch (_) {
    // 隐私模式下写不进去，忽略即可。
  }
}

/** 把 'a.b.c' 这样的键从字典里取出来；取不到返回 undefined。 */
function lookup(dict, key) {
  return key.split('.').reduce((node, part) => {
    if (node && typeof node === 'object' && part in node) return node[part];
    return undefined;
  }, dict);
}

function applyTranslations(dict) {
  document.querySelectorAll('[data-i18n]').forEach((el) => {
    const value = lookup(dict, el.dataset.i18n);
    if (typeof value === 'string') {
      el.textContent = value.replaceAll('{version}', APP_VERSION);
    }
  });
  document.querySelectorAll('[data-i18n-attr]').forEach((el) => {
    el.dataset.i18nAttr.split(',').forEach((pair) => {
      const [attr, key] = pair.split(':').map((s) => s.trim());
      if (!attr || !key) return;
      const value = lookup(dict, key);
      if (typeof value === 'string') {
        el.setAttribute(attr, value.replaceAll('{version}', APP_VERSION));
      }
    });
  });
  if (typeof dict?.meta?.title === 'string') {
    document.title = dict.meta.title;
  }
}

/** 把 ?lang= / 上次选择 / 浏览器语言 / 默认语言 归一成一个受支持的代码。 */
function detectLang() {
  const fromQuery = new URLSearchParams(location.search).get('lang');
  const candidates = [fromQuery, readStorage(LANG_KEY), ...(navigator.languages || [navigator.language || ''])];
  for (const raw of candidates) {
    if (!raw) continue;
    const lower = String(raw).toLowerCase();
    const hit = LANGS.find((lang) =>
      lang.names.some((name) => lower === name.toLowerCase() || lower.startsWith(name.toLowerCase() + '-')),
    );
    if (hit) return hit.code;
  }
  return DEFAULT_LANG;
}

async function loadLocale(lang) {
  const response = await fetch(`assets/i18n/${lang}.json`, { cache: 'no-cache' });
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return response.json();
}

function setupLanguages() {
  const select = document.getElementById('lang-select');
  let current = detectLang();
  select.value = current;

  const setLang = async (lang) => {
    try {
      const dict = await loadLocale(lang);
      applyTranslations(dict);
      document.documentElement.lang = lang;
      current = lang;
      writeStorage(LANG_KEY, lang);
      select.value = lang;
    } catch (error) {
      console.warn(`[site] 无法加载语言包 ${lang}:`, error);
      if (lang !== DEFAULT_LANG) select.value = current;
    }
  };

  select.addEventListener('change', () => setLang(select.value));

  // 首屏：HTML 里写的是简体中文，其它语言才需要拉语言包。
  if (current !== DEFAULT_LANG) {
    setLang(current);
  } else {
    writeStorage(LANG_KEY, current);
  }
}

function applyTheme(theme) {
  document.documentElement.dataset.theme = theme;
  const meta = document.querySelector('meta[name="theme-color"]');
  if (meta) meta.setAttribute('content', theme === 'light' ? '#F4F6FA' : '#0A0E14');
}

function setupTheme() {
  const stored = readStorage(THEME_KEY);
  const prefersLight =
    window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches;
  applyTheme(stored || (prefersLight ? 'light' : 'dark'));

  document.getElementById('theme-toggle').addEventListener('click', () => {
    const next = document.documentElement.dataset.theme === 'light' ? 'dark' : 'light';
    applyTheme(next);
    writeStorage(THEME_KEY, next);
  });
}

function setupDownloads() {
  document.querySelectorAll('[data-download]').forEach((link) => {
    const file = ASSETS[link.dataset.download];
    if (file) link.href = `${RELEASE_BASE}/${file}`;
  });
}

setupLanguages();
setupTheme();
setupDownloads();
