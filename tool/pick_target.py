#!/usr/bin/env python3
"""从 flutter 的 `--machine` JSON 输出里挑一个目标 id。

用法（Justfile 里就是这么用的，JSON 走标准输入）：

    flutter devices  --machine | python tool/pick_target.py device
    flutter emulators --machine | python tool/pick_target.py emulator

- ``device``   : 挑第一个可用的 Android 设备 / 模拟器的 id（真机优先，其次模拟器）
- ``emulator`` : 挑第一个 Android AVD 的 id

挑不到时什么都不输出并返回 0，交由调用方（Justfile）打印提示信息；
输入不是合法 JSON 时返回 2，方便排查 `flutter` 本身报错的情况。

只用标准库，Windows / macOS / Linux 都能跑。
"""

from __future__ import annotations

import json
import sys

# flutter devices --machine 里目标平台的字段名与取值前缀
_ANDROID_PREFIX = "android"


def _load(stdin_text: str) -> list[dict]:
    """尽力从 flutter 的输出里解析出 JSON 数组。

    `flutter` 偶尔会在 JSON 之前打印升级提示之类的日志，所以从第一个
    `[` 开始截取；解析失败返回空列表。
    """
    text = stdin_text.strip()
    start = text.find("[")
    if start < 0:
        return []
    try:
        data = json.loads(text[start:])
    except json.JSONDecodeError:
        return []
    if not isinstance(data, list):
        return []
    return [item for item in data if isinstance(item, dict)]


def _is_android(item: dict) -> bool:
    platform = str(item.get("targetPlatform") or "").lower()
    kind = str(item.get("platformType") or "").lower()
    return platform.startswith(_ANDROID_PREFIX) or kind == _ANDROID_PREFIX


def pick_device(items: list[dict]) -> str:
    """真机优先，其次模拟器；都按 flutter 给出的顺序取第一个。"""
    android = [item for item in items if _is_android(item)]
    physical = [item for item in android if not item.get("emulator")]
    for item in physical + android:
        device_id = str(item.get("id") or "").strip()
        if device_id:
            return device_id
    return ""


def pick_emulator(items: list[dict]) -> str:
    for item in items:
        if not _is_android(item):
            continue
        emulator_id = str(item.get("id") or item.get("name") or "").strip()
        if emulator_id:
            return emulator_id
    return ""


MODES = {
    "device": pick_device,
    "emulator": pick_emulator,
}


def main(argv: list[str]) -> int:
    if len(argv) != 2 or argv[1] not in MODES:
        # 用法提示保持 ASCII，避免 Windows 控制台代码页把中文打成乱码
        print(f"usage: {argv[0]} {'|'.join(MODES)}  < flutter ... --machine", file=sys.stderr)
        return 2

    raw = sys.stdin.read()
    items = _load(raw)
    if not items:
        # 空输出或全是日志：调用方会当成「没找到目标」，给出自己的提示
        return 0

    target = MODES[argv[1]](items)
    if target:
        print(target)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
