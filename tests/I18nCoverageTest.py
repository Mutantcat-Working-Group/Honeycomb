#!/usr/bin/env python3
"""守卫：QML 界面文案必须走 i18n，且两份语言表必须一致。

五组检查：
1. QML 的 text/title/placeholderText/label 属性里不许有硬编码中文。
2. zh_CN.js 与 en_US.js 的 key 集合必须完全相同。
3. 单份语言表内不许有重复 key（JS 对象后写覆盖先写，会造成文案串窗口）。
4. en_US.js 的值里不许残留中文，且 QML 引用的 key 必须已定义。
5. 语言名一类的自称（endonym）或有意不翻译的字符串，用行尾 `i18n-ignore` 显式豁免。
6. 不许用 qsTr() 包中文字面量：项目没有加载 QTranslator，qsTr 只会原样返回中文。
7. I18n.t("key") 必须带第二个实参 appSettings.language：QML 只有读到可观察属性
   才会把绑定登记成依赖，缺了它，切换语言后已打开的窗口不会刷新。

检查 1 不再要求属性出现在行首：`Text { text: "中文" }` 这种单行 QML、
`{ label: "预设" }` 这种 JSON 式数据表同样属于用户可见文案，之前会被漏掉。
纯图标（✔ ← 🔗）没有中文，天然不会被命中。
命令行传入源码根目录。
"""
import glob
import os
import re
import sys

CJK = re.compile(r'[\u4e00-\u9fff]')
UI_PROP = re.compile(r'(?<![A-Za-z0-9_])(placeholderText|text|title|label)\s*:')
I18N_CALL = 'I18n.t('
IGNORE_MARK = 'i18n-ignore'
KEY_LINE = re.compile(r'^\s{4,}([A-Za-z_$][\w$]*)\s*:\s*"((?:[^"\\]|\\.)*)"', re.M)
KEY_USAGE = re.compile(r'I18n\.t\(\s*["\']([^"\']+)["\']')


def read(path):
    with open(path, encoding='utf-8') as handle:
        return handle.read()


def qml_sources(root):
    files = sorted(glob.glob(os.path.join(root, 'windows', '*.qml')))
    main = os.path.join(root, 'Main.qml')
    if os.path.exists(main):
        files.append(main)
    return files


def strip_comment(line):
    """去掉行尾注释，但保留字符串里的 //（例如 https://）。"""
    out = []
    quote = None
    index = 0
    while index < len(line):
        char = line[index]
        if quote:
            out.append(char)
            if char == '\\' and index + 1 < len(line):
                out.append(line[index + 1])
                index += 2
                continue
            if char == quote:
                quote = None
            index += 1
            continue
        if char in '"\'':
            quote = char
            out.append(char)
            index += 1
            continue
        if char == '/' and line.startswith('//', index):
            break
        out.append(char)
        index += 1
    return ''.join(out)


def scan_hardcoded(root):
    violations = []
    files = qml_sources(root)
    for path in files:
        rel = os.path.relpath(path, root)
        for lineno, line in enumerate(read(path).splitlines(), 1):
            if IGNORE_MARK in line:
                continue
            code = strip_comment(line)
            if I18N_CALL in code:
                continue
            if not UI_PROP.search(code):
                continue
            if not CJK.search(code):
                continue
            violations.append(f'{rel}:{lineno}: {line.strip()}')
    return violations


def scan_fake_translation(root):
    """qsTr() 只在加载了 QTranslator 时才有译文，这里没有，属于假翻译。"""
    violations = []
    for path in qml_sources(root):
        rel = os.path.relpath(path, root)
        for lineno, line in enumerate(read(path).splitlines(), 1):
            if IGNORE_MARK in line:
                continue
            code = strip_comment(line)
            if not re.search(r'qsTr\s*\(', code):
                continue
            if not CJK.search(code):
                continue
            violations.append(f'{rel}:{lineno}: {line.strip()}')
    return violations


def scan_unreactive_calls(root):
    """I18n.t 只有一个人参时，绑定不会随语言切换重算。"""
    violations = []
    pattern = re.compile(
        r'I18n\.t\(\s*("(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)*\')\s*\)')
    for path in qml_sources(root):
        rel = os.path.relpath(path, root)
        for lineno, line in enumerate(read(path).splitlines(), 1):
            if IGNORE_MARK in line:
                continue
            code = strip_comment(line)
            match = pattern.search(code)
            if match:
                violations.append(f'{rel}:{lineno}: {match.group(0)}')
    return violations


def scan_locales(root):
    tables = {}
    for lang in ('zh_CN', 'en_US'):
        path = os.path.join(root, 'i18n', f'{lang}.js')
        entries = KEY_LINE.findall(read(path))
        keys = [key for key, _ in entries]
        tables[lang] = (keys, dict(entries))
    return tables


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else os.getcwd()
    problems = []

    hardcoded = scan_hardcoded(root)
    if hardcoded:
        problems.append(f'Untranslated UI strings ({len(hardcoded)}):')
        problems.extend(f'  {item}' for item in hardcoded)

    fake = scan_fake_translation(root)
    if fake:
        problems.append(f'Chinese wrapped in qsTr() ({len(fake)}); use I18n.t() instead:')
        problems.extend(f'  {item}' for item in fake)

    unreactive = scan_unreactive_calls(root)
    if unreactive:
        problems.append(
            f'I18n.t() calls without a language argument ({len(unreactive)}); '
            'pass appSettings.language so bindings refresh on language switch:')
        problems.extend(f'  {item}' for item in unreactive)

    tables = scan_locales(root)
    zh_keys, zh_values = tables['zh_CN']
    en_keys, en_values = tables['en_US']

    for lang, keys in (('zh_CN', zh_keys), ('en_US', en_keys)):
        seen = set()
        dups = sorted({key for key in keys if key in seen or seen.add(key)})
        if dups:
            problems.append(f'{lang}.js has duplicated keys: {", ".join(dups)}')

    only_zh = sorted(set(zh_keys) - set(en_keys))
    only_en = sorted(set(en_keys) - set(zh_keys))
    if only_zh:
        problems.append(f'Keys missing from en_US.js: {", ".join(only_zh)}')
    if only_en:
        problems.append(f'Keys missing from zh_CN.js: {", ".join(only_en)}')

    cjk_values = sorted(key for key, value in en_values.items() if CJK.search(value))
    if cjk_values:
        problems.append(f'en_US.js values still contain Chinese: {", ".join(cjk_values)}')

    sources = qml_sources(root)
    used = set()
    for source in sources:
        used.update(KEY_USAGE.findall(read(source)))
    dangling = sorted(used - set(zh_keys))
    if dangling:
        problems.append(f'QML references undefined i18n keys: {", ".join(dangling)}')

    # 没人引用的 key 只会让后来者猜哪份才是真的，发现就删掉。
    unused = sorted(set(zh_keys) - used)
    if unused:
        problems.append(f'Unused i18n keys ({len(unused)}, remove them): {", ".join(unused)}')

    if problems:
        print(f'i18n check failed ({len(problems)} issue(s)):', file=sys.stderr)
        for item in problems:
            print(f'  {item}', file=sys.stderr)
        return 1

    print(f'i18n OK: {len(zh_keys)} keys, zh/en aligned, no hardcoded Chinese in UI properties')
    return 0


if __name__ == '__main__':
    sys.exit(main())
