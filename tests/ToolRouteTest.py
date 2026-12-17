#!/usr/bin/env python3
"""守卫：主界面的工具卡片与工具窗口路由必须一一对上。

Main.qml 里有两份平行数据：
  windowComponents  —— 工具 id -> 窗口 QML 路径
  getToolsData()    —— 每个分类下的工具卡片（title / subtitle / key）

任何一处打字错误都会让用户点了卡片什么也不发生（openToolWindow 只打一行
console.log），所以这里做静态校验：

1. 工具 id 必须是 ASCII 标识符，不许再用中文字面量当身份。
2. 卡片的 key 必须能在 windowComponents 里找到对应窗口。
3. 每个窗口路由都必须被至少一张卡片使用，避免留下点不开的死路由。
4. 路由指向的 windows/*.qml 必须真实存在。
5. 卡片 key 不许重复，路由不许重复定义。
6. windows/ 下的窗口都应该被路由到（已知未接线的文件列在 ALLOW_UNREFERENCED）。

命令行传入源码根目录。
"""
import glob
import os
import re
import sys

MAIN = 'Main.qml'
ROUTE = re.compile(
    r'^\s*([A-Za-z_][\w]*)\s*:\s*"(qrc:/qt/qml/Honeycomb/windows/([^"]+))"\s*,?\s*$',
    re.M)
CARD = re.compile(
    r'\{\s*title:\s*I18n\.t\("([\w$]+)"(?:,\s*appSettings\.language)?\)\s*,\s*'
    r'subtitle:\s*I18n\.t\("([\w$]+)"(?:,\s*appSettings\.language)?\)\s*,\s*'
    r'key:\s*"([^"]+)"\s*\}')
IDENT = re.compile(r'^[A-Za-z][A-Za-z0-9]*$')

# 目前每个窗口都必须有入口；如果确实要留一个未接线的窗口，
# 把文件名加进这个集合，并在旁边写清为什么。
ALLOW_UNREFERENCED = set()


def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else os.getcwd()
    main_qml = os.path.join(root, MAIN)
    if not os.path.exists(main_qml):
        print(f'{MAIN} not found under {root}', file=sys.stderr)
        return 1

    source = read(main_qml)
    routes = ROUTE.findall(source)
    cards = CARD.findall(source)
    problems = []

    if not routes:
        problems.append('no window route found in Main.qml; the parser is out of date')
    if not cards:
        problems.append('no tool card found in getToolsData(); the parser is out of date')

    route_map = {}
    for tool_id, url, filename in routes:
        if tool_id in route_map:
            problems.append(f'duplicate route id: {tool_id}')
        route_map[tool_id] = (url, filename)

    card_keys = []
    for title_key, subtitle_key, key in cards:
        card_keys.append(key)

    for key in card_keys:
        if key in route_map:
            continue
        problems.append(f'tool card "{key}" has no window route')

    seen_cards = set()
    for key in card_keys:
        if key in seen_cards:
            problems.append(f'duplicate tool card key: {key}')
        seen_cards.add(key)

    for tool_id, (url, filename) in sorted(route_map.items()):
        if not IDENT.match(tool_id):
            problems.append(f'route id is not an ASCII identifier: {tool_id}')
        target = os.path.join(root, 'windows', filename)
        if not os.path.exists(target):
            problems.append(f'route {tool_id} points at a missing window: {filename}')
        if not url.startswith('qrc:/qt/qml/Honeycomb/windows/'):
            problems.append(f'route {tool_id} uses an unexpected url: {url}')

    unused_routes = sorted(set(route_map) - set(card_keys))
    for tool_id in unused_routes:
        problems.append(f'window route "{tool_id}" is never opened by any tool card')

    routed_files = {filename for _, filename in route_map.values()}
    for path in sorted(glob.glob(os.path.join(root, 'windows', '*.qml'))):
        filename = os.path.basename(path)
        if filename in routed_files or filename in ALLOW_UNREFERENCED:
            continue
        problems.append(f'window is not routed from Main.qml: {filename}')

    if problems:
        print(f'tool routing check failed ({len(problems)} issue(s)):', file=sys.stderr)
        for item in problems:
            print(f'  {item}', file=sys.stderr)
        return 1

    print(f'tool routing OK: {len(cards)} cards -> {len(route_map)} windows')
    return 0


if __name__ == '__main__':
    sys.exit(main())
