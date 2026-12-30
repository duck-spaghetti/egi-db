"""Verify the approved storage disposition and consumer matrix against the built inventory."""
import argparse
import csv
import json
from pathlib import Path
import re
import subprocess

from db_inventory.render import slug, GUIDES
from transition import ROOT, LEGACY, APP, IMPORTER, DEVELOPMENT

PINS = {'app': ('egi_app', APP), 'main': ('egi-importer', IMPORTER), 'dev': ('egi-importer', DEVELOPMENT)}
DOCS = ROOT / 'docs'
CONTRACT = ROOT / 'tests/contract'


def storage(objects):
    """Match every candidate once and every installed table or view to a Markdown disposition."""
    plan = (LEGACY / 'design/baseline-tables.md').read_text()
    candidates = {domain + '.' + table for domain, group in re.findall(
        r'^\| (?:\d{3}|deferred) \| (\w+) \| ([^|]+)', plan, re.M) for table in re.findall(r'`(\w+)`', group)}
    installed = {key.split(':', 1)[1]: key for key in objects if key.startswith(('table:', 'view:'))}
    source = (DOCS / 'transition/storage.md').read_text()
    mapped, extras = source.split('## Additional tables')
    rows = re.findall(r'^\| `([\w.]+)` \| ([^|]+) \| ([^|]+) \| ([^|\n]+) \|$', mapped, re.M)
    if {r[0] for r in rows} != candidates or len(candidates) != len(rows) or len(rows) != 172:
        raise ValueError('Candidate relation coverage changed')
    for candidate, change, disposition, reason in rows:
        names = re.findall(r'\[`([\w.]+)`\]', disposition)
        if candidate == 'api.export_manifests' and change == 'deferred' and not names:
            continue
        if not names or not reason or (candidate in installed and names != [candidate]):
            raise ValueError('Missing disposition of ' + candidate)
        expected = {objects[installed[k]]['changes'][0]['change'][:3] for k in names}
        if set(change.split(', ')) != expected:
            raise ValueError('Wrong first owner of ' + candidate)
    added = set(re.findall(r'^\| \[`([\w.]+)`\]', extras, re.M))
    if added != installed.keys() - candidates:
        raise ValueError('Supporting storage changes need a documented reason')
    for name, key in installed.items():
        link = f'[`{name}`](../database/inventory/{slug(key)})'
        if link not in source:
            raise ValueError('Missing dictionary link for ' + key)
    return len(candidates), len(installed)


def api_row(objects, name):
    """Require one unambiguous deployed SQL identity and build a vault-local link."""
    prefix = 'routine:api.' + name + '('
    key, = [k for k in objects if k.startswith(prefix)]
    return objects[key], f'[`{key[8:]}`](../database/inventory/{slug(key)})'


def verify_fixture(row, objects, workspace):
    """Check exact signatures, inherited fixture roles and adverse SQL examples."""
    name, adverse = row['operation'], row['adverse']
    definition, call = api_row(objects, name)
    _, negative = api_row(objects, adverse)
    role = 'egi_' + row['role']
    if [role, 'EXECUTE', False] not in definition['acl']:
        raise ValueError(f'Unexpected grant for {role} on {name}')
    login, = re.findall(r'CREATE ROLE (\w+) LOGIN IN ROLE ' + role + ';', (CONTRACT / 'actors.sql').read_text())
    path = CONTRACT / (row['fixture'] + '.sql')
    text = path.read_text()
    included = [CONTRACT / dep for dep in re.findall(r'^\\ir ([\w-]+\.sql)', text, re.M)]
    available = text + '\n' + '\n'.join(p.read_text() for p in included)
    if row['positive'] not in text or 'api.' + name + '(' not in text or 'AUTHORIZATION ' + login not in available:
        raise ValueError('Missing positive call in ' + path.name)
    failures = re.findall(r'pg_temp\.expect_error\(([^;]+)\);', text)
    if not any('api.' + adverse + '(' in f and "'" + row['state'] + "'" in f for f in failures):
        raise ValueError('Missing adverse statement in ' + path.name + ' for ' + row['scenario'])
    repo, rev = PINS[row['repo']]
    if workspace:
        for location in row['callers'].split():
            subprocess.run(['git', '-C', workspace / repo, 'cat-file', '-e', rev + ':' + location], check=True)
    return call, negative, role, login, definition['changes'][0]['change']


