#!/usr/bin/env python3
"""抓取 w3schools 的 Java / PHP / Python / C++ / C / Go / Rust / C# / React / Node.js / Vue / Angular /
HTML / CSS / JavaScript / TypeScript / Kotlin / Bash / Swift / MongoDB / PostgreSQL / MySQL / SQLite / Dart 教程与参考页，
以及 Oracle Java SE 27 API 文档的模块 / 包摘要页、Chrome 扩展 API、VS Code Extension API、
eBPF 官方文档（docs.ebpf.io）、Just 官方手册（just.systems/man）与 Go 官方文档
（Effective Go、pkg.go.dev 标准库），生成离线手册数据库。

用法::

    python tool/fetch_handbook.py            # 抓取（默认使用缓存）并重建数据库
    python tool/fetch_handbook.py --refresh  # 忽略缓存，全部重新抓取

输出::

    assets/db/handbook.db   # 供 Flutter 应用读取的离线手册数据
    tool/.cache/w3/         # w3schools 抓取到的原始 HTML（不入库，可删）
    tool/.cache/javadoc/    # Oracle Java 27 API 抓取到的原始 HTML（不入库，可删）
    tool/.cache/chromedocs/ # Chrome Extensions API 抓取到的原始页面（不入库，可删）
    tool/.cache/vscodedocs/ # VS Code Extension API 抓取到的原始页面（不入库，可删）
    tool/.cache/ebpfdocs/   # eBPF 文档抓取到的页面（只留正文，不入库，可删）
    tool/.cache/justdocs/   # Just 手册抓取到的页面（不入库，可删）
    tool/.cache/godocs/     # Go Effective Go 与标准库包文档（不入库，可删）

侧栏 `#sidenav` 按 `<h2>` 分区，每个分区取标题匹配的页面链接（参考手册只取
顶级页面，过滤掉 `ref_*` / `func_*` 之类的函数级页面）。正文 `#main` 解析成
结构化内容块（标题 / 段落 / 代码 / 示例 / 提示 / 列表 / 表格），存成 JSON；
应用侧读取逻辑在 `lib/services/handbook_store.dart`。
"""

from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import sqlite3
import subprocess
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
VSCODE_CACHE = ROOT / 'tool' / '.cache' / 'vscodedocs'
VSCODE_PAGES = VSCODE_CACHE / 'pages'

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

# 非 w3schools / javadoc / RDoc / ExDoc 来源：VS Code Extension API 文档（Markdown 来源）。
VSCODE_BASE = 'https://code.visualstudio.com'
VSCODE_BOOK = {
    'slug': 'vscode',
    'name': 'VS Code Extensions',
    'home': 'https://code.visualstudio.com/api',
}

# 非 w3schools / javadoc / RDoc / ExDoc 来源：Chrome 扩展程序 Manifest V3 参考（API / 权限 / 清单）。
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
# Chrome 扩展程序 Manifest V3 参考：API、权限与清单文件（developer.chrome.google.cn）
# ---------------------------------------------------------------------------
_CHROME_BOOK = CHROMEDOC_BOOKS[0]
_CHROME_BASE = _CHROME_BOOK['base']
_CHROME_REFERENCE_BASE = _CHROME_BASE.rsplit('api/', 1)[0]
_CHROME_EXTRA_PAGES = ('permissions-list', 'manifest')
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
            if not term:
                continue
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
    all_paths = paths + [p for p in _CHROME_EXTRA_PAGES if p not in seen]
    pages = []
    for path in all_paths:
        filename = path.replace('/', '__') + '.html'
        base = _CHROME_REFERENCE_BASE if path in _CHROME_EXTRA_PAGES else _CHROME_BASE
        pages.append({
            'path': path,
            'slug': f'{lang}-{path.replace("/", "-").lower()}',
            'url': f'{base}{path}?hl=zh-cn',
            'cache': CHROME_PAGES / filename,
        })
    total = len(pages)
    print(f'  {config["name"]}: {total} 篇参考页面')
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


# ---------------------------------------------------------------------------
# VS Code Extension API 文档（Markdown 来源 + 单页 API 参考 HTML）
# ---------------------------------------------------------------------------

VSCODE_INDEX_URL = f'{VSCODE_BASE}/llms.txt'
VSCODE_API_PAGE_URL = f'{VSCODE_BASE}/api/references/vscode-api'
VSCODE_API_HTML_URL = f'{VSCODE_BASE}/api/references/vscode-api'
VSCODE_CODE_MAP = {
    'ts': 'typescript',
    'tsx': 'typescript',
    'typescript': 'typescript',
    'js': 'javascript',
    'jsx': 'javascript',
    'javascript': 'javascript',
    'node': 'javascript',
    'shell': 'bash',
    'sh': 'bash',
    'bash': 'bash',
    'zsh': 'bash',
    'jsonc': 'json',
    'json': 'json',
    'yaml': 'yaml',
    'yml': 'yaml',
    'html': 'html',
    'css': 'css',
    'sql': 'sql',
    'xml': 'xml',
    'diff': 'diff',
    'markdown': 'markdown',
    'md': 'markdown',
    'text': 'text',
    'txt': 'text',
    'plaintext': 'text',
}


def _vscode_fetch(url: str, cache: Path, refresh: bool, min_bytes: int = 200) -> str:
    """读取 VS Code 文档的 Markdown / HTML（requests 失败时回退到 curl）。"""
    cache.parent.mkdir(parents=True, exist_ok=True)
    if cache.exists() and not refresh:
        text = cache.read_text(encoding='utf-8', errors='replace')
        if len(text) >= min_bytes:
            return text
    headers = {
        **HEADERS,
        'Accept': 'text/markdown,text/html;q=0.9,*/*;q=0.8',
    }
    text = ''
    for attempt in range(3):
        try:
            resp = requests.get(url, headers=headers, timeout=45)
            resp.raise_for_status()
            resp.encoding = resp.encoding or 'utf-8'
            text = resp.text
            if len(text) >= min_bytes:
                break
        except Exception:
            time.sleep(1 + attempt)
    if len(text) < min_bytes:
        try:
            proc = subprocess.run(
                [
                    'curl', '-fsSL', '-A', headers['User-Agent'], '--max-time', '90', url
                ],
                capture_output=True,
                check=True,
            )
            decoded = proc.stdout.decode('utf-8', errors='replace')
            if len(decoded) >= min_bytes:
                text = decoded
        except Exception:
            pass
    if len(text) < min_bytes:
        raise RuntimeError(f'VS Code 文档抓取失败：{url}')
    cache.write_text(text, encoding='utf-8')
    return text


def _vscode_normalize_lang(lang: str) -> str:
    token = (lang or '').strip().strip('`').strip().lower()
    if not token:
        return 'text'
    token = re.split(r'[\s,:{}]+', token)[0].strip('`"\'')
    return VSCODE_CODE_MAP.get(token, 'text')


def _vscode_parse_index(text: str) -> list[tuple[str, list[dict]]]:
    """解析 llms.txt 的 Extension API 部分：分区 → 页面（Electron / VS Code API 文档入口）。"""
    sections: list[tuple[str, list[dict]]] = []
    in_api = False
    current_title = ''
    current_pages: list[dict] = []
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith('## '):
            if in_api:
                break
            if line[3:].strip() == 'Extension API':
                in_api = True
            continue
        if not in_api:
            continue
        if line.startswith('### '):
            if current_title:
                sections.append((current_title, current_pages))
            current_title = _clean(line[4:])
            current_pages = []
            continue
        m = re.match(r'^-\s+\[(.+?)\]\(([^)]+)\)(?::\s*(.*))?$', line)
        if not m or not current_title:
            continue
        title, url, desc = m.group(1), m.group(2).strip(), _clean(m.group(3) or '')
        current_pages.append({'title': _md_inline(title), 'url': url, 'description': _md_inline(desc)})
    if current_title:
        sections.append((current_title, current_pages))
    return sections


_MD_HEADING_RE = re.compile(r'^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$')
_MD_FENCE_RE = re.compile(r'^(\s*)(`{3,}|~{3,})(.*)$')
_MD_LIST_RE = re.compile(r'^(\s*)([-*+]|\d+[.)])\s+(.*)$')
_MD_HR_RE = re.compile(r'^\s{0,3}([-*_])(?:\s*\1){2,}\s*$')


def _vscode_preprocess_markdown(text: str) -> str:
    """去掉 AI agents 提示 / 注释 / video / details 标签，并把 summary 转成标题。"""
    lines = text.replace('\r\n', '\n').replace('\r', '\n').split('\n')
    out: list[str] = []
    i = 0
    in_comment = False
    in_video = False
    while i < len(lines):
        line = lines[i]
        m_fence = _MD_FENCE_RE.match(line)
        if m_fence and not in_comment and not in_video:
            out.append(line)
            char = m_fence.group(2)[0]
            count = len(m_fence.group(2))
            i += 1
            close_re = re.compile(r'^\s*' + re.escape(char) + '{' + str(count) + r',}\s*$')
            while i < len(lines):
                out.append(lines[i])
                if close_re.match(lines[i]):
                    i += 1
                    break
                i += 1
            continue
        stripped = line.strip()
        if in_comment:
            if '-->' in line:
                in_comment = False
                rest = line[line.index('-->') + 3 :]
                if rest.strip():
                    lines[i] = rest
                    continue
            i += 1
            continue
        if in_video:
            if '</video>' in stripped:
                in_video = False
            i += 1
            continue
        if stripped.startswith('<!--'):
            if '-->' not in stripped:
                in_comment = True
            else:
                rest = stripped[stripped.index('-->') + 3 :]
                if rest.strip():
                    lines[i] = rest
                    continue
            i += 1
            continue
        if stripped.startswith('> AI agents:'):
            i += 1
            continue
        if '<video' in stripped:
            in_video = '</video>' not in stripped
            i += 1
            continue
        if re.fullmatch(r'</?details(?:\s[^>]*)?>', stripped, flags=re.I):
            i += 1
            continue
        m_summary = re.match(r'^(\s*)<summary>(.*?)</summary>\s*$', line, flags=re.I)
        if m_summary:
            title = _md_inline(m_summary.group(2))
            if title:
                out.append(f'{m_summary.group(1)}#### {title}')
            i += 1
            continue
        if re.fullmatch(r'</?div(?:\s[^>]*)?>', stripped, flags=re.I):
            i += 1
            continue
        if re.fullmatch(r'<br\s*/?>', stripped, flags=re.I):
            i += 1
            continue
        if re.fullmatch(r'<a\b[^>]*>\s*<img\b[^>]*>\s*</a>', stripped, flags=re.I):
            i += 1
            continue
        if re.fullmatch(r'<img\b[^>]*>', stripped, flags=re.I):
            i += 1
            continue
        out.append(line)
        i += 1
    return '\n'.join(out)


def _md_inline(text: str, *, keep_breaks: bool = False) -> str:
    """Markdown 行内语法 → 纯文本（保留既有内联代码内容）。"""
    if not text:
        return ''
    placeholders: list[str] = []

    def stash(value: str) -> str:
        placeholders.append(value)
        return f'\x01{len(placeholders) - 1}\x02'

    s = text.replace('\xa0', ' ')
    s = re.sub(r'!\[[^\]]*\]\([^)]*\)', '', s)
    s = re.sub(r'\[\s*\]\([^)]*\)', '', s)
    s = re.sub(
        r'<i\b[^>]*\bcodicon-([a-z0-9-]+)[^>]*>\s*</i>',
        lambda m: stash(f'$({m.group(1)})'),
        s,
        flags=re.I,
    )
    s = re.sub(
        r'<(https?://[^>\s]+|mailto:[^>\s]+)>',
        lambda m: stash(m.group(1)),
        s,
        flags=re.I,
    )
    s = re.sub(r'\bkb\(([^()\s]+)\)', lambda m: stash(m.group(1)), s)

    def stash_raw_code(match: re.Match) -> str:
        inner = match.group(1)
        inner = re.sub(r'<[^>]+>', '', inner)
        inner = html.unescape(inner)
        inner = re.sub(r'\\([\\`*_{}\[\]()#+\-.!|>~])', r'\1', inner)
        return stash(inner.strip())

    s = re.sub(r'<code\b[^>]*>(.*?)</code>', stash_raw_code, s, flags=re.I | re.S)
    s = re.sub(
        r'(`+)(.+?)\1',
        lambda m: stash(html.unescape(m.group(2)).strip()),
        s,
        flags=re.S,
    )
    s = re.sub(r'\[([^\]\n]+)\]\((?:[^()\n]|\([^()\n]*\))*\)', r'\1', s)
    s = re.sub(r'<br\s*/?>', '\n', s, flags=re.I)
    s = re.sub(r'</?wbr\s*/?>', '', s, flags=re.I)
    s = re.sub(r'</?[A-Za-z][^>]*>', '', s, flags=re.S)
    s = html.unescape(s)
    s = re.sub(r'\*\*(.+?)\*\*', r'\1', s, flags=re.S)
    s = re.sub(r'(?<![\w])__(.+?)__(?![\w])', r'\1', s, flags=re.S)
    s = re.sub(r'~~(.+?)~~', r'\1', s, flags=re.S)
    s = re.sub(r'(?<!\*)\*([^*\n]+)\*(?!\*)', r'\1', s)
    s = re.sub(r'(?<![\w])_([^_\n]+)_(?![\w])', r'\1', s)
    s = re.sub(r'\\([\\`*_{}\[\]()#+\-.!|>~])', r'\1', s)
    for index in range(len(placeholders) - 1, -1, -1):
        s = s.replace(f'\x01{index}\x02', placeholders[index])
    lines = [re.sub(r'[ \t]+', ' ', ln).strip() for ln in s.split('\n')]
    if keep_breaks:
        return '\n'.join(ln for ln in lines if ln)
    return ' '.join(ln for ln in lines if ln)


