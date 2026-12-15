#!/usr/bin/env python3
"""Assemble the ordered source fragments without changing bytes or runtime scope."""
import argparse
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'game-src'

def assemble():
    config = json.loads((SOURCE / 'manifest.json').read_text(encoding='utf-8'))
    if config['format'] != 1 or config['output'] != 'app/src/main/assets/index.html':
        raise ValueError('Unsupported source manifest')
    parts = config['parts']
    if not parts or len(parts) != len(set(parts)):
        raise ValueError('Missing or duplicate fragments')
    paths = [(SOURCE / p).resolve() for p in parts]
    if any(not p.is_relative_to(SOURCE.resolve()) for p in paths):
        raise ValueError('Source path escapes game-src')
    registered = set(paths)
    actual = {p.resolve() for p in (SOURCE / 'parts').iterdir() if p.is_file()}
    if registered != actual:
        raise ValueError('Unregistered or missing source fragments')
    return ROOT / config['output'], b''.join(p.read_bytes() for p in paths)

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='Fail if generated HTML differs')
    args = parser.parse_args()
    output, data = assemble()
    if args.check:
        if not output.is_file() or output.read_bytes() != data:
            raise SystemExit('Generated index.html differs. Run python3 scripts/build_game.py and commit both sources and output.')
    else:
        output.write_bytes(data)
    print(f'Game bundle OK: {len(data)} bytes; SHA-256 {hashlib.sha256(data).hexdigest()}')
