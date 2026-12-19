#!/usr/bin/env python3
"""抓取 https://tool.geek.cab/category/cheatsheet 的命令速查数据并生成 SQLite 数据库。

用法::

    python tool/fetch_commands.py            # 抓取（默认使用缓存）并重建数据库
    python tool/fetch_commands.py --refresh  # 忽略缓存，全部重新抓取

输出::

    assets/db/commands.db   # 供 Flutter 应用读取的命令数据
    tool/.cache/pages/      # 抓取到的原始 HTML（不入库，可删）

数据库结构见 `_SCHEMA`，应用侧读取逻辑在 `lib/services/command_database.dart`。
"""

from __future__ import annotations

import argparse
import html
import json
import re
import sqlite3
import sys
import time
from pathlib import Path

import requests
from bs4 import BeautifulSoup

BASE = 'https://tool.geek.cab'
CATEGORY_URL = f'{BASE}/category/cheatsheet'

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / 'tool' / '.cache' / 'pages'
OUTPUT = ROOT / 'assets' / 'db' / 'commands.db'

# 分类页没有收录、但要并进速查库的工具页：slug → 目标领域 key。
# 这类页面是「表格 + 分页」模板，命令清单只存在于页面自己的 JS chunk 里，
# 线上一次渲染只吐第一页，所以要额外去 chunk 里挖。【注意】新增时同步检查
# `lib/ui/commands/command_icon.dart` 里有没有对应图标名。
EXTRA_SHEETS = {'adb-commands': 'system'}

# 站点没有收录、由外部教程整理的速查（见 tool/custom_sheets.json）。
# 例如 awk 命令参考：https://www.runoob.com/linux/linux-comm-awk.html
CUSTOM_SHEETS_FILE = ROOT / 'tool' / 'custom_sheets.json'


def load_custom_sheets() -> dict[str, dict]:
    if not CUSTOM_SHEETS_FILE.exists():
        return {}
    data = json.loads(CUSTOM_SHEETS_FILE.read_text(encoding='utf-8'))
    for slug, spec in data.items():
        spec.setdefault('slug', slug)
        spec['command_count'] = sum(len(g['commands']) for g in spec['groups'])
        spec['group_count'] = len(spec['groups'])
        spec['tagline'] = spec['tagline'].replace('{count}', str(spec['command_count']))
    return data

# JS chunk 里前端表格的数据：{id:1,command:"adb devices",description:"…",category:"…"}
_CHUNK_ROW = re.compile(
    r'\{id:(\d+),command:"((?:[^"\\]|\\.)*)",'
    r'description:"((?:[^"\\]|\\.)*)",category:"((?:[^"\\]|\\.)*)"\}'
)

HEADERS = {
    'User-Agent': (
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
    ),
    'Accept-Language': 'zh-CN,zh;q=0.9',
}