def _md_split_row(line: str) -> list[str]:
    """拆分 Markdown 表格行，跳过内联代码里的竖线（含 `\\|` 转义）。"""
    text = line.strip()
    if text.startswith('|'):
        text = text[1:]
    if text.endswith('|') and not text.endswith('\\|'):
        text = text[:-1]
    cells: list[str] = []
    current: list[str] = []
    i = 0
    ticks = 0
    while i < len(text):
        ch = text[i]
        if ch == '`':
            j = i
            while j < len(text) and text[j] == '`':
                j += 1
            run = j - i
            if ticks == 0:
                ticks = run
            elif ticks == run:
                ticks = 0
            current.append(text[i:j])
            i = j
            continue
        if ch == '\\' and i + 1 < len(text) and text[i + 1] == '|':
            current.append('\\|')
            i += 2
            continue
        if ch == '|' and ticks == 0:
            cells.append(''.join(current))
            current = []
            i += 1
            continue
        current.append(ch)
        i += 1
    cells.append(''.join(current))
    return [cell.strip() for cell in cells]


def _md_table_start(lines: list[str], index: int) -> bool:
    if index + 1 >= len(lines):
        return False
    if '|' not in lines[index] or '|' not in lines[index + 1]:
        return False
    header = _md_split_row(lines[index])
    sep = _md_split_row(lines[index + 1])
    if not header or not sep or len(header) != len(sep):
        return False
    return all(re.fullmatch(r':?-+:?', cell.strip()) for cell in sep if cell.strip() != '') and any(
        cell.strip() for cell in sep
    )


def _md_starts_block(lines: list[str], index: int) -> bool:
    line = lines[index]
    stripped = line.strip()
    if not stripped:
        return True
    if _MD_HEADING_RE.match(line):
        return True
    if _MD_FENCE_RE.match(line):
        return True
    if _MD_LIST_RE.match(line):
        return True
    if stripped.startswith('>'):
        return True
    if _MD_HR_RE.match(line):
        return True
    if _md_table_start(lines, index):
        return True
    return False


def _vscode_parse_markdown_blocks(text: str) -> list[dict]:
    lines = text.replace('\r\n', '\n').replace('\r', '\n').split('\n')

    def parse_blocks(block_lines: list[str]) -> list[dict]:
        out: list[dict] = []
        i = 0
        skip_until_section_end = False
        while i < len(block_lines):
            line = block_lines[i]
            stripped = line.strip()
            if not stripped:
                i += 1
                continue
            # 文档末尾的 "Related content" / "Next steps" 等保留，仅跳过免责声明式链接区块? 保持原文。
            if _MD_HR_RE.match(line) and not _md_table_start(block_lines, i):
                i += 1
                continue
            m_heading = _MD_HEADING_RE.match(line)
            if m_heading:
                level = len(m_heading.group(1))
                title = _md_inline(m_heading.group(2))
                if title:
                    out.append({'type': 'heading', 'level': level, 'text': title})
                i += 1
                continue
            m_fence = _MD_FENCE_RE.match(line)
            if m_fence:
                indent = m_fence.group(1)
                fence = m_fence.group(2)
                char = fence[0]
                count = len(fence)
                lang = _vscode_normalize_lang(m_fence.group(3))
                close_re = re.compile(r'^\s*' + re.escape(char) + '{' + str(count) + r',}\s*$')
                code_lines: list[str] = []
                i += 1
                while i < len(block_lines):
                    inner_line = block_lines[i]
                    if close_re.match(inner_line):
                        i += 1
                        break
                    if indent and inner_line.startswith(indent):
                        inner_line = inner_line[len(indent) :]
                    code_lines.append(inner_line)
                    i += 1
                code = '\n'.join(code_lines).rstrip('\n')
                if code.strip():
                    out.append({'type': 'code', 'lang': lang, 'text': code})
                continue
            if _md_table_start(block_lines, i):
                header = [_md_inline(cell) for cell in _md_split_row(block_lines[i])]
                i += 2
                rows: list[list[str]] = []
                while i < len(block_lines):
                    row_line = block_lines[i]
                    if not row_line.strip() or '|' not in row_line:
                        break
                    cells = _md_split_row(row_line)
                    if not cells:
                        break
                    if len(cells) < len(header):
                        cells = cells + [''] * (len(header) - len(cells))
                    elif len(cells) > len(header):
                        cells = cells[: len(header)]
                    rows.append([_md_inline(cell, keep_breaks=True) for cell in cells])
                    i += 1
                if header or rows:
                    out.append({'type': 'table', 'header': header, 'rows': rows})
                continue
            if stripped.startswith('>'):
                quote_lines: list[str] = []
                while i < len(block_lines):
                    qline = block_lines[i]
                    if qline.lstrip().startswith('>'):
                        quote_lines.append(re.sub(r'^\s{0,3}>\s?', '', qline))
                        i += 1
                        continue
                    if not qline.strip():
                        # 引用中的空行：下一行仍以 > 开头则继续
                        j = i + 1
                        if j < len(block_lines) and block_lines[j].lstrip().startswith('>'):
                            quote_lines.append('')
                            i += 1
                            continue
                    break
                inner = parse_blocks(quote_lines)
                kind = 'note'
                alert = re.match(
                    r'^\s*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*(.*)$',
                    quote_lines[0] if quote_lines else '',
                    flags=re.I,
                )
                if alert:
                    label = alert.group(1).upper()
                    kind = 'warning' if label in ('WARNING', 'IMPORTANT', 'CAUTION') else 'note'
                    if label == 'TIP':
                        kind = 'tip'
                    if alert.group(2).strip():
                        quote_lines[0] = alert.group(2)
                    else:
                        quote_lines = quote_lines[1:]
                    inner = parse_blocks(quote_lines)
                parts: list[str] = []
                for b in inner:
                    if b['type'] in ('p', 'heading', 'note'):
                        parts.append(b.get('text', ''))
                    elif b['type'] == 'list':
                        parts.append('\n'.join(f'• {item}' for item in b.get('items', [])))
                    elif b['type'] == 'code':
                        parts.append(b.get('text', ''))
                note_text = '\n'.join(p for p in parts if p).strip()
                if note_text and not alert:
                    m_kind = re.match(r'^(Note|Tip|Warning|Important|Caution)\s*[:：]\s*', note_text, flags=re.I)
                    if m_kind:
                        word = m_kind.group(1).lower()
                        if word == 'tip':
                            kind = 'tip'
                        elif word in ('warning', 'important', 'caution'):
                            kind = 'warning'
                        else:
                            kind = 'note'
                        note_text = note_text[m_kind.end() :].strip()
                    elif note_text.lower().startswith('tip:'):
                        kind = 'tip'
                if note_text:
                    out.append({'type': 'note', 'kind': kind, 'text': note_text})
                continue
            m_list = _MD_LIST_RE.match(line)
            if m_list:
                base_indent = len(m_list.group(1).replace('\t', '    '))
                ordered = m_list.group(2)[0].isdigit()
                pending: list[str] = []
                while i < len(block_lines):
                    m_item = _MD_LIST_RE.match(block_lines[i])
                    if not m_item:
                        break
                    item_indent = len(m_item.group(1).replace('\t', '    '))
                    if item_indent != base_indent:
                        break
                    item_lines = [m_item.group(3)]
                    i += 1
                    # 收集该列表项的续行（缩进大于列表起始列）
                    while i < len(block_lines):
                        nxt = block_lines[i]
                        if not nxt.strip():
                            j = i
                            while j < len(block_lines) and not block_lines[j].strip():
                                j += 1
                            if j < len(block_lines):
                                next_line = block_lines[j]
                                next_indent = len(next_line) - len(next_line.lstrip(' '))
                                next_marker = _MD_LIST_RE.match(next_line)
                                if next_marker and len(next_marker.group(1).replace('\t', '    ')) == base_indent:
                                    break
                                if next_indent > base_indent:
                                    item_lines.append('')
                                    i += 1
                                    continue
                            break
                        nxt_indent = len(nxt) - len(nxt.lstrip(' '))
                        if nxt_indent <= base_indent:
                            break
                        item_lines.append(nxt)
                        i += 1
                    # 去掉列表项续行的公共缩进
                    continuation = [ln for ln in item_lines[1:] if ln.strip()]
                    if continuation:
                        min_indent = min(len(ln) - len(ln.lstrip(' ')) for ln in continuation)
                        if min_indent > 0:
                            item_lines = [item_lines[0]] + [
                                ln[min_indent:] if len(ln) >= min_indent else ln.lstrip()
                                for ln in item_lines[1:]
                            ]
                    item_blocks = parse_blocks(item_lines)
                    texts: list[str] = []
                    heavy: list[dict] = []
                    for b in item_blocks:
                        if b['type'] == 'p':
                            texts.append(b['text'])
                        else:
                            heavy.append(b)
                    text_part = ' '.join(t for t in texts if t).strip()
                    if text_part:
                        pending.append(text_part)
                    if heavy:
                        if pending:
                            out.append({'type': 'list', 'ordered': ordered, 'items': pending})
                            pending = []
                        out.extend(heavy)
                    # 列表项之间可能隔着空行，或直接就是同缩进的下一个列表项
                    j = i
                    while j < len(block_lines) and not block_lines[j].strip():
                        j += 1
                    if j < len(block_lines):
                        next_marker = _MD_LIST_RE.match(block_lines[j])
                        if next_marker and len(next_marker.group(1).replace('\t', '    ')) == base_indent:
                            i = j
                            continue
                    # 结束当前列表
                    break
                if pending:
                    out.append({'type': 'list', 'ordered': ordered, 'items': pending})
                continue
            # 普通段落：直到空行或下一个块开始
            para_lines = [stripped]
            i += 1
            while i < len(block_lines):
                nxt = block_lines[i]
                if not nxt.strip():
                    break
                if _md_starts_block(block_lines, i):
                    break
                para_lines.append(nxt.strip())
                i += 1
            para = _md_inline(' '.join(para_lines))
            if para:
                out.append({'type': 'p', 'text': para})
        return out

    return parse_blocks(lines)


def _vscode_parse_markdown_page(text: str, fallback_title: str) -> tuple[str, list[dict]]:
    text = _vscode_preprocess_markdown(text)
    lines = text.replace('\r\n', '\n').split('\n')
    title = fallback_title
    for idx, line in enumerate(lines):
        m = _MD_HEADING_RE.match(line)
        if m and len(m.group(1)) == 1:
            found = _md_inline(m.group(2))
            if found:
                title = found
            lines = lines[:idx] + lines[idx + 1 :]
            break
    blocks = _vscode_parse_markdown_blocks('\n'.join(lines))
    return title, blocks


def _vscode_html_text(el: Tag) -> str:
    """HTML 注释正文转纯文本：保留 <code> 内字面量，其余位置去掉 Markdown 链接外壳。"""
    chunks: list[str] = []
    code_values: list[str] = []

    def collect(node) -> None:
        if isinstance(node, NavigableString):
            chunks.append(str(node))
            return
        if not isinstance(node, Tag):
            return
        if node.name in ('script', 'style'):
            return
        if node.name == 'br':
            chunks.append('\n')
            return
        if node.name in ('code', 'kbd'):
            value = node.get_text('', strip=False).replace('\xa0', ' ')
            code_values.append(value)
            chunks.append(f'\x03{len(code_values) - 1}\x04')
            return
        for child in node.children:
            collect(child)

    collect(el)
    text = ''.join(chunks).replace('\xa0', ' ')
    # 注释正文里偶尔残留 Markdown 链接（如 [ChatCommand command](#ChatCommand command)）
    text = re.sub(r'\[([^\]\n]+)\]\((?:[^()\n]|\([^()\n]*\))*\)', r'\1', text)
    for index in range(len(code_values) - 1, -1, -1):
        text = text.replace(f'\x03{index}\x04', code_values[index])
    text = _clean(text)
    text = re.sub(r'\s+([,.;:!?])', r'\1', text)
    text = re.sub(r'([([])\s+', r'\1', text)
    return _clean(text)


