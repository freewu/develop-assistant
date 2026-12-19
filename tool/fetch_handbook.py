#!/usr/bin/env python3
"""抓取 w3schools 的 Java / PHP / Python / C++ / C / Go / Rust / C# / React / Node.js / Vue / Angular /
HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart 教程与参考页，
以及 Oracle Java SE 27 API 文档的模块 / 包摘要页，生成离线手册数据库。

用法::

    python tool/fetch_handbook.py            # 抓取（默认使用缓存）并重建数据库
    python tool/fetch_handbook.py --refresh  # 忽略缓存，全部重新抓取

输出::

    assets/db/handbook.db   # 供 Flutter 应用读取的离线手册数据
    tool/.cache/w3/         # w3schools 抓取到的原始 HTML（不入库，可删）
    tool/.cache/javadoc/    # Oracle Java 27 API 抓取到的原始 HTML（不入库，可删）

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
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup, NavigableString, Tag

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / 'tool' / '.cache' / 'w3'
PAGES = CACHE / 'pages'
OUTPUT = ROOT / 'assets' / 'db' / 'handbook.db'
EXAMPLES = ROOT / 'tool' / 'handbook_examples.json'

BASE = 'https://www.w3schools.com'

JAVADOC_CACHE = ROOT / 'tool' / '.cache' / 'javadoc'
RDOC_CACHE = ROOT / 'tool' / '.cache' / 'rdoc'
ERDOC_CACHE = ROOT / 'tool' / '.cache' / 'erlang'
CHROME_CACHE = ROOT / 'tool' / '.cache' / 'chromedocs'
CHROME_PAGES = CHROME_CACHE / 'pages'

# 非 w3schools 来源：按模块 / 包组织的 API 参考文档。
# `style: legacy` 是 javadoc 8 那套旧模板（frames + table.typeSummary，没有 module）。
JAVADOC_BOOKS = [
    {
        'slug': 'java27',
        'name': 'Java 27',
        'home': 'https://docs.oracle.com/en/java/javase/27/docs/api/index.html',
        'index': 'https://docs.oracle.com/en/java/javase/27/docs/api/allpackages-index.html',
        'base': 'https://docs.oracle.com/en/java/javase/27/docs/api/',
    },
    {
        'slug': 'java8',
        'name': 'Java 8',
        'style': 'legacy',
        'home': 'https://docs.oracle.com/javase/8/docs/api/index.html',
        'packages': 'https://docs.oracle.com/javase/8/docs/api/package-list',
        'base': 'https://docs.oracle.com/javase/8/docs/api/',
    },
]

# 非 w3schools / javadoc 来源：RDoc 生成的类与模块 API 文档（一个类 / 模块一页）。
RDOC_BOOKS = [
    {
        'slug': 'ruby',
        'name': 'Ruby',
        'home': 'https://docs.ruby-lang.org/en/4.0/index.html',
        'base': 'https://docs.ruby-lang.org/en/4.0/',
    },
]

# 非 w3schools / javadoc / RDoc 来源：Erlang/OTP ExDoc 在线文档（模块参考 + 系统指南）。
ERDOC_BOOKS = [
    {
        'slug': 'erlang',
        'name': 'Erlang',
        'home': 'https://www.erlang.org/doc/readme.html',
        'base': 'https://www.erlang.org/doc/',
    },
]

# 非 w3schools / javadoc / RDoc / ExDoc 来源：Chrome 扩展程序 Manifest V3 API 参考。
CHROMEDOC_BOOKS = [
    {
        'slug': 'chrome',
        'name': 'Chrome Extensions',
        'home': 'https://developer.chrome.google.cn/docs/extensions/reference/api?hl=zh-cn',
        'base': 'https://developer.chrome.google.cn/docs/extensions/reference/api/',
    },
]

# Ruby 核心类与模块（顶层命名空间）：归到「核心类与模块」分区，其余作为标准库分组。
RDOC_CORE_NAMESPACES = {
    'ARGF',
    'ArgumentError',
    'Array',
    'BasicObject',
    'Binding',
    'Class',
    'ClosedQueueError',
    'Comparable',
    'Complex',
    'Continuation',
    'Data',
    'Dir',
    'ENV',
    'EOFError',
    'Encoding',
    'EncodingError',
    'Enumerable',
    'Enumerator',
    'Errno',
    'Exception',
    'FalseClass',
    'Fiber',
    'FiberError',
    'File',
    'FileTest',
    'Float',
    'FloatDomainError',
    'FrozenError',
    'GC',
    'Hash',
    'IO',
    'IOError',
    'IndexError',
    'Integer',
    'Interrupt',
    'Kernel',
    'KeyError',
    'LoadError',
    'LocalJumpError',
    'Marshal',
    'MatchData',
    'Math',
    'Method',
    'Module',
    'NameError',
    'NilClass',
    'NoMatchingPatternError',
    'NoMatchingPatternKeyError',
    'NoMemoryError',
    'NoMethodError',
    'NotImplementedError',
    'Numeric',
    'Object',
    'ObjectSpace',
    'Proc',
    'Process',
    'Ractor',
    'Random',
    'Range',
    'RangeError',
    'Rational',
    'Refinement',
    'Regexp',
    'RegexpError',
    'Ruby',
    'RubyVM',
    'RuntimeError',
    'ScriptError',
    'SecurityError',
    'Signal',
    'SignalException',
    'StandardError',
    'StopIteration',
    'String',
    'Struct',
    'Symbol',
    'SyntaxError',
    'SystemCallError',
    'SystemExit',
    'SystemStackError',
    'Thread',
    'ThreadError',
    'ThreadGroup',
    'Time',
    'TracePoint',
    'TrueClass',
    'TypeError',
    'UnboundMethod',
    'UncaughtThrowError',
    'Warning',
    'ZJIT',
    'ZeroDivisionError',
    'fatal',
}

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


def fetch(url: str, cache: Path, refresh: bool, min_bytes: int = 5000) -> str:
    cache.parent.mkdir(parents=True, exist_ok=True)
    if cache.exists() and not refresh:
        return cache.read_text(encoding='utf-8')
    last: Exception | None = None
    for attempt in range(1, 5):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=40)
            resp.raise_for_status()
            resp.encoding = 'utf-8'
            if len(resp.text) < min_bytes:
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



_JAVADOC_SKIP = {'script', 'style', 'noscript', 'iframe', 'svg', 'button', 'form', 'input'}
_JAVADOC_BLOCK = {
    'p', 'div', 'section', 'ul', 'ol', 'dl', 'pre', 'table',
    'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'blockquote', 'hr',
}


def _javadoc_text(el: Tag) -> str:
    """取元素文本；保留内联标签之间的原始空格，避免 `Object ,` 这类断词。"""
    return _clean(el.get_text('', strip=False))


def _javadoc_summary_table(el: Tag) -> dict | None:
    """Javadoc 的摘要表用 div 网格排版（div.table-header / div.col-first ...）。"""
    headers: list[str] = []
    cells: list[str] = []
    for child in el.find_all(recursive=False):
        if not isinstance(child, Tag):
            continue
        classes = set(child.get('class') or [])
        if 'table-header' in classes:
            headers.append(_javadoc_text(child))
        elif child.name == 'div':
            cells.append(_javadoc_text(child))
    if not headers:
        return None
    columns = len(headers)
    rows = [headers]
    for i in range(0, len(cells), columns):
        row = cells[i:i + columns]
        if len(row) < columns:
            row += [''] * (columns - len(row))
        rows.append(row)
    return {'type': 'table', 'header': True, 'rows': rows}


def _javadoc_collect(el: Tag, out: list[dict]) -> None:
    """把 Javadoc 包页面里的混合正文转成内容块（标题 / 段落 / 列表 / 代码 / 表格）。"""
    if not isinstance(el, Tag):
        return
    if el.name in _JAVADOC_SKIP:
        return
    classes = set(el.get('class') or [])
    name = el.name
    if 'table-tabs' in classes or 'package-signature' in classes:
        return
    if 'summary-table' in classes:
        block = _javadoc_summary_table(el)
        if block is not None:
            out.append(block)
        return
    if name == 'h1':
        return
    if name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
        text = _javadoc_text(el)
        if text:
            out.append({'type': 'heading', 'level': int(name[1]), 'text': text})
        return
    if name == 'pre':
        code = _code_text(el)
        if code.strip():
            out.append({'type': 'code', 'lang': 'java', 'text': code})
        return
    if name == 'table':
        block = _table_block(el)
        if block is not None:
            out.append(block)
        return
    if name in {'ul', 'ol'}:
        items = []
        for li in el.find_all('li', recursive=False):
            text = _javadoc_text(li)
            if text:
                items.append(text)
        if items:
            out.append({'type': 'list', 'ordered': name == 'ol', 'items': items})
        return
    if name == 'dl':
        text = _javadoc_text(el)
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    if name == 'p':
        text = _javadoc_text(el)
        if text:
            out.append({'type': 'p', 'text': text})
        return
    if name == 'blockquote':
        text = _javadoc_text(el)
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    # 容器：直接文本与块级子元素混排时，先把连续的内联文本拼成段落。
    buffer: list[str] = []

    def flush() -> None:
        if not buffer:
            return
        text = _clean(''.join(buffer))
        buffer.clear()
        if text:
            out.append({'type': 'p', 'text': text})

    for child in el.children:
        if isinstance(child, NavigableString):
            buffer.append(str(child))
            continue
        if not isinstance(child, Tag):
            continue
        if child.name in _JAVADOC_SKIP:
            continue
        child_classes = set(child.get('class') or [])
        if (
            child.name in _JAVADOC_BLOCK
            or 'summary-table' in child_classes
            or 'table-tabs' in child_classes
        ):
            flush()
            _javadoc_collect(child, out)
        else:
            buffer.append(child.get_text('', strip=False))
    flush()


def parse_javadoc_package(
    html_text: str,
    fallback_title: str,
    fallback_description: str,
) -> tuple[str, str, list[dict]]:
    """解析一页 Javadoc package-summary.html。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.select_one('main')
    if main is None:
        return fallback_title, fallback_description, []
    title_el = main.select_one('div.header h1')
    title = _javadoc_text(title_el) if title_el is not None else ''
    if title.startswith('Package '):
        title = title[len('Package '):].strip()
    if not title:
        title = fallback_title
    blocks: list[dict] = []
    description_el = main.select_one('section.package-description')
    if description_el is not None:
        _javadoc_collect(description_el, blocks)
    summary_el = main.select_one('section.summary')
    if summary_el is not None:
        for item in summary_el.select('ul.summary-list > li'):
            heading = item.select_one('.caption')
            if heading is not None:
                heading_text = _javadoc_text(heading)
            else:
                active = item.select_one('.table-tabs .active-table-tab')
                heading_text = _javadoc_text(active) if active is not None else ''
            if heading_text:
                blocks.append({'type': 'heading', 'level': 3, 'text': heading_text})
            for table in item.select('.summary-table'):
                block = _javadoc_summary_table(table)
                if block is not None:
                    blocks.append(block)
    description = fallback_description
    for block in blocks:
        if block.get('type') == 'p':
            description = str(block.get('text', ''))[:200]
            break
    return title, description, blocks