_SCHEMA = """
PRAGMA journal_mode = OFF;
PRAGMA synchronous = OFF;

CREATE TABLE meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

-- 13 个领域：系统与 Shell、容器与 Kubernetes ……
CREATE TABLE category (
  id          INTEGER PRIMARY KEY,
  key         TEXT NOT NULL UNIQUE,
  name        TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  position    INTEGER NOT NULL
);

-- 速查手册（大部分对应 tool.geek.cab 的一个工具页，另有自定义整理）
CREATE TABLE cheatsheet (
  id            INTEGER PRIMARY KEY,
  slug          TEXT NOT NULL UNIQUE,
  url           TEXT NOT NULL,
  category_id   INTEGER NOT NULL REFERENCES category(id),
  name          TEXT NOT NULL,
  tagline       TEXT NOT NULL DEFAULT '',
  summary       TEXT NOT NULL DEFAULT '',
  icon          TEXT NOT NULL DEFAULT '',
  about         TEXT NOT NULL DEFAULT '',
  updated       TEXT NOT NULL DEFAULT '',
  command_count INTEGER NOT NULL DEFAULT 0,
  group_count   INTEGER NOT NULL DEFAULT 0,
  position      INTEGER NOT NULL
);

-- 一部速查内部的分组（如 Git 的「仓库与远程」）
CREATE TABLE command_group (
  id            INTEGER PRIMARY KEY,
  cheatsheet_id INTEGER NOT NULL REFERENCES cheatsheet(id),
  name          TEXT NOT NULL,
  emoji         TEXT NOT NULL DEFAULT '',
  position      INTEGER NOT NULL
);

-- 单条命令
CREATE TABLE command (
  id            INTEGER PRIMARY KEY,
  cheatsheet_id INTEGER NOT NULL REFERENCES cheatsheet(id),
  group_id      INTEGER NOT NULL REFERENCES command_group(id),
  command       TEXT NOT NULL,
  description   TEXT NOT NULL DEFAULT '',
  position      INTEGER NOT NULL
);

-- 「常用流程」：一条组合命令 + 场景名
CREATE TABLE recipe (
  id            INTEGER PRIMARY KEY,
  cheatsheet_id INTEGER NOT NULL REFERENCES cheatsheet(id),
  name          TEXT NOT NULL,
  command       TEXT NOT NULL,
  position      INTEGER NOT NULL
);

-- 「常见问题」
CREATE TABLE faq (
  id            INTEGER PRIMARY KEY,
  cheatsheet_id INTEGER NOT NULL REFERENCES cheatsheet(id),
  question      TEXT NOT NULL,
  answer        TEXT NOT NULL DEFAULT '',
  position      INTEGER NOT NULL
);

-- 速查页「核心能力」列表
CREATE TABLE highlight (
  id            INTEGER PRIMARY KEY,
  cheatsheet_id INTEGER NOT NULL REFERENCES cheatsheet(id),
  text          TEXT NOT NULL,
  position      INTEGER NOT NULL
);

CREATE INDEX idx_cheatsheet_category ON cheatsheet(category_id, position);
CREATE INDEX idx_group_cheatsheet ON command_group(cheatsheet_id, position);
CREATE INDEX idx_command_cheatsheet ON command(cheatsheet_id, group_id, position);
CREATE INDEX idx_command_group ON command(group_id, position);
CREATE INDEX idx_command_text ON command(command);
CREATE INDEX idx_recipe_cheatsheet ON recipe(cheatsheet_id, position);
CREATE INDEX idx_faq_cheatsheet ON faq(cheatsheet_id, position);
CREATE INDEX idx_highlight_cheatsheet ON highlight(cheatsheet_id, position);

PRAGMA user_version = 1;
"""


def _clean(text: str) -> str:
    """压缩空白、还原实体，用于标题 / 描述这类单行文本。"""
    return re.sub(r'\s+', ' ', html.unescape(text or '')).strip()


def _block(text: str) -> str:
    """保留段落换行，用于「关于」这类长文本。"""
    lines = [re.sub(r'[ \t]+', ' ', ln).strip() for ln in (text or '').splitlines()]
    return '\n'.join(ln for ln in lines if ln).strip()


# 个别手册在界面上用更简短的名称覆盖页面 H1。
SHEET_NAME_OVERRIDES = {
    'systemctl-commands': 'systemctl',
    'adb-commands': 'adb',
    'wireshark-filters': 'Wireshark',
}

# 站点标题统一带「命令速查 / 命令大全」后缀（如「Linux命令速查」「ADB命令大全」），
# 界面上手册名只留主题词。
_NAME_SUFFIXES = ('命令速查', '大全')


def _sheet_name(text: str, slug: str) -> str:
    """把页面 H1 变成手册名：优先用覆盖表，否则去掉「命令速查 / 命令大全」这类后缀。"""
    override = SHEET_NAME_OVERRIDES.get(slug)
    if override:
        return override
    name = _clean(text)
    for suffix in _NAME_SUFFIXES:
        name = name.replace(suffix, '', 1)
    return name.strip() or slug


