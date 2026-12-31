"""Render the Obsidian data dictionary and its deterministic JSON source."""
from collections import Counter, defaultdict
from hashlib import sha256
import json
import re

from .operations import LIFETIME, SENSITIVE, boundaries, consumer

# The number is the owning change, even for entrypoints in the shared api schema.
GUIDES = {
    '001': 'access', '002': 'access', '003': 'transports', '004': 'sources',
    '005': 'references', '006': 'cards', '007': 'preparation', '008': 'ai',
    '009': 'catalogue', '010': 'moderation', '011': 'publication',
    '012': 'readers', '013': 'operations', '014': 'access', '015': 'operations', '016': 'moderation',
    '017': 'transports', '018': 'editorial', '019': 'publication', '020': 'catalogue',
}

RETENTION = {
    'transports': 'Sealed editions survive manifest rollback. There is no automatic SQL pruning.',
    'access': 'Protect credentials and identities. Retain decision history separately from expired request state.',
    'sources': 'Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.',
    'preparation': 'Keep frozen members and their evidence while referenced. Recovery creates new work.',
    'cards': 'Immutable revisions preserve explicit clears, sites and evidence for older releases.',
    'catalogue': 'Keep historical selection and decisions. Recheck current visibility on every outward read.',
    'taxonomy': 'Keep adopted vocabulary versions and referenced assignments.',
    'i18n': 'Retain the original text. Obsolete translations cannot silently replace a new source.',
    'geo': 'Keep referenced builds and past decisions. Re-evaluate positions after address changes.',
    'ai': 'Protect job inputs. Keep reservation and charge history through retries.',
}


def slug(key):
    """Keep overloaded routine names distinct without relying on HTML anchors."""
    kind, name = key.split(':', 1)
    stem = re.sub(r'[^a-z0-9]+', '-', name.split('(')[0].lower()).strip('-')
    suffix = '-' + sha256(key.encode()).hexdigest()[:10] if kind == 'routine' else ''
    return f'{kind}-{stem}{suffix}.md'


def page(objects, key):
    """Keep indexes, constraints and triggers on the page of their owning table."""
    parent = objects[key].get('parent')
    if parent:
        for kind in ('table:', 'view:', 'materialized-view:'):
            if kind + parent in objects:
                return slug(kind + parent)
    return slug(key)


def link(objects, key):
    """Quote external references and link every application identity."""
    if key not in objects:
        return f'`{key}`'
    return f'[`{key}`]({page(objects,key)})'


def safe(value):
    """Keep expressions containing vertical bars on one Markdown table row."""
    return ' '.join(str(value).splitlines()).replace('|', '&#124;')


def access(row):
    """Distinguish direct privileges, grant options and inherited role rights."""
    by_role = defaultdict(list)
    for role, right, grant in row.get('acl', []):
        by_role[role].append(right + ('*' if grant else ''))
    for role, right, via in row.get('inherited', []):
        by_role[f'{role} via {via}'].append(right)
    return ' · '.join(f'{name} {", ".join(rights)}' for name, rights in by_role.items())