def _javadoc_slug(lang: str, package: str) -> str:
    stem = re.sub(r'[^a-z0-9]+', '-', package.lower()).strip('-')
    return f'{lang}-{stem}'


def _legacy_summary_table(el: Tag) -> dict | None:
    """javadoc 8 的 table.typeSummary：表头是两列 <th scope="col">。"""
    rows: list[list[str]] = []
    for tr in el.find_all('tr'):
        cells = tr.find_all(['th', 'td'], recursive=False)
        if not cells:
            continue
        row = [_javadoc_text(c) for c in cells]
        if any(row):
            rows.append(row)
    if len(rows) < 2:
        return None
    return {'type': 'table', 'header': True, 'rows': rows}


def _legacy_summary_blocks(el: Tag, out: list[dict]) -> None:
    """把 ul.blockList 里的各张摘要表（Interface / Class / Enum / Exception …）转成
    带小标题的表格块。"""
    for table in el.find_all('table', recursive=True):
        classes = set(table.get('class') or [])
        if 'typeSummary' not in classes and 'overviewSummary' not in classes:
            continue
        caption = table.find('caption')
        caption_text = _clean(caption.get_text(' ', strip=True)) if caption else ''
        if caption_text:
            out.append({'type': 'heading', 'level': 3, 'text': caption_text})
        block = _legacy_summary_table(table)
        if block is not None:
            out.append(block)


