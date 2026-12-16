#!/usr/bin/env python3
"""抓取 w3schools 的 Java / PHP / Python / C++ / C / Go / Rust / C# / React / Node.js / Vue / Angular /
HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart 教程与参考页，生成离线手册数据库。

用法::

    python tool/fetch_handbook.py            # 抓取（默认使用缓存）并重建数据库
    python tool/fetch_handbook.py --refresh  # 忽略缓存，全部重新抓取

输出::

    assets/db/handbook.db   # 供 Flutter 应用读取的离线手册数据
    tool/.cache/w3/         # 抓取到的原始 HTML（不入库，可删）

侧栏 `#sidenav` 按 `<h2>` 分区，每个分区取标题匹配的页面链接（参考手册只取
顶级页面，过滤掉 `ref_*` / `func_*` 之类的函数级页面）。正文 `#main` 解析成
结构化内容块（标题 / 段落 / 代码 / 示例 / 提示 / 列表 / 表格），存成 JSON；
应用侧读取逻辑在 `lib/services/handbook_store.dart`。
"""

from __future__ import annotations

import argparse
import html
import json
import re
import sqlite3
import sys
import textwrap
import threading
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

import requests
from bs4 import BeautifulSoup, NavigableString, Tag

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / 'tool' / '.cache' / 'w3'
PAGES = CACHE / 'pages'
OUTPUT = ROOT / 'assets' / 'db' / 'handbook.db'

BASE = 'https://www.w3schools.com'

HEADERS = {
    'User-Agent': (
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
    ),
    'Accept-Language': 'zh-CN,zh;q=0.9',
}