def note(row, objects, children, incoming, data, hits):
    """Explain one object and expose both sides of each documented relationship."""
    key = row['id']
    kind, name = key.split(':', 1)
    domain = row['schema']
    guide = GUIDES[row['changes'][0]['change'][:3]]
    contracts = f'[Contract](../../contracts/{guide}.md)'
    if key == 'routine:access.visible_text(text)':
        contracts = ('[Editorial](../../contracts/editorial.md) · [Sync](../../contracts/sync-json.md) · '
                     '[Sources](../../contracts/sources.md)')
    owner = domain if domain not in ('_shared', 'public') else 'access'
    yield f'# {name}'
    yield ''
    yield (f'[Home](../../README.md) · [Domain](../../domains/{owner}.md) · '
           f'{contracts} · [Index](inventory-{domain}.md)')
    yield ''
    yield row.get('comment', row.get('reason', 'See the owning contract.'))
    yield ''
    state = 'installed, consumer migration planned' if row['status'] == 'planned' else row['status']
    yield f'**{kind}** · {state} · ' + ' → '.join(f'`{c["change"]}`' for c in row['changes'])
    if row.get('evidence'):
        yield ''
        for src, modes in row['evidence'].items():
            for mode, target in modes.items():
                yield f'- {src} {mode} `{target}`'
    if 'arguments' in row:
        security = 'definer' if row['definer'] else 'invoker'
        yield ''
        yield f'`({row["arguments"]}) → {row.get("result","void")}`'
        yield ''
        yield f'{row["language"]} · {security} · `{", ".join(row.get("settings", [])) or "session defaults"}`'
    if 'options' in row:
        yield ''
        yield 'View options · ' + ', '.join(f'`{option}`' for option in row['options'])
    if 'labels' in row:
        yield ''
        yield 'Enum labels · ' + ', '.join(f'`{label}`' for label in row['labels'])
    if kind == 'role':
        yield ''
        yield 'Login ' + str(row['login']) + ' · superuser ' + str(row['superuser'])
    if 'acl' in row:
        yield ''
        yield 'Owner `' + row['owner'] + '` · ' + (access(row) or 'No additional grants')
    if kind == 'routine' and name.startswith('api.'):
        operation = name.split('(')[0]
        yield from consumer(row, operation, data[operation])
    if kind in ('table', 'view', 'materialized-view'):
        yield from ['', '## Lifetime and privacy', '',
                    LIFETIME.get(name, RETENTION.get(domain, 'Derived presentation follows its source.')), '',
                    SENSITIVE.get(domain, 'Check the applicable disclosure policy before presenting any data.')]
    if 'columns' in row:
        yield from ['', '## Fields', '', '| Column | Type | Nullable | Default or identity | Meaning |',
                    '| --- | --- | --- | --- | --- |']
        for field in row['columns']:
            expr = field.get('expression', '')
            if field['identity']:
                expr = 'identity ' + ('always' if field['identity'] == 'a' else 'by default')
            if field['generated']:
                expr = 'generated ' + expr
            nulls = 'yes' if field['nullable'] else 'no'
            yield (f'| `{field["name"]}` | `{field["type"]}` | {nulls} | {safe(expr)} '
                   f'| {safe(field.get("comment",""))} |')
    if 'definition' in row:
        yield from ['', '```sql', row['definition'], '```']
    if children:
        yield from ['', '## Keys and rules', '']
        for child in children:
            sub = objects[child]
            if sub.get('kind') == 'n':
                continue  # PostgreSQL 18 NOT NULL rows are already shown in Fields.
            yield f'- `{child.split(".")[-1]}` · `{safe(sub["definition"])}`'
            if 'cardinality' in sub:
                yield '  - ' + sub['cardinality'] + ' · ' + link(objects, 'table:' + sub['references'])
            if 'routine' in sub:
                yield '  - ' + link(objects, 'routine:' + sub['routine'])
    if key in hits:
        relation = kind == 'routine'
        heading = 'Affected relations' if relation else 'API readers and writers'
        yield from ['', '## ' + heading, '',
                    'Possible paths inferred through calls and triggers. Branches depend on the input. '
                    'These links do not confer permission.', '']
        for op, label in [('reads', 'Read'), ('writes', 'Write')]:
            records = sorted(hits[key].get(op, set()))
            if records:
                yield f'- {label} · ' + ', '.join(link(objects, t) for t in records)
    links = defaultdict(set)
    for how, target, confidence in row['links']:
        links[how, confidence].add(target)
    for how, source, confidence in incoming[key]:
        if how != 'on':
            links['target of ' + how, confidence].add(source)
    if links:
        yield from ['', '## Connections', '']
        for (how, confidence), targets in sorted(links.items()):
            yield f'- {how.capitalize()} ({confidence}) · ' + ', '.join(link(objects, t) for t in sorted(targets))


def render(model):
    """Build per-object pages, domain indexes and the stable machine-readable file."""
    objects = model['objects']
    data, hits = boundaries(objects)
    domains = defaultdict(list)
    children = defaultdict(list)
    incoming = defaultdict(list)
    kinds = Counter()
    for key, row in objects.items():
        kinds[key.split(':')[0]] += 1
        domains[row['schema']].append(key)
        if 'parent' in row:
            children[row['parent']].append(key)
        for how, target, confidence in row['links']:
            incoming[target].append((how, key, confidence))
    intro = ['# Database inventory', '', '[Home](../../README.md) · [Reading guide](../README.md)', '',
             f'**{len(objects)} objects** · ' + ' · '.join(f'{s} {n}' for s,n in model['totals'].items()),
             '', '## Domains', '']
    files = {}
    for schema, keys in sorted(domains.items()):
        counts = Counter(k.split(':')[0] for k in keys)
        intro.append(f'- [{schema}](inventory-{schema}.md) · ' +
                     ', '.join(f'{kind} {n}' for kind,n in sorted(counts.items())))
        index = [f'# {schema} inventory', '', '[All domains](README.md)', '']
        last = ''
        for key in keys:
            if 'parent' in objects[key]:
                continue
            kind, name = key.split(':', 1)
            if kind != last:
                index.extend(['', f'## {kind.capitalize()}', ''])
                last = kind
            index.append(f'- {link(objects,key)}')
            filename = slug(key)
            if filename in files:
                raise ValueError(f'Page name collision for {key}')
            files[filename] = '\n'.join(note(objects[key],objects,children[name],incoming,data,hits)).rstrip() + '\n'
        files[f'inventory-{schema}.md'] = '\n'.join(index) + '\n'
    intro.extend(['', '## Reviewed revisions', ''])
    intro.extend(f'- **{s}** · {ref}' for s, ref in model['sources'].items())
    intro.extend(['', '## Coverage limits', ''])
    intro.extend('- ' + gap for gap in model['gaps'])
    intro.extend(['', '## Shared privileges', ''])
    for label in ('database_acl', 'public_schema_acl'):
        intro.append(f'- {label} · ' + (access({'acl': model['access'][label]}) or 'No additional grants'))
    intro.append(f'- Altered default privilege rules · {len(model["access"]["default_privileges"])}')
    files['README.md'] = '\n'.join(intro) + '\n'
    # One line per identity keeps generated diffs local to the changed objects.
    header = {k: v for k, v in model.items() if k != 'objects'}
    entries = [f'    {json.dumps(key)}: {json.dumps(value, sort_keys=True, ensure_ascii=False)}'
               for key, value in sorted(objects.items())]
    files['inventory.json'] = (json.dumps(header, sort_keys=True, ensure_ascii=False, indent=2)[:-2]
                               + ',\n  "objects": {\n' + ',\n'.join(entries) + '\n  }\n}\n')
    return files