def parse_javadoc_legacy_package(
    html_text: str,
    fallback_title: str,
    fallback_description: str,
) -> tuple[str, str, list[dict]]:
    """解析一页 javadoc 8 的 package-summary.html（无 <main>、无 module）。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    header = soup.select_one('div.header')
    if header is None:
        return fallback_title, fallback_description, []
    title_el = header.select_one('h1')
    title = _javadoc_text(title_el) if title_el is not None else ''
    if title.startswith('Package '):
        title = title[len('Package '):].strip()
    if not title:
        title = fallback_title
    description = fallback_description
    doc_summary = header.select_one('div.docSummary')
    if doc_summary is not None:
        summary_text = _javadoc_text(doc_summary)
        if summary_text:
            description = summary_text[:200]
    container = soup.select_one('div.contentContainer')
    if container is None:
        return title, description, []
    description_blocks: list[dict] = []
    summary_blocks: list[dict] = []
    for child in container.find_all(recursive=False):
        if not isinstance(child, Tag):
            continue
        classes = set(child.get('class') or [])
        if child.name == 'ul' and 'blockList' in classes:
            _legacy_summary_blocks(child, summary_blocks)
            continue
        if child.name == 'h2':
            # 「Package java.lang Description」这个标题与页面标题重复，跳过。
            continue
        if child.name == 'div' and 'block' in classes:
            _javadoc_collect(child, description_blocks)
            continue
        _javadoc_collect(child, description_blocks)
    blocks = description_blocks + summary_blocks
    return title, description, blocks


def _legacy_package_groups(config: dict, refresh: bool) -> tuple[list[str], dict[str, list[dict]]]:
    """javadoc 8 的 package-list 只有包名，没有模块；按前两段包名分区。"""
    lang = config['slug']
    base = config['base']
    print(f'读取 {config["name"]} 包列表 {config["packages"]}')
    list_cache = JAVADOC_CACHE / f'{lang}-package-list.txt'
    text = fetch(config['packages'], list_cache, refresh, min_bytes=100)
    groups: dict[str, list[dict]] = {}
    seen_slugs: set[str] = set()
    for line in text.splitlines():
        package = line.strip()
        if not package or '.' not in package:
            continue
        href = package.replace('.', '/') + '/package-summary.html'
        parts = package.split('.')
        group = '.'.join(parts[:2]) if len(parts) >= 2 else parts[0]
        slug = _javadoc_slug(lang, package)
        suffix = 2
        base_slug = slug
        while slug in seen_slugs:
            slug = f'{base_slug}-{suffix}'
            suffix += 1
        seen_slugs.add(slug)
        groups.setdefault(group, []).append(
            {
                'href': href,
                'title': package,
                'slug': slug,
                'url': f'{base}{href}',
                'description': '',
                'cache': JAVADOC_CACHE / 'pages' / lang / href,
            }
        )
    order = sorted(groups)
    return order, groups


def load_javadoc_books(refresh: bool) -> list[dict]:
    """抓取并解析 Oracle API 文档：模块 / 包组作为分区，包摘要页作为文章。"""
    books: list[dict] = []
    for config in JAVADOC_BOOKS:
        lang = config['slug']
        legacy = config.get('style') == 'legacy'
        if legacy:
            module_names, modules = _legacy_package_groups(config, refresh)
            parser = parse_javadoc_legacy_package
        else:
            module_names, modules = _modern_package_groups(config, refresh)
            parser = parse_javadoc_package
        total = sum(len(items) for items in modules.values())
        print(
            f'  {config["name"]}: {len(module_names)} 个'
            f'{"包组" if legacy else "模块"} · {total} 个包'
        )
        results: dict[str, str] = {}
        jobs = [item for name in module_names for item in modules[name]]
        done = 0
        with ThreadPoolExecutor(max_workers=6) as pool:
            futures = {
                pool.submit(fetch, item['url'], item['cache'], refresh): item['href']
                for item in jobs
            }
            for future in as_completed(futures):
                results[futures[future]] = future.result()
                done += 1
                if done % 25 == 0 or done == total:
                    print(f'  抓取进度 {done}/{total}')
        sections: list[tuple[str, list[dict]]] = []
        for module in module_names:
            pages: list[dict] = []
            for item in modules[module]:
                title, description, blocks = parser(
                    results[item['href']],
                    item['title'],
                    item['description'],
                )
                if not blocks:
                    print(f'  ! {lang}/{item["href"]} 没有解析到正文', file=sys.stderr)
                    if item['description']:
                        blocks = [{'type': 'p', 'text': item['description']}]
                pages.append(
                    {
                        'slug': item['slug'],
                        'title': title or item['title'],
                        'url': item['url'],
                        'description': description,
                        'blocks': blocks,
                    }
                )
            sections.append((module, pages))
        books.append(
            {
                'slug': lang,
                'name': config['name'],
                'home': config['home'],
                'sections': sections,
            }
        )
    return books


def _modern_package_groups(
    config: dict, refresh: bool
) -> tuple[list[str], dict[str, list[dict]]]:
    """javadoc 27 的 allpackages-index：模块作为分区。"""
    lang = config['slug']
    base = config['base']
    print(f'读取 {config["name"]} 索引 {config["index"]}')
    index_cache = JAVADOC_CACHE / f'{lang}-allpackages-index.html'
    index_html = fetch(config['index'], index_cache, refresh)
    soup = BeautifulSoup(index_html, 'html.parser')
    main = soup.select_one('main') or soup
    table = main.select_one('div.summary-table')
    if table is None:
        raise SystemExit(f'{lang} 索引页没有 div.summary-table，页面结构可能变了')
    modules: dict[str, list[dict]] = {}
    seen_href: set[str] = set()
    seen_slugs: set[str] = set()
    cells = [c for c in table.find_all(recursive=False) if isinstance(c, Tag)]
    index = 0
    while index < len(cells):
        cell = cells[index]
        classes = set(cell.get('class') or [])
        if 'table-header' in classes:
            index += 1
            continue
        if 'col-first' not in classes:
            index += 1
            continue
        link = cell.find('a', href=True)
        if link is None:
            index += 1
            continue
        href = str(link.get('href', '')).strip()
        if not href.endswith('package-summary.html') or href in seen_href:
            index += 2
            continue
        package = _clean(link.get_text(' ', strip=True))
        if not package:
            index += 2
            continue
        description = ''
        if index + 1 < len(cells):
            next_cell = cells[index + 1]
            if 'col-last' in (next_cell.get('class') or []):
                description = _javadoc_text(next_cell)
        module = href.split('/', 1)[0]
        slug = _javadoc_slug(lang, package)
        suffix = 2
        base_slug = slug
        while slug in seen_slugs:
            slug = f'{base_slug}-{suffix}'
            suffix += 1
        seen_slugs.add(slug)
        seen_href.add(href)
        modules.setdefault(module, []).append(
            {
                'href': href,
                'title': package,
                'slug': slug,
                'url': f'{base}{href}',
                'description': description,
                'cache': JAVADOC_CACHE / 'pages' / href,
            }
        )
        index += 2
    module_names = sorted(
        modules,
        key=lambda name: (0 if name.startswith('java.') else 1, name),
    )
    return module_names, modules


# ---------------------------------------------------------------------------
# RDoc（docs.ruby-lang.org）类与模块文档
# ---------------------------------------------------------------------------
_RDOC_SKIP_CLASSES = {
    'method-source-code',
    'method-controls',
    'method-source-toggle',
    'breadcrumb',
    'table-of-contents',
    'method-calls-super',
}


def _rdoc_blocks(el: Tag, out: list[dict], methods: list[dict] | None = None) -> None:
    """把 RDoc 页面里的普通内容（段落 / 标题 / 列表 / 代码 / 表格）转成内容块。"""
    for child in el.children:
        if not isinstance(child, Tag):
            continue
        name = child.name
        classes = set(child.get('class') or [])
        if classes & _RDOC_SKIP_CLASSES:
            continue
        if name == 'h1':
            continue
        if name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
            text = _clean(child.get_text(' ', strip=True))
            if text:
                out.append({'type': 'heading', 'level': min(int(name[1]), 4), 'text': text})
            continue
        if name == 'p':
            text = _clean(child.get_text(' ', strip=True))
            if text:
                out.append({'type': 'p', 'text': text})
            continue
        if name == 'pre':
            block = _code_block(child, 'ruby', '')
            if block is not None:
                out.append(block)
            continue
        if name in {'ul', 'ol'}:
            items = []
            for li in child.find_all('li', recursive=False):
                if li.find(['pre', 'ul', 'ol', 'table']) is not None:
                    if items:
                        out.append({
                            'type': 'list',
                            'ordered': name == 'ol',
                            'items': items,
                        })
                        items = []
                    _rdoc_blocks(li, out, methods)
                    continue
                text = _clean(li.get_text(' ', strip=True))
                if text:
                    items.append(text)
            if items:
                out.append({'type': 'list', 'ordered': name == 'ol', 'items': items})
            continue
        if name == 'dl':
            for part in child.children:
                if not isinstance(part, Tag):
                    continue
                if part.name == 'dt':
                    text = _clean(part.get_text(' ', strip=True))
                    if text:
                        out.append({'type': 'heading', 'level': 4, 'text': text})
                elif part.name == 'dd':
                    _rdoc_blocks(part, out, methods)
            continue
        if name == 'table':
            block = _table_block(child)
            if block is not None:
                out.append(block)
            continue
        if name == 'div':
            if 'method-detail' in classes:
                _rdoc_method(child, out, methods)
                continue
            if 'aliases' in classes:
                text = _clean(child.get_text(' ', strip=True))
                if text:
                    out.append({'type': 'note', 'kind': 'note', 'text': text})
                continue
            _rdoc_blocks(child, out, methods)
            continue
        if name in {'section', 'header', 'article', 'blockquote', 'details', 'aside'}:
            _rdoc_blocks(child, out, methods)
            continue


def _rdoc_method(el: Tag, out: list[dict], methods: list[dict] | None) -> None:
    """一个 div.method-detail：方法签名标题 + 文档说明，忽略源码实现。"""
    classes = set(el.get('class') or [])
    heading = el.find(class_='method-heading')
    signature = ''
    if heading is not None:
        callseq = heading.find(class_='method-callseq')
        if callseq is not None:
            signature = _clean(callseq.get_text(' ', strip=True))
        else:
            name_el = heading.find(class_='method-name')
            args_el = heading.find(class_='method-args')
            access_el = heading.find(class_='attribute-access-type')
            signature = (name_el.get_text('', strip=True) if name_el else '') + (
                args_el.get_text('', strip=True) if args_el else ''
            )
            if access_el is not None:
                signature = f'{signature} {_clean(access_el.get_text(" ", strip=True))}'.strip()
    if signature:
        out.append({'type': 'heading', 'level': 4, 'text': signature})
    start = len(out) - 1 if signature else len(out)
    desc = el.find(class_='method-description', recursive=False)
    if desc is not None:
        _rdoc_blocks(desc, out, None)
    aliases = el.find(class_='aliases', recursive=False)
    if aliases is not None:
        text = _clean(aliases.get_text(' ', strip=True))
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
    # 别名条目只做展示，不参与示例补充。
    if methods is not None and 'method-alias' not in classes:
        anchor = str(el.get('id') or '').strip()
        if anchor:
            methods.append({'id': anchor, 'start': start, 'end': len(out) - 1})


def parse_rdoc_page(
    html_text: str,
    fallback_title: str,
) -> tuple[str, str, list[dict], int, list[dict]]:
    """解析一页 RDoc 类 / 模块文档。

    返回 (标题, 摘要, 内容块, 描述区内容块数量, [{id: 方法锚点, end: 最后一块下标}])。
    """
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.find('main')
    if main is None:
        return fallback_title, '', [], 0, []
    h1 = main.find('h1')
    raw_title = _clean(h1.get_text(' ', strip=True)) if h1 is not None else ''
    title = re.sub(r'^(?:class|module)\s+', '', raw_title).strip() or fallback_title
    blocks: list[dict] = []
    methods: list[dict] = []
    desc_el = main.find('section', class_='description')
    if desc_el is not None:
        _rdoc_blocks(desc_el, blocks)
    desc_len = len(blocks)
    for sec in main.find_all('section', class_='documentation-section'):
        _rdoc_blocks(sec, blocks, methods)
    if not blocks and raw_title:
        # 空类 / 空模块页（没有描述也没有方法）：至少保留类声明。
        blocks.append({'type': 'p', 'text': f'Ruby {raw_title}.'})
        desc_len = 1
    description = ''
    for block in blocks:
        if block.get('type') == 'p' and block.get('text'):
            description = str(block['text'])[:200]
            break
    return title, description, blocks, desc_len, methods


def _rdoc_groups(config: dict, refresh: bool) -> list[tuple[str, list[dict]]]:
    """RDoc 首页的类索引：核心类 / 标准库命名空间分组。"""
    lang = config['slug']
    base = config['base']
    print(f'读取 {config["name"]} 索引 {config["home"]}')
    index_cache = RDOC_CACHE / lang / 'index.html'
    index_html = fetch(config['home'], index_cache, refresh, min_bytes=2000)
    soup = BeautifulSoup(index_html, 'html.parser')
    box = soup.find('div', id='classindex-section')
    if box is None:
        raise SystemExit(f'{lang} 索引页没有 div#classindex-section，页面结构可能变了')
    hrefs: list[str] = []
    seen_href: set[str] = set()
    for link in box.find_all('a', href=True):
        href = str(link['href']).strip()
        if href.startswith('./'):
            href = href[2:]
        if not href.endswith('.html') or href in seen_href or href.startswith('http'):
            continue
        seen_href.add(href)
        hrefs.append(href)
    items: list[dict] = []
    seen_slugs: set[str] = set()
    for href in hrefs:
        name = href[:-5].replace('/', '::')
        stem = re.sub(r'[^a-z0-9]+', '-', href[:-5].lower()).strip('-')
        slug = f'{lang}-{stem}'
        suffix = 2
        while slug in seen_slugs:
            slug = f'{lang}-{stem}-{suffix}'
            suffix += 1
        seen_slugs.add(slug)
        items.append({
            'href': href,
            'title': name,
            'slug': slug,
            'url': f'{base}{href}',
            'cache': RDOC_CACHE / lang / 'pages' / href,
        })
    core: list[dict] = []
    libraries: dict[str, list[dict]] = {}
    for item in items:
        ns = item['title'].split('::')[0]
        if ns in RDOC_CORE_NAMESPACES:
            core.append(item)
        else:
            libraries.setdefault(ns, []).append(item)
    groups: list[tuple[str, list[dict]]] = []
    core.sort(key=lambda it: it['title'])
    if core:
        groups.append(('核心类与模块', core))
    small: list[dict] = []
    for ns in sorted(libraries):
        pages = sorted(libraries[ns], key=lambda it: it['title'])
        if len(pages) >= 3:
            groups.append((ns, pages))
        else:
            small.extend(pages)
    if small:
        small.sort(key=lambda it: it['title'])
        groups.append(('其他标准库', small))
    return groups


def load_rdoc_books(refresh: bool) -> list[dict]:
    """抓取并解析 RDoc 类 / 模块文档：核心类与标准库命名空间作为分区。"""
    books: list[dict] = []
    for config in RDOC_BOOKS:
        lang = config['slug']
        groups = _rdoc_groups(config, refresh)
        jobs = [item for _name, items in groups for item in items]
        total = len(jobs)
        print(f'  {config["name"]}: {len(groups)} 个分区 · {total} 篇')
        results: dict[str, str] = {}
        done = 0
        with ThreadPoolExecutor(max_workers=8) as pool:
            futures = {
                pool.submit(fetch, item['url'], item['cache'], refresh, 1000): item['href']
                for item in jobs
            }
            for future in as_completed(futures):
                results[futures[future]] = future.result()
                done += 1
                if done % 50 == 0 or done == total:
                    print(f'  抓取进度 {done}/{total}')
        sections: list[tuple[str, list[dict]]] = []
        for sec_title, items in groups:
            pages: list[dict] = []
            for item in items:
                title, description, blocks, desc_len, methods = parse_rdoc_page(
                    results[item['href']], item['title']
                )
                if not blocks:
                    print(f'  ! {lang}/{item["href"]} 没有解析到正文', file=sys.stderr)
                pages.append({
                    'slug': item['slug'],
                    'title': title or item['title'],
                    'url': item['url'],
                    'description': description,
                    'blocks': blocks,
                    'desc_len': desc_len,
                    'methods': methods,
                })
            sections.append((sec_title, pages))
        books.append({
            'slug': lang,
            'name': config['name'],
            'home': config['home'],
            'style': 'rdoc',
            'sections': sections,
        })
    return books


# ---------------------------------------------------------------------------
# ExDoc（www.erlang.org/doc）模块参考与系统指南
# ---------------------------------------------------------------------------
_EXDOC_BOOK = ERDOC_BOOKS[0]
_EXDOC_BASE = _EXDOC_BOOK['base']


def _exdoc_cache(href: str) -> Path:
    return ERDOC_CACHE / href.replace('/', '__')


def _exdoc_fetch(href: str, refresh: bool, min_bytes: int = 1000) -> str:
    return fetch(f'{_EXDOC_BASE}{href}', _exdoc_cache(href), refresh, min_bytes)


def _exdoc_sidebar(page_href: str, page_html: str, refresh: bool) -> dict:
    """读取 ExDoc 页面引用的 sidebar_items-*.js，返回 sidebarNodes 数据。"""
    match = re.search(r'src="([^"]*dist/sidebar_items-[^"]+\.js)"', page_html)
    if not match:
        return {}
    src = match.group(1)
    url = urljoin(f'{_EXDOC_BASE}{page_href}', src)
    js_name = src.rsplit('/', 1)[-1]
    cache = ERDOC_CACHE / ('dist__' + js_name)
    js = fetch(url, cache, refresh, min_bytes=1000)
    match = re.search(r'sidebarNodes\s*=\s*(\{.*\})', js, re.S)
    if not match:
        return {}
    try:
        return json.loads(match.group(1))
    except Exception:
        return {}


def _exdoc_code_lang(pre: Tag) -> str:
    classes: list[str] = []
    code = pre.find('code')
    if code is not None:
        classes.extend(code.get('class') or [])
    classes.extend(pre.get('class') or [])
    for cls in classes:
        if cls in {'erlang', 'erl'}:
            return 'erlang'
        if cls.startswith('language-'):
            lang = cls[len('language-'):].lower()
            if lang in {'erl', 'erlang'}:
                return 'erlang'
            return lang
        if cls in {'text', 'console', 'shell', 'sh', 'bash'}:
            return 'shell'
        if cls in {'c++', 'cpp'}:
            return 'cpp'
        if cls in {'js', 'javascript', 'json', 'xml', 'html', 'css', 'sql', 'python', 'c'}:
            return cls
    return 'erlang'


def _exdoc_code_block(pre: Tag, default_lang: str = 'erlang') -> dict | None:
    code = _code_text(pre)
    if not code.strip():
        return None
    lang = _exdoc_code_lang(pre) if pre.find('code') is not None else default_lang
    return {'type': 'code', 'lang': lang, 'text': code}


_EXDOC_SKIP_CLASSES = {
    'detail-header',
    'detail-link',
    'heading-with-actions',
    'hover-link',
    'icon-action',
    'sr-only',
    'bottom-actions',
    'footer',
    'top-search',
}


def _exdoc_blocks(
    el: Tag,
    out: list[dict],
    *,
    detail: bool = False,
    title_level: int = 2,
) -> None:
    """把 ExDoc 的内容节点转成手册内容块。"""
    for child in el.children:
        if not isinstance(child, Tag):
            continue
        name = child.name
        classes = set(child.get('class') or [])
        if classes & _EXDOC_SKIP_CLASSES:
            continue
        if name in {'script', 'style', 'noscript', 'svg', 'button', 'form', 'input', 'h1'}:
            continue
        if name == 'section' and 'admonition' in classes:
            title_el = child.find('h4', class_='admonition-title')
            title = _clean(title_el.get_text(' ', strip=True)) if title_el else ''
            body_blocks: list[dict] = []
            for part in child.children:
                if isinstance(part, Tag) and part is title_el:
                    continue
                if isinstance(part, Tag):
                    wrapper = BeautifulSoup('', 'html.parser')
                    wrapper.append(part)
                    _exdoc_blocks(wrapper, body_blocks, detail=detail, title_level=title_level)
            body = '\n'.join(
                str(b.get('text', '')).strip()
                for b in body_blocks
                if str(b.get('text', '')).strip()
            )
            if not body:
                body = _clean(child.get_text(' ', strip=True))
                if title and body.startswith(title):
                    body = body[len(title):].strip()
            if title and body:
                body = f'{title}: {body}'
            if body:
                raw_cls = ' '.join(child.get('class') or [])
                kind = 'note'
                if 'warning' in raw_cls or 'danger' in raw_cls or 'error' in raw_cls:
                    kind = 'warning'
                elif 'tip' in raw_cls or 'success' in raw_cls:
                    kind = 'tip'
                out.append({'type': 'note', 'kind': kind, 'text': body})
            continue
        if name == 'div' and 'specs' in classes:
            for pre in child.find_all('pre'):
                block = _exdoc_code_block(pre, 'erlang')
                if block is not None:
                    block['spec'] = True
                    out.append(block)
            continue
        if name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
            text = _clean(child.get_text(' ', strip=True))
            if not text:
                continue
            raw_level = int(name[1])
            if detail:
                level = 4
            else:
                level = max(title_level, min(raw_level, 4))
            out.append({'type': 'heading', 'level': level, 'text': text})
            continue
        if name == 'p':
            text = _clean(child.get_text(' ', strip=True))
            if text:
                out.append({'type': 'p', 'text': text})
            continue
        if name == 'pre':
            block = _exdoc_code_block(child, 'erlang')
            if block is not None:
                out.append(block)
            continue
        if name in {'ul', 'ol'}:
            items: list[str] = []
            for li in child.find_all('li', recursive=False):
                if li.find(['pre', 'ul', 'ol', 'table']) is not None:
                    if items:
                        out.append({
                            'type': 'list',
                            'ordered': name == 'ol',
                            'items': items,
                        })
                        items = []
                    _exdoc_blocks(li, out, detail=detail, title_level=title_level)
                    continue
                text = _clean(li.get_text(' ', strip=True))
                if text:
                    items.append(text)
            if items:
                out.append({'type': 'list', 'ordered': name == 'ol', 'items': items})
            continue
        if name == 'dl':
            for part in child.children:
                if not isinstance(part, Tag):
                    continue
                if part.name == 'dt':
                    text = _clean(part.get_text(' ', strip=True))
                    if text:
                        out.append({'type': 'heading', 'level': 4, 'text': text})
                elif part.name == 'dd':
                    _exdoc_blocks(part, out, detail=detail, title_level=title_level)
            continue
        if name == 'table':
            block = _table_block(child)
            if block is not None:
                out.append(block)
            continue
        if name == 'blockquote':
            _exdoc_blocks(child, out, detail=detail, title_level=title_level)
            continue
        if name in {'div', 'section', 'article', 'aside', 'details'}:
            _exdoc_blocks(child, out, detail=detail, title_level=title_level)
            continue


def parse_exdoc_module_page(
    html_text: str,
    fallback_title: str,
) -> tuple[str, str, list[dict], int, list[dict]]:
    """解析一页 ExDoc 模块文档：模块说明 + 各分组下的函数 / 类型 / 回调。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.find('div', id='content') or soup.find('main')
    if main is None:
        return fallback_title, '', [], 0, []
    top = main.find('div', id='top-content') or main
    heading = top.find('h1')
    title = ''
    if heading is not None:
        span = heading.find('span', attrs={'translate': 'no'})
        title = _clean(span.get_text(' ', strip=True)) if span is not None else ''
        if not title:
            title = re.sub(r'\s*\([^)]*v\d[^)]*\)\s*$', '', _clean(heading.get_text(' ', strip=True)))
    title = title or fallback_title
    blocks: list[dict] = []
    methods: list[dict] = []
    desc_el = top.find('section', id='moduledoc')
    if desc_el is not None:
        _exdoc_blocks(desc_el, blocks)
    desc_len = len(blocks)
    for section in main.find_all('section', class_='details-list'):
        sid = section.get('id') or ''
        if sid == 'summary':
            continue
        h2 = section.find('h2', class_='section-heading')
        group_title = _clean(h2.get_text(' ', strip=True)) if h2 is not None else ''
        if group_title:
            blocks.append({'type': 'heading', 'level': 2, 'text': group_title})
        for detail in section.find_all('section', class_='detail'):
            anchor = str(detail.get('id') or '').strip()
            signature_el = detail.find('h1', class_='signature')
            signature = _clean(signature_el.get_text(' ', strip=True)) if signature_el is not None else ''
            start = len(blocks)
            if signature:
                blocks.append({'type': 'heading', 'level': 3, 'text': signature})
            doc = detail.find('section', class_='docstring')
            if doc is not None:
                _exdoc_blocks(doc, blocks, detail=True)
            end = len(blocks) - 1
            if anchor:
                kind = 'function'
                kind_title = 'function'
                if anchor.startswith('t:'):
                    kind = 'type'
                    kind_title = 'type'
                elif anchor.startswith('c:'):
                    kind = 'callback'
                    kind_title = 'callback'
                methods.append({
                    'id': anchor,
                    'start': start,
                    'end': end,
                    'signature': signature,
                    'kind': kind,
                    'kind_title': kind_title,
                })
    description = ''
    for block in blocks[:desc_len] or blocks:
        if block.get('type') == 'p' and block.get('text'):
            description = str(block['text'])[:200]
            break
    return title, description, blocks, desc_len, methods