def matrix(objects, workspace=None):
    """Build the reader's index from reviewed fixture results without inferring test success."""
    with (ROOT / 'tests/consumer-scenarios.csv').open() as stream:
        rows = list(csv.DictReader(stream, delimiter='|'))
    expected = [f'{letter}{i+1}' for letter, count in (('C', 7), ('M', 5), ('I', 6)) for i in range(count)]
    if [row['scenario'] for row in rows] != expected:
        raise ValueError('A consumer scenario is missing or out of order')
    result = [
        '# Consumer scenarios on the canonical database', '',
        '[Home](../README.md) · [Guided example](../workflows/journey.md) · [Decisions](decisions.md) · '
        '[SQL contracts](../contracts/README.md)', '',
        'The test paths are relative to `tests/contract/`. The actor is a real test login. '
        'Each SQL file exercises both successful and rejected commands. Follow a signature '
        'for the inputs, grants and example. The last column records observed provider '
        'outcomes on PostgreSQL 18.3 with PostGIS 3.6.0. The independent final run on a '
        'specific Git revision belongs to the local delivery report.', '',
        'The app and importer still need their own adapters. The ticket references identify '
        'local consumer work. No HTTP, browser, paid-model or live transport test is implied.', '',
        '## Input pins', '']
    result += [f'- `{label}` · `{repo}@{ref}`' for label, (repo, ref) in PINS.items()]
    result += ['', '## Checked pairs', '',
               '| Scenario | Prior callers and pin | Change, login and role | Positive and adverse calls | '
               'Fixture and assertion | Expected result | Observed provider result | Consumer work |',
               '| --- | --- | --- | --- | --- | --- | --- | --- |']
    for row in rows:
        call, negative, role, login, change = verify_fixture(row, objects, workspace)
        guide = GUIDES[change[:3]]
        if row['observed'] != 'pass':
            raise ValueError('Recheck ' + row['scenario'])
        callers = ', '.join(f'`{path}`' for path in row['callers'].split())
        operations = call if call == negative else call + ' · ' + negative
        result.append(f"| {row['scenario']} | `{row['repo']}` · {callers} | "
                      f"[`{change}`](../contracts/{guide}.md) · `{login}` inherits `{role}` | "
                      f"{operations} | `{row['fixture']}.sql` · {row['positive']} | "
                      f"{row['expectation']} Adverse SQLSTATE `{row['state']}`. | "
                      f"{row['observed']} | {row['ticket']} |")
    result += ['', '## Additional connected evidence', '',
               '- `12-journey.sql` starts at evidence acquisition. It keeps two catalogues independent, '
               'adds a third input to an autonomous listing, removes support, records a negative match '
               'and tests a restoration after protection. [Follow the journey](../workflows/journey.md).',
               '- `12-aliases.sql` reconciles retained identities without live supporters and checks two successive replacements through a release.',
               '- `12-automation.sql` exercises selection and independent policy for a second source.',
               '- `12-review-rights.sql` checks cross-input grant loss, closed selections and protected reports.',
               '- `12-terminology.sql` traces an adopted label through linguistic verification and two releases.',
               '- `12-contact-keys.sql` checks a shared identifier on a service and its provider.',
               '- `12-evidence.sql`, `12-readers.sql` and `11-publication.sql` exercise forged links, '
               'restricted sites, review failure, contact suppression, cache invalidation and HSDS references.',
               '- `10-moderation.sql` includes denial, withdrawals, reactivation and stale geocoding. '
               'The reference and translation cases are in the five `05-*.sql` files.',
               '- `13-permissions.sql` checks effective execution on every interface. `coverage.sql` '
               'checks actual executions in the primary and restored databases after the client cases.',
               '- `16-visitors.sql` compares unchanged and replaced values on first correction against '
               'private, foreign, suppressed and public evidence.',
               '- `18-editorial.sql` and `19-lineage.sql` follow an accepted report through detachment, '
               'Map and HSDS reads, reopening and refusal of a different accepted version.',
               '- `20-empty.sql` separates confirmation of an empty field from actual removal. '
               'The direct intake case in `10-moderation.sql` rechecks activation and restoration after detachment.',
               '- `tests/module_lifecycle.py` upgrades historical 018 attributions and 019 empty values through 020, '
               'then verifies automation, receipt replay and fresh restore denials.',
               '- `tests/clients/races.py`, `transport.py` and `recovery.py` cover competing writers, '
               'both SQLite references and independent recovery from an exported snapshot.', '']
    return '\n'.join(result)


def check(write=False, workspace=None):
    """Keep authored outcomes separate from the reproducible generated index."""
    objects = json.loads((DOCS / 'database/inventory/inventory.json').read_text())['objects']
    counts = storage(objects)
    desired = matrix(objects, workspace)
    path = DOCS / 'transition/scenarios.md'
    if write:
        path.write_text(desired)
    elif desired != path.read_text():
        raise ValueError('Review the outcomes and regenerate with scripts/handoff.py --write')
    return counts


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    parser.add_argument('--workspace', type=Path)
    args = parser.parse_args()
    candidates, relations = check(args.write, args.workspace)
    print(candidates, 'candidates', relations, 'relations', 18, 'scenarios')