def _vscode_pre_text(pre: Tag) -> str:
    line_spans = pre.select('span.line')
    if line_spans:
        code = '\n'.join(span.get_text('') for span in line_spans)
    else:
        code = pre.get_text('')
    return code.replace('\xa0', ' ').rstrip()


def _vscode_html_blocks(el: Tag) -> list[dict]:
    out: list[dict] = []

    def walk(node) -> None:
        if not isinstance(node, Tag):
            return
        name = node.name
        classes = set(node.get('class') or [])
        if name in ('script', 'style', 'button', 'svg', 'nav', 'footer', 'header', 'form'):
            return
        if 'feedback' in classes or 'signature' in classes or 'docs-markdown-actions' in classes:
            return
        if name in ('h1', 'h2', 'h3', 'h4', 'h5', 'h6'):
            lvl = min(6, max(2, int(name[1]) + 1))
            text = _vscode_html_text(node)
            if text:
                out.append({'type': 'heading', 'level': lvl, 'text': text})
            return
        if name == 'p':
            text = _vscode_html_text(node)
            if text:
                out.append({'type': 'p', 'text': text})
            return
        if name in ('ul', 'ol'):
            items: list[str] = []
            for li in node.find_all('li', recursive=False):
                text = _vscode_html_text(li)
                if text:
                    items.append(text)
            if items:
                out.append({'type': 'list', 'ordered': name == 'ol', 'items': items})
            return
        if name == 'pre':
            code = _vscode_pre_text(node)
            if code.strip():
                lang = _vscode_normalize_lang(node.get('data-lang') or '')
                if lang == 'text':
                    lang = _vscode_normalize_lang(
                        next((c for c in classes if c.startswith('language-')), '').replace('language-', '')
                    )
                out.append({'type': 'code', 'lang': lang, 'text': code})
            return
        if name == 'blockquote':
            text = _vscode_html_text(node)
            if text:
                out.append({'type': 'note', 'kind': 'note', 'text': text})
            return
        if name == 'table':
            rows: list[list[str]] = []
            header: list[str] = []
            for tr in node.find_all('tr'):
                ths = tr.find_all('th', recursive=False)
                tds = tr.find_all('td', recursive=False)
                if ths and not rows and not header:
                    header = [_vscode_html_text(th) for th in ths]
                elif tds:
                    rows.append([_vscode_html_text(td) for td in tds])
            if header or rows:
                out.append({'type': 'table', 'header': header, 'rows': rows})
            return
        if name == 'hr':
            return
        if name in ('div', 'section', 'article', 'main'):
            has_block = node.find(
                ['p', 'ul', 'ol', 'pre', 'table', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'div', 'blockquote']
            ) is not None
            if has_block:
                for child in node.children:
                    walk(child)
            else:
                text = _vscode_html_text(node)
                if text:
                    out.append({'type': 'p', 'text': text})
            return
        # 其他内联 / 未识别标签：若含块级子节点则下钻，否则按文本段落输出
        if node.find(['p', 'ul', 'ol', 'pre', 'table', 'div']) is not None:
            for child in node.children:
                walk(child)
        else:
            text = _vscode_html_text(node)
            if text:
                out.append({'type': 'p', 'text': text})

    walk(el)
    return out


def _vscode_signature_blocks(details: Tag) -> list[dict]:
    sig = details.find('div', class_='signature', recursive=False)
    if sig is None:
        sig = details.find('div', class_='signature')
    if sig is None:
        return []
    table = sig.find('table')
    if table is None:
        return []
    out: list[dict] = []
    section = ''
    params: list[str] = []
    returns: list[str] = []

    def flush_params() -> None:
        if params:
            out.append({'type': 'heading', 'level': 4, 'text': '参数'})
            out.append({'type': 'list', 'ordered': False, 'items': list(params)})
            params.clear()

    def flush_returns() -> None:
        if returns:
            out.append({'type': 'heading', 'level': 4, 'text': '返回值'})
            out.append({'type': 'list', 'ordered': False, 'items': list(returns)})
            returns.clear()

    for tr in table.find_all('tr'):
        ths = tr.find_all('th', recursive=False)
        tds = tr.find_all('td', recursive=False)
        if ths:
            section = _vscode_html_text(ths[0])
            continue
        if len(tds) < 2:
            continue
        left = _clean(tds[0].get_text('')).replace('\xa0', ' ')
        right = _vscode_html_text(tds[1])
        if section.lower().startswith('return'):
            flush_params()
            if left and right:
                returns.append(f'{left}：{right}')
            elif left or right:
                returns.append(left or right)
        else:
            flush_returns()
            if left and right:
                params.append(f'{left}：{right}')
            elif left or right:
                params.append(left or right)
    flush_params()
    flush_returns()
    return out


def _vscode_is_signature_p(node: Tag) -> bool:
    return node.name == 'p' and node.select_one('span.ts') is not None


def _vscode_member_info(sig_p: Tag) -> tuple[str, str]:
    sig_span = sig_p.select_one('span.ts')
    signature = _clean(sig_span.get_text('') if sig_span else sig_p.get_text('')) if sig_span else ''
    signature = signature.replace('\xa0', ' ').strip()
    anchor = sig_p.find('a', attrs={'name': True})
    ident = anchor.get('name') if anchor and anchor.get('name') else ''
    if ident:
        name = ident.split('.')[-1]
    else:
        m = re.match(r'^([A-Za-z_$][\w$]*)', signature)
        name = m.group(1) if m else signature[:32]
    return name, signature


def _vscode_member_blocks(children: list[Tag], class_title: str) -> list[dict]:
    out: list[dict] = []
    group: str | None = None
    j = 0
    while j < len(children):
        node = children[j]
        if not isinstance(node, Tag):
            j += 1
            continue
        if node.name == 'h4':
            group = _vscode_html_text(node)
            if group:
                out.append({'type': 'heading', 'level': 2, 'text': group})
            j += 1
            continue
        if _vscode_is_signature_p(node):
            entries: list[dict] = []
            member_ident = ''
            while j < len(children):
                cur = children[j]
                if not isinstance(cur, Tag) or not _vscode_is_signature_p(cur):
                    break
                anchor = cur.find('a', attrs={'name': True})
                ident = anchor.get('name') if anchor and anchor.get('name') else ''
                if entries and ident and member_ident and ident != member_ident:
                    break
                details = None
                if (
                    j + 1 < len(children)
                    and isinstance(children[j + 1], Tag)
                    and children[j + 1].name == 'div'
                    and 'details' in (children[j + 1].get('class') or [])
                ):
                    details = children[j + 1]
                member_name, signature = _vscode_member_info(cur)
                if not entries:
                    member_ident = ident
                entries.append(
                    {
                        'name': member_name,
                        'signature': signature,
                        'details': details,
                    }
                )
                j += 1
                if details is not None:
                    j += 1
            if not entries:
                continue
            name = entries[0]['name']
            skip_heading = group is None and name == class_title
            if not skip_heading:
                out.append({'type': 'heading', 'level': 3, 'text': name})
            for entry in entries:
                if entry['signature']:
                    out.append({'type': 'code', 'lang': 'typescript', 'text': entry['signature']})
                details = entry['details']
                if details is not None:
                    out.extend(_vscode_html_blocks(details))
                    out.extend(_vscode_signature_blocks(details))
            continue
        if node.name == 'div' and 'comment' in (node.get('class') or []):
            out.extend(_vscode_html_blocks(node))
            j += 1
            continue
        if node.name == 'pre':
            out.extend(_vscode_html_blocks(node))
            j += 1
            continue
        if node.name in ('p', 'ul', 'ol', 'blockquote', 'table'):
            out.extend(_vscode_html_blocks(node))
            j += 1
            continue
        j += 1
    return out


def _vscode_comment_text(el: Tag | None) -> str:
    if el is None:
        return ''
    first_p = el.find('p')
    if first_p is not None:
        text = _vscode_html_text(first_p)
        if text:
            return text
    return _vscode_html_text(el)


def _vscode_trim_desc(text: str, limit: int = 220) -> str:
    text = _clean(text)
    if len(text) <= limit:
        return text
    return text[: limit - 1].rstrip() + '…'