def parse_exdoc_guide_page(html_text: str) -> tuple[str, str, list[dict]]:
    """解析 ExDoc 系统指南 / 说明页：顶层标题 + 正文内容块。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.find('div', id='content') or soup.find('main')
    if main is None:
        return '', '', []
    top = main.find('div', id='top-content') or main
    blocks: list[dict] = []
    _exdoc_blocks(top, blocks, title_level=2)
    description = ''
    for block in blocks:
        if block.get('type') == 'p' and block.get('text'):
            description = str(block['text'])[:200]
            break
    return '', description, blocks


def load_erlang_books(refresh: bool) -> list[dict]:
    """抓取 Erlang/OTP 官方 ExDoc 文档：模块按 OTP 应用分组，系统指南按官方分组。"""
    config = _EXDOC_BOOK
    lang = config['slug']
    print(f'读取 {config["name"]} 索引 {config["home"]}')
    readme_html = _exdoc_fetch('readme.html', refresh, min_bytes=2000)
    main_sidebar = _exdoc_sidebar('readme.html', readme_html, refresh)
    main_extras = [e for e in main_sidebar.get('extras', []) if isinstance(e, dict)]

    # 应用 → 官方分组（Core / Database / ...）。
    app_group: dict[str, str] = {}
    group_order: list[str] = []
    for extra in main_extras:
        group = str(extra.get('group') or '').strip()
        eid = str(extra.get('id') or '').strip()
        if not group or not eid:
            continue
        if group not in group_order:
            group_order.append(group)
        app_group[eid] = group

    system_html = _exdoc_fetch('system/getting_started.html', refresh, min_bytes=2000)
    system_sidebar = _exdoc_sidebar('system/getting_started.html', system_html, refresh)
    system_extras = [e for e in system_sidebar.get('extras', []) if isinstance(e, dict)]

    # 规划页面：Overview（readme / deprecations 等）+ 系统指南 + 各 OTP 应用模块。
    sections: list[tuple[str, list[dict]]] = []
    overview_titles = {
        'readme': 'Erlang/OTP 29.2',
        'deprecations': 'Deprecations',
        'removed': 'Removed Functionality',
        'scheduled_for_removal': 'Scheduled for Removal',
        'upcoming_incompatibilities': 'Upcoming Potential Incompatibilities',
    }
    overview_items: list[dict] = []
    for extra in main_extras:
        eid = str(extra.get('id') or '').strip()
        if eid not in overview_titles:
            continue
        overview_items.append({
            'href': f'{eid}.html',
            'title': str(extra.get('title') or overview_titles[eid]).strip(),
            'slug': f'{lang}-{eid}',
            'url': f'{_EXDOC_BASE}{eid}.html',
            'style': 'guide',
        })
    if overview_items:
        sections.append(('Overview', overview_items))

    guide_groups: dict[str, list[dict]] = {}
    guide_order: list[str] = []
    for extra in system_extras:
        eid = str(extra.get('id') or '').strip()
        group = str(extra.get('group') or '').strip()
        if not eid or not group or eid == 'readme':
            continue
        if group not in guide_groups:
            guide_groups[group] = []
            guide_order.append(group)
        guide_groups[group].append({
            'href': f'system/{eid}.html',
            'title': str(extra.get('title') or eid).strip(),
            'slug': f'{lang}-guide-{eid}',
            'url': f'{_EXDOC_BASE}system/{eid}.html',
            'style': 'guide',
        })
    for group in guide_order:
        sections.append((group, guide_groups[group]))

    # 模块索引（man_index.html）：模块名 / 描述 / 所属应用。
    man_html = _exdoc_fetch('man_index.html', refresh, min_bytes=2000)
    man_soup = BeautifulSoup(man_html, 'html.parser')
    table = man_soup.find('div', id='content')
    table = table.find('table') if table is not None else None
    modules: list[dict] = []
    if table is not None:
        for tr in table.find_all('tr')[1:]:
            tds = tr.find_all('td')
            if len(tds) < 3:
                continue
            link = tds[0].find('a', href=True)
            if link is None:
                continue
            href = str(link.get('href', '')).strip()
            if not href.endswith('.html'):
                continue
            name = _clean(link.get_text(' ', strip=True))
            parts = href.split('/')
            app = parts[1] if len(parts) >= 3 and parts[0] == 'apps' else ''
            desc = _clean(tds[1].get_text(' ', strip=True))
            group = app_group.get(app, 'Other Applications')
            modules.append({
                'name': name,
                'href': href,
                'app': app,
                'group': group,
                'description': desc,
                'slug': f'{lang}-{name.lower()}',
                'url': f'{_EXDOC_BASE}{href}',
                'style': 'module',
                'title': name,
            })
    # 官方分组顺序：sidebar 里的应用分组（Core → Database → ...）。
    sidebar_groups = [g for g in group_order if any(m['group'] == g for m in modules)]
    other_groups = sorted({m['group'] for m in modules} - set(sidebar_groups))
    for group in [*sidebar_groups, *other_groups]:
        pages = sorted(
            (m for m in modules if m['group'] == group),
            key=lambda m: (m['name'].lower(), m['href']),
        )
        sections.append((group, pages))

    jobs = [page for _title, pages in sections for page in pages]
    total = len(jobs)
    print(f'  {config["name"]}: {len(sections)} 个分区 · {total} 篇（模块 {len(modules)}）')
    results: dict[str, str] = {}
    done = 0
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {
            pool.submit(_exdoc_fetch, page['href'], refresh, 1000): page['href']
            for page in jobs
        }
        for future in as_completed(futures):
            results[futures[future]] = future.result()
            done += 1
            if done % 50 == 0 or done == total:
                print(f'  抓取进度 {done}/{total}')

    out_sections: list[tuple[str, list[dict]]] = []
    for sec_title, pages in sections:
        pages_out: list[dict] = []
        for page in pages:
            page_html = results[page['href']]
            if page['style'] == 'module':
                title, description, blocks, desc_len, methods = parse_exdoc_module_page(
                    page_html, page['title']
                )
                if not blocks:
                    print(f'  ! {lang}/{page["href"]} 没有解析到正文', file=sys.stderr)
                pages_out.append({
                    'slug': page['slug'],
                    'title': title or page['title'],
                    'url': page['url'],
                    'description': description,
                    'blocks': blocks,
                    'desc_len': desc_len,
                    'methods': methods,
                })
            else:
                _title, description, blocks = parse_exdoc_guide_page(page_html)
                if not blocks:
                    print(f'  ! {lang}/{page["href"]} 没有解析到正文', file=sys.stderr)
                pages_out.append({
                    'slug': page['slug'],
                    'title': page['title'],
                    'url': page['url'],
                    'description': description,
                    'blocks': blocks,
                })
        out_sections.append((sec_title, pages_out))
    return [{
        'slug': lang,
        'name': config['name'],
        'home': config['home'],
        'style': 'exdoc',
        'sections': out_sections,
    }]


# ---------------------------------------------------------------------------
# Chrome 扩展程序 Manifest V3 API 参考（developer.chrome.google.cn）
# ---------------------------------------------------------------------------
_CHROME_BOOK = CHROMEDOC_BOOKS[0]
_CHROME_BASE = _CHROME_BOOK['base']
_CHROME_INDEX_URL = _CHROME_BOOK['home']
_CHROME_SKIP_TAGS = {
    'script', 'style', 'noscript', 'iframe', 'svg', 'button', 'form', 'input',
    'h1', 'img', 'source', 'picture', 'video', 'audio', 'canvas', 'devsite-toc',
}
_CHROME_CONTAINERS = {
    'div', 'section', 'article', 'main', 'center', 'device-selector',
    'devsite-selector', 'web-tabs', 'web-tab',
}


def _chrome_code_lang(pre: Tag) -> str:
    syntax = _clean(pre.get('syntax') or '').lower()
    mapping = {
        'javascript': 'javascript',
        'typescript': 'typescript',
        'json': 'json',
        'html': 'html',
        'xml': 'html',
        'css': 'css',
        'css+lasso': 'css',
        'bash': 'bash',
        'shell': 'bash',
    }
    if syntax in mapping:
        return mapping[syntax]
    if 'json' in syntax:
        return 'json'
    if 'javascript' in syntax:
        return 'javascript'
    if 'typescript' in syntax:
        return 'typescript'
    if 'html' in syntax:
        return 'html'
    if 'css' in syntax:
        return 'css'
    if 'bash' in syntax or 'shell' in syntax:
        return 'bash'
    return 'text'


def _chrome_code_block(el: Tag) -> dict | None:
    pre = el.find('pre') if el.name != 'pre' else el
    if pre is None:
        return None
    code = _code_text(pre)
    if not code.strip():
        return None
    return {'type': 'code', 'lang': _chrome_code_lang(pre), 'text': code}


def _chrome_tags(el: Tag) -> list[str]:
    titles: list[str] = []
    for tab in el.find_all('web-tab'):
        title = _clean(str(tab.get('title') or ''))
        if title and title not in titles:
            titles.append(title)
    return titles


def _chrome_note_kind(classes: set[str]) -> str:
    if classes & {'warning', 'caution', 'important'}:
        return 'warning'
    if classes & {'success', 'key-point'}:
        return 'tip'
    return 'note'


def _chrome_node(el: Tag, out: list[dict], *, skip_ref: Tag | None = None) -> None:
    if not isinstance(el, Tag):
        return
    if el is skip_ref:
        return
    name = el.name
    classes = set(el.get('class') or [])
    if name in _CHROME_SKIP_TAGS:
        return
    if name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
        text = _clean(el.get_text(' ', strip=True))
        if text:
            out.append({'type': 'heading', 'level': int(name[1]), 'text': text})
        return
    if name == 'p':
        text = _clean(el.get_text(' ', strip=True))
        if text:
            out.append({'type': 'p', 'text': text})
        for wt in el.find_all('web-tabs'):
            titles = _chrome_tags(wt)
            if titles:
                out.append({'type': 'p', 'text': ' / '.join(titles)})
        return
    if name in {'devsite-code', 'pre'}:
        block = _chrome_code_block(el)
        if block is not None:
            out.append(block)
        return
    if name == 'table':
        block = _table_block(el)
        if block is not None:
            out.append(block)
        return
    if name in {'ul', 'ol'}:
        items: list[str] = []
        for li in el.find_all('li', recursive=False):
            text = _clean(li.get_text(' ', strip=True))
            if text:
                items.append(text)
        if items:
            out.append({'type': 'list', 'ordered': name == 'ol', 'items': items})
        return
    if name in {'aside', 'blockquote'}:
        text = _clean(el.get_text(' ', strip=True))
        if text:
            out.append({'type': 'note', 'kind': _chrome_note_kind(classes), 'text': text})
        return
    if name == 'dl':
        items: list[str] = []
        terms = el.find_all('dt', recursive=False)
        for dt in terms:
            term = _clean(dt.get_text(' ', strip=True))
            dd = dt.find_next_sibling('dd')
            desc = _clean(dd.get_text(' ', strip=True)) if dd is not None else ''
            if term and desc:
                items.append(f'{term}：{desc}')
            elif term or desc:
                items.append(term or desc)
        if items:
            out.append({'type': 'list', 'ordered': False, 'items': items})
        return
    if name == 'figure':
        cap = el.find('figcaption')
        if cap is not None:
            text = _clean(cap.get_text(' ', strip=True))
            if text:
                out.append({'type': 'p', 'text': text})
        for child in el.children:
            if isinstance(child, Tag) and child.name not in {'figcaption', 'img'}:
                _chrome_node(child, out, skip_ref=skip_ref)
        return
    if name == 'span':
        if classes & {'dcc-code-sections__callback'}:
            for child in el.children:
                _chrome_node(child, out, skip_ref=skip_ref)
        return
    if name in {'web-tabs', 'devsite-selector'}:
        titles = _chrome_tags(el)
        if titles:
            out.append({'type': 'p', 'text': ' / '.join(titles)})
        for child in el.children:
            if isinstance(child, Tag) and child.name not in {'web-tab'}:
                _chrome_node(child, out, skip_ref=skip_ref)
        return
    if name in _CHROME_CONTAINERS or name.startswith('web-') or '-' in name:
        for child in el.children:
            _chrome_node(child, out, skip_ref=skip_ref)


def _chrome_walk(el: Tag, out: list[dict], *, skip_ref: Tag | None = None) -> None:
    for child in el.children:
        if isinstance(child, Tag):
            _chrome_node(child, out, skip_ref=skip_ref)


def _chrome_label_name(el: Tag) -> str:
    ident = str(el.get('id') or '').strip()
    for prefix in ('property-', 'type-', 'method-', 'event-'):
        if ident.startswith(prefix):
            tail = ident[len(prefix):]
            if tail:
                return tail.rsplit('-', 1)[-1]
    return _clean(el.get_text(' ', strip=True))


def _chrome_item_summary(li: Tag) -> str:
    header = None
    for child in li.children:
        if not isinstance(child, Tag) or child.name != 'div':
            continue
        if 'dcc-code-sections' in (child.get('class') or []):
            continue
        if child.find(class_='dcc-code-sections__label') is not None or child.find(class_='dcc-type--xsmall') is not None:
            header = child
            break
    name = ''
    type_text = ''
    if header is not None:
        label = header.find(class_='dcc-code-sections__label')
        if label is not None:
            name = _chrome_label_name(label)
        type_el = header.find(class_='dcc-type--xsmall')
        if type_el is not None:
            type_text = _clean(type_el.get_text(' ', strip=True))
        if not name:
            name = _clean(header.get_text(' ', strip=True))
    parts: list[str] = []
    for child in li.children:
        if isinstance(child, Tag) and child.name == 'p':
            if 'dcc-code-sections__deprecated' in (child.get('class') or []):
                continue
            text = _clean(child.get_text(' ', strip=True))
            if text:
                parts.append(text)
    summary = name
    if type_text:
        summary = f'{summary}（{type_text}）' if summary else type_text
    desc = ' '.join(parts)
    if desc:
        summary = f'{summary}：{desc}' if summary else desc
    return summary


def _chrome_code_list(ul: Tag, out: list[dict]) -> None:
    items: list[str] = []

    def flush() -> None:
        if items:
            out.append({'type': 'list', 'ordered': False, 'items': list(items)})
            items.clear()

    for li in ul.find_all('li', recursive=False):
        summary = _chrome_item_summary(li)
        extras: list[Tag] = []
        for child in li.children:
            if not isinstance(child, Tag):
                continue
            if child.name == 'devsite-code':
                extras.append(child)
            elif child.name == 'div' and 'dcc-code-sections' in (child.get('class') or []):
                extras.append(child)
            elif child.name == 'ul':
                extras.append(child)
            elif child.name == 'p' and 'dcc-code-sections__deprecated' in (child.get('class') or []):
                extras.append(child)
        if summary and not extras:
            items.append(summary)
            continue
        if summary:
            items.append(summary)
        flush()
        for extra in extras:
            if extra.name == 'p':
                text = _clean(extra.get_text(' ', strip=True))
                if text:
                    out.append({'type': 'note', 'kind': 'warning', 'text': text})
            elif extra.name == 'ul':
                _chrome_code_list(extra, out)
            elif 'dcc-code-sections' in (extra.get('class') or []):
                _chrome_code_sections(extra, out)
            else:
                block = _chrome_code_block(extra)
                if block is not None:
                    out.append(block)
    flush()


def _chrome_code_sections(section: Tag, out: list[dict]) -> None:
    for child in section.children:
        if not isinstance(child, Tag):
            continue
        name = child.name
        classes = set(child.get('class') or [])
        if name == 'h4':
            text = _clean(child.get_text(' ', strip=True))
            if text:
                out.append({'type': 'heading', 'level': 4, 'text': text})
        elif name == 'devsite-code':
            block = _chrome_code_block(child)
            if block is not None:
                out.append(block)
        elif name in {'ul', 'ol'}:
            _chrome_code_list(child, out)
        elif name == 'div' and 'dcc-code-sections' in classes:
            _chrome_code_sections(child, out)
        elif name == 'div' and 'dcc-code-sections__overline' in classes:
            values = [
                _clean(v.get_text(' ', strip=True))
                for v in child.select('.dcc-code-sections__value')
            ]
            values = [v for v in values if v]
            if len(values) > 1:
                out.append({'type': 'list', 'ordered': False, 'items': values})
            elif values:
                out.append({'type': 'p', 'text': values[0]})
            else:
                text = _clean(child.get_text(' ', strip=True))
                if text:
                    out.append({'type': 'p', 'text': text})
        elif name == 'p':
            text = _clean(child.get_text(' ', strip=True))
            if not text:
                continue
            if 'dcc-code-sections__deprecated' in classes:
                out.append({'type': 'note', 'kind': 'warning', 'text': text})
            else:
                out.append({'type': 'p', 'text': text})
        elif name == 'div' and 'pad-top-200' not in classes:
            _chrome_code_sections(child, out)


def _chrome_parse_reference(
    ref: Tag,
    blocks: list[dict],
    methods: list[dict],
) -> None:
    group_titles = {
        'type': '类型',
        'property': '属性',
        'method': '方法',
        'event': '事件',
    }
    for group in ref.children:
        if not isinstance(group, Tag):
            continue
        if group.name == 'h2':
            gid = str(group.get('id') or '').strip()
            text = _clean(group.get_text(' ', strip=True)) or group_titles.get(gid, gid)
            if text:
                blocks.append({'type': 'heading', 'level': 2, 'text': text})
            continue
        if group.name != 'div':
            continue
        children = list(group.children)
        index = 0
        while index < len(children):
            child = children[index]
            if not isinstance(child, Tag):
                index += 1
                continue
            h3 = child.find('h3') if child.name == 'div' else None
            if h3 is None:
                index += 1
                continue
            entry_id = str(h3.get('id') or '').strip()
            start = len(blocks)
            title = _clean(h3.get_text(' ', strip=True))
            if title:
                blocks.append({'type': 'heading', 'level': 3, 'text': title})
            for hc in child.children:
                if not isinstance(hc, Tag):
                    continue
                if hc.find('h3') is not None:
                    continue
                _chrome_node(hc, blocks)
            index += 1
            while index < len(children):
                nxt = children[index]
                if not isinstance(nxt, Tag):
                    index += 1
                    continue
                if nxt.name == 'div' and 'dcc-code-sections' in (nxt.get('class') or []):
                    _chrome_code_sections(nxt, blocks)
                    index += 1
                    continue
                break
            end = len(blocks) - 1
            if entry_id:
                kind = entry_id.split('-', 1)[0]
                methods.append({
                    'id': entry_id,
                    'start': start,
                    'end': end,
                    'kind': kind,
                })


def _chrome_title(soup: BeautifulSoup, fallback: str) -> str:
    h1 = soup.find('h1', class_='devsite-page-title') or soup.find('h1')
    if h1 is not None:
        frag = BeautifulSoup(str(h1), 'html.parser').find('h1')
        if frag is not None:
            for node in frag.select(
                '[data-nosnippet], devsite-actions, .devsite-heading-link, .devsite-snippet'
            ):
                node.decompose()
            title = _clean(frag.get_text(' ', strip=True))
            if title:
                return title
    return fallback


def _chrome_description(body: Tag) -> str:
    heading = body.find('h2', id='description') or body.find('h2', class_='dcc-api-title')
    if heading is None:
        return ''
    for sibling in heading.next_siblings:
        if not isinstance(sibling, Tag):
            continue
        if sibling.name == 'h2':
            break
        if sibling.name == 'p':
            text = _clean(sibling.get_text(' ', strip=True))
            if text:
                return text[:240]
        elif sibling.name == 'div':
            if sibling.find('h2', recursive=False) is not None:
                break
            for p in sibling.find_all('p'):
                text = _clean(p.get_text(' ', strip=True))
                if text:
                    return text[:240]
    return ''


def parse_chromedocs_page(
    html_text: str,
    fallback_title: str,
) -> tuple[str, str, list[dict], int, list[dict]]:
    """解析一页 Chrome 扩展 API 参考：说明 / 权限 / 示例 + 类型属性方法事件。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    body = soup.select_one('.devsite-article-body')
    if body is None:
        return fallback_title, '', [], 0, []
    title = _chrome_title(soup, fallback_title)
    ref = None
    for candidate in body.find_all('div', class_='dcc-reference', recursive=False):
        if candidate.find('h2', recursive=False) is not None:
            ref = candidate
            break
    blocks: list[dict] = []
    _chrome_walk(body, blocks, skip_ref=ref)
    cleaned: list[dict] = []
    for block in blocks:
        if cleaned and block == cleaned[-1]:
            continue
        cleaned.append(block)
    blocks = cleaned
    description = _chrome_description(body)
    if not description:
        for block in blocks:
            if block.get('type') == 'p' and str(block.get('text', '')).strip():
                description = str(block['text'])[:200]
                break
    desc_len = len(blocks)
    methods: list[dict] = []
    if ref is not None:
        _chrome_parse_reference(ref, blocks, methods)
    return title, description, blocks, desc_len, methods


