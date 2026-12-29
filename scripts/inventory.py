"""Generate or check the database reference against a disposable deployment."""
import argparse
from collections import Counter
import json
import sys

from db_inventory.live import ROOT, extract
from db_inventory.model import inventory
from db_inventory.render import render

DOCS = ROOT / 'docs/database'


def differences(directory, files):
    """Report changed identities and stale generated pages without writing."""
    snapshot = directory / 'inventory.json'
    if snapshot.is_file():
        old = json.loads(snapshot.read_text())['objects']
        new = json.loads(files['inventory.json'])['objects']
        for key in sorted(old.keys() | new.keys()):
            if key not in old:
                yield f'added {key}'
            elif key not in new:
                yield f'removed {key}'
            elif old[key] != new[key]:
                fields = sorted(f for f in old[key].keys() | new[key].keys()
                                if old[key].get(f) != new[key].get(f))
                yield f'changed {key} ({", ".join(fields)})'
    for name, contents in files.items():
        path = directory / name
        if not path.is_file() or path.read_bytes() != contents.encode():
            yield f'stale {name}'
    for path in sorted(directory.glob('*.md')):
        if path.name not in files:
            yield f'obsolete page {path.name}'


def run(snapshot, docs, write):
    """Validate reviewed input before updating any generated artifact."""
    rows, boundaries = snapshot
    review = json.loads((docs / 'usage.json').read_text())
    model = inventory(rows, review)
    model['access'] = boundaries
    files = render(model)
    directory = docs / 'inventory'
    if write:
        directory.mkdir(exist_ok=True)
        for name, contents in files.items():
            (directory / name).write_bytes(contents.encode())
    changes = list(differences(directory, files))
    if changes:
        print('\n'.join(changes[:30]), file=sys.stderr)
        print(f'{len(changes)} differences. Review usage.json and regenerate with --write.', file=sys.stderr)
        return 1
    print(len(rows), 'objects', dict(Counter(r['status'] for r in rows)))
    return 0


def main():
    """Require an explicit operation and propagate prerequisite failures."""
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument('--check', action='store_true', help='fail on inventory drift')
    mode.add_argument('--write', action='store_true', help='refresh generated JSON and Markdown')
    args = parser.parse_args()
    try:
        return run(extract(), DOCS, args.write)
    except ValueError as error:
        print(f'Inventory error: {error}', file=sys.stderr)
        return 1


if __name__ == '__main__':
    sys.exit(main())
