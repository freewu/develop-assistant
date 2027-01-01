// 官网（docs/）脚本：语言切换、深浅主题、下载链接、首屏截图轮播。
//
// 纯静态实现，不依赖任何外部 CDN。所有可见文案放在 assets/i18n/<语言>.json，
// 通过 [data-i18n] / [data-i18n-attr="属性:键,属性:键"] 替换。
'use strict';

// 发版时改这里的版本号（与 pubspec.yaml / lib/core/app_version.dart 保持一致）。
const APP_VERSION = '1.4.0';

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

// 启动时把需要翻译的节点和属性一次性收集好，切换语言时不再重复查询 DOM。
const i18nNodes = [];
const i18nAttrs = [];
function collectI18nNodes() {
  document.querySelectorAll('[data-i18n]').forEach((el) => {
    i18nNodes.push({ el, key: el.dataset.i18n });
  });
  document.querySelectorAll('[data-i18n-attr]').forEach((el) => {
    const pairs = [];
    el.dataset.i18nAttr.split(',').forEach((pair) => {
      const [attr, key] = pair.split(':').map((s) => s.trim());
      if (attr && key) pairs.push([attr, key]);
    });
    if (pairs.length) i18nAttrs.push({ el, pairs });
  });
}

function applyTranslations(dict) {
  for (const { el, key } of i18nNodes) {
    const value = lookup(dict, key);
    if (typeof value !== 'string') continue;
    const next = value.replaceAll('{version}', APP_VERSION);
    if (el.textContent !== next) el.textContent = next;
  }
  for (const { el, pairs } of i18nAttrs) {
    for (const [attr, key] of pairs) {
      const value = lookup(dict, key);
      if (typeof value !== 'string') continue;
      const next = value.replaceAll('{version}', APP_VERSION);
      if (el.getAttribute(attr) !== next) el.setAttribute(attr, next);
    }
  }
  if (typeof dict?.meta?.title === 'string' && document.title !== dict.meta.title) {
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

// 语言包很小且静态，按语言缓存 Promise / JSON，切换时不再重复走网络。
const localePromises = new Map();
const localeCache = new Map();

function loadLocale(lang) {
  const cached = localeCache.get(lang);
  if (cached) return Promise.resolve(cached);
  const pending = localePromises.get(lang);
  if (pending) return pending;
  const promise = fetch(`assets/i18n/${lang}.json?v=${encodeURIComponent(APP_VERSION)}`)
    .then((response) => {
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      return response.json();
    })
    .then((dict) => {
      localeCache.set(lang, dict);
      localePromises.delete(lang);
      return dict;
    })
    .catch((error) => {
      localePromises.delete(lang);
      throw error;
    });
  localePromises.set(lang, promise);
  return promise;
}

// 首屏渲染后空闲时预取其它语言包，用户第一次点切换也能立即生效。
function prefetchLocales() {
  const idle = window.requestIdleCallback || ((fn) => setTimeout(fn, 200));
  idle(() => {
    for (const lang of LANGS) {
      if (lang.code === currentLang) continue;
      loadLocale(lang.code).catch(() => {
        // 预取失败不打扰用户，真正切换时会重试。
      });
    }
  });
}

let currentLang = DEFAULT_LANG;
let langRequestId = 0;

function setupLanguages() {
  const select = document.getElementById('lang-select');
  currentLang = detectLang();
  select.value = currentLang;
  collectI18nNodes();

  const setLang = async (lang) => {
    const requestId = ++langRequestId;
    try {
      const dict = await loadLocale(lang);
      // 快速连续切换时只应用最后一次选择，避免旧请求覆盖新语言。
      if (requestId !== langRequestId) return;
      applyTranslations(dict);
      document.documentElement.lang = lang;
      currentLang = lang;
      writeStorage(LANG_KEY, lang);
      select.value = lang;
    } catch (error) {
      console.warn(`[site] 无法加载语言包 ${lang}:`, error);
      if (requestId === langRequestId) select.value = currentLang;
    }
  };

  select.addEventListener('change', () => setLang(select.value));

  // 首屏：HTML 里写的是简体中文，其它语言才需要拉语言包。
  if (currentLang !== DEFAULT_LANG) {
    setLang(currentLang);
  } else {
    writeStorage(LANG_KEY, currentLang);
  }
  prefetchLocales();
}

// 轮播图链接指向当前主题对应的原图，方便点击查看大图。
function syncScreenshotTheme(theme) {
  document.querySelectorAll('.carousel-slide a[data-shot-dark]').forEach((link) => {
    const src = theme === 'light' ? link.dataset.shotLight : link.dataset.shotDark;
    if (src) link.href = src;
  });
}

function applyTheme(theme) {
  document.documentElement.dataset.theme = theme;
  syncScreenshotTheme(theme);
  document.dispatchEvent(new CustomEvent('site-theme-change', { detail: theme }));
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

// 首屏截图轮播：左右箭头 / 圆点 / 键盘方向键 / 触屏滑动，悬停或聚焦时暂停自动播放。
function setupCarousel() {
  const root = document.getElementById('hero-carousel');
  if (!root) return;
  const track = root.querySelector('.carousel-track');
  const dotsWrap = root.querySelector('[data-carousel-dots]');
  const slides = Array.from(root.querySelectorAll('.carousel-slide'));
  if (!track || !dotsWrap || slides.length < 2) return;

  const reduceMotion =
    window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  let index = 0;
  let timer = null;
  let hovering = false;
  let focused = false;
  let touchStartX = null;
  let touchStartY = null;

  const dots = slides.map((_, i) => {
    const dot = document.createElement('button');
    dot.type = 'button';
    dot.className = 'carousel-dot';
    dot.setAttribute('role', 'tab');
    dot.setAttribute('aria-label', String(i + 1));
    dot.addEventListener('click', () => {
      goTo(i);
      syncAutoplay();
    });
    dotsWrap.appendChild(dot);
    return dot;
  });

  function ensureLoaded(i) {
    const slide = slides[(i + slides.length) % slides.length];
    if (!slide) return;
    const selector =
      document.documentElement.dataset.theme === 'light' ? 'img.shot-light' : 'img.shot-dark';
    const img = slide.querySelector(selector);
    if (img && img.loading === 'lazy') img.loading = 'eager';
  }

  function goTo(next) {
    index = (next + slides.length) % slides.length;
    track.style.transform = `translateX(-${index * 100}%)`;
    slides.forEach((slide, i) => {
      const active = i === index;
      slide.setAttribute('aria-hidden', active ? 'false' : 'true');
      slide.querySelectorAll('a').forEach((link) => {
        if (active) link.removeAttribute('tabindex');
        else link.setAttribute('tabindex', '-1');
      });
    });
    dots.forEach((dot, i) => {
      dot.setAttribute('aria-selected', i === index ? 'true' : 'false');
      dot.tabIndex = i === index ? 0 : -1;
    });
    // 提前加载当前与前后相邻的截图，切换时不闪白。
    ensureLoaded(index);
    ensureLoaded(index + 1);
    ensureLoaded(index - 1);
  }

  function step(delta) {
    goTo(index + delta);
  }

  function stopAutoplay() {
    if (timer) {
      clearInterval(timer);
      timer = null;
    }
  }

  function syncAutoplay() {
    stopAutoplay();
    if (reduceMotion || document.hidden || hovering || focused) return;
    timer = setInterval(() => goTo(index + 1), 5000);
  }

  root.querySelectorAll('[data-carousel-prev]').forEach((btn) => {
    btn.addEventListener('click', () => {
      step(-1);
      syncAutoplay();
    });
  });
  root.querySelectorAll('[data-carousel-next]').forEach((btn) => {
    btn.addEventListener('click', () => {
      step(1);
      syncAutoplay();
    });
  });

  root.addEventListener('mouseenter', () => {
    hovering = true;
    syncAutoplay();
  });
  root.addEventListener('mouseleave', () => {
    hovering = false;
    syncAutoplay();
  });
  root.addEventListener('focusin', () => {
    focused = true;
    syncAutoplay();
  });
  root.addEventListener('focusout', (event) => {
    if (!root.contains(event.relatedTarget)) {
      focused = false;
      syncAutoplay();
    }
  });
  root.addEventListener('keydown', (event) => {
    if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') {
      event.preventDefault();
      step(event.key === 'ArrowLeft' ? -1 : 1);
      syncAutoplay();
    }
  });
  document.addEventListener('visibilitychange', syncAutoplay);
  document.addEventListener('site-theme-change', () => {
    ensureLoaded(index);
    ensureLoaded(index + 1);
    ensureLoaded(index - 1);
  });

  // 触屏左右滑动切换（竖向滑动仍交给页面滚动）。
  track.addEventListener(
    'touchstart',
    (event) => {
      const touch = event.changedTouches[0];
      touchStartX = touch.clientX;
      touchStartY = touch.clientY;
    },
    { passive: true },
  );
  track.addEventListener(
    'touchend',
    (event) => {
      if (touchStartX === null) return;
      const touch = event.changedTouches[0];
      const dx = touch.clientX - touchStartX;
      const dy = touch.clientY - touchStartY;
      touchStartX = null;
      touchStartY = null;
      if (Math.abs(dx) > 40 && Math.abs(dx) > Math.abs(dy)) {
        event.preventDefault();
        step(dx < 0 ? 1 : -1);
        syncAutoplay();
      }
    },
    { passive: false },
  );
  track.addEventListener('touchcancel', () => {
    touchStartX = null;
    touchStartY = null;
  });

  goTo(0);
  syncAutoplay();
}

setupLanguages();
setupTheme();
setupDownloads();
setupCarousel();