def _parse_vscode_api_html(html_text: str) -> dict[str, list[dict]]:
    """拆分单页 vscode-api 参考：总览 / 16 个命名空间 / 514 个类与接口 / API 模式。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.select_one('main.docs-main-content') or soup.body or soup
    kids = [child for child in main.children if isinstance(child, Tag)]
    h2_positions = [
        (idx, _vscode_html_text(child)) for idx, child in enumerate(kids) if child.name == 'h2'
    ]
    pattern_idx = next((idx for idx, text in h2_positions if text == 'API Patterns'), len(kids))
    ns_positions = [
        (idx, text)
        for idx, text in h2_positions
        if idx > 4 and text and text not in ('API namespaces and classes', 'API Patterns')
    ]
    overview_blocks: list[dict] = []
    for child in kids:
        if child.name == 'h1':
            continue
        if child.name == 'hr':
            continue
        if child.name == 'h2':
            text = _vscode_html_text(child)
            if text in ('API namespaces and classes',):
                overview_blocks.append({'type': 'heading', 'level': 2, 'text': text})
            elif text:
                break
            continue
        if child.name in ('p', 'pre') or child.name in ('ul', 'ol', 'div'):
            if child.name == 'div' and 'docs-markdown-actions' in (child.get('class') or []):
                continue
            overview_blocks.extend(_vscode_html_blocks(child))
        if len(overview_blocks) > 12:
            break
    overview_blocks = [
        b
        for b in overview_blocks
        if not (b['type'] == 'p' and not b.get('text', '').strip())
    ]

    namespaces: list[dict] = []
    for ns_i, (start, ns_title) in enumerate(ns_positions):
        next_h2 = ns_positions[ns_i + 1][0] if ns_i + 1 < len(ns_positions) else pattern_idx
        end = next_h2
        for idx in range(start + 1, next_h2):
            if kids[idx].name == 'h3':
                end = idx
                break
        page_slug = 'vscode-api-' + re.sub(r'[^a-z0-9]+', '-', ns_title.lower()).strip('-')
        children = kids[start + 1 : end]
        first_comment = next(
            (c for c in children if c.name == 'div' and 'comment' in (c.get('class') or [])), None
        )
        description = _vscode_trim_desc(_vscode_comment_text(first_comment) or f'{ns_title} 命名空间。')
        blocks = _vscode_member_blocks(children, ns_title)
        namespaces.append(
            {
                'slug': page_slug,
                'title': ns_title,
                'url': f'{VSCODE_API_PAGE_URL}#{ns_title}',
                'description': description,
                'blocks': blocks,
            }
        )

    class_start = None
    if ns_positions:
        for idx in range(ns_positions[-1][0] + 1, pattern_idx):
            if kids[idx].name == 'h3':
                class_start = idx
                break
    if class_start is None:
        class_start = pattern_idx
    class_positions = [
        (idx, kids[idx])
        for idx in range(class_start, pattern_idx)
        if kids[idx].name == 'h3'
    ]
    classes: list[dict] = []
    used_slugs: set[str] = set()
    for pos_i, (start, h3) in enumerate(class_positions):
        end = class_positions[pos_i + 1][0] if pos_i + 1 < len(class_positions) else pattern_idx
        raw_title = _clean(h3.get_text('')) or _vscode_html_text(h3)
        title = raw_title
        base_slug = re.sub(r'[^a-z0-9]+', '-', re.sub(r'<.*?>', '', title).lower()).strip('-') or 'class'
        slug = 'vscode-api-' + base_slug
        suffix = 2
        while slug in used_slugs:
            slug = f'vscode-api-{base_slug}-{suffix}'
            suffix += 1
        used_slugs.add(slug)
        children = kids[start + 1 : end]
        first_comment = next(
            (c for c in children if c.name == 'div' and 'comment' in (c.get('class') or [])), None
        )
        description = (
            _vscode_trim_desc(_vscode_comment_text(first_comment))
            if first_comment is not None
            else f'VS Code API {title} 参考。'
        )
        anchor_id = h3.get('id') or title
        blocks = _vscode_member_blocks(children, title)
        classes.append(
            {
                'slug': slug,
                'title': title,
                'url': f'{VSCODE_API_PAGE_URL}#{anchor_id}',
                'description': description,
                'blocks': blocks,
            }
        )

    patterns: list[dict] = []
    pattern_h3 = [
        (idx, kids[idx]) for idx in range(pattern_idx + 1, len(kids)) if kids[idx].name == 'h3'
    ]
    for pos_i, (start, h3) in enumerate(pattern_h3):
        end = pattern_h3[pos_i + 1][0] if pos_i + 1 < len(pattern_h3) else len(kids)
        title = _vscode_html_text(h3)
        if not title:
            continue
        slug = 'vscode-api-pattern-' + re.sub(r'[^a-z0-9]+', '-', title.lower()).strip('-')
        blocks: list[dict] = []
        for node in kids[start + 1 : end]:
            if not isinstance(node, Tag):
                continue
            if node.name == 'div' and ('feedback' in (node.get('class') or [])):
                continue
            if node.name == 'p':
                # 跳过返回顶部的反馈组件文本
                text = _vscode_html_text(node)
                if text:
                    blocks.append({'type': 'p', 'text': text})
            elif node.name in ('pre', 'ul', 'ol', 'blockquote', 'table'):
                blocks.extend(_vscode_html_blocks(node))
            elif node.name in ('h4', 'h5'):
                text = _vscode_html_text(node)
                if text:
                    blocks.append({'type': 'heading', 'level': 4, 'text': text})
        first_p = next((b['text'] for b in blocks if b['type'] == 'p'), '')
        patterns.append(
            {
                'slug': slug,
                'title': title,
                'url': VSCODE_API_PAGE_URL,
                'description': _vscode_trim_desc(first_p or f'VS Code API {title} 模式。'),
                'blocks': blocks,
            }
        )
    return {
        'overview': [
            {
                'slug': 'vscode-api',
                'title': 'VS Code API',
                'url': VSCODE_API_PAGE_URL,
                'description': '',
                'blocks': overview_blocks,
            }
        ],
        'namespaces': namespaces,
        'classes': classes,
        'patterns': patterns,
    }


def load_vscodedocs_books(refresh: bool) -> list[dict]:
    """加载 VS Code Extension API 文档：Markdown 指南 + 拆分的 API 参考页。"""
    index_text = _vscode_fetch(VSCODE_INDEX_URL, VSCODE_CACHE / 'llms.txt', refresh, min_bytes=1000)
    index_sections = _vscode_parse_index(index_text)

    regular_jobs: dict[str, tuple[str, Path, str]] = {}
    for section_title, entries in index_sections:
        for entry in entries:
            if entry['url'].rstrip('/').endswith('/api/references/vscode-api.md') or entry['url'].rstrip('/').endswith('/api/references/vscode-api'):
                continue
            parsed = urlparse(entry['url'])
            path = parsed.path.strip('/')
            if path.startswith('api/') and path.endswith('.md'):
                cache_name = path.replace('/', '__')
                display_url = f"{VSCODE_BASE}/{path[:-3]}"
            elif path.endswith('.md'):
                cache_name = path.replace('/', '__')
                display_url = f"{VSCODE_BASE}/{path[:-3]}"
            else:
                cache_name = path.replace('/', '__') + '.md'
                display_url = f"{VSCODE_BASE}/{path}"
            regular_jobs[entry['url']] = (display_url, VSCODE_PAGES / cache_name, entry['title'])

    page_texts: dict[str, str] = {}
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {
            pool.submit(_vscode_fetch, url, cache, refresh, 200): url
            for url, (_display, cache, _title) in regular_jobs.items()
        }
        for future in as_completed(futures):
            url = futures[future]
            try:
                page_texts[url] = future.result()
            except Exception as exc:
                print(f'  ! VS Code 页面抓取失败 {url}: {exc}', file=sys.stderr)

    api_html = _vscode_fetch(
        VSCODE_API_HTML_URL,
        VSCODE_CACHE / 'vscode-api.html',
        refresh,
        min_bytes=10000,
    )
    api_pages = _parse_vscode_api_html(api_html)
    overview = api_pages['overview'][0]
    # 总览页描述取自 llms.txt 中 vscode-api 条目的说明
    for _section, entries in index_sections:
        for entry in entries:
            if '/references/vscode-api' in entry['url']:
                overview['description'] = _vscode_trim_desc(entry['description']) or 'VS Code Extension API 参考。'
                break
        if overview['description']:
            break
    if not overview['description']:
        overview['description'] = 'VS Code Extension API 参考：命名空间、类与模式。'

    sections_out: list[tuple[str, list[dict]]] = []
    for section_title, entries in index_sections:
        pages_out: list[dict] = []
        for entry in entries:
            url = entry['url']
            if '/references/vscode-api' in url:
                pages_out.append(overview)
                continue
            raw = page_texts.get(url)
            if raw is None:
                continue
            title, blocks = _vscode_parse_markdown_page(raw, entry['title'])
            description = entry['description']
            if not description:
                first_p = next((b['text'] for b in blocks if b['type'] == 'p'), '')
                description = _vscode_trim_desc(first_p)
            display_url = regular_jobs[url][0]
            slug_base = urlparse(display_url).path.strip('/').replace('/', '-').replace('.html', '')
            slug = re.sub(r'[^a-zA-Z0-9]+', '-', slug_base).strip('-').lower() or 'page'
            pages_out.append(
                {
                    'slug': slug,
                    'title': title,
                    'url': display_url,
                    'description': description,
                    'blocks': blocks,
                }
            )
        if pages_out:
            sections_out.append((section_title, pages_out))

    sections_out.append(('API 命名空间', api_pages['namespaces']))
    sections_out.append(('API 类与接口', api_pages['classes']))
    sections_out.append(('API 模式', api_pages['patterns']))

    all_pages = sum(len(pages) for _title, pages in sections_out)
    print(
        f'  VS Code Extensions: {len(sections_out)} 个分区 · {all_pages} 篇'
        f'（API 命名空间 {len(api_pages["namespaces"])} · 类 {len(api_pages["classes"])}'
        f' · 模式 {len(api_pages["patterns"])}）'
    )
    return [
        {
            'slug': VSCODE_BOOK['slug'],
            'name': VSCODE_BOOK['name'],
            'home': VSCODE_BOOK['home'],
            'style': 'vscodedocs',
            'sections': sections_out,
        }
    ]



# ---------------------------------------------------------------------------
# eBPF Docs（https://docs.ebpf.io/，MkDocs Material 文档站）
# ---------------------------------------------------------------------------

EBPF_CACHE = ROOT / 'tool' / '.cache' / 'ebpfdocs'
EBPF_PAGES = EBPF_CACHE / 'pages'
EBPF_HOME = 'https://docs.ebpf.io/'
EBPF_BOOK = {'slug': 'ebpf', 'name': 'eBPF'}

# 官方导航里的二级 / 顶级目录 -> 应用内的分区标题（按这里给出的顺序展示）。
# 页面按 nav 的链接最长前缀归入对应分区，保持官方导航顺序。
EBPF_SECTIONS = [
    ('Linux 参考 · 核心概念', 'linux/concepts/'),
    ('Linux 参考 · 程序类型', 'linux/program-type/'),
    ('Linux 参考 · 映射类型', 'linux/map-type/'),
    ('Linux 参考 · 辅助函数', 'linux/helper-function/'),
    ('Linux 参考 · 系统调用命令', 'linux/syscall/'),
    ('Linux 参考 · KFuncs', 'linux/kfuncs/'),
    ('Linux 参考 · 时间线', 'linux/timeline/'),
    ('eBPF 库 · Libbpf（用户态）', 'ebpf-library/libbpf/userspace/'),
    ('eBPF 库 · Libbpf（eBPF 侧）', 'ebpf-library/libbpf/ebpf/'),
    ('eBPF 库 · Libbpf 概念', 'ebpf-library/libbpf/concepts/'),
    ('eBPF 库 · Libxdp', 'ebpf-library/libxdp/'),
    ('eBPF 库 · SCX', 'ebpf-library/scx/'),
    ('核心概念', 'concepts/'),
    ('Meta 文档', 'meta/'),
    ('常见问题', 'faq/'),
]

_EBPF_SKIP_TAGS = {
    'script', 'style', 'noscript', 'iframe', 'svg', 'button', 'form', 'input',
    'img', 'source', 'picture', 'video', 'audio', 'canvas', 'hr', 'label',
    'summary', 'li', 'thead', 'tbody', 'tr', 'td', 'th',
}

_EBPF_SKIP_CLASSES = {
    'md-content__button', 'md-clipboard', 'headerlink', 'footnote-backref',
    'md-source-file', 'tabbed-labels', 'admonition-title',
}

_EBPF_ADMONITION_KINDS = {
    'note': 'note', 'info': 'note', 'abstract': 'note', 'summary': 'note',
    'tldr': 'note', 'question': 'note', 'faq': 'note', 'help': 'note',
    'example': 'note', 'quote': 'note', 'cite': 'note',
    'tip': 'tip', 'hint': 'tip', 'important': 'tip', 'success': 'tip',
    'check': 'tip', 'done': 'tip',
    'warning': 'warning', 'caution': 'warning', 'attention': 'warning',
    'failure': 'warning', 'fail': 'warning', 'missing': 'warning',
    'danger': 'warning', 'error': 'warning', 'bug': 'warning',
}

_EBPF_SHELL_WORDS = {
    'apt', 'apt-get', 'awk', 'bpftool', 'bpftrace', 'cat', 'cd', 'chmod',
    'chown', 'clang', 'cmake', 'cp', 'curl', 'dd', 'dnf', 'dwarves', 'echo',
    'export', 'g++', 'gcc', 'git', 'grep', 'head', 'insmod', 'ip', 'journalctl',
    'less', 'llvm-objcopy', 'llvm-objdump', 'llvm-readelf', 'llvm-strip', 'ln',
    'ls', 'make', 'mkdir', 'modprobe', 'mount', 'mv', 'nm', 'objdump', 'pahole',
    'perf', 'pkg-config', 'python', 'python3', 'readelf', 'rm', 'rmmod', 'sed',
    'strace', 'sudo', 'sysctl', 'systemctl', 'tail', 'tar', 'tc', 'trace-cmd',
    'umount', 'unshare', 'wget', 'yum',
}


def _ebpf_cache_name(path: str) -> str:
    """按路径生成缓存文件名（附短哈希，避开大小写不敏感文件系统的同名冲突）。"""
    digest = hashlib.md5(path.encode('utf-8')).hexdigest()[:8]
    stem = path.replace('/', '__')
    return f'{stem}-{digest}.html'


def _ebpf_fetch(
    url: str, cache: Path, refresh: bool, min_bytes: int = 200
) -> str:
    """抓取 eBPF 文档页，缓存只保留正文 article 与 meta 信息，去掉庞大导航。"""
    if cache.exists() and not refresh:
        cached = cache.read_text(encoding='utf-8')
        if len(cached.encode('utf-8')) >= min_bytes:
            return cached
    last: Exception | None = None
    for attempt in range(1, 5):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=45)
            resp.raise_for_status()
            resp.encoding = 'utf-8'
            soup = BeautifulSoup(resp.text, 'html.parser')
            article = soup.select_one('article.md-content__inner') or soup.select_one(
                'article'
            )
            if article is None:
                raise ValueError('未找到正文 article')
            desc_meta = soup.find('meta', attrs={'name': 'description'})
            desc = str(desc_meta.get('content') or '') if desc_meta else ''
            payload = (
                '<!doctype html><html><head><meta charset="utf-8">'
                f'<meta name="description" content="{html.escape(desc, quote=True)}">'
                '</head><body>'
                f'{article}</body></html>'
            )
            if len(payload.encode('utf-8')) < min_bytes:
                raise ValueError(f'正文过短 ({len(payload)} 字节)')
            cache.parent.mkdir(parents=True, exist_ok=True)
            cache.write_text(payload, encoding='utf-8')
            return payload
        except Exception as exc:  # noqa: BLE001 - 失败重试后跳过 / 报错
            last = exc
            time.sleep(1.5 * attempt)
    raise RuntimeError(f'抓取失败 {url}: {last}')


def _ebpf_label(el: Tag) -> str:
    span = el.find('span', class_='md-ellipsis')
    return _clean((span or el).get_text(' ', strip=True))


def _ebpf_nav_node(li: Tag) -> dict | None:
    link = li.find('a', recursive=False)
    if link is None:
        container = li.find('div', class_='md-nav__container', recursive=False)
        if container is not None:
            link = container.find('a', recursive=False)
    href = str(link.get('href') or '') if link is not None else ''
    label = _ebpf_label(link) if link is not None else ''
    children: list[dict] = []
    subnav = li.find('nav', recursive=False)
    if subnav is not None:
        subul = subnav.find('ul', recursive=False)
        if subul is not None:
            for child in subul.find_all('li', recursive=False):
                node = _ebpf_nav_node(child)
                if node is not None:
                    children.append(node)
    if not label and not href and not children:
        return None
    return {'label': label, 'href': href, 'children': children}


def _ebpf_collect_leaves(nodes: list[dict], out: list[tuple[str, str, str]]) -> None:
    for node in nodes:
        if node['children']:
            _ebpf_collect_leaves(node['children'], out)
            continue
        href = str(node['href'] or '').strip()
        if not href or href.startswith(('#', 'mailto:', 'javascript:')):
            continue
        url = urljoin(EBPF_HOME, href)
        parsed = urlparse(url)
        if parsed.netloc != 'docs.ebpf.io':
            continue
        path = parsed.path.strip('/')
        if not path or not node['label']:
            continue
        out.append((path, str(node['label']), url))


def _ebpf_section_title(path: str) -> str | None:
    best: tuple[int, str] | None = None
    for title, prefix in EBPF_SECTIONS:
        p = prefix.rstrip('/')
        if path == p or path.startswith(prefix):
            if best is None or len(prefix) > best[0]:
                best = (len(prefix), title)
    return best[1] if best is not None else None


def _ebpf_code_lang(pre: Tag, code: str) -> str:
    for node in [pre, *pre.find_all('code', limit=1)]:
        for cls in node.get('class') or []:
            m = re.match(r'(?:language|lang)-([A-Za-z0-9+#]+)', str(cls))
            if m:
                lang = m.group(1).lower()
                return {'shell': 'bash', 'sh': 'bash'}.get(lang, lang)
    first = next((ln.strip() for ln in code.splitlines() if ln.strip()), '')
    if not first:
        return 'c'
    if first.startswith('#!/'):
        return 'bash' if 'sh' in first else 'c'
    probe = first[2:].strip() if first.startswith(('$ ', '# ')) else first
    head = re.split(r'\s+', probe, maxsplit=1)[0] if probe else ''
    if head in _EBPF_SHELL_WORDS:
        return 'bash'
    if first.startswith('$ '):
        return 'bash'
    return 'c'


def _ebpf_code_block(pre: Tag) -> dict | None:
    code = _code_text(pre)
    if not code.strip():
        return None
    return {'type': 'code', 'lang': _ebpf_code_lang(pre, code), 'text': code}


def _ebpf_table_block(el: Tag) -> dict | None:
    rows: list[list[str]] = []
    header = False
    for tr in el.find_all('tr'):
        cells = tr.find_all(['th', 'td'], recursive=False)
        if not cells:
            continue
        if not rows and all(c.name == 'th' for c in cells):
            header = True
        row = [_clean(c.get_text(' ', strip=True)) for c in cells]
        if any(row):
            rows.append(row)
    if not rows:
        return None
    return {'type': 'table', 'header': header, 'rows': rows}


def _ebpf_li_text(li: Tag) -> str:
    parts: list[str] = []
    for child in li.children:
        if isinstance(child, NavigableString):
            parts.append(str(child))
        elif isinstance(child, Tag) and child.name not in {'ul', 'ol'}:
            chunk = child.get_text('', strip=False)
            if child.name in {'p', 'div'}:
                parts.append(f' {chunk} ')
            else:
                parts.append(chunk)
    return _clean(''.join(parts))


def _ebpf_list_blocks(el: Tag, out: list[dict]) -> None:
    items: list[str] = []
    nested: list[Tag] = []
    for li in el.find_all('li', recursive=False):
        text = _ebpf_li_text(li)
        if text:
            items.append(text)
        nested.extend(li.find_all(['ul', 'ol'], recursive=False))
    if items:
        out.append({'type': 'list', 'ordered': el.name == 'ol', 'items': items})
    for sub in nested:
        _ebpf_list_blocks(sub, out)


def _ebpf_dl_blocks(el: Tag, out: list[dict]) -> None:
    items: list[str] = []
    for dt in el.find_all('dt', recursive=False):
        dd = dt.find_next_sibling('dd')
        name = _clean(dt.get_text('', strip=True))
        desc = _clean(dd.get_text('', strip=True)) if dd is not None else ''
        if name and desc:
            items.append(f'{name}：{desc}')
        elif name or desc:
            items.append(name or desc)
    if items:
        out.append({'type': 'list', 'items': items})


def _ebpf_admonition(el: Tag, classes: set[str], out: list[dict]) -> None:
    title_el = el.find('p', class_='admonition-title') or el.find(
        'summary', class_='admonition-title'
    )
    title = _clean(title_el.get_text('')) if title_el is not None else ''
    kind = 'note'
    for cls in classes:
        if cls in _EBPF_ADMONITION_KINDS:
            kind = _EBPF_ADMONITION_KINDS[cls]
            break
    has_complex = any(el.find(tag) is not None for tag in ('pre', 'table'))
    paragraphs: list[str] = []
    extras: list[str] = []
    for child in el.children:
        if child is title_el or not isinstance(child, Tag):
            continue
        if child.name == 'p':
            text = _clean(child.get_text(''))
            if text:
                paragraphs.append(text)
        elif child.name in {'ul', 'ol'}:
            items = [_ebpf_li_text(li) for li in child.find_all('li', recursive=False)]
            items = [x for x in items if x]
            if items:
                extras.append('\n'.join(f'• {x}' for x in items))
        elif child.name not in {'pre', 'table'}:
            text = _clean(child.get_text(' '))
            if text:
                extras.append(text)
    parts = [x for x in [title, *paragraphs, *extras] if x]
    if parts:
        out.append({'type': 'note', 'kind': kind, 'text': '\n'.join(parts)})
    if not has_complex:
        return
    # 含代码 / 表格的提示：正文细节单独按块输出，避免被压成纯文本。
    for child in el.children:
        if child is title_el or not isinstance(child, Tag):
            continue
        if child.name == 'pre' or child.name == 'table':
            _ebpf_walk(child, out)
        elif child.name not in {'p', 'ul', 'ol'} and child.find(['pre', 'table']) is not None:
            _ebpf_walk(child, out)


def _ebpf_walk(el: Tag | NavigableString, out: list[dict]) -> None:
    if isinstance(el, NavigableString) or not isinstance(el, Tag):
        return
    if el.name in _EBPF_SKIP_TAGS:
        return
    classes = {str(c) for c in (el.get('class') or [])}
    if classes & _EBPF_SKIP_CLASSES:
        if el.name != 'p' or 'admonition-title' not in classes:
            return
    if el.name == 'h1':
        return
    if el.name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'heading', 'level': int(el.name[1]), 'text': text})
        return
    if el.name == 'p':
        # 纯 Pygments 行内代码段落（函数签名 / 结构体定义）按代码块输出。
        meaningful = [
            c
            for c in el.children
            if not (isinstance(c, NavigableString) and not str(c).strip())
        ]
        if (
            len(meaningful) == 1
            and isinstance(meaningful[0], Tag)
            and meaningful[0].name == 'code'
            and 'highlight' in (meaningful[0].get('class') or [])
        ):
            code = _code_text(meaningful[0])
            if code.strip():
                out.append({
                    'type': 'code',
                    'lang': _ebpf_code_lang(meaningful[0], code),
                    'text': code,
                })
                return
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'p', 'text': text})
        return
    if el.name == 'pre':
        block = _ebpf_code_block(el)
        if block is not None:
            out.append(block)
        return
    if el.name == 'table':
        block = _ebpf_table_block(el)
        if block is not None:
            out.append(block)
        return
    if el.name in {'ul', 'ol'}:
        _ebpf_list_blocks(el, out)
        return
    if el.name == 'dl':
        _ebpf_dl_blocks(el, out)
        return
    if el.name == 'blockquote':
        parts = [_clean(p.get_text('')) for p in el.find_all('p')]
        if not parts:
            parts = [_clean(el.get_text(' '))]
        text = '\n'.join(x for x in parts if x)
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    if el.name == 'details':
        summary = el.find('summary', recursive=False)
        title = _clean(summary.get_text('')) if summary is not None else ''
        if title:
            out.append({'type': 'heading', 'level': 4, 'text': title})
        for child in el.children:
            if child is summary:
                continue
            _ebpf_walk(child, out)
        return
    if 'tabbed-set' in classes:
        labels_wrap = el.find('div', class_='tabbed-labels')
        labels = (
            [_clean(x.get_text('')) for x in labels_wrap.find_all('label', recursive=False)]
            if labels_wrap is not None
            else []
        )
        content_wrap = el.find('div', class_='tabbed-content')
        tab_blocks = (
            content_wrap.find_all('div', class_='tabbed-block', recursive=False)
            if content_wrap is not None
            else []
        )
        if tab_blocks:
            for i, tab in enumerate(tab_blocks):
                label = labels[i] if i < len(labels) else ''
                if label:
                    out.append({'type': 'heading', 'level': 4, 'text': label})
                for child in tab.children:
                    _ebpf_walk(child, out)
        else:
            for child in el.children:
                if isinstance(child, Tag) and child.name not in {'div'}:
                    _ebpf_walk(child, out)
        return
    if 'admonition' in classes:
        _ebpf_admonition(el, classes, out)
        return
    if 'footnote' in classes:
        _ebpf_list_blocks(el.find('ol') or el, out)
        return
    before = len(out)
    for child in el.children:
        _ebpf_walk(child, out)
    if len(out) == before:
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'p', 'text': text})


def parse_ebpfdocs_page(
    html_text: str, fallback_title: str
) -> tuple[str, str, list[dict]]:
    soup = BeautifulSoup(html_text, 'html.parser')
    article = soup.select_one('article.md-content__inner') or soup.select_one('article')
    if article is None:
        return fallback_title, '', []
    for node in article.select(
        '.footnote-backref, .headerlink, .md-content__button, .md-clipboard, '
        'script, style'
    ):
        node.decompose()
    desc_meta = soup.find('meta', attrs={'name': 'description'})
    description = _clean(str(desc_meta.get('content') or '')) if desc_meta else ''
    blocks: list[dict] = []
    for child in article.children:
        _ebpf_walk(child, blocks)
    cleaned: list[dict] = []
    for block in blocks:
        if cleaned and block == cleaned[-1]:
            continue
        cleaned.append(block)
    blocks = cleaned
    if len(description) > 280:
        description = description[:277].rstrip() + '...'
    if not description:
        for block in blocks:
            if block.get('type') == 'p' and str(block.get('text', '')).strip():
                description = str(block['text'])[:200]
                break
    return fallback_title, description, blocks


def load_ebpfdocs_books(refresh: bool) -> list[dict]:
    """抓取 eBPF 官方文档（docs.ebpf.io），按官方导航组织为单部手册。"""
    print(f'读取 {EBPF_BOOK["name"]} 首页 {EBPF_HOME}')
    home_html = fetch(EBPF_HOME, EBPF_CACHE / 'home.html', refresh, min_bytes=10000)
    soup = BeautifulSoup(home_html, 'html.parser')
    nav = soup.select_one('nav.md-nav--primary')
    if nav is None:
        raise SystemExit('eBPF 文档首页没有 nav.md-nav--primary，站点结构可能变了')
    top = nav.find('ul', recursive=False)
    nodes: list[dict] = []
    if top is not None:
        for li in top.find_all('li', recursive=False):
            node = _ebpf_nav_node(li)
            if node is not None:
                nodes.append(node)
    leaves: list[tuple[str, str, str]] = []
    _ebpf_collect_leaves(nodes, leaves)

    buckets: dict[str, list[dict]] = {title: [] for title, _ in EBPF_SECTIONS}
    seen_paths: set[str] = set()
    seen_slugs: set[str] = set()
    for path, label, url in leaves:
        if path in seen_paths:
            continue
        section = _ebpf_section_title(path)
        if section is None:
            continue
        seen_paths.add(path)
        slug = re.sub(r'[^a-z0-9]+', '-', path.lower()).strip('-') or 'page'
        base_slug = slug
        suffix = 2
        while slug in seen_slugs:
            slug = f'{base_slug}-{suffix}'
            suffix += 1
        seen_slugs.add(slug)
        buckets[section].append({
            'path': path,
            'slug': slug,
            'title': label,
            'url': url,
            'cache': EBPF_PAGES / _ebpf_cache_name(path),
        })

    jobs = [
        page
        for title, _prefix in EBPF_SECTIONS
        for page in buckets[title]
    ]
    total = len(jobs)
    print(f'  {EBPF_BOOK["name"]}: {total} 篇文档')
    results: dict[str, str] = {}
    done = 0
    failed = 0
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {
            pool.submit(_ebpf_fetch, page['url'], page['cache'], refresh, 200): page['path']
            for page in jobs
        }
        for future in as_completed(futures):
            path = futures[future]
            try:
                results[path] = future.result()
            except Exception as exc:  # noqa: BLE001 - 单页失败不阻断整库构建
                failed += 1
                print(f'  ! eBPF 页面抓取失败 {path}: {exc}', file=sys.stderr)
            done += 1
            if done % 100 == 0 or done == total:
                print(f'  抓取进度 {done}/{total}')

    pages_by_section: dict[str, list[dict]] = {title: [] for title, _ in EBPF_SECTIONS}
    for title, _prefix in EBPF_SECTIONS:
        for page in buckets[title]:
            raw = results.get(page['path'])
            if raw is None:
                continue
            rich_title, description, blocks = parse_ebpfdocs_page(raw, page['title'])
            if not blocks:
                print(f'  ! {EBPF_BOOK["slug"]}/{page["path"]} 没有解析到正文', file=sys.stderr)
            pages_by_section[title].append({
                'slug': page['slug'],
                'title': rich_title or page['title'],
                'url': page['url'],
                'description': description,
                'blocks': blocks,
            })

    sections_out: list[tuple[str, list[dict]]] = []
    for title, _prefix in EBPF_SECTIONS:
        if pages_by_section[title]:
            sections_out.append((title, pages_by_section[title]))
    pages_count = sum(len(pages) for _title, pages in sections_out)
    print(
        f'  {EBPF_BOOK["name"]}: {len(sections_out)} 个分区 · {pages_count} 篇'
        + (f' · 失败 {failed} 篇' if failed else '')
    )
    return [
        {
            'slug': EBPF_BOOK['slug'],
            'name': EBPF_BOOK['name'],
            'home': EBPF_HOME,
            'style': 'ebpfdocs',
            'sections': sections_out,
        }
    ]



# ---------------------------------------------------------------------------
# Just 官方手册（https://just.systems/man/en/，mdBook 静态站）
# ---------------------------------------------------------------------------

JUST_CACHE = ROOT / 'tool' / '.cache' / 'justdocs'
JUST_PAGES = JUST_CACHE / 'pages'
JUST_HOME = 'https://just.systems/man/en/'
JUST_BOOK = {'slug': 'just', 'name': 'Just'}

_JUST_SKIP_TAGS = {
    'script', 'style', 'noscript', 'iframe', 'svg', 'button', 'form', 'input',
    'img', 'source', 'picture', 'video', 'audio', 'canvas', 'hr', 'label',
    'summary', 'nav', 'footer',
}


def _just_js_unescape(text: str) -> str:
    """还原 mdBook toc.js 里单引号 JS 字符串的转义。"""
    out: list[str] = []
    i = 0
    while i < len(text):
        ch = text[i]
        if ch != '\\' or i + 1 >= len(text):
            out.append(ch)
            i += 1
            continue
        nxt = text[i + 1]
        if nxt in "'\"\\/":
            out.append(nxt)
            i += 2
        elif nxt == 'n':
            out.append('\n')
            i += 2
        elif nxt == 'r':
            out.append('\r')
            i += 2
        elif nxt == 't':
            out.append('\t')
            i += 2
        elif nxt in 'ux' and i + 2 < len(text):
            size = 4 if nxt == 'u' else 2
            digits = text[i + 2 : i + 2 + size]
            if len(digits) == size and all(c in '0123456789abcdefABCDEF' for c in digits):
                out.append(chr(int(digits, 16)))
                i += 2 + size
            else:
                out.append(nxt)
                i += 2
        else:
            out.append(nxt)
            i += 2
    return ''.join(out)


def _parse_just_toc(toc_js: str) -> list[tuple[str, str, str]]:
    """解析 toc.js 的 sidebar HTML：返回 [(href, 编号, 标题)]。"""
    match = re.search(r"this\.innerHTML\s*=\s*'(.*?)';", toc_js, re.S)
    if not match:
        raise SystemExit('Just 手册 toc.js 里没有找到侧栏 HTML')
    toc_html = _just_js_unescape(match.group(1))
    soup = BeautifulSoup(toc_html, 'html.parser')
    entries: list[tuple[str, str, str]] = []
    for li in soup.select('li.chapter-item'):
        wrapper = li.find('span', class_='chapter-link-wrapper')
        link = li.find('a', recursive=False)
        if link is None and wrapper is not None:
            link = wrapper.find('a')
        if link is None:
            continue
        href = str(link.get('href') or '').strip()
        number_el = link.find('strong')
        number = _clean(number_el.get_text('')) if number_el is not None else ''
        if number_el is not None:
            number_el.extract()
        title = _clean(link.get_text(''))
        if href and title:
            entries.append((href, number, title))
    return entries


def _just_cache_name(href: str) -> str:
    return href.replace('/', '__')


def _just_code_lang(pre: Tag) -> str:
    for node in [pre, *pre.find_all('code', limit=1)]:
        for cls in node.get('class') or []:
            m = re.match(r'(?:language|lang)-([A-Za-z0-9+#.-]+)', str(cls))
            if m:
                lang = m.group(1).lower()
                return {'shell': 'bash', 'sh': 'bash'}.get(lang, lang)
    return ''


def _just_code_block(pre: Tag) -> dict | None:
    code = _code_text(pre)
    if not code.strip():
        return None
    return {'type': 'code', 'lang': _just_code_lang(pre), 'text': code}


def _just_walk(el: Tag | NavigableString, out: list[dict]) -> None:
    if isinstance(el, NavigableString) or not isinstance(el, Tag):
        return
    if el.name in _JUST_SKIP_TAGS:
        return
    if el.name in {'h1', 'h2', 'h3', 'h4', 'h5', 'h6'}:
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'heading', 'level': int(el.name[1]), 'text': text})
        return
    if el.name == 'p':
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'p', 'text': text})
        return
    if el.name == 'pre':
        block = _just_code_block(el)
        if block is not None:
            out.append(block)
        return
    if el.name == 'table':
        block = _ebpf_table_block(el)
        if block is not None:
            out.append(block)
        return
    if el.name in {'ul', 'ol'}:
        _ebpf_list_blocks(el, out)
        return
    if el.name == 'dl':
        _ebpf_dl_blocks(el, out)
        return
    if el.name == 'blockquote':
        parts = [_clean(p.get_text('')) for p in el.find_all('p')]
        if not parts:
            parts = [_clean(el.get_text(' '))]
        text = '\n'.join(x for x in parts if x)
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    if el.name == 'details':
        summary = el.find('summary', recursive=False)
        title = _clean(summary.get_text('')) if summary is not None else ''
        if title:
            out.append({'type': 'heading', 'level': 4, 'text': title})
        for child in el.children:
            if child is summary:
                continue
            _just_walk(child, out)
        return
    if el.name in {'div', 'section', 'article', 'main', 'body', 'span', 'figure'}:
        for child in el.children:
            _just_walk(child, out)


def parse_justdocs_page(
    html_text: str, fallback_title: str
) -> tuple[str, str, list[dict]]:
    soup = BeautifulSoup(html_text, 'html.parser')
    main = soup.select_one('main')
    if main is None:
        return fallback_title, '', []
    blocks: list[dict] = []
    for child in main.children:
        _just_walk(child, blocks)
    cleaned: list[dict] = []
    for block in blocks:
        if cleaned and block == cleaned[-1]:
            continue
        cleaned.append(block)
    if cleaned and cleaned[0].get('type') == 'heading':
        first = _clean(str(cleaned[0].get('text', '')))
        if int(cleaned[0].get('level', 0)) == 1 or first.casefold() == _clean(fallback_title).casefold():
            cleaned.pop(0)
    meta = soup.find('meta', attrs={'name': 'description'})
    description = _clean(str(meta.get('content') or '')) if meta is not None else ''
    if not description:
        for block in cleaned:
            if block.get('type') == 'p' and str(block.get('text', '')).strip():
                description = str(block['text'])
                break
    if len(description) < 25 or description.endswith(':'):
        for block in cleaned:
            if block.get('type') != 'p':
                continue
            text = _clean(str(block.get('text', '')))
            if len(text) >= 35 and not text.endswith(':'):
                description = text
                break
    if len(description) > 260:
        description = description[:257].rstrip() + '...'
    return fallback_title, description, cleaned


def load_justdocs_books(refresh: bool) -> list[dict]:
    """抓取 Just Programmer's Manual（just.systems/man），按章分组为一部手册。"""
    print(f'读取 {JUST_BOOK["name"]} 手册首页 {JUST_HOME}')
    home_html = fetch(JUST_HOME, JUST_CACHE / 'index.html', refresh, min_bytes=5000)
    soup = BeautifulSoup(home_html, 'html.parser')
    toc_src = ''
    for script in soup.find_all('script', src=True):
        src = str(script.get('src') or '')
        if 'toc' in src:
            toc_src = urljoin(JUST_HOME, src)
            break
    if not toc_src:
        raise SystemExit('Just 手册首页没有找到 toc.js，站点结构可能变了')
    toc_js = fetch(toc_src, JUST_CACHE / 'toc.js', refresh, min_bytes=3000)
    entries = _parse_just_toc(toc_js)
    print(f'  {JUST_BOOK["name"]}: {len(entries)} 个目录条目')

    section_plans: list[tuple[str, list[dict]]] = []
    seen_slugs: set[str] = set()
    jobs: list[dict] = []
    for href, number, title in entries:
        url = urljoin(JUST_HOME, href)
        parsed = urlparse(url)
        if parsed.netloc != 'just.systems' or not parsed.path.startswith('/man/en/'):
            continue
        stem = re.sub(r'\.html?$', '', href, flags=re.I)
        base_slug = 'just-' + (re.sub(r'[^a-z0-9]+', '-', stem.lower()).strip('-') or 'page')
        slug = base_slug
        suffix = 2
        while slug in seen_slugs:
            slug = f'{base_slug}-{suffix}'
            suffix += 1
        seen_slugs.add(slug)
        page = {
            'href': href,
            'title': title,
            'slug': slug,
            'url': url,
            'cache': JUST_PAGES / _just_cache_name(href),
        }
        jobs.append(page)
        parts = [int(x) for x in re.findall(r'\d+', number)]
        if len(parts) <= 2 or not section_plans:
            section_plans.append((title, [page]))
        else:
            section_plans[-1][1].append(page)

    print(f'  {JUST_BOOK["name"]}: {len(jobs)} 篇文档')
    results: dict[str, str] = {}
    done = 0
    with ThreadPoolExecutor(max_workers=6) as pool:
        futures = {
            pool.submit(fetch, page['url'], page['cache'], refresh, 1000): page['href']
            for page in jobs
        }
        for future in as_completed(futures):
            results[futures[future]] = future.result()
            done += 1
            if done % 25 == 0 or done == len(jobs):
                print(f'  抓取进度 {done}/{len(jobs)}')

    pages_by_href: dict[str, dict] = {}
    empty = 0
    for page in jobs:
        href = page['href']
        if href not in results:
            continue
        _title, description, blocks = parse_justdocs_page(
            results[href], page['title']
        )
        if not blocks:
            empty += 1
            continue
        pages_by_href[href] = {
            'slug': page['slug'],
            'title': page['title'],
            'url': page['url'],
            'description': description,
            'blocks': blocks,
        }

    sections_out: list[tuple[str, list[dict]]] = []
    for title, pages in section_plans:
        pages_out = [pages_by_href[p['href']] for p in pages if p['href'] in pages_by_href]
        if pages_out:
            sections_out.append((title, pages_out))
    pages_count = sum(len(pages) for _title, pages in sections_out)
    print(
        f'  {JUST_BOOK["name"]}: {len(sections_out)} 个章节分组 · {pages_count} 篇'
        + (f' · 跳过空目录页 {empty} 篇' if empty else '')
    )
    return [
        {
            'slug': JUST_BOOK['slug'],
            'name': JUST_BOOK['name'],
            'home': JUST_HOME,
            'sections': sections_out,
        }
    ]