def fetch(url: str, cache_name: str, refresh: bool) -> str:
    CACHE.mkdir(parents=True, exist_ok=True)
    cached = CACHE / cache_name
    if cached.exists() and not refresh:
        return cached.read_text(encoding='utf-8')
    for attempt in range(1, 4):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=40)
            resp.raise_for_status()
            resp.encoding = 'utf-8'
            cached.write_text(resp.text, encoding='utf-8')
            time.sleep(0.25)
            return resp.text
        except Exception as exc:  # noqa: BLE001 - 抓取失败重试后整体报错
            if attempt == 3:
                raise
            print(f'  重试 {attempt} {url}: {exc}', file=sys.stderr)
            time.sleep(2 * attempt)
    raise RuntimeError('unreachable')


def parse_category(html_text: str):
    """解析分类页：13 个领域，以及每个领域下的速查卡片。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    categories = []
    for pos, section in enumerate(soup.select('section[id^="group-"]')):
        title = section.find('h3')
        desc = section.find('p')
        cards = []
        for link in section.select('ul li a[href^="/tools/"]'):
            slug = link['href'].rsplit('/', 1)[-1]
            name_el = link.select_one('span.font-semibold')
            spans = link.select('span')
            cards.append(
                {
                    'slug': slug,
                    'name': _clean(name_el.get_text() if name_el else slug),
                    'summary': _clean(spans[-1].get_text() if spans else ''),
                }
            )
        categories.append(
            {
                'key': section['id'].removeprefix('group-'),
                'name': _clean(title.get_text() if title else ''),
                'description': _clean(desc.get_text() if desc else ''),
                'cards': cards,
            }
        )
    return categories


def _lucide_icon(node) -> str:
    """工具页标题左侧的图标是 lucide 图标，取它的名字（如 git-merge）。"""
    if node is None:
        return ''
    svg = node.find('svg')
    if svg is None:
        return ''
    for cls in svg.get('class') or []:
        if cls.startswith('lucide-'):
            return cls.removeprefix('lucide-')
    return ''


def _parse_recipes(container) -> list[dict]:
    rows = []
    if container is None:
        return rows
    body = container.find_next_sibling('div')
    if body is None:
        return rows
    for item in body.find_all('div', recursive=False):
        code = item.find('code')
        label = item.find('span')
        if code is None or label is None:
            continue
        rows.append(
            {
                'name': _clean(label.get_text()),
                'command': html.unescape(code.get_text()),
            }
        )
    return rows


def _parse_faqs(container) -> list[dict]:
    rows = []
    if container is None:
        return rows
    body = container.find_next_sibling('div')
    if body is None:
        return rows
    for item in body.find_all('div', recursive=False):
        ps = item.find_all('p')
        if len(ps) < 2:
            continue
        question = _clean(ps[0].get_text())
        question = re.sub(r'^\d+[.、]\s*', '', question)
        rows.append({'question': question, 'answer': _block(ps[1].get_text())})
    return rows


def _parse_about(soup) -> tuple[str, str, list[str]]:
    """返回 (关于正文, 内容更新日期, 核心能力列表)。"""
    for h2 in soup.find_all('h2'):
        if not h2.get_text(strip=True).startswith('关于'):
            continue
        section = h2
        while section is not None and section.name != 'section':
            section = section.parent
        if section is None:
            section = h2.parent
        about = ''
        updated = ''
        for p in section.find_all('p'):
            text = _clean(p.get_text())
            if text.startswith('内容更新'):
                updated = text.split('：')[-1].strip()
            elif len(text) > len(about):
                about = text
        highlights = []
        for h3 in section.find_all('h3'):
            if not _clean(h3.get_text()).startswith('核心能力'):
                continue
            card = h3.find_parent('div')
            ul = card.find('ul') if card is not None else None
            if ul is None:
                continue
            for li in ul.find_all('li'):
                text = _clean(li.get_text())
                if text:
                    highlights.append(text)
        return about, updated, highlights
    return '', '', []


def parse_tool(slug: str, html_text: str) -> dict:
    soup = BeautifulSoup(html_text, 'html.parser')
    body = soup.select_one('.tool-page-body') or soup
    h1 = body.find('h1')
    name = _sheet_name(h1.get_text() if h1 else '', slug)
    tagline = ''
    if h1 is not None and h1.find_next('p') is not None:
        tagline = _clean(h1.find_next('p').get_text())

    icon = ''
    if h1 is not None:
        tile = h1.find_previous('div', class_='icon-tile')
        icon = _lucide_icon(tile)

    groups = []
    for btn in body.select('button[aria-expanded]'):
        h2 = btn.find('h2')
        if h2 is None:
            continue
        emoji_el = btn.select_one('span.text-2xl')
        table = btn.find_next('table')
        commands = []
        if table is not None:
            for tr in table.select('tbody tr'):
                tds = tr.find_all('td')
                if len(tds) < 2:
                    continue
                code = tds[0].find('code')
                text = html.unescape(code.get_text()) if code else ''
                if not text.strip():
                    continue
                commands.append(
                    {
                        'command': text,
                        'description': _clean(tds[1].get_text()),
                    }
                )
        groups.append(
            {
                'name': _clean(h2.get_text()),
                'emoji': _clean(emoji_el.get_text()) if emoji_el else '',
                'commands': commands,
            }
        )

    # 页面底部的附加卡片：不同速查的叫法略有差异，按关键词归类。
    recipes_h2 = None
    faq_h2 = None
    for h2 in body.find_all('h2'):
        text = h2.get_text(strip=True)
        if any(k in text for k in ('常用组合', '常用流程')):
            recipes_h2 = h2
        elif any(k in text for k in ('常见问题', '实战要点')):
            faq_h2 = h2

    about, updated, highlights = _parse_about(soup)
    command_count = sum(len(g['commands']) for g in groups)

    return {
        'slug': slug,
        'name': name,
        'tagline': tagline,
        'icon': icon,
        'about': about,
        'updated': updated,
        'groups': groups,
        'recipes': _parse_recipes(recipes_h2),
        'faqs': _parse_faqs(faq_h2),
        'highlights': highlights,
        'command_count': command_count,
        'group_count': len(groups),
    }


def _chunk_rows(slug: str, html_text: str, refresh: bool) -> list[dict]:
    """从页面自己的 JS chunk 里挖出完整命令表（含分页后的全部行）。"""
    for src in re.findall(r'<script[^>]+src="([^"]+)"', html_text):
        if f'/tools/{slug}/' not in src:
            continue
        js = fetch(f'{BASE}{src}', f'{slug}-{src.rsplit("/", 1)[-1]}', refresh)
        rows = _CHUNK_ROW.findall(js)
        if rows:
            return [
                {
                    'id': int(row_id),
                    'command': body,
                    'description': python_unescape(description),
                    'category': python_unescape(category),
                }
                for row_id, body, description, category in rows
            ]
    return []


def python_unescape(text: str) -> str:
    """JS 字符串里的转义（\\" \\\\ \\n）还原成普通文本。"""
    return (
        text.replace('\\n', '\n')
        .replace('\\t', '\t')
        .replace('\\"', '"')
        .replace('\\\\', '\\')
    )


