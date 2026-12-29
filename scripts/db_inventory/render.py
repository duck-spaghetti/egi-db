"""Render deterministic, linked inventory pages and a machine-readable snapshot."""
from collections import Counter, defaultdict
from hashlib import sha256
import json

CONTRACTS = {
    'data': 'operations directory preparation-sites',
    'governance': 'operations sync directory',
    'api': 'directory sync', 'audit': 'operations',
    'sources': 'sync operations', 'taxonomy': 'directory', 'i18n': 'directory',
    'geo': 'operations geographic-reviews', 'access': 'access',
    'address_catalog': 'address-catalogue', 'community': 'community-workspace',
    'editorial': 'editorial community-acceptance geographic-reviews catalogue-reads '
                 'map-projections map-field-evidence contextual-map-reports preparation-library',
    'preparation': 'preparations preparation-sites preparation-jobs workbench-plans '
                   'edition-receipts worksheet-edits archive-flows',
    'evidence_archive': 'object-archive archive-flows archive-storage',
    '_shared': 'README access sync'
}


def anchor(key):
    """Make stable, punctuation-independent anchors including overloaded arguments."""
    return 'obj-' + sha256(key.encode()).hexdigest()[:16]


def link(objects, key):
    """Link application identities while leaving external references as text."""
    if key not in objects:
        return f'`{key}`'
    return f'[`{key}`]({objects[key]["schema"]}.md#{anchor(key)})'


def access(row):
    """Distinguish direct privileges, grant options and inherited role rights."""
    by_role = defaultdict(list)
    for role, right, grant in row.get('acl', []):
        by_role[role].append(right + ('*' if grant else ''))
    for role, right, via in row.get('inherited', []):
        by_role[f'{role} via {via}'].append(right)
    return ' · '.join(f'{name} {", ".join(rights)}' for name, rights in by_role.items())


def describe(row, objects):
    """Keep member detail beside its parent and avoid repeating the raw JSON."""
    key = row['id']
    kind, name = key.split(':', 1)
    changes = row['changes']
    trail = ' → '.join(f'[{c["change"]}](../../../deploy/{c["change"]}.sql)' for c in changes)
    yield f'<a id="{anchor(key)}"></a>'
    yield ''
    if kind in ('index', 'constraint', 'trigger'):
        definition = ' '.join(row['definition'].splitlines())
        yield f'- `{name.split(".")[-1]}` · `{definition}` · {trail}'
        if 'cardinality' in row:
            yield '  - ' + row['cardinality'] + ' · ' + link(objects, 'table:' + row['references'])
        if 'routine' in row:
            yield '  - ' + link(objects, 'routine:' + row['routine'])
        return
    yield f'### {kind} `{name}`'
    yield ''
    if 'evidence' in row:
        refs = [f'{src} {mode} `{where}`' for src, modes in row['evidence'].items()
                for mode, where in modes.items()]
        yield '**active** · ' + ' · '.join(refs)
    else:
        yield f'**{row["status"]}** · {row["reason"]}'
    yield ''
    yield trail
    if 'arguments' in row:
        yield ''
        security = 'definer' if row['definer'] else 'invoker'
        yield f'`({row["arguments"]}) → {row.get("result", "void")}`'
        yield ''
        yield f'{row["language"]} · {security} · `{", ".join(row.get("settings", [])) or "session defaults"}`'
    if 'options' in row:
        yield from ['', 'View options · ' + ', '.join(f'`{option}`' for option in row['options'])]
    if 'labels' in row:
        yield from ['', 'Enum labels · ' + ', '.join(f'`{label}`' for label in row['labels'])]
    if 'definition' in row:
        yield from ['', '```sql', row['definition'], '```']
    if kind == 'role':
        yield ''
        yield 'Login ' + str(row['login']) + ' · superuser ' + str(row['superuser'])
    if 'acl' in row:
        yield ''
        yield 'Owner `' + row['owner'] + '` · ' + (access(row) or 'No additional grants')
    if 'columns' in row:
        yield from ['', '| Column | Type | Nulls | Expression or identity |',
                    '| --- | --- | --- | --- |']
        for field in row['columns']:
            expr = field.get('expression', '').replace('|', '&#124;').replace('\n', ' ')
            if field['identity']:
                expr = 'identity ' + ('always' if field['identity'] == 'a' else 'by default')
            if field['generated']:
                expr = 'generated ' + expr
            nulls = 'yes' if field['nullable'] else 'no'
            yield f'| `{field["name"]}` | `{field["type"]}` | {nulls} | {expr} |'
    groups = defaultdict(list)
    for how, target, confidence in row['links']:
        groups[how, confidence].append(link(objects, target))
    for (how, confidence), targets in groups.items():
        yield ''
        yield f'{how.capitalize()} ({confidence}) · ' + ', '.join(targets)