# ---------------------------------------------------------------------------
# Go 官方文档（Effective Go：go.dev/doc/effective_go + 标准库：pkg.go.dev/std）
# ---------------------------------------------------------------------------

GODOCS_CACHE = ROOT / 'tool' / '.cache' / 'godocs'
GODOCS_PAGES = GODOCS_CACHE / 'pages'
GODOCS_STD_URL = 'https://pkg.go.dev/std'
EFFECTIVE_GO_URL = 'https://go.dev/doc/effective_go'

_GODOCS_SKIP_TAGS = {
    'script', 'style', 'noscript', 'iframe', 'svg', 'button', 'form', 'input',
    'img', 'source', 'picture', 'video', 'audio', 'canvas', 'hr', 'label',
    'summary', 'nav', 'footer',
}
_GODOCS_SKIP_CLASSES = {
    'Documentation-idLink', 'Documentation-sinceVersion', 'Documentation-toc',
    'Documentation-declarationLink', 'Documentation-deprecatedBody',
    'Documentation-exampleButtonsContainer', 'Documentation-exampleError',
    'Documentation-exampleOutputContainer', 'Documentation-exampleOutputLabel',
    'Documentation-exampleDetailsHeader', 'Documentation-empty',
    'Documentation-source',
}
_GODOCS_BLOCK_TAGS = {
    'address', 'article', 'aside', 'blockquote', 'details', 'div', 'dl',
    'fieldset', 'figcaption', 'figure', 'footer', 'form', 'h1', 'h2', 'h3',
    'h4', 'h5', 'h6', 'header', 'hgroup', 'hr', 'main', 'menu', 'nav', 'ol',
    'p', 'pre', 'section', 'table', 'ul',
}
_GODOCS_TAG_RE = re.compile(
    r'<!--.*?-->|<![^>]*>|<(/?)([a-zA-Z][a-zA-Z0-9]*)(?:\s[^>]*)?>', re.S
)


