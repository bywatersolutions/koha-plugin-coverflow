#!/usr/bin/env python3
"""Resolve release inputs and verify the CoverFlow KPZ before testing it."""

import argparse
import json
from pathlib import Path, PurePosixPath
import re
import stat
import subprocess
from zipfile import ZipFile


MODULE = 'Koha/Plugin/Com/ByWaterSolutions/CoverFlow.pm'
BUNDLE = MODULE.removesuffix('.pm')
KOHA_REPO = 'https://github.com/Koha-Community/Koha.git'


def minimum_version(source):
    declarations = re.findall(r'(?m)^\s*minimum_version\s*=>[^\r\n]*', source)
    if len(declarations) != 1:
        raise ValueError('Expected exactly one minimum_version declaration')
    match = re.fullmatch(r'''\s*minimum_version\s*=>\s*(['"])(\d{2}\.\d{2})\1\s*,\s*''', declarations[0])
    if not match:
        raise ValueError('Expected an explicit Koha minimum_version (YY.MM)')
    return match.group(2)


def package_version(ref):
    if not ref.startswith('refs/tags/'):
        return '0.0.1'  # A disposable CI build, never a published release.
    match = re.fullmatch(r'refs/tags/v([0-9]+(?:\.[0-9]+){2,3})', ref)
    if not match:
        raise ValueError(f'Unsupported release tag: {ref}')
    return match.group(1)


def test_matrix(refs, minimum):
    branches = set()
    for line in refs.splitlines():
        _, _, ref = line.partition('\t')
        if ref.startswith('refs/heads/'):
            branches.add(ref.removeprefix('refs/heads/'))
    if 'main' not in branches or f'{minimum}.x' not in branches:
        raise ValueError(f'Koha main or declared minimum {minimum}.x is missing')

    releases = sorted((b[:-2] for b in branches if re.fullmatch(r'\d{2}\.\d{2}\.x', b)), reverse=True)
    # Always cover the declared minimum, even after it falls out of oldstable.
    # Do not silently test an unsupported series or duplicate a matrix leg.
    series = sorted({minimum, *(v for v in releases[:2] if v >= minimum)})
    return {'include': [{'branch': f'{v}.x', 'image': v} for v in series]
                       + [{'branch': 'main', 'image': 'main'}]}


def expected_files():
    tracked = subprocess.check_output(['git', 'ls-files', '-z', '--', 'Koha']).decode('utf-8')
    files = set(tracked.rstrip('\0').split('\0'))
    if MODULE not in files:
        raise ValueError('Plugin module is not tracked')
    for doc in ('README.md', 'CHANGELOG.md'):
        if Path(doc).is_file():
            files.add(f'{BUNDLE}/{doc}')
    return files


def verify_package(filename, expected, minimum):
    with ZipFile(filename) as kpz:
        corrupt = kpz.testzip()
        if corrupt is not None:
            raise ValueError(f'Corrupt KPZ entry: {corrupt}')
        entries = {}
        seen = set()
        for entry in kpz.infolist():
            name = entry.filename.removeprefix('./').rstrip('/')
            path = PurePosixPath(name)
            if (not name or name != str(path) or path.is_absolute()
                    or '..' in path.parts or '\\' in name or path.parts[0] != 'Koha'):
                raise ValueError(f'Unexpected KPZ path: {entry.filename}')
            if name in seen:
                raise ValueError(f'Duplicate KPZ entry: {name}')
            seen.add(name)
            mode = entry.external_attr >> 16
            if stat.S_IFMT(mode) not in (0, stat.S_IFDIR, stat.S_IFREG):
                raise ValueError(f'Unsupported KPZ entry type: {name}')
            if not entry.is_dir():
                entries[name] = entry

        missing = expected - entries.keys()
        extra = entries.keys() - expected
        if missing or extra:
            raise ValueError(f'KPZ contents differ from source: missing={sorted(missing)}, extra={sorted(extra)}')
        source = kpz.read(entries[MODULE]).decode('utf-8')
        if minimum_version(source) != minimum:
            raise ValueError('Packaged minimum_version differs from source')
        for name in ('openapi.json', 'staticapi.json'):
            json.loads(kpz.read(entries[f'{BUNDLE}/{name}']))
    print(f'Verified {len(entries)} packaged files; minimum Koha {minimum}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest='command', required=True)
    plan = commands.add_parser('plan')
    plan.add_argument('ref')
    plan.add_argument('repository')
    verify = commands.add_parser('verify')
    verify.add_argument('filename')
    verify.add_argument('minimum')
    args = parser.parse_args()

    if args.command == 'plan':
        version = package_version(args.ref)
        minimum = minimum_version(Path(MODULE).read_text(encoding='utf-8'))
        refs = subprocess.check_output(['git', 'ls-remote', '--heads', KOHA_REPO,
                                        'refs/heads/main', 'refs/heads/*.x'], text=True)
        matrix = test_matrix(refs, minimum)
        print(f'github_repo={args.repository.split("/", 1)[1]}')
        print(f'tag_version={version}')
        print(f'minimum_version={minimum}')
        print(f'matrix={json.dumps(matrix, separators=(",", ":"))}')
    else:
        verify_package(args.filename, expected_files(), args.minimum)


if __name__ == '__main__':
    main()
