#!/usr/bin/env python3
"""Apply the reviewed, version-pinned catalog to a clean upstream checkout.

Translations use recorded Swift AST byte ranges. Integration and optional UI features
use separately reviewed exact patches. All upstream targets are verified before writing.
"""
import argparse
import hashlib
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE_MAP = defaultdict(list)


def load_catalog():
    return json.loads((ROOT / 'translations/zh-Hans.json').read_text())


def validate_entry(row):
    numbers = re.findall(r'⟦(\d+)⟧', row['translation'])
    expected = set(map(str, range(len(row['expressions']))))
    omitted = row.get('omittedEnglishGrammar', {})
    if set(numbers) | set(omitted) != expected or len(numbers) != len(set(numbers)):
        raise ValueError(f"Placeholder mismatch: {row['path']}:{row['line']}")
    for index, expression in omitted.items():
        if expression != row['expressions'][int(index)] or not re.fullmatch(
            r'\\\([^\n]* \? "(?:s|es|space|spaces|tab|tabs|has|have|its|their|it uses|they use|)" : "(?:s|es|space|spaces|tab|tabs|has|have|its|their|it uses|they use|)"\)', expression
        ):
            raise ValueError(f'Unsafe grammatical omission: {expression}')
    if row['opening'] != '"' or row['closing'] != '"':
        raise ValueError('Only regular single-line Swift literals are supported')
    # New source fragments must be literal content; all original interpolation is supplied below.
    if '"' in row['translation'].replace('\\"', '') or '\\(' in row['translation'] or '\n' in row['translation']:
        raise ValueError(f'Unescaped Swift literal: {row["translation"]}')


def rewrite(data, entries):
    """Preserve nested interpolations; choose a branch before evaluating any value."""
    for row in entries:
        validate_entry(row)
        if data[row['start']:row['end']].decode() != row['source']:
            raise ValueError(f'Source mismatch: {row["path"]}:{row["line"]}')
    ordered = sorted(entries, key=lambda r: (r['start'], -r['end']))

    def region(start, end, candidates):
        out = []; cursor = start
        for r in candidates:
            a, b = r['start'], r['end']
            if a < cursor or b > end:
                continue  # This node is handled by its containing interpolation.
            out.append(data[cursor:a].decode())
            zh = r['translation']
            for i, (x, y) in enumerate(r['expressionRanges']):
                expression = region(x, y, [c for c in ordered if x <= c['start'] and c['end'] <= y])
                zh = zh.replace(f'⟦{i}⟧', expression)
            localized = f'(CraL10n.isChinese ? "{zh}" : {r["source"]})'
            out.append(localized)
            SOURCE_MAP[r["path"]].append([localized, r["source"]])
            cursor = b
        out.append(data[cursor:end].decode())
        return ''.join(out)
    return region(0, len(data), ordered).encode()


def prepare(source):
    meta = json.loads((ROOT / 'upstream.json').read_text())
    catalog = load_catalog()
    grouped = defaultdict(list)
    for entry in catalog:
        grouped[entry['path']].append(entry)
    pending = {}
    for path, digest in meta['files'].items():
        target = source / path
        if target.is_symlink():
            raise ValueError(f'Source must not be a symlink: {path}')
        data = target.read_bytes()
        if hashlib.sha256(data).hexdigest() != digest:
            raise ValueError(f'Unsupported or modified source: {path}. Use clean {meta["tag"]}.')
        if path in grouped:
            pending[path] = rewrite(data, grouped[path])
    return pending


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('--check', action='store_true', help='Validate without writing')
    args = parser.parse_args()
    pending = prepare(args.source.resolve())
    upstream_files = json.loads((ROOT / 'upstream.json').read_text())['files']
    # Integration modifications are small, separately reviewed exact patches.
    patch_files = [ROOT / 'translations/integration.json', *sorted((ROOT / 'features').glob('*.json'))]
    for patch_file in patch_files:
        for path, edits in json.loads(patch_file.read_text()).items():
            if path not in upstream_files:
                raise ValueError(f'Patch target lacks an upstream digest: {path}')
            data = pending.get(path, (args.source / path).read_bytes()).decode()
            for edit in edits:
                if data.count(edit['before']) != 1:
                    raise ValueError(f'Patch anchor must occur exactly once: {path}: {edit["before"][:60]}')
                data = data.replace(edit['before'], edit['after'], 1)
            pending[path] = data.encode()
    pending['scripts/cra-zh-source-map.json'] = json.dumps({
        path: sorted(set(map(tuple, pairs)), key=lambda pair: -len(pair[0]))
        for path, pairs in SOURCE_MAP.items()
    }, ensure_ascii=False).encode()
    for overlay in (ROOT / 'overlay').rglob('*'):
        if overlay.is_file() and (args.source / overlay.relative_to(ROOT / 'overlay')).exists():
            raise ValueError(f'Overlay target already exists: {overlay}')
    if not args.check:
        for path, data in pending.items():
            (args.source / path).write_bytes(data)
        for path in (ROOT / 'overlay').rglob('*'):
            if path.is_file():
                target = args.source / path.relative_to(ROOT / 'overlay')
                if target.exists():
                    raise ValueError(f'Overlay target already exists: {target}')
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(path.read_bytes())
    print(f'{"Validated" if args.check else "Applied"} {len(load_catalog())} localized expressions in {len(pending)} files.')


if __name__ == '__main__':
    main()