def render(model):
    """Generate an index, domain pages and JSON from the same ordered facts."""
    objects = model['objects']
    domains = defaultdict(list)
    children = defaultdict(list)
    kinds = Counter()
    for key, row in objects.items():
        kinds[key.split(':')[0]] += 1
        domains[row['schema']].append(key)
        if 'parent' in row:
            children[row['parent']].append(key)

    intro = ['# Database inventory', '', 'Generated from the complete plan on a fresh PostgreSQL cluster.',
             'See the [reading guide](../README.md), [usage evidence](../usage.json) and [JSON](inventory.json).',
             '', f'**{len(objects)} objects** · ' + ' · '.join(f'{s} {n}' for s, n in model['totals'].items()),
             '', '| Domain | ' + ' | '.join(kinds) + ' |', '| --- |' + ' ---: |' * len(kinds)]
    files = {}
    for schema, keys in sorted(domains.items()):
        counts = Counter(k.split(':')[0] for k in keys)
        intro.append(f'| [{schema}]({schema}.md) | ' + ' | '.join(str(counts[k]) for k in kinds) + ' |')
        contracts = CONTRACTS.get(schema, 'README').split()
        refs = ' · '.join(f'[{c}](../../contracts/{c}.md)' for c in contracts)
        page = [f'# {schema}', '', '[Inventory](README.md) · ' + refs, '',
                'Indexes, constraints and triggers support their parent unless explicitly classified otherwise.',
                'See [object index](objects.md) for all classifications.', '']
        for key in keys:
            if 'parent' in objects[key]:
                continue
            page.extend(describe(objects[key], objects))
            page.append('')
            if key.startswith(('table:', 'view:', 'materialized-view:')):
                for child in children[key.split(':', 1)[1]]:
                    page.extend(describe(objects[child], objects))
                    page.append('')
        files[schema + '.md'] = '\n'.join(page).rstrip() + '\n'
    intro.extend(['| **Total** | ' + ' | '.join(map(str, kinds.values())) + ' |',
                  '', '[Search all objects](objects.md)', '', '## Reviewed revisions', ''])
    intro.extend(f'- **{s}** · {ref}' for s, ref in model['sources'].items())
    intro.extend(['', '## Coverage limits', ''])
    intro.extend('- ' + gap for gap in model['gaps'])
    intro.extend(['', '## Open questions and retirement candidates', ''])
    for key, row in objects.items():
        if row['status'] in ('unknown', 'retirement_candidate'):
            intro.append('- ' + link(objects, key) + ' · ' + row['status'])
    intro.extend(['', '## Shared privileges', ''])
    for label in ('database_acl', 'public_schema_acl'):
        intro.append(f'- {label} · ' + (access({'acl': model['access'][label]}) or 'No additional grants'))
    intro.append(f'- Altered default privilege rules · {len(model["access"]["default_privileges"])}')
    files['README.md'] = '\n'.join(intro) + '\n'
    files['objects.md'] = '# Object index\n\n[Inventory](README.md)\n\n' + ''.join(
        f'- {link(objects, key)} · {row["status"]}\n' for key, row in objects.items())
    # One line per identity keeps generated diffs local to the changed objects.
    header = {k: v for k, v in model.items() if k != 'objects'}
    entries = [f'    {json.dumps(key)}: {json.dumps(value, sort_keys=True, ensure_ascii=False)}'
               for key, value in sorted(objects.items())]
    files['inventory.json'] = (json.dumps(header, sort_keys=True, ensure_ascii=False, indent=2)[:-2]
                               + ',\n  "objects": {\n' + ',\n'.join(entries) + '\n  }\n}\n')
    return files