def _parse_intro(soup) -> tuple[str, list[str]]:
    """返回 (简介正文, 主要功能列表)：这类页面用「什么是 ADB？」讲用途。

    正文里串上「使用前提」，主要功能单独成列表。
    """
    for h2 in soup.find_all('h2'):
        if not _clean(h2.get_text()).startswith('什么是'):
            continue
        about = ''
        highlights = []
        bucket = 'about'
        for node in h2.parent.find_all(['h2', 'p', 'li']):
            if node.name == 'h2':
                if node is h2:
                    continue
                if node.parent is not h2.parent:
                    continue
                break
            text = _clean(node.get_text())
            if not text:
                continue
            if node.name == 'p':
                if text.startswith('主要功能'):
                    bucket = 'highlights'
                elif text.startswith('使用前提'):
                    bucket = 'about'
                    about = f'{about}\n\n{text}'.strip()
                elif bucket == 'about':
                    about = f'{about}\n\n{text}'.strip()
            elif bucket == 'highlights':
                highlights.append(text)
            else:
                about = f'{about}\n• {text}'.strip()
        return about, highlights
    return '', []


def _parse_updated(soup) -> str:
    """页面上的「内容更新：2026-07-31」。"""
    for p in soup.find_all('p'):
        text = _clean(p.get_text())
        if text.startswith('内容更新'):
            return text.split('：')[-1].strip()
    return ''


