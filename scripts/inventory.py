"""Generate or check the database reference against a disposable deployment."""
import argparse
from collections import Counter
import json
import sys

from db_inventory.live import ROOT, extract
from db_inventory.model import inventory
from db_inventory.render import render

DOCS = ROOT / 'docs/database'


def object_differences(directory, current):
    """Compare identities even when a missing review prevents rendering."""
    snapshot = directory / 'inventory.json'
    if not snapshot.is_file():
        return
    old = json.loads(snapshot.read_text())['objects']
    for key in sorted(old.keys() | current.keys()):
        if key not in old:
            yield f'added {key}'
        elif key not in current:
            yield f'removed {key}'
        elif old[key] != current[key]:
            fields = old[key].keys() | current[key].keys()
            if 'status' not in current[key]:
                fields -= {'status', 'reason', 'evidence'}
            changed = sorted(f for f in fields if old[key].get(f) != current[key].get(f))
            if changed:
                yield f'changed {key} ({", ".join(changed)})'


def differences(directory, files):
    """Report changed identities and stale generated pages without writing."""
    yield from object_differences(directory, json.loads(files['inventory.json'])['objects'])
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
    directory = docs / 'inventory'
    try:
        model = inventory(rows, review)
    except ValueError as error:
        # Match the JSON representation of tuples used for links and ACLs.
        current = json.loads(json.dumps({row['id']: row for row in rows}))
        for change in object_differences(directory, current):
            print(change, file=sys.stderr)
        print(error, file=sys.stderr)
        return 1
    model['access'] = boundaries
    files = render(model)
    if write:
        directory.mkdir(exist_ok=True)
        for name, contents in files.items():
            (directory / name).write_bytes(contents.encode())
    changes = list(differences(directory, files))
    if changes:
        print('\n'.join(changes), file=sys.stderr)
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
