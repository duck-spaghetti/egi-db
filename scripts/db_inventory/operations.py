"""Join reviewed API examples to deployed metadata without granting any new authority."""
from collections import defaultdict
import csv
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
TESTS = HERE.parents[1] / 'tests'
TRANSACTIONS = {
    'read': 'Read in the current request. Start a fresh request after authority changes.',
    'write': 'Use `READ COMMITTED`. Commit before advancing the caller’s state.',
    'fence': 'Use `READ COMMITTED`. If the [registry protocol](../../contracts/sources.md) applies, '
             'mark the secondary pending, begin the fence in this transaction and reconcile after commit.',
    'bind': 'Verify once in this transaction. Use `READ COMMITTED` for writes. An editor’s read binding '
            'also writes private request state, so use a writable `REPEATABLE READ` transaction for projections.',
    'snapshot': 'Use one `REPEATABLE READ` transaction per response. Map may use read-only mode. '
                'An editor binds the session in a writable transaction. On `40001` start a new transaction.',
    'backup': 'Use `REPEATABLE READ` after committing the backup handle. Keep the transaction open '
              'until the dump using the same snapshot finishes.',
    'reference': 'One `READ COMMITTED` transaction covers the build, street and civic batches and activation.',
    'load': 'Keep begin, every append and finish in the same `READ COMMITTED` transaction. '
            'Leave both manifest files unchanged until a successful commit.',
}
SENSITIVE = {
    'access': 'Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.',
    'transports': 'Return complete timetable rows through an exact feed and version. Keep loader handles private.',
    'sources': 'Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.',
    'preparation': 'Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.',
    'ai': 'Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.',
    'cards': 'The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.',
    'catalogue': 'Assignments, submissions, decisions and support are private. Public release data still require current policy checks.',
    'geo': 'Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.',
    'taxonomy': 'Review source mappings privately. Expose eligible labels through selected releases.',
    'i18n': 'A candidate text remains private until reviewed, published and selected for the destination.',
}
LIFETIME = {
    'catalogue.visitor_receipts': 'Codes expire 90 days after final closure and are invalidated during recovery.',
    'sources.visitor_uploads': 'Abandoned requests expire after 24 hours. Non-admitted uploads expire 30 days after closure. Admitted evidence follows source policy.',
    'access.request_actors': 'Binding validity ends at transaction completion. Maintenance removes bindings over one day old.',
    'catalogue.submissions': 'Contact access expires after 90 days. The maintenance sweep removes expired details and retains the receipt.',
    'geo.geocoding_cache': 'Reuse only until the stored expiry and only for the exact target. Maintenance removes expired cached results.',
    'ai.jobs': 'Maintenance clears terminal inputs and redaction spans after 30 days. Expired dispatch remains financially uncertain.',
    'ai.budget_reservations': 'Unknown provider outcomes remain reserved until explicit reconciliation.',
    'catalogue.shared_entities': 'A view has no separate retention policy. Its authorized current dependency closure changes with selection.',
    'sources.backup_sets': 'An unexpired set protects its member content. An unfinished set can protect all content.',
    'sources.restore_attempts': 'A recovery lease lasts at most one hour. Completed recovery attempts retain their counts for review.',
    'transports.versions': 'Never commit a staging row. Keep sealed editions available for manifest rollback and recovery.',
}


def operations():
    """Load one hand-written example, retry policy and positive fixture per public entrypoint."""
    with (HERE / 'operations.tsv').open() as stream:
        rows = list(csv.DictReader(stream, delimiter='\t'))
    definitions = {}
    for entry in rows:
        name = 'api.' + entry['name']
        if name in definitions or entry['transaction'] not in TRANSACTIONS:
            raise ValueError(f'Invalid operation metadata for {name}')
        test = TESTS / entry['fixture']
        if not test.is_relative_to(TESTS) or name + '(' not in test.read_text():
            raise ValueError(f'Missing executable fixture for {name}')
        definitions[name] = entry
    return definitions


def sql(name, entry, prepare=False):
    """Render the same parameterized example in Markdown or as a PostgreSQL parse check."""
    arguments = entry['example_arguments']
    if prepare:
        order = {}

        def number(match):
            """Bind one named parameter or keep the quoted fragment intact."""
            if match[1] is None:
                return match[0]  # Quoted string, e.g. a JSON literal containing :true.
            return '$' + str(order.setdefault(match[1], len(order) + 1))

        arguments = re.sub(r"'(?:''|[^'])*'|(?<!:):([a-z][a-z0-9_]*)\b", number, arguments)
    return f'SELECT * FROM {name}({arguments});'


def prepare_examples():
    """Check all examples against installed SQL without providing data or writing application state."""
    for name, entry in operations().items():
        yield 'PREPARE example AS ' + sql(name, entry, True)
        yield 'DEALLOCATE example;'


def boundaries(objects):
    """Trace possible reads and writes through static calls and write triggers. Actual paths vary by branch."""
    data = operations()
    public = {key for key in objects if key.startswith('routine:api.')}
    if {key[8:].split('(')[0] for key in public} != data.keys() or len(public) != len(data):
        raise ValueError('Update operations.tsv for changed API entrypoints')
    triggers = defaultdict(set)
    for name, row in objects.items():
        if name.startswith('trigger:'):
            triggers['table:' + row['parent']].add('routine:' + row['routine'])
    hits = defaultdict(lambda: defaultdict(set))
    for root in public:
        seen = set()
        queue = [root]
        while queue:
            caller = queue.pop()
            if caller in seen:
                continue
            seen.add(caller)
            for how, key, confidence in objects.get(caller, {}).get('links', []):
                if confidence == 'ambiguous':
                    continue
                if how in ('calls', 'dispatches'):
                    queue.append(key)
                if how in ('reads', 'writes') and key.startswith(('table:', 'view:')):
                    hits[root][how].add(key)
                    hits[key][how].add(root)
                    if how == 'writes':
                        queue.extend(triggers.get(key, ()))
    return data, hits


def consumer(row, name, entry):
    """Describe transaction scope and retries separately from the extracted SQL signature."""
    roles = sorted({role for role, right, grant in row['acl'] if right == 'EXECUTE' and role != row['owner']})
    yield from ['', '## Caller contract', '',
                'Connect through ' + ' or '.join(f'`{role}`' for role in roles) + '. '
                'Use the [role matrix](../../roles.md) for identity and scope requirements. '
                'An unauthorized call fails with `42501`.', '', TRANSACTIONS[entry['transaction']]]
    if 'egi_app_editor' in roles and name not in ('api.verify_session', 'api.adapter_baseline'):
        yield 'Editor calls first [verify the session](../../contracts/access.md) in this transaction.'
    yield from ['', entry['retry_and_conditions'], '', '### Example', '',
                '```sql', sql(name, entry), '```', '',
                'Bind the named parameters to the types in the signature above. '
                f'The provider exercises this operation in `tests/{entry["fixture"]}`. '
                'See the [example conventions](../README.md#examples) for request keys and version pins.']