def load_chromedocs_books(refresh: bool) -> list[dict]:
    """抓取 Chrome 扩展程序官方 API 参考，按官方索引顺序组织为单分区手册。"""
    config = _CHROME_BOOK
    lang = config['slug']
    print(f'读取 {config["name"]} 索引 {config["home"]}')
    index_html = fetch(
        _CHROME_INDEX_URL,
        CHROME_CACHE / 'api_index.html',
        refresh,
        min_bytes=5000,
    )
    soup = BeautifulSoup(index_html, 'html.parser')
    nav = soup.select_one('.devsite-book-nav') or soup
    marker = '/docs/extensions/reference/api/'
    paths: list[str] = []
    seen: set[str] = set()
    for link in nav.select('a[href]'):
        href = urljoin(_CHROME_INDEX_URL, str(link.get('href') or ''))
        parsed = urlparse(href)
        if marker not in parsed.path:
            continue
        path = parsed.path.split(marker, 1)[1].strip('/')
        if not path or path in seen:
            continue
        seen.add(path)
        paths.append(path)
    pages = []
    for path in paths:
        filename = path.replace('/', '__') + '.html'
        pages.append({
            'path': path,
            'slug': f'{lang}-{path.replace("/", "-").lower()}',
            'url': f'{_CHROME_BASE}{path}?hl=zh-cn',
            'cache': CHROME_PAGES / filename,
        })
    total = len(pages)
    print(f'  {config["name"]}: {total} 篇 API 参考')
    results: dict[str, str] = {}
    done = 0
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {
            pool.submit(fetch, page['url'], page['cache'], refresh, 3000): page['path']
            for page in pages
        }
        for future in as_completed(futures):
            results[futures[future]] = future.result()
            done += 1
            if done % 50 == 0 or done == total:
                print(f'  抓取进度 {done}/{total}')

    pages_out: list[dict] = []
    for page in pages:
        html = results[page['path']]
        title, description, blocks, desc_len, methods = parse_chromedocs_page(
            html, page['path']
        )
        if not blocks:
            print(f'  ! {lang}/{page["path"]} 没有解析到正文', file=sys.stderr)
        pages_out.append({
            'slug': page['slug'],
            'title': title or page['path'],
            'url': page['url'],
            'description': description,
            'blocks': blocks,
            'desc_len': desc_len,
            'methods': methods,
        })
    entries = sum(len(page['methods']) for page in pages_out)
    print(f'  {config["name"]}: {len(pages_out)} 篇 · {entries} 个类型/属性/方法/事件')
    return [{
        'slug': lang,
        'name': config['name'],
        'home': config['home'],
        'style': 'chromedocs',
        'sections': [('API', pages_out)],
    }]


