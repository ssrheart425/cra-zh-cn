#!/usr/bin/env python3
"""Regenerate CraL10n's lookup table from the reviewed catalogs."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def generated():
    table = json.loads((ROOT/'translations/static.json').read_text())
    for row in json.loads((ROOT/'translations/zh-Hans.json').read_text()):
        def normalized(value):
            value = re.sub(r'⟦\d+⟧', '…', value).replace('\\n', ' ').replace('\\"', '"')
            return re.sub(r'\s+', ' ', value).strip()
        en, zh = normalized(row['text']), normalized(row['translation'])
        if en and '\\' not in en:
            table.setdefault(en, zh)
    target = ROOT/'overlay/Packages/CraCore/Sources/CraCore/CraL10n.swift'
    marker = '    private static let translations: [String: String] = [\n'
    header = target.read_text().split(marker)[0] + marker
    quote = lambda value: json.dumps(value, ensure_ascii=False)
    result = header + '\n'.join('        '+quote(k)+': '+quote(v)+',' for k,v in sorted(table.items())) + '\n    ]\n}\n'
    return target, result


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    target, result = generated()
    if args.check:
        if target.read_text() != result:
            raise SystemExit('Lookup table is stale; run python3 tools/render.py')
    else:
        target.write_text(result)
    print('Localization lookup table is current.')