def parse_extra_sheet(slug: str, html_text: str, rows: list[dict]) -> dict:
    """解析「表格 + 分页」类工具页，产出与 [parse_tool] 相同结构的数据。"""
    soup = BeautifulSoup(html_text, 'html.parser')
    body = soup.select_one('.tool-page-body') or soup
    h1 = body.find('h1')
    name = _sheet_name(h1.get_text() if h1 else '', slug)
    tagline = ''
    if h1 is not None and h1.find_next('p') is not None:
        tagline = _clean(h1.find_next('p').get_text())
    icon = _lucide_icon(h1.find_previous('div', class_='icon-tile')) if h1 else ''

    # 按数据里分类出现的先后顺序分组。
    groups: list[dict] = []
    index: dict[str, dict] = {}
    for row in rows:
        group = index.get(row['category'])
        if group is None:
            group = {'name': row['category'], 'emoji': '', 'commands': []}
            index[row['category']] = group
            groups.append(group)
        if row['command'].strip():
            group['commands'].append(
                {'command': row['command'], 'description': row['description']}
            )

    about, highlights = _parse_intro(soup)
    return {
        'slug': slug,
        'name': name,
        'tagline': tagline,
        'icon': icon,
        'about': about,
        'updated': _parse_updated(soup),
        'groups': groups,
        'recipes': [],
        'faqs': [],
        'highlights': highlights,
        'command_count': sum(len(g['commands']) for g in groups),
        'group_count': len(groups),
    }