# 参考资料表格（类 / 方法 / 函数 / 属性）缺少使用示例时，从 EXAMPLES 里补充
# `Usage Examples` 小节（每个条目一个带标题的代码块，紧跟在对应表格后面）。
# 表头首列 → 条目类型；只有包含 Description 列的这些表格会被识别。
_EXAMPLE_TABLE_KINDS = {
    'class': 'class',
    'attribute class': 'class',
    'class name': 'class',
    'channels': 'class',
    'attribute views': 'class',
    'interface': 'class',
    'enum': 'class',
    'error': 'class',
    'annotation type': 'class',
    'exception': 'class',
    'method': 'method',
    'function': 'function',
    'property/method': 'property',
    'property / method': 'property',
    'method or property': 'property',
    'property or method': 'property',
    'property': 'property',
    'field': 'property',
    'module': 'module',
}

_EXAMPLE_LANG = {
    'java': 'java',
    'java8': 'java',
    'java27': 'java',
    'php': 'php',
    'python': 'python',
    'cpp': 'cpp',
    'c': 'c',
    'cs': 'csharp',
    'go': 'go',
    'rust': 'rust',
    'js': 'js',
    'nodejs': 'nodejs',
    'typescript': 'typescript',
    'react': 'jsx',
    'vue': 'vue',
    'angular': 'ts',
    'html': 'html',
    'css': 'css',
    'mysql': 'mysql',
    'sqlite': 'sqlite',
    'postgresql': 'postgresql',
    'dart': 'dart',
    'kotlin': 'kotlin',
    'bash': 'bash',
    'swift': 'swift',
    'mongodb': 'mongodb',
    'ruby': 'ruby',
    'chrome': 'javascript',
}

