"""Plan a one-way r0.22 rehearsal from already screened, decoded records. No database or file I/O."""
from collections import Counter
import json
from uuid import NAMESPACE_URL, uuid5


def identifier(*parts):
    """Keep the original opaque keys distinct even when they contain separators."""
    encoded = json.dumps(parts, ensure_ascii=False, separators=(',', ':'), allow_nan=False)
    return str(uuid5(NAMESPACE_URL, 'egi:r0.22:rehearsal:' + encoded))


def string(value, limit=1024):
    """Accept bounded nonempty PostgreSQL text and preserve the original spelling."""
    return isinstance(value, str) and value.strip() != '' and '\0' not in value and len(value) <= limit


def number(value, lower=1):
    """Require a bounded ordinal or revision, excluding booleans."""
    return type(value) is int and lower <= value < 2 ** 63


def from_preparation(preparation, history):
    """Reconcile the current private body with its own supporting history before inspecting rows."""
    key = preparation['id']
    current = preparation['body']
    if (not string(key) or not isinstance(current, dict) or current.get('id') != key
            or not number(current.get('rev')) or current.get('trashed') or current.get('pending')):
        raise ValueError('Unavailable preparation')
    ordinals = set()
    matched = []
    for event in history:
        ordinal = event['ordinal']
        if (event['id'] != key or not number(ordinal) or ordinal in ordinals
                or not number(event['rev']) or event['rev'] > current['rev']
                or event['body'].get('id') != key or event['body'].get('rev') != event['rev']):
            raise ValueError('Inconsistent preparation history')
        ordinals.add(ordinal)
        if event['rev'] == current['rev']:
            if event['body'] != current:
                raise ValueError('Conflicting current body')
            matched.append(ordinal)
    return plan(['preparation', key], current['rows'],
                {'preparation': key, 'revision': current['rev'], 'history': sorted(matched)})


def from_snapshot(catalogue, release, pin, *, preparation_missing):
    """Use only the explicitly pinned public snapshot when no preparation is available."""
    key = catalogue['id']
    version = catalogue['public_version']
    if (preparation_missing is not True or not string(key) or not number(version)
            or catalogue.get('active') is not True or not number(pin.get('high'), 0)
            or any(item.get('id') != key or not number(item.get('version'))
                   or item['version'] != version for item in (release, pin))):
        raise ValueError('No matching public snapshot and history pin')
    return plan(['snapshot', key, version], release['items'],
                {'catalogue': key, 'version': version, 'high': pin['high']})


def disposition(row, counts):
    """Classify a row before copying any text. Ambiguous source identities require human review."""
    if not isinstance(row, dict) or not string(row.get('key')) or not string(row.get('name')):
        return 'rejected', 'invalid'
    if row.get('protected') or row.get('trashed'):
        return 'rejected', 'withheld'
    if any(row.get(k) is not None and row[k] != '' and not string(row[k], 8192)
           for k in ('organization', 'place', 'description', 'mode')):
        return 'rejected', 'invalid_text'
    if (counts[row['key']] != 1 or row.get('merged') or row.get('collision') or row.get('copy')
            or row.get('state') in ('duplicate', 'pending', 'suspended')):
        return 'ambiguous', 'review_identity'
    return 'accepted', 'partial'


def plan(scope, rows, context):
    """Return counts and stable parameters for a single all-or-nothing private save."""
    if not isinstance(rows, list) or len(rows) > 1000:
        raise ValueError('Expected at most 1000 rows')
    keys = Counter(r['key'] for r in rows if isinstance(r, dict) and string(r.get('key')))
    report = dict(accepted=0, ambiguous=0, rejected=0)
    reasons = Counter()
    accepted = []
    for row in rows:
        status, reason = disposition(row, keys)
        report[status] += 1
        reasons[reason] += 1
        if status != 'accepted':
            continue
        hints = {k: row[k] for k in ('organization', 'place', 'mode') if row.get(k)}
        legacy = dict(context, key=row['key'], hints=hints)
        body = {'name': row['name'], 'extensions': {'legacy': legacy}}
        if row.get('description'):
            body['description'] = row['description']
        accepted.append({'key': identifier('item', *scope, row['key']), 'expected': None,
                         'kind': 'service', 'state': 'partial', 'body': body})
    accepted.sort(key=lambda row: row['key'])
    return {'counts': report, 'reasons': dict(reasons), 'rows': accepted,
            'create_request': identifier('create', *scope), 'save_request': identifier('save', *scope)}