def _godocs_fix_p(html_text: str) -> str:
    """补上 HTML 中可省略的 </p>：Effective Go 有段落没闭合，html.parser 会把后续标题吞进 <p>。"""
    out: list[str] = []
    pos = 0
    p_open = False
    skip: str | None = None
    for match in _GODOCS_TAG_RE.finditer(html_text):
        tag_text = match.group(0)
        if tag_text.startswith('<!'):
            continue
        closing = match.group(1) == '/'
        tag = (match.group(2) or '').lower()
        if skip is not None:
            if closing and tag == skip:
                skip = None
            continue
        if not closing and tag in {'script', 'style'}:
            skip = tag
            continue
        if not closing:
            if tag == 'p':
                if p_open:
                    out.append(html_text[pos:match.start()])
                    out.append('</p>')
                    pos = match.start()
                p_open = True
            elif tag in _GODOCS_BLOCK_TAGS and p_open:
                out.append(html_text[pos:match.start()])
                out.append('</p>')
                pos = match.start()
                p_open = False
        elif tag == 'p':
            p_open = False
    if pos == 0:
        return html_text
    out.append(html_text[pos:])
    return ''.join(out)


def _godocs_pre_text(el: Tag) -> str:
    text = el.get_text('')
    text = text.replace('\xa0', ' ').replace('\r\n', '\n').replace('\r', '\n')
    lines = [line.rstrip() for line in text.split('\n')]
    while lines and not lines[0].strip():
        lines.pop(0)
    while lines and not lines[-1].strip():
        lines.pop()
    if not lines:
        return ''
    return textwrap.dedent('\n'.join(lines)).strip('\n')