# 每个语言抓取哪些侧栏分区；参考手册分区只保留顶级页面（用 ref_prefix 过滤）。
HANDBOOKS = [
    {
        'slug': 'java',
        'name': 'Java',
        'home': 'https://www.w3schools.com/java/',
        'sections': [
            'Java Tutorial',
            'Java Methods',
            'Java Classes',
            'Java Errors',
            'Java File Handling',
            'Java I/O Streams',
            'Java Data Structures',
            'Java Advanced',
            'Java Reference',
        ],
        'ref_section': 'Java Reference',
        'ref_prefix': 'java_ref_',
    },
    {
        'slug': 'php',
        'name': 'PHP',
        'home': 'https://www.w3schools.com/php/',
        'sections': [
            'PHP Tutorial',
            'PHP Forms',
            'PHP Advanced',
            'PHP OOP',
            'MySQL Database',
            'PHP XML',
            'PHP - AJAX',
            'PHP Reference',
        ],
        'ref_section': 'PHP Reference',
        'ref_prefix': 'php_ref_',
    },
    {
        'slug': 'python',
        'name': 'Python',
        'home': 'https://www.w3schools.com/python/',
        'sections': [
            'Python Tutorial',
            'Python Classes',
            'File Handling',
            'Python Modules',
            'Python Turtle',
            'Python Tkinter',
            'Python Matplotlib',
            'Machine Learning',
            'Python DSA',
            'Python SQLite',
            'Python MySQL',
            'Python MongoDB',
            'Python Reference',
            'Module Reference',
        ],
        'ref_section': None,
        'ref_prefix': None,
        'ref_sections': {
            'Python Reference': ('python_reference.asp|python_ref_', None),
            'Module Reference': ('module_', None),
        },
    },
    {
        'slug': 'cpp',
        'name': 'C++',
        'home': 'https://www.w3schools.com/cpp/',
        'sections': [
            'C++ Tutorial',
            'C++ Functions',
            'C++ Classes',
            'C++ Files',
            'C++ Date',
            'C++ Errors',
            'C++ Problem Solving',
            'C++ Projects',
            'C++ Data Structures',
            'C++ Namespaces',
            'C++ How To',
            'C++ Examples',
            'C++ Reference',
        ],
        'ref_section': 'C++ Reference',
        'ref_prefix': 'cpp_ref_',
    },
    {
        'slug': 'c',
        'name': 'C',
        'home': 'https://www.w3schools.com/c/',
        'sections': [
            'C Tutorial',
            'C Functions',
            'C Files',
            'C Structures',
            'C Enums',
            'C Memory',
            'C Errors',
            'C Problem Solving',
            'C Projects',
            'C More',
            'C DSA',
            'C Examples',
            'C Reference',
        ],
        'ref_section': 'C Reference',
        'ref_prefix': 'c_ref_',
    },
    {
        'slug': 'cs',
        'name': 'C#',
        'home': 'https://www.w3schools.com/cs/index.php',
        'sections': [
            'C# Tutorial',
            'C# Methods',
            'C# Classes',
            'C# Errors',
            'C# Problem Solving',
            'C# Data Structures',
            'C# Advanced',
            'C# How To',
            'C# Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'go',
        'name': 'Go',
        'home': 'https://www.w3schools.com/go/',
        'sections': [
            'Go Tutorial',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'rust',
        'name': 'Rust',
        'home': 'https://www.w3schools.com/rust/',
        'sections': [
            'Rust Tutorial',
            'Rust Data Structures',
            'Rust Errors',
            'Rust Problem Solving',
            'Rust Advanced',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'react',
        'name': 'React',
        'home': 'https://www.w3schools.com/react/',
        'sections': [
            'React Tutorial',
            'React Hooks',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'nodejs',
        'name': 'Node.js',
        'home': 'https://www.w3schools.com/nodejs/',
        'sections': [
            'Node.js Tutorial',
            'Asynchronous',
            'Module Basics',
            'Core Modules',
            'JS & TS Features',
            'Building Applications',
            'Database Integration',
            'Advanced Communication',
            'Testing & Debugging',
            'Node.js Deployment',
            'Performance & Scaling',
            'Node.js Advanced',
            'Hardware & IoT',
            'Node.js Reference',
        ],
        'ref_section': 'Node.js Reference',
        'ref_prefix': 'ref_',
        'section_aliases': {'Perfomance & Scaling': 'Performance & Scaling'},
        'allow_hrefs': ('nodejs_raspberrypi_webserver_websocket.asp',),
    },
    {
        'slug': 'vue',
        'name': 'Vue',
        'home': 'https://www.w3schools.com/vue/',
        'sections': [
            'Vue Tutorial',
            'Scaling Up',
            'Vue Reference',
            'Vue Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
        'ref_sections': {
            'Vue Reference': ('vue_ref_', None),
        },
    },
    {
        'slug': 'angular',
        'name': 'Angular',
        'home': 'https://www.w3schools.com/angular/',
        'sections': [
            'Angular Tutorial',
            'Advanced Angular',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'html',
        'name': 'HTML',
        'home': 'https://www.w3schools.com/html/',
        'sections': [
            'HTML Tutorial',
            'HTML Forms',
            'HTML Graphics',
            'HTML Media',
            'Web Accessibility',
            'Web APIs',
            'HTML Advanced',
            'HTML Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'css',
        'name': 'CSS',
        'home': 'https://www.w3schools.com/css/',
        'sections': [
            'CSS Tutorial',
            'CSS Advanced',
            'CSS Flexbox',
            'CSS Grid',
            'CSS Responsive',
            'CSS Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'js',
        'name': 'JavaScript',
        'home': 'https://www.w3schools.com/js/',
        'sections': [
            'JS Tutorial',
            'JS Web API',
            'JS Advanced',
            'Old Technologies',
            'JS Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'typescript',
        'name': 'TypeScript',
        'home': 'https://www.w3schools.com/typescript/',
        'sections': [
            'TypeScript tutorial',
            'TypeScript Advanced',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'kotlin',
        'name': 'Kotlin',
        'home': 'https://www.w3schools.com/kotlin/',
        'sections': [
            'Kotlin Tutorial',
            'Kotlin Collections',
            'Kotlin Classes',
            'Kotlin Errors',
            'Kotlin Problem Solving',
            'Kotlin Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'bash',
        'name': 'Bash',
        'home': 'https://www.w3schools.com/bash/',
        'sections': [
            'Bash Tutorial',
            'Basic Commands',
            'Pipes and Redirection',
            'Text Processing',
            'System Monitoring',
            'Networking',
            'File Compression',
            'File Permissions',
            'Scripting',
            'Bash Reference',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'swift',
        'name': 'Swift',
        'home': 'https://www.w3schools.com/swift/',
        'sections': [
            'Swift Basics',
            'Swift Types & Functions',
            'Swift Object Model',
            'Swift Robustness & Async',
            'Swift Tooling',
            'SwiftUI Basics',
            'SwiftUI Data & Architecture',
            'iOS Capabilities',
            'iOS Quality & Compliance',
            'iOS Release & Distribution',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'mongodb',
        'name': 'MongoDB',
        'home': 'https://www.w3schools.com/mongodb/',
        'sections': [
            'MongoDB Tutorial',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'postgresql',
        'name': 'PostgreSQL',
        'home': 'https://www.w3schools.com/postgresql/',
        'sections': [
            'PostgreSQL Tutorial',
            'Database',
            'PostgreSQL Syntax',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'mysql',
        'name': 'MySQL',
        'home': 'https://www.w3schools.com/mysql/',
        'sections': [
            'MySQL Tutorial',
            'MySQL SQL',
            'MySQL Database',
            'MySQL References',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'sqlite',
        'name': 'SQLite',
        'home': 'https://www.w3schools.com/sqlite/',
        'sections': [
            'SQLite Tutorial',
            'SQLite SQL',
            'SQLite Advanced',
            'SQLite Database',
            'SQLite Tools',
            'SQLite References',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
    {
        'slug': 'dart',
        'name': 'Dart',
        'home': 'https://www.w3schools.com/dart/',
        'sections': [
            'Dart Tutorial',
            'Dart Collections',
            'Dart Functions',
            'Dart Classes',
            'Dart 3 Features',
            'Dart Errors',
            'Dart Async',
            'Dart Libraries',
            'Dart Examples',
        ],
        'ref_section': None,
        'ref_prefix': None,
    },
]

# 非教学页 / 广告页的链接。
_SKIP_HREF = re.compile(
    r'exercise|quiz|compiler|server|videos|practice|syllabus|study|'
    r'interview|challenge|bootcamp|signup|login|certificate|cert',
    re.I,
)

_SCHEMA = """
PRAGMA journal_mode = OFF;
PRAGMA synchronous = OFF;

CREATE TABLE meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE handbook (
  id         INTEGER PRIMARY KEY,
  slug       TEXT NOT NULL UNIQUE,
  name       TEXT NOT NULL,
  home_url   TEXT NOT NULL,
  position   INTEGER NOT NULL
);

CREATE TABLE section (
  id          INTEGER PRIMARY KEY,
  handbook_id INTEGER NOT NULL REFERENCES handbook(id),
  title       TEXT NOT NULL,
  position    INTEGER NOT NULL
);

CREATE TABLE page (
  id          INTEGER PRIMARY KEY,
  handbook_id INTEGER NOT NULL REFERENCES handbook(id),
  section_id  INTEGER NOT NULL REFERENCES section(id),
  slug        TEXT NOT NULL,
  title       TEXT NOT NULL,
  url         TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  blocks      TEXT NOT NULL DEFAULT '[]',
  search_text TEXT NOT NULL DEFAULT '',
  position    INTEGER NOT NULL,
  UNIQUE(handbook_id, slug)
);

CREATE INDEX idx_section_handbook ON section(handbook_id, position);
CREATE INDEX idx_page_section ON page(section_id, position);
CREATE INDEX idx_page_handbook ON page(handbook_id, position);

PRAGMA user_version = 1;
"""


def _clean(text: str) -> str:
    """压缩空白，用于标题 / 段落这类单行文本。"""
    return re.sub(r'\s+', ' ', html.unescape(text or '')).strip()


def fetch(url: str, cache: Path, refresh: bool) -> str:
    cache.parent.mkdir(parents=True, exist_ok=True)
    if cache.exists() and not refresh:
        return cache.read_text(encoding='utf-8')
    last: Exception | None = None
    for attempt in range(1, 5):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=40)
            resp.raise_for_status()
            resp.encoding = 'utf-8'
            if len(resp.text) < 5000:
                raise ValueError(f'响应过短 ({len(resp.text)} 字节)')
            cache.write_text(resp.text, encoding='utf-8')
            return resp.text
        except Exception as exc:  # noqa: BLE001 - 失败重试后整体报错
            last = exc
            time.sleep(1.5 * attempt)
    raise RuntimeError(f'抓取失败 {url}: {last}')


def parse_sidebar(html_text: str, config: dict) -> list[tuple[str, list[tuple[str, str]]]]:
    """解析侧栏：返回 [(分区名, [(href, 标题), ...]), ...]。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    nav = soup.select_one('#sidenav')
    if nav is None:
        raise SystemExit(f'{config["slug"]} 首页没有 #sidenav，页面结构可能变了')
    wanted = set(config['sections'])
    aliases = config.get('section_aliases', {})
    ref_sections = config.get('ref_sections', {})
    if config.get('ref_section'):
        ref_sections = {
            config['ref_section']: (config.get('ref_prefix') or '', None),
        }

    sections: list[tuple[str, list[tuple[str, str]]]] = []
    current = ''
    seen: set[tuple[str, str]] = set()
    for el in nav.find_all(['h2', 'a']):
        if el.name == 'h2':
            raw = _clean(el.get_text())
            current = aliases.get(raw, raw)
            continue
        if current not in wanted:
            continue
        href = (el.get('href') or '').split('#')[0].strip()
        title = _clean(el.get_text(' ', strip=True))
        if not href or not title:
            continue
        if href.startswith(('/', 'http:', 'https:', 'mailto:', 'javascript:')):
            continue
        if '#' in (el.get('href') or ''):
            # 只保留锚点链接（同一页内跳转不是独立页面）。
            if (el.get('href') or '').startswith('#'):
                continue
        is_ref = current in ref_sections
        allow = set(config.get('allow_hrefs', ()))
        if not is_ref and href not in allow and _SKIP_HREF.search(href):
            continue
        if is_ref:
            rule, _ = ref_sections[current]
            if '|' in rule:
                # module_ 规则同时允许顶级总览页。
                allowed = tuple(rule.split('|'))
                if not href.startswith(allowed):
                    continue
            elif not href.startswith(rule):
                continue
        if (current, href) in seen:
            continue
        seen.add((current, href))
        # 找到或追加分区。
        for sec_title, items in sections:
            if sec_title == current:
                items.append((href, title))
                break
        else:
            sections.append((current, [(href, title)]))
    # 保持配置里的分区顺序。
    order = {name: i for i, name in enumerate(config['sections'])}
    sections.sort(key=lambda pair: order.get(pair[0], 999))
    return sections


def _is_skipped(el: Tag) -> bool:
    classes = set(el.get('class') or [])
    if classes & {
        'nextprev',
        'ws-share',
        'user-profile-bottom-wrapper',
        'w3-clear',
        'w3-btn',
        'quest-nextprev',
        'w3-hide',
    }:
        return True
    if el.get('id') == 'midcontentadcontainer':
        return True
    if el.name in {'script', 'style', 'noscript', 'iframe', 'svg', 'button', 'form', 'input'}:
        return True
    return False


def _code_lang(el: Tag, default: str) -> str:
    for node in [el, *el.find_all(['code', 'pre', 'div'], limit=4)]:
        for cls in node.get('class') or []:
            m = re.match(r'language-([A-Za-z0-9+#]+)', cls)
            if m:
                lang = m.group(1).lower()
                # w3schools 用 clike 作为 Swift 代码块的标记。
                if lang == 'clike' and default == 'swift':
                    return 'swift'
                return lang
    return default


def _code_text(el: Tag) -> str:
    """取代码文本：`<br>` 当换行，兼容老页面用 div.w3-code + br 排版。"""
    parts: list[str] = []
    trim_next = False

    def walk(node):
        nonlocal trim_next
        if isinstance(node, NavigableString):
            text = str(node)
            if trim_next:
                # `<br/>` 后面的源码缩进不属于代码内容（真实缩进用 &nbsp;）。
                stripped = text.lstrip(' \t\r\n')
                if stripped:
                    trim_next = False
                text = stripped
            if text:
                parts.append(text)
            return
        if not isinstance(node, Tag):
            return
        if node.name in {'script', 'style'}:
            return
        if node.name == 'br':
            parts.append('\n')
            trim_next = True
            return
        for child in node.children:
            walk(child)

    walk(el)
    code = ''.join(parts).replace('\xa0', ' ').replace('\r\n', '\n').replace('\r', '\n')
    lines = [ln.rstrip() for ln in code.split('\n') if ln.strip()]
    code = textwrap.dedent('\n'.join(lines))
    # 去掉 HTML 缩进在第一行留下的前导空白。
    first_lines = code.split('\n', 1)
    first_lines[0] = first_lines[0].lstrip()
    return '\n'.join(first_lines).rstrip()


def _code_block(el: Tag, default_lang: str, title: str = '') -> dict | None:
    code = _code_text(el)
    if not code.strip():
        return None
    block = {
        'type': 'code',
        'lang': _code_lang(el, default_lang),
        'text': code,
    }
    if title:
        block['title'] = _clean(title)
    return block


def _table_block(el: Tag) -> dict | None:
    rows: list[list[str]] = []
    header = False
    for tr in el.select('tr'):
        cells = tr.find_all(['th', 'td'], recursive=False)
        if not cells:
            continue
        if cells and all(c.name == 'th' for c in cells):
            header = True
        row = [_clean(c.get_text(' ', strip=True)) for c in cells]
        if any(row):
            rows.append(row)
    if not rows:
        return None
    return {'type': 'table', 'header': header, 'rows': rows}


def _note_block(el: Tag) -> dict | None:
    text = _clean(el.get_text(' ', strip=True))
    if not text:
        return None
    classes = ' '.join(el.get('class') or [])
    kind = 'note'
    if 'pale-red' in classes or 'danger' in classes or 'warning' in classes:
        kind = 'warning'
    elif 'pale-green' in classes or 'success' in classes:
        kind = 'tip'
    # 提示里的多个段落用换行分隔。
    parts = []
    for node in el.find_all(['p', 'li'], recursive=True):
        if node.find_parent(['p', 'li']) is not None:
            continue
        chunk = _clean(node.get_text(' ', strip=True))
        if chunk and chunk not in parts:
            parts.append(chunk)
    return {'type': 'note', 'kind': kind, 'text': '\n'.join(parts) if parts else text}


def _collect(el: Tag | NavigableString, out: list[dict], lang: str) -> None:
    if isinstance(el, NavigableString):
        return
    if not isinstance(el, Tag):
        return
    if _is_skipped(el):
        return
    name = el.name
    classes = set(el.get('class') or [])

    if name == 'h1':
        return
    if name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
        text = _clean(el.get_text(' ', strip=True))
        if text:
            out.append({'type': 'heading', 'level': int(name[1]), 'text': text})
        return
    if name == 'p':
        # 跳过只包含按钮的段落（Try it Yourself）。
        if el.find('a', class_='w3-btn') is not None and len(_clean(el.get_text(' ', strip=True))) < 40:
            return
        if el.find('a', class_='w3-btn') is not None:
            for btn in el.find_all('a', class_='w3-btn'):
                btn.decompose()
        text = _clean(el.get_text(' ', strip=True))
        if text:
            out.append({'type': 'p', 'text': text})
        return
    if name == 'pre':
        block = _code_block(el, lang, el.get('data-tab-header') or '')
        if block:
            out.append(block)
        return
    if name == 'table':
        block = _table_block(el)
        if block:
            out.append(block)
        return
    if name in {'ul', 'ol'}:
        items = []
        for li in el.find_all('li', recursive=False):
            text = _clean(li.get_text(' ', strip=True))
            if text:
                items.append(text)
        if items:
            out.append({'type': 'list', 'ordered': name == 'ol', 'items': items})
        return
    if name == 'blockquote':
        text = _clean(el.get_text(' ', strip=True))
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    if name == 'div':
        if 'w3-example' in classes:
            _collect_example(el, out, lang)
            return
        if 'w3-code' in classes:
            block = _code_block(el, lang, el.get('data-tab-header') or '')
            if block:
                out.append(block)
            return
        if 'w3-panel' in classes or 'ws-note' in classes or 'w3-note' in classes:
            block = _note_block(el)
            if block:
                out.append(block)
            return
        if 'w3-padding' in classes and 'w3-round' in classes:
            # 视频卡片 / 广告位置。
            return
        if el.find(['h2', 'h3', 'p', 'pre', 'table', 'ul', 'ol'], recursive=True) is not None:
            for child in el.children:
                _collect(child, out, lang)
            return
    if name in {'section', 'article', 'main', 'center'}:
        for child in el.children:
            _collect(child, out, lang)
        return
    if name in {'hr', 'br', 'img', 'a', 'span', 'strong', 'em', 'code', 'b', 'i'}:
        return


def _collect_example(el: Tag, out: list[dict], lang: str) -> None:
    """示例块：`<h3>Example</h3>` + 代码 + `Try it Yourself »`。"""
    for child in el.children:
        if not isinstance(child, Tag):
            continue
        if _is_skipped(child):
            continue
        classes = set(child.get('class') or [])
        if child.name == 'h3':
            text = _clean(child.get_text(' ', strip=True))
            if text.lower() in {'example', 'output', 'output:', 'example:', 'result', 'result:'}:
                continue
            if text:
                out.append({'type': 'heading', 'level': 4, 'text': text})
            continue
        if child.name == 'pre':
            block = _code_block(child, lang, child.get('data-tab-header') or '')
            if block:
                out.append(block)
            continue
        if child.name == 'div' and 'w3-code' in classes:
            block = _code_block(child, lang, child.get('data-tab-header') or '')
            if block:
                out.append(block)
            continue
        if child.name == 'p':
            if child.find('a', class_='w3-btn') is not None:
                for btn in child.find_all('a', class_='w3-btn'):
                    btn.decompose()
            text = _clean(child.get_text(' ', strip=True))
            if text:
                out.append({'type': 'p', 'text': text})
            continue
        if child.name == 'h3':
            continue
        _collect(child, out, lang)


def parse_page(html_text: str, lang: str, title: str) -> tuple[str, str, list[dict]]:
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.select_one('#main') or soup.select_one('main')
    if main is None:
        return title, '', []
    h1 = main.find('h1')
    page_title = _clean(h1.get_text(' ', strip=True)) if h1 else title
    if not page_title:
        page_title = title
    meta = soup.select_one('meta[name="description"]')
    description = _clean(meta.get('content', '')) if meta else ''
    blocks: list[dict] = []
    for child in main.children:
        _collect(child, blocks, lang)
    if not description:
        for block in blocks:
            if block.get('type') == 'p':
                description = str(block.get('text', ''))[:200]
                break
    # 移除末尾的空白 / 重复块；首个标题与页面标题相同时去掉（标题栏已经展示）。
    cleaned: list[dict] = []
    for block in blocks:
        if cleaned and block == cleaned[-1]:
            continue
        cleaned.append(block)
    if (
        cleaned
        and cleaned[0].get('type') == 'heading'
        and _clean(str(cleaned[0].get('text', ''))) == page_title
    ):
        cleaned.pop(0)
    return page_title, description, cleaned


def _block_text(block: dict) -> str:
    kind = block.get('type')
    if kind in {'heading', 'p', 'code', 'note'}:
        return str(block.get('text', ''))
    if kind == 'list':
        return ' '.join(str(i) for i in block.get('items', []))
    if kind == 'table':
        return ' '.join(' '.join(str(c) for c in row) for row in block.get('rows', []))
    return ''


def _slug_of(href: str, lang: str) -> str:
    stem = re.sub(r'\.(?:asp|php|html?)$', '', href, flags=re.I)
    stem = re.sub(r'[^a-z0-9]+', '-', stem.lower()).strip('-')
    return f'{lang}-{stem}' if not stem.startswith(f'{lang}-') else stem


def build(books: list[dict], output: Path) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists():
        output.unlink()
    db = sqlite3.connect(output)
    db.executescript(_SCHEMA)
    now = time.strftime('%Y-%m-%d')
    page_id = 0
    section_id = 0
    total_pages = 0
    for hb_pos, book in enumerate(books):
        db.execute(
            'INSERT INTO handbook(id, slug, name, home_url, position) VALUES(?, ?, ?, ?, ?)',
            (hb_pos + 1, book['slug'], book['name'], book['home'], hb_pos),
        )
        for sec_pos, (sec_title, pages) in enumerate(book['sections']):
            section_id += 1
            sec_id = section_id
            db.execute(
                'INSERT INTO section(id, handbook_id, title, position) VALUES(?, ?, ?, ?)',
                (sec_id, hb_pos + 1, sec_title, sec_pos),
            )
            for page_pos, page in enumerate(pages):
                page_id += 1
                total_pages += 1
                blocks_json = json.dumps(page['blocks'], ensure_ascii=False)
                search_parts = [
                    page['title'],
                    page['description'],
                    *(_block_text(b) for b in page['blocks']),
                ]
                search_text = _clean(' '.join(search_parts))
                db.execute(
                    'INSERT INTO page(id, handbook_id, section_id, slug, title, url, '
                    'description, blocks, search_text, position) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                    (
                        page_id,
                        hb_pos + 1,
                        sec_id,
                        page['slug'],
                        page['title'],
                        page['url'],
                        page['description'],
                        blocks_json,
                        search_text,
                        page_pos,
                    ),
                )
    db.execute("INSERT INTO meta(key, value) VALUES('source', 'w3schools.com')")
    db.execute("INSERT INTO meta(key, value) VALUES('generated_at', ?)", (now,))
    db.execute("INSERT INTO meta(key, value) VALUES('page_total', ?)", (str(total_pages),))
    db.execute(
        "INSERT INTO meta(key, value) VALUES('handbook_total', ?)",
        (str(len(books)),),
    )
    db.commit()
    db.execute('VACUUM')
    db.close()
    print(
        f'写入 {output} · {len(books)} 部手册 · {total_pages} 篇 · '
        f'{output.stat().st_size / 1024:.0f} KB'
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--refresh', action='store_true', help='忽略缓存重新抓取')
    parser.add_argument('--output', default=str(OUTPUT), help='输出数据库路径')
    args = parser.parse_args()

    # 1. 抓首页并解析侧栏目录。
    plans: list[dict] = []
    all_jobs: list[tuple[str, str, str, Path, str]] = []
    for config in HANDBOOKS:
        lang = config['slug']
        home_cache = CACHE / f'{lang}.html'
        print(f'读取 {config["name"]} 首页 {config["home"]}')
        home_html = fetch(config['home'], home_cache, args.refresh)
        sections = parse_sidebar(home_html, config)
        section_plans = []
        seen_slugs: set[str] = set()
        for sec_title, items in sections:
            page_plans = []
            for href, title in items:
                page_cache = PAGES / f'{lang}_{href}'
                url = f'{BASE}/{lang}/{href}'
                base_slug = _slug_of(href, lang)
                slug = base_slug
                suffix = 2
                while slug in seen_slugs:
                    slug = f'{base_slug}-{suffix}'
                    suffix += 1
                seen_slugs.add(slug)
                all_jobs.append((lang, href, title, page_cache, url))
                page_plans.append({'href': href, 'title': title, 'slug': slug})
            section_plans.append((sec_title, page_plans))
        plans.append({**config, 'section_plans': section_plans})
        print(
            f'  {config["name"]}: {len(section_plans)} 个分区 · '
            f'{sum(len(p) for _, p in section_plans)} 篇'
        )

    # 2. 并发抓取详情页（有缓存直接读）。
    cache_lock = threading.Lock()
    results: dict[tuple[str, str], str] = {}
    total = len(all_jobs)
    done = 0
    with ThreadPoolExecutor(max_workers=6) as pool:
        futures = {
            pool.submit(fetch, url, cache, args.refresh): (lang, href)
            for lang, href, _title, cache, url in all_jobs
        }
        for future in as_completed(futures):
            results[futures[future]] = future.result()
            done += 1
            if done % 25 == 0 or done == total:
                print(f'  抓取进度 {done}/{total}')

    # 3. 解析正文并落库。
    books: list[dict] = []
    for plan in plans:
        lang = plan['slug']
        sections_out = []
        for sec_title, page_plans in plan['section_plans']:
            pages_out = []
            for page in page_plans:
                href = page['href']
                page_html = results[(lang, href)]
                title, description, blocks = parse_page(page_html, lang, page['title'])
                if not blocks:
                    print(f'  ! {lang}/{href} 没有解析到正文', file=sys.stderr)
                pages_out.append(
                    {
                        'slug': page['slug'],
                        'title': title or page['title'],
                        'url': f'{BASE}/{lang}/{href}',
                        'description': description,
                        'blocks': blocks,
                    }
                )
            sections_out.append((sec_title, pages_out))
        books.append(
            {
                'slug': lang,
                'name': plan['name'],
                'home': plan['home'],
                'sections': sections_out,
            }
        )
    build(books, Path(args.output))


if __name__ == '__main__':
    main()