_EXAMPLE_METHOD_RE = re.compile(r'^[A-Za-z_$][\w$]*(\.[A-Za-z_$][\w$]*)*(\(.*\))?$')


def _example_table_kind(header: list[str]) -> str | None:
    if not header or 'Description' not in header:
        return None
    return _EXAMPLE_TABLE_KINDS.get(header[0].lower())


def _example_row_ok(handbook_slug: str, kind: str, name: str) -> bool:
    if kind in {'method', 'function'}:
        if '(' not in name:
            # SQL 参考表的函数名不带括号（如 ASCII、CHAR）。
            if handbook_slug not in {'mysql', 'sqlite', 'postgresql'}:
                return False
            return bool(re.match(r'^[A-Za-z_][\w]*$', name))
        return bool(_EXAMPLE_METHOD_RE.match(name))
    if kind == 'class':
        return bool(re.match(r'^[A-Za-z_$][\w$.<>,\s?\[\]]*$', name))
    if kind == 'property':
        return bool(re.match(r'^[A-Za-z_$.][\w$.]*(\s*\(.*\))?$', name))
    if kind == 'module':
        return bool(re.match(r'^[A-Za-z_][\w-]*$', name))
    return False


def _apply_rdoc_examples(page: dict, page_data: dict, code_lang: str = 'ruby') -> int:
    """把 RDoc / ExDoc 页面的示例插入：类 / 模块示例接在描述区之后，方法示例接在方法说明之后。"""
    blocks = page.get('blocks') or []
    desc_len = int(page.get('desc_len') or 0)
    method_ends = {m['id']: int(m['end']) for m in page.get('methods') or []}
    inserts: dict[int, list[dict]] = {}
    count = 0
    class_code = str(page_data.get('class') or '').strip()
    if class_code:
        inserts.setdefault(desc_len, []).append(
            {'type': 'heading', 'level': 2, 'text': 'Usage Examples'}
        )
        inserts[desc_len].append({'type': 'code', 'lang': code_lang, 'text': class_code})
        count += 1
    for method_id, code in (page_data.get('methods') or {}).items():
        code = str(code or '').strip()
        if not code:
            continue
        end = method_ends.get(str(method_id))
        if end is None:
            continue
        inserts.setdefault(end + 1, []).append(
            {'type': 'code', 'lang': code_lang, 'text': code}
        )
        count += 1
    if not inserts:
        return 0
    out: list[dict] = []
    for index, block in enumerate(blocks):
        out.extend(inserts.get(index, []))
        out.append(block)
    out.extend(inserts.get(len(blocks), []))
    page['blocks'] = out
    return count