def _godocs_heading_text(el: Tag) -> str:
    parts: list[str] = []
    for node in el.find_all(string=True):
        skip = False
        parent = node.parent
        while isinstance(parent, Tag) and parent is not el:
            if set(parent.get('class') or []) & _GODOCS_SKIP_CLASSES:
                skip = True
                break
            parent = parent.parent
        if not skip:
            parts.append(str(node))
    return _clean(''.join(parts)).replace('¶', '').strip()


def _godocs_example(details: Tag, out: list[dict]) -> None:
    summary = details.find('summary', recursive=False)
    title = _clean(summary.get_text('')).replace('¶', '').strip() if summary is not None else ''
    body = details.find(class_='Documentation-exampleDetailsBody') or details
    code_el = body.find('pre', class_='Documentation-exampleCode')
    output_el = body.find(class_='Documentation-exampleOutput')
    if code_el is not None:
        code = _godocs_pre_text(code_el)
        if code:
            block = {'type': 'code', 'lang': 'go', 'text': code}
            if title:
                block['title'] = title
            out.append(block)
    if output_el is not None:
        output = _godocs_pre_text(output_el)
        if output:
            out.append({'type': 'note', 'kind': 'note', 'text': f'Output:\n{output}'})
    for child in list(body.children):
        if not isinstance(child, Tag) or child is code_el:
            continue
        classes = set(child.get('class') or [])
        if 'Documentation-exampleOutputContainer' in classes or child is output_el:
            continue
        if 'Documentation-exampleButtonsContainer' in classes:
            continue
        _godocs_walk(child, out)


def _godocs_dl(el: Tag, out: list[dict]) -> None:
    for child in el.find_all(['dt', 'dd'], recursive=False):
        if child.name == 'dt':
            text = _clean(child.get_text(''))
            if text:
                out.append({'type': 'heading', 'level': 4, 'text': text})
        else:
            for sub in list(child.children):
                _godocs_walk(sub, out)


def _godocs_walk(el: Tag | NavigableString, out: list[dict]) -> None:
    if isinstance(el, NavigableString) or not isinstance(el, Tag):
        return
    if el.name in _GODOCS_SKIP_TAGS:
        return
    classes = set(el.get('class') or [])
    if classes & _GODOCS_SKIP_CLASSES:
        return
    if el.name in {'h1', 'h2', 'h3', 'h4', 'h5', 'h6'}:
        if classes & {
            'Documentation-overviewHeader', 'Documentation-constantsHeader',
            'Documentation-variablesHeader', 'Documentation-functionsHeader',
            'Documentation-typesHeader', 'Documentation-examplesHeader',
            'Documentation-indexHeader',
        }:
            return
        text = _godocs_heading_text(el)
        if text:
            level = max(2, int(el.name[1]) - 1)
            out.append({'type': 'heading', 'level': level, 'text': text})
        return
    if el.name == 'p':
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'p', 'text': text})
        return
    if el.name == 'pre':
        code = _godocs_pre_text(el)
        if code:
            out.append({'type': 'code', 'lang': 'go', 'text': code})
        return
    if el.name == 'table':
        block = _ebpf_table_block(el)
        if block is not None:
            out.append(block)
        return
    if el.name in {'ul', 'ol'}:
        _ebpf_list_blocks(el, out)
        return
    if el.name == 'dl':
        _godocs_dl(el, out)
        return
    if el.name == 'blockquote':
        parts = [_clean(p.get_text('')) for p in el.find_all('p')]
        if not parts:
            parts = [_clean(el.get_text(' '))]
        text = '\n'.join(part for part in parts if part)
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    if 'Documentation-declaration' in classes:
        pre = el.find('pre')
        code = _godocs_pre_text(pre) if pre is not None else _clean(el.get_text(''))
        if code:
            out.append({'type': 'code', 'lang': 'go', 'text': code})
        return
    if 'Documentation-exampleDetails' in classes or (
        el.name == 'details' and el.find(class_='Documentation-exampleDetailsBody') is not None
    ):
        _godocs_example(el, out)
        return
    if 'Documentation-deprecatedDetails' in classes:
        body = el.find(class_='Documentation-deprecatedItemBody') or el
        for child in list(body.children):
            _godocs_walk(child, out)
        return
    if el.name == 'details':
        summary = el.find('summary', recursive=False)
        for child in list(el.children):
            if child is summary:
                continue
            _godocs_walk(child, out)
        return
    before = len(out)
    for child in list(el.children):
        _godocs_walk(child, out)
    if len(out) == before and el.name in {
        'div', 'section', 'article', 'main', 'body', 'span', 'figure',
        'td', 'th', 'li', 'dd',
    }:
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'p', 'text': text})


def _godocs_description(blocks: list[dict]) -> str:
    desc = ''
    for block in blocks:
        if block.get('type') != 'p':
            continue
        text = _clean(str(block.get('text', '')))
        if len(text) >= 25 and not text.endswith(':'):
            desc = text
            break
    if not desc:
        for block in blocks:
            if block.get('type') == 'p':
                desc = _clean(str(block.get('text', '')))
                break
    if len(desc) > 260:
        desc = desc[:257].rstrip() + '...'
    return desc


def _godocs_header(out: list[dict], container: Tag, level: int) -> Tag | None:
    header = container.find(
        class_=lambda value: value and any(
            name in value
            for name in (
                'Documentation-functionHeader', 'Documentation-typeFuncHeader',
                'Documentation-typeMethodHeader', 'Documentation-typeHeader',
            )
        )
    )
    if header is None:
        return None
    hid = str(header.get('id') or '')
    classes = set(header.get('class') or [])
    kind = str(header.get('data-kind') or '')
    if 'Documentation-typeHeader' in classes or kind == 'type':
        text = f'type {hid}' if hid else _godocs_heading_text(header)
    elif (
        kind == 'function'
        or 'Documentation-functionHeader' in classes
        or 'Documentation-typeFuncHeader' in classes
    ):
        text = f'func {hid}' if hid else _godocs_heading_text(header)
    else:
        text = hid or _godocs_heading_text(header)
    if header.find(class_='Documentation-deprecatedTag') is not None:
        text = f'{text} (deprecated)'
    if text:
        out.append({'type': 'heading', 'level': level, 'text': text})
    return header


def _godocs_content(container: Tag) -> tuple[Tag, Tag | None]:
    dep = None
    for child in container.children:
        if (
            isinstance(child, Tag)
            and child.name == 'details'
            and 'Documentation-deprecatedDetails' in (child.get('class') or [])
        ):
            dep = child
            break
    if dep is not None:
        body = dep.find(class_='Documentation-deprecatedItemBody') or dep
        return body, dep
    return container, None


def _godocs_emit_declaration(content: Tag, out: list[dict]) -> None:
    decl = None
    for child in content.children:
        if isinstance(child, Tag) and 'Documentation-declaration' in (child.get('class') or []):
            decl = child
            break
    if decl is None:
        decl = content.find(class_='Documentation-declaration')
    if decl is None:
        return
    pre = decl.find('pre')
    code = _godocs_pre_text(pre) if pre is not None else _clean(decl.get_text(''))
    if code:
        out.append({'type': 'code', 'lang': 'go', 'text': code})
    decl.extract()


def _godocs_func_block(container: Tag, out: list[dict], level: int = 3) -> None:
    header = _godocs_header(out, container, level)
    if header is None:
        _godocs_walk(container, out)
        return
    content, _dep = _godocs_content(container)
    _godocs_emit_declaration(content, out)
    for child in list(content.children):
        if child is header:
            continue
        _godocs_walk(child, out)


def _godocs_type_block(container: Tag, out: list[dict]) -> None:
    header = _godocs_header(out, container, 3)
    if header is None:
        _godocs_walk(container, out)
        return
    content, _dep = _godocs_content(container)
    _godocs_emit_declaration(content, out)
    for child in list(content.children):
        if child is header:
            continue
        if isinstance(child, Tag):
            classes = set(child.get('class') or [])
            if 'Documentation-typeFunc' in classes or 'Documentation-typeMethod' in classes:
                _godocs_func_block(child, out, 4)
                continue
        _godocs_walk(child, out)


def _godocs_section_empty(sec: Tag) -> bool:
    if sec.find(class_='Documentation-empty') is not None and not sec.find_all(class_='Documentation-declaration'):
        return True
    return not _clean(sec.get_text(''))


def parse_godocs_package(
    html_text: str, fallback_title: str
) -> tuple[str, str, list[dict]]:
    soup = BeautifulSoup(_godocs_fix_p(html_text), 'html.parser')
    content = soup.select_one('.Documentation-content')
    if content is None:
        return fallback_title, '', []
    blocks: list[dict] = []
    overview = content.find('section', class_='Documentation-overview')
    if overview is not None and not _godocs_section_empty(overview):
        tmp: list[dict] = []
        for child in list(overview.children):
            if not isinstance(child, Tag):
                continue
            classes = set(child.get('class') or [])
            if 'Documentation-overviewHeader' in classes:
                continue
            if child.find(class_='Documentation-toc') is not None:
                continue
            _godocs_walk(child, tmp)
        if tmp:
            blocks.append({'type': 'heading', 'level': 2, 'text': 'Overview'})
            blocks.extend(tmp)
    for class_name, title in [
        ('Documentation-constants', 'Constants'),
        ('Documentation-variables', 'Variables'),
    ]:
        sec = content.find('section', class_=class_name)
        if sec is None or _godocs_section_empty(sec):
            continue
        tmp = []
        for child in list(sec.children):
            _godocs_walk(child, tmp)
        if tmp:
            blocks.append({'type': 'heading', 'level': 2, 'text': title})
            blocks.extend(tmp)
    sec = content.find('section', class_='Documentation-functions')
    if sec is not None:
        tmp = []
        for fn in sec.find_all('div', class_='Documentation-function', recursive=False):
            _godocs_func_block(fn, tmp, 3)
        if tmp:
            blocks.append({'type': 'heading', 'level': 2, 'text': 'Functions'})
            blocks.extend(tmp)
    sec = content.find('section', class_='Documentation-types')
    if sec is not None:
        tmp = []
        for ty in sec.find_all('div', class_='Documentation-type', recursive=False):
            _godocs_type_block(ty, tmp)
        if tmp:
            blocks.append({'type': 'heading', 'level': 2, 'text': 'Types'})
            blocks.extend(tmp)
    cleaned: list[dict] = []
    for block in blocks:
        if cleaned and block == cleaned[-1]:
            continue
        cleaned.append(block)
    return fallback_title, _godocs_description(cleaned), cleaned