def build(categories: list[dict], sheets: list[dict], output: Path) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists():
        output.unlink()
    db = sqlite3.connect(output)
    db.executescript(_SCHEMA)
    db.execute("INSERT INTO meta(key, value) VALUES('source', ?)", (CATEGORY_URL,))
    db.execute("INSERT INTO meta(key, value) VALUES('generated_at', ?)", (time.strftime('%Y-%m-%d'),))

    sheet_id = 0
    group_id = 0
    command_id = 0
    for cat_pos, cat in enumerate(categories):
        cur = db.execute(
            'INSERT INTO category(key, name, description, position) VALUES(?, ?, ?, ?)',
            (cat['key'], cat['name'], cat['description'], cat_pos),
        )
        category_id = cur.lastrowid
        cards = list(cat['cards'])
        for slug, target in EXTRA_SHEETS.items():
            if target != cat['key']:
                continue
            sheet = sheets[slug]
            cards.append(
                {
                    'slug': slug,
                    'name': sheet['name'],
                    'summary': sheet['tagline'],
                }
            )
        for slug, spec in sheets.items():
            if spec.get('category') != cat['key']:
                continue
            cards.append(
                {
                    'slug': slug,
                    'name': spec['name'],
                    'summary': spec['card_summary'],
                }
            )
        for card in cards:
            sheet = sheets[card['slug']]
            sheet_id += 1
            db.execute(
                """INSERT INTO cheatsheet(slug, url, category_id, name, tagline, summary,
                        icon, about, updated, command_count, group_count, position)
                   VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
                (
                    sheet['slug'],
                    sheet.get('url') or f'{BASE}/tools/{sheet["slug"]}',
                    category_id,
                    sheet['name'] or card['name'],
                    sheet['tagline'],
                    card['summary'],
                    sheet['icon'],
                    sheet['about'],
                    sheet['updated'],
                    sheet['command_count'],
                    sheet['group_count'],
                    sheet_id,
                ),
            )
            for g_pos, group in enumerate(sheet['groups']):
                group_id += 1
                db.execute(
                    'INSERT INTO command_group(id, cheatsheet_id, name, emoji, position) '
                    'VALUES(?, ?, ?, ?, ?)',
                    (group_id, sheet_id, group['name'], group['emoji'], g_pos),
                )
                for c_pos, item in enumerate(group['commands']):
                    command_id += 1
                    db.execute(
                        'INSERT INTO command(id, cheatsheet_id, group_id, command, description, position) '
                        'VALUES(?, ?, ?, ?, ?, ?)',
                        (command_id, sheet_id, group_id, item['command'], item['description'], c_pos),
                    )
            for r_pos, recipe in enumerate(sheet['recipes']):
                db.execute(
                    'INSERT INTO recipe(cheatsheet_id, name, command, position) VALUES(?, ?, ?, ?)',
                    (sheet_id, recipe['name'], recipe['command'], r_pos),
                )
            for f_pos, faq in enumerate(sheet['faqs']):
                db.execute(
                    'INSERT INTO faq(cheatsheet_id, question, answer, position) VALUES(?, ?, ?, ?)',
                    (sheet_id, faq['question'], faq['answer'], f_pos),
                )
            for h_pos, text in enumerate(sheet['highlights']):
                db.execute(
                    'INSERT INTO highlight(cheatsheet_id, text, position) VALUES(?, ?, ?)',
                    (sheet_id, text, h_pos),
                )

    db.commit()
    total = db.execute('SELECT COUNT(*) FROM command').fetchone()[0]
    db.execute("INSERT INTO meta(key, value) VALUES('command_total', ?)", (str(total),))
    db.commit()
    db.execute('VACUUM')
    db.close()
    print(f'写入 {output} · {sheet_id} 部速查 · {total} 条命令 · {output.stat().st_size / 1024:.0f} KB')


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--refresh', action='store_true', help='忽略缓存重新抓取')
    parser.add_argument('--output', default=str(OUTPUT), help='输出数据库路径')
    args = parser.parse_args()

    print(f'抓取分类页 {CATEGORY_URL}')
    categories = parse_category(fetch(CATEGORY_URL, 'category-cheatsheet.html', args.refresh))
    slugs = [card['slug'] for cat in categories for card in cat['cards']]
    print(f'发现 {len(categories)} 个领域 · {len(slugs)} 部速查')

    sheets = {}
    for index, slug in enumerate(slugs, 1):
        html_text = fetch(f'{BASE}/tools/{slug}', f'{slug}.html', args.refresh)
        sheet = parse_tool(slug, html_text)
        if sheet['command_count'] == 0:
            print(f'  ! {slug} 没有解析到命令', file=sys.stderr)
        sheets[slug] = sheet
        print(f'  [{index:>2}/{len(slugs)}] {slug:<32} {sheet["command_count"]:>4} 条 · {sheet["group_count"]:>2} 组')

    category_keys = {cat['key'] for cat in categories}
    for slug, spec in load_custom_sheets().items():
        if spec['category'] not in category_keys:
            raise SystemExit(f'custom_sheets.json 里的 {slug} 指向不存在的领域 {spec["category"]}')
        sheets[slug] = spec
        print(
            f'  [自定义] {slug:<26} {spec["command_count"]:>4} 条 · {spec["group_count"]:>2} 组'
        )
    for slug, target in EXTRA_SHEETS.items():
        if target not in category_keys:
            raise SystemExit(f'EXTRA_SHEETS 里的 {slug} 指向不存在的领域 {target}')
        html_text = fetch(f'{BASE}/tools/{slug}', f'{slug}.html', args.refresh)
        rows = _chunk_rows(slug, html_text, args.refresh)
        sheet = parse_extra_sheet(slug, html_text, rows)
        sheets[slug] = sheet
        print(
            f'  [补充] {slug:<28} {sheet["command_count"]:>4} 条 · {sheet["group_count"]:>2} 组'
        )

    build(categories, sheets, Path(args.output))


if __name__ == '__main__':
    main()
