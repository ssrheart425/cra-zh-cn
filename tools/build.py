#!/usr/bin/env python3
"""Build a separate Cra 中文版.app from the pinned upstream release (macOS only)."""
import argparse
import json
import os
import platform
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VERSION = '0.1.62-zh.2'
BUNDLE_ID = 'io.github.ssrheart425.cra.zh'


def run(*args, cwd=None, env=None):
    subprocess.run(list(map(str, args)), cwd=cwd, env=env, check=True)


def app_info(app):
    return json.loads(subprocess.check_output([
        '/usr/bin/plutil', '-convert', 'json', '-o', '-', str(app/'Contents/Info.plist')
    ], text=True))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base-app', type=Path, help='Reuse the engine of an installed Cra 0.1.62 (read only)')
    parser.add_argument('--work-dir', type=Path, default=ROOT/'.work/build', help='A new, empty build directory')
    parser.add_argument('--output', type=Path, default=ROOT/'dist/Cra 中文版.app')
    parser.add_argument('--configuration', choices=['debug','release'], default='release')
    args = parser.parse_args()
    if platform.system() != 'Darwin':
        parser.error('Building Cra requires macOS and Xcode 26 or newer.')
    meta = json.loads((ROOT/'upstream.json').read_text())
    work, output = args.work_dir.resolve(), args.output.resolve()
    if work.exists() or output.exists():
        parser.error('The work directory and output must not already exist; choose new paths to preserve existing files.')
    run('xcrun', '--find', 'swiftc')
    base = args.base_app.resolve() if args.base_app else None
    if base:
        info = app_info(base)
        if info.get('CFBundleShortVersionString') != '0.1.62':
            parser.error('--base-app must be exactly Cra 0.1.62; omit it to download the pinned engine.')
        framework = base/'Contents/Frameworks/Cra Framework.framework'
        if not framework.is_dir():
            parser.error('The base app does not contain Cra Framework.framework.')
        run('lipo', framework/'Cra Framework', '-verify_arch', platform.machine())
    work.mkdir(parents=True)
    source = work/'upstream'
    run('git', 'clone', '--depth', '1', '--branch', meta['tag'], meta['upstream'], source)
    commit = subprocess.check_output(['git','rev-parse','HEAD'],cwd=source,text=True).strip()
    if commit != meta['commit']:
        raise SystemExit('Upstream tag differs from the reviewed commit; refusing to apply.')
    run('python3', ROOT/'tools/render.py', '--check')
    run('python3', ROOT/'tools/apply.py', source)
    env = os.environ.copy()
    # Prevent ambient release/install flags from touching an installed app or enabling the upstream feed.
    for key in ['CRA_RELEASE','CRA_ENGINE_TEST','CRA_INSTALL_DIR','CRA_ENGINE_OUT','CRA_ENGINE_FRAMEWORKS','CRA_CEF_DIR']:
        env.pop(key, None)
    env.update(CRA_VERSION=VERSION, CRA_BUNDLE_ID=BUNDLE_ID, CRA_ENGINE='chromium', CRA_ARCH=platform.machine())
    if base:
        engine = work/'engine'
        engine.mkdir()
        (engine/'Cra.app').symlink_to(base, target_is_directory=True)
        env['CRA_ENGINE_OUT'] = str(engine)
    run('bash', source/'scripts/build.sh', args.configuration, env=env)
    output.parent.mkdir(parents=True, exist_ok=True)
    run('ditto', source/'build/Cra.app', output)
    built = app_info(output)
    if built.get('CFBundleIdentifier') != BUNDLE_ID or 'SUFeedURL' in built:
        raise SystemExit('Unexpected app identity/update feed; do not install this output.')
    run('codesign', '--verify', '--deep', '--strict', output)
    print(f'Built: {output}\nOriginal Cra and its data were not modified.')


if __name__ == '__main__':
    main()