def _effective_walk(el: Tag | NavigableString, out: list[dict]) -> None:
    if isinstance(el, NavigableString) or not isinstance(el, Tag):
        return
    if el.name in _GODOCS_SKIP_TAGS:
        return
    classes = set(el.get('class') or [])
    if classes & {'TOC', 'SiteBreadcrumb'}:
        return
    if el.name == 'h1':
        return
    if el.name in {'h2', 'h3', 'h4', 'h5', 'h6'}:
        text = _clean(el.get_text('')).replace('¶', '').strip()
        if text:
            out.append({'type': 'heading', 'level': max(2, int(el.name[1]) - 1), 'text': text})
        return
    if el.name == 'pre':
        code = _godocs_pre_text(el)
        if code:
            out.append({'type': 'code', 'lang': 'go', 'text': code})
        return
    if el.name == 'div':
        if 'code' in classes:
            for child in list(el.children):
                _effective_walk(child, out)
            return
        if 'Note' in classes:
            text = _clean(el.get_text(' '))
            if text:
                out.append({'type': 'note', 'kind': 'note', 'text': text})
            return
        for child in list(el.children):
            _effective_walk(child, out)
        return
    if el.name == 'p':
        text = _clean(el.get_text(''))
        if text:
            out.append({'type': 'p', 'text': text})
        return
    if el.name == 'blockquote':
        text = _clean(el.get_text(' '))
        if text:
            out.append({'type': 'note', 'kind': 'note', 'text': text})
        return
    if el.name in {'ul', 'ol'}:
        _ebpf_list_blocks(el, out)
        return
    if el.name == 'dl':
        _godocs_dl(el, out)
        return
    if el.name == 'table':
        block = _ebpf_table_block(el)
        if block is not None:
            out.append(block)
        return
    for child in list(el.children):
        _effective_walk(child, out)


def parse_effective_go_pages(html_text: str) -> list[tuple[str, str, list[dict]]]:
    soup = BeautifulSoup(_godocs_fix_p(html_text), 'html.parser')
    article = soup.select_one('article.Doc.Article') or soup.select_one('article')
    if article is None:
        return []
    headings = [node for node in article.children if isinstance(node, Tag) and node.name == 'h2']
    prelude: list[dict] = []
    if headings:
        for child in list(article.children):
            if child is headings[0]:
                break
            if isinstance(child, Tag):
                _effective_walk(child, prelude)
    pages: list[tuple[str, str, list[dict]]] = []
    for heading in headings:
        hid = str(heading.get('id') or '').strip()
        title = _clean(heading.get_text(''))
        if not hid or not title:
            continue
        blocks: list[dict] = []
        if hid == 'introduction' and prelude:
            blocks.extend(prelude)
        node = heading.next_sibling
        while node is not None:
            if isinstance(node, Tag) and node.name == 'h2':
                break
            if isinstance(node, Tag):
                _effective_walk(node, blocks)
            node = node.next_sibling
        cleaned: list[dict] = []
        for block in blocks:
            if cleaned and block == cleaned[-1]:
                continue
            cleaned.append(block)
        pages.append((hid, title, cleaned))
    return pages


def _godocs_fetch(url: str, cache: Path, refresh: bool, min_bytes: int) -> str:
    cache.parent.mkdir(parents=True, exist_ok=True)
    if cache.exists() and not refresh:
        return cache.read_text(encoding='utf-8')
    last: Exception | None = None
    for attempt in range(1, 7):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=45)
            if resp.status_code == 429:
                time.sleep(5 * attempt)
                last = RuntimeError('HTTP 429 Too Many Requests')
                continue
            resp.raise_for_status()
            resp.encoding = 'utf-8'
            if len(resp.text) < min_bytes:
                raise ValueError(f'响应过短 ({len(resp.text)} 字节)')
            cache.write_text(resp.text, encoding='utf-8')
            return resp.text
        except Exception as exc:  # noqa: BLE001 - 失败重试后继续
            last = exc
            time.sleep(1.5 * attempt)
    raise RuntimeError(f'抓取失败 {url}: {last}')


def _parse_godocs_std_links(html_text: str) -> list[tuple[str, str]]:
    soup = BeautifulSoup(html_text, 'html.parser')
    links: list[tuple[str, str]] = []
    seen: set[str] = set()
    for link in soup.select('main a[href]'):
        href = str(link.get('href') or '')
        if not href.startswith('/') or '@' not in href:
            continue
        pkg, version = href.lstrip('/').split('@', 1)
        if (
            not pkg
            or pkg == 'std'
            or '/internal' in pkg
            or pkg.startswith('internal')
            or '/vendor' in pkg
            or pkg.startswith('vendor')
        ):
            continue
        if pkg in seen:
            continue
        seen.add(pkg)
        links.append((pkg, version))
    return links


def load_godocs_sections(refresh: bool) -> list[tuple[str, list[dict]]]:
    """抓取 Go 官方 Effective Go 与标准库包文档，返回要并入 Go 手册的分区列表。"""
    print(f'读取 Go 标准库索引 {GODOCS_STD_URL}')
    std_html = _godocs_fetch(GODOCS_STD_URL, GODOCS_CACHE / 'std.html', refresh, 5000)
    links = _parse_godocs_std_links(std_html)
    print(f'  Go 标准库: {len(links)} 个包')
    print(f'读取 Effective Go {EFFECTIVE_GO_URL}')
    effective_html = _godocs_fetch(
        EFFECTIVE_GO_URL, GODOCS_CACHE / 'effective_go.html', refresh, 5000
    )
    effective_pages: list[dict] = []
    for hid, title, blocks in parse_effective_go_pages(effective_html):
        if not blocks:
            continue
        slug = 'go-effective-' + re.sub(r'[^a-z0-9]+', '-', hid.lower()).strip('-')
        effective_pages.append({
            'slug': slug,
            'title': f'Effective Go: {title}',
            'url': f'{EFFECTIVE_GO_URL}#{hid}',
            'description': _godocs_description(blocks),
            'blocks': blocks,
        })
    print(f'  Effective Go: {len(effective_pages)} 篇')

    jobs: list[dict] = []
    for pkg, version in links:
        cache = GODOCS_PAGES / (pkg.replace('/', '__') + '.html')
        jobs.append({
            'pkg': pkg,
            'version': version,
            'url': f'https://pkg.go.dev/{pkg}@{version}',
            'cache': cache,
        })
    results: dict[str, str] = {}
    done = 0
    failed: list[str] = []
    with ThreadPoolExecutor(max_workers=3) as pool:
        futures = {
            pool.submit(_godocs_fetch, job['url'], job['cache'], refresh, 1000): job['pkg']
            for job in jobs
        }
        for future in as_completed(futures):
            pkg = futures[future]
            try:
                results[pkg] = future.result()
            except Exception as exc:  # noqa: BLE001 - 单包失败不阻断整库构建
                failed.append(pkg)
                print(f'  ! Go 标准库包抓取失败 {pkg}: {exc}', file=sys.stderr)
            done += 1
            if done % 25 == 0 or done == len(jobs):
                print(f'  Go 标准库抓取进度 {done}/{len(jobs)}')

    std_pages: list[dict] = []
    empty = 0
    for job in jobs:
        pkg = job['pkg']
        raw = results.get(pkg)
        if raw is None:
            continue
        _title, description, blocks = parse_godocs_package(raw, pkg)
        if not blocks:
            empty += 1
            continue
        std_pages.append({
            'slug': 'go-std-' + pkg.replace('/', '-'),
            'title': pkg,
            'url': job['url'],
            'description': description,
            'blocks': blocks,
        })
    print(
        f'  Go 标准库: {len(std_pages)} 篇'
        + (f' · 跳过空包 {empty} 篇' if empty else '')
        + (f' · 失败 {len(failed)} 篇' if failed else '')
    )
    sections: list[tuple[str, list[dict]]] = []
    if effective_pages:
        sections.append(('Effective Go', effective_pages))
    if std_pages:
        sections.append(('Standard Library', std_pages))
    return sections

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


def _apply_ebpfdocs_examples(page: dict, entries: list[dict]) -> int:
    """把 eBPF 手册示例插入到页尾的 Example(s) 小节；没有该小节则追加新的「示例」。"""
    blocks = page.get('blocks') or []
    # 找到最后一个 Example/Examples 标题，且该小节为空（只有占位提示或空子标题）
    target = None
    for index, block in enumerate(blocks):
        if block.get('type') != 'heading':
            continue
        if str(block.get('text') or '').strip() not in {'Example', 'Examples'}:
            continue
        level = int(block.get('level') or 2)
        end = len(blocks)
        for j in range(index + 1, len(blocks)):
            nb = blocks[j]
            if nb.get('type') == 'heading' and int(nb.get('level') or 2) <= level:
                end = j
                break
        tail = blocks[index + 1:end]
        if any(b.get('type') == 'code' for b in tail):
            continue
        if any(b.get('type') not in {'heading', 'note'} for b in tail):
            continue
        target = (index, end)
    code_blocks: list[dict] = []
    for entry in entries:
        code = str(entry.get('code') or '').strip()
        if not code:
            continue
        block = {
            'type': 'code',
            'lang': str(entry.get('lang') or 'c'),
            'text': code,
        }
        title = str(entry.get('title') or '').strip()
        if title:
            block['title'] = title
        code_blocks.append(block)
    if not code_blocks:
        return 0
    if target is None:
        blocks.append({'type': 'heading', 'level': 2, 'text': '示例'})
        blocks.extend(code_blocks)
    else:
        index, end = target
        blocks[index + 1:end] = code_blocks
    page['blocks'] = blocks
    return len(code_blocks)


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
        if book.get('style') == 'ebpfdocs':
            book_data = data.get(book['slug']) or {}
            for _section_title, pages in book['sections']:
                for page in pages:
                    entries = book_data.get(page['slug']) or []
                    added = _apply_ebpfdocs_examples(page, entries) if entries else 0
                    if added:
                        added_pages += 1
                        added_blocks += added
            continue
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
    section_plan: list[tuple[bool, int, int, str, list[dict]]] = []
    for hb_pos, book in enumerate(books):
        db.execute(
            'INSERT INTO handbook(id, slug, name, home_url, position) VALUES(?, ?, ?, ?, ?)',
            (hb_pos + 1, book['slug'], book['name'], book['home'], hb_pos),
        )
        extra_sections = int(book.get('extra_sections') or 0)
        first_extra = len(book['sections']) - extra_sections
        for sec_pos, (sec_title, pages) in enumerate(book['sections']):
            section_plan.append(
                (sec_pos >= first_extra, hb_pos + 1, sec_pos, sec_title, pages)
            )
    # 后加的手册分区排在所有既有分区 / 文章之后取 id，
    # 既有 section id（测试与深链依赖）保持不变，展示顺序仍按 position。
    section_plan.sort(key=lambda item: item[0])
    for _is_extra, hb_id, sec_pos, sec_title, pages in section_plan:
        section_id += 1
        sec_id = section_id
        db.execute(
            'INSERT INTO section(id, handbook_id, title, position) VALUES(?, ?, ?, ?)',
            (sec_id, hb_id, sec_title, sec_pos),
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
                    hb_id,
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
        "INSERT INTO meta(key, value) VALUES('source', 'w3schools.com + docs.oracle.com + docs.ruby-lang.org + erlang.org + developer.chrome.google.cn + code.visualstudio.com + docs.ebpf.io + just.systems + go.dev/doc/effective_go + pkg.go.dev/std')"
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
    books.extend(load_vscodedocs_books(args.refresh))
    books.extend(load_ebpfdocs_books(args.refresh))
    books.extend(load_justdocs_books(args.refresh))
    go_sections = load_godocs_sections(args.refresh)
    for book in books:
        if book['slug'] == 'go':
            book['sections'].extend(go_sections)
            book['extra_sections'] = len(go_sections)
            break
    apply_examples(books)
    build(books, Path(args.output))


if __name__ == '__main__':
    main()