def apply_examples(books: list[dict], examples_path: Path | None = None) -> None:
    """把 tool/handbook_examples.json 里的示例代码块插入到对应参考表格之后 / RDoc 方法说明之后。"""
    path = examples_path or EXAMPLES
    if not path.exists():
        print(f'! 未找到示例数据 {path}，跳过补充使用示例', file=sys.stderr)
        return
    data = json.loads(path.read_text(encoding='utf-8'))
    added_pages = 0
    added_blocks = 0
    for book in books:
        if book.get('style') in {'rdoc', 'exdoc', 'chromedocs'}:
            code_lang = {
                'rdoc': 'ruby',
                'exdoc': 'erlang',
                'chromedocs': 'javascript',
            }.get(book.get('style'), 'text')
            book_data = data.get(book['slug']) or {}
            for _section_title, pages in book['sections']:
                for page in pages:
                    page_data = book_data.get(page['slug']) or {}
                    added = (
                        _apply_rdoc_examples(page, page_data, code_lang)
                        if page_data
                        else 0
                    )
                    page.pop('desc_len', None)
                    page.pop('methods', None)
                    if added:
                        added_pages += 1
                        added_blocks += added
            continue
        book_data = data.get(book['slug'])
        if not book_data:
            continue
        lang = _EXAMPLE_LANG.get(book['slug'], 'text')
        for _section_title, pages in book['sections']:
            for page in pages:
                page_data = book_data.get(page['slug'])
                if not page_data:
                    continue
                blocks = page['blocks']
                out: list[dict] = []
                table_index = 0
                page_added = 0
                for block in blocks:
                    if block.get('type') == 'table' and block.get('rows'):
                        header = [str(c).strip() for c in block['rows'][0]]
                        kind = _example_table_kind(header)
                        if kind:
                            examples = page_data.get(str(table_index), {})
                            table_index += 1
                            out.append(block)
                            items: list[tuple[str, str]] = []
                            for row_index, row in enumerate(block['rows'][1:]):
                                if not row:
                                    continue
                                name = str(row[0]).strip()
                                if not name or not _example_row_ok(book['slug'], kind, name):
                                    continue
                                code = str(examples.get(str(row_index), '')).strip()
                                if code:
                                    items.append((name, code))
                            if items:
                                out.append({'type': 'heading', 'level': 3, 'text': 'Usage Examples'})
                                for name, code in items:
                                    out.append({
                                        'type': 'code',
                                        'lang': lang,
                                        'title': name,
                                        'text': code,
                                    })
                                page_added += len(items)
                            continue
                    out.append(block)
                if page_added:
                    page['blocks'] = out
                    added_pages += 1
                    added_blocks += page_added
    print(f'补充使用示例：{added_pages} 篇 · {added_blocks} 条')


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
    db.execute(
        "INSERT INTO meta(key, value) VALUES('source', 'w3schools.com + docs.oracle.com + docs.ruby-lang.org + erlang.org + developer.chrome.google.cn')"
    )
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
    books.extend(load_javadoc_books(args.refresh))
    books.extend(load_rdoc_books(args.refresh))
    books.extend(load_erlang_books(args.refresh))
    books.extend(load_chromedocs_books(args.refresh))
    apply_examples(books)
    build(books, Path(args.output))


if __name__ == '__main__':
    main()
