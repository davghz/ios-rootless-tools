"""Merge matching slice trees, then sign and audit every executable."""
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys


def output(*args):
    return subprocess.check_output(args, text=True)


def require(ok, reason):
    if not ok:
        raise SystemExit(reason)


def macho(path):
    with path.open('rb') as stream:
        return stream.read(4) in (b'\xcf\xfa\xed\xfe', b'\xca\xfe\xba\xbe', b'\xca\xfe\xba\xbf')


def inventory(root):
    return {p.relative_to(root): os.readlink(p) if p.is_symlink() else p.is_dir()
            for p in root.rglob('*')}


def merge(dest, *stages):
    stages = list(map(Path, stages))
    tree = inventory(stages[0])
    for stage in stages[1:]:
        require(inventory(stage) == tree, f'Different staging layout in {stage}')
    if dest.exists():
        shutil.rmtree(dest)
    shutil.copytree(stages[0], dest, symlinks=True)
    for rel, kind in tree.items():
        if kind is not False:
            continue
        files = [s / rel for s in stages]
        if macho(files[0]):
            for s, f in zip(stages, files):
                require(output('lipo', '-archs', f).strip() == s.parent.name,
                        f'Wrong architecture in {f}')
            if len(files) > 1:
                subprocess.run(['lipo', '-create', *files, '-output', dest / rel], check=True)
        else:
            require(all(f.read_bytes() == files[0].read_bytes() for f in files[1:]),
                    f'Architecture-dependent data in {rel}')


def unavailable(sdk):
    # Best effort for C prototypes, including configure probes with no headers.
    cache = Path('build') / (Path(sdk).name + '.deny')
    if not cache.exists():
        names = {'strchrnul'}
        late = re.compile(r'(?:__IOS_AVAILABLE|ios)\s*\(\s*(?:1[6-9]|[2-9]\d)\.')
        for header in (Path(sdk) / 'usr/include').rglob('*.h'):
            src = header.read_text(errors='ignore')
            if not late.search(src):
                continue
            src = re.sub(r'/\*.*?\*/|//[^\n]*', '', src, flags=re.S)
            for decl in src.split(';'):
                if late.search(decl):
                    names.update(re.findall(r'\b([a-z][a-z0-9_]+)\s*\(', decl))
        names.difference_update({'ios', 'macos', 'tvos', 'watchos', 'defined'})
        tmp = cache.with_suffix(f'.{os.getpid()}')
        tmp.write_text('\n'.join(sorted(names)))
        tmp.replace(cache)
    return {'_' + n for n in cache.read_text().splitlines()}


def sign(dest, entitlements, sdk, depends):
    deny = unavailable(sdk)
    count = 0
    for path in dest.rglob('*'):
        if path.is_symlink() or not path.is_file():
            continue
        require(path.relative_to(dest).parts[:2] == ('var', 'jb'), f'Outside /var/jb: {path}')
        if not macho(path):
            continue
        count += 1
        subprocess.run(['xcrun', 'strip', '-x', path], check=True)
        subprocess.run(['ldid', '-S' + entitlements, path], check=True)
        require(b'/Users/' not in path.read_bytes(), f'Host path in {path}')
        for arch in output('lipo', '-archs', path).split():
            build = output('xcrun', 'vtool', '-arch', arch, '-show-build', path)
            require('platform IOS' in build and re.search(r'minos 15\.0$', build, re.M),
                    f'Wrong platform or deployment target: {build}')
            cmds = output('otool', '-arch', arch, '-l', path)
            require('LC_RPATH' not in cmds and 'LC_CODE_SIGNATURE' in cmds, f'Bad load commands in {path}')
            for line in output('otool', '-arch', arch, '-L', path).splitlines()[1:]:
                lib = line.strip().split(' (')[0]
                allowed = lib.startswith(('/usr/lib/', '/System/Library/Frameworks/'))
                if 'libiosexec1 (>= 1.3.1)' in depends:
                    allowed |= lib == '/var/jb/usr/lib/libiosexec.1.dylib'
                require(allowed, f'Unexpected dependency {lib} in {path}')
            imports = output('xcrun', 'dyld_info', '-arch', arch, '-imports', path)
            for line in imports.splitlines():
                if '0x' not in line:
                    continue
                symbol = line.split()[1]
                # LibreSSL defines this weak hook internally.
                local = symbol == '___explicit_bzero_hook' and '<weak-def-coalesce>' in line
                require(symbol not in deny and ('weak' not in line.lower() or local),
                        f'Check iOS 15 availability in {path}: {line}')
            print(f'Checked {path.name} ({arch})')
    require(count, 'No Mach-O binaries staged')


if __name__ == '__main__':
    action, directory, *args = sys.argv[1:]
    {'merge': merge, 'sign': sign}[action](Path(directory), *args)
