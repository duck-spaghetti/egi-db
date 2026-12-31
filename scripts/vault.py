"""Build the in-vault glossary and role index, then check every Markdown navigation path."""
import argparse
from collections import defaultdict, deque
import json
from pathlib import Path
import re
from urllib.parse import unquote

from db_inventory.render import GUIDES, slug
from handoff import check as handoff_check

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / 'docs'
HOME = DOCS / 'README.md'
GROUPS = {
    'egi_app_editor': 'App · verified human, purpose and resource grants.',
    'egi_session_broker': 'App · trusted credential validation and session issuance only.',
    'egi_map_reader': 'App · public catalogue, reference and Map projections.',
    'egi_intake': 'App · accept submissions when enabled. No inbox access.',
    'egi_importer': 'Importer · scoped preparation, synchronization and delegated selection.',
    'egi_reference_writer': 'Importer · addresses, taxonomy, translation and calendar versions.',
    'egi_evidence_writer': 'Importer · private receipts and retained original access.',
    'egi_evidence_backup': 'Operator · independent registry, protected copies and restoration.',
    'egi_ai_worker': 'App · redacted work, short leases and provider outcomes.',
    'egi_maintenance': 'Operator · audit, bounded maintenance and cost reconciliation.',
    'egi_transport_loader': 'Importer · probe and ingest exact timetable editions.',
    'egi_transport_reader': 'App · probe, boardings and realtime trip resolution.',
}
LINK = re.compile(r'\]\(([^)\n]+)\)')
MERMAID = re.compile(r'^```mermaid\n(.*?)^```[ \t]*$', re.M | re.S)
CARDINALITY = re.compile(r'^\s*[\w"]+\s+[|o}{]{2}--[|o}{]{2}\s+[\w"]+\s*:\s*.+$')


def glossary():
    """Only local link prefixes differ from the maintained root glossary."""
    text = (ROOT / 'GLOSSARY.md').read_text()
    terms = re.split(r'^## ', text, flags=re.M)[1:]
    if not terms or len(terms) != len({s.splitlines()[0] for s in terms}):
        raise ValueError('Missing or duplicated glossary terms')
    for term in terms:
        if not re.search(r'\]\(docs/(?:domains/[a-z_0-9]+|history)\.md\)', term):
            raise ValueError('Unlinked term ' + term.splitlines()[0])
    return text.replace('](docs/', '](')


def roles(objects):
    """Derive every supported role and operation directly from the deployed ACLs."""
    grants = defaultdict(lambda: defaultdict(list))
    for key, row in sorted(objects.items()):
        if not key.startswith('routine:api.'):
            continue
        change = row['changes'][0]['change']
        for who, right, grant in row['acl']:
            if who == row['owner']:
                continue
            if who not in GROUPS or right != 'EXECUTE' or grant:
                raise ValueError('Unexpected public grant ' + key)
            grants[who][change].append(key)
    if grants.keys() != GROUPS.keys():
        raise ValueError('Role index disagrees with effective API grants')
    lines = ['# Who can do what?', '',
             '[Home](README.md) · [Identity and sessions](contracts/access.md) · '
             '[Audit](contracts/operations.md) · [All signatures](database/inventory/inventory-api.md)', '',
             'Each application login inherits **one** group directly. Give it database `CONNECT`. '
             'The group supplies `USAGE` on `api` and the executions below. The private tables, sequences '
             'and helper schemas stay closed. `egi_core_owner` is an internal non-login owner with no members.', '',
             'Register every service login as a machine except the human editor pool and session broker. '
             'The editor pool binds a verified session once per request. A function grant alone never '
             'authorizes a particular source, preparation, catalogue or protected field.', '',
             '| Group | Responsibility | Functions |', '| --- | --- | --- |']
    for group, purpose in GROUPS.items():
        note = slug('role:' + group)
        lines.append(f'| [`{group}`](database/inventory/{note}) | {purpose} | '
                     f'{sum(map(len, grants[group].values()))} |')
    lines += ['', '## Protected fields', '',
              'A public reader receives only currently released and allowed service facts. '
              'A moderator can see a report with moderation scope. Reading the submitter’s contact also '
              'requires evidence authority and an unexpired private record. Original bytes require source '
              'authority and an unsuppressed acquisition. Follow the [privacy walkthrough](workflows/navigation.md) '
              'for the distinction between public contacts, submitted details and stored evidence.']
    for group in GROUPS:
        lines += ['', '## ' + group, '']
        for change, keys in sorted(grants[group].items()):
            guide = GUIDES[change[:3]]
            calls = [f'[{k[12:].split("(")[0]}](database/inventory/{slug(k)})' for k in keys]
            lines.append(f'- [{change}](contracts/{guide}.md) · ' + ', '.join(calls))
    return '\n'.join(lines) + '\n'


def graph_distance(graph, source):
    """Measure directed note distance from one starting point."""
    distance = {source: 0}
    queue = deque([source])
    while queue:
        path = queue.popleft()
        for child in graph[path]:
            if child not in distance:
                queue.append(child)
                distance[child] = distance[path] + 1
    return distance


def heading(text):
    """Map a Markdown heading to a stable link slug without relying on HTML anchor tags."""
    return re.sub(r'[^\w -]', '', text.lower()).replace(' ', '-')


def targets(path, text, notes):
    """Reject missing relative targets, external glossary paths and invalid fragments."""
    prose = re.sub(r'^```[^\n]*\n.*?^```[ \t]*$', '', text, flags=re.M | re.S)
    if prose.count('```') or '[[' in prose:
        raise ValueError(f'Unbalanced fence or wiki-only navigation in {path.name}')
    for link in LINK.findall(prose):
        if link.startswith(('https://', 'http://')):
            continue
        rel, _, anchor = unquote(link).partition('#')
        dest = (path.parent / rel).resolve() if rel else path
        if not dest.is_relative_to(DOCS) or not dest.is_file():
            raise ValueError(f'Invalid vault link in {path.relative_to(ROOT)} to {link}')
        if dest.suffix != '.md':
            continue
        if dest.name.lower() == 'glossary.md' and dest != DOCS / 'glossary.md':
            raise ValueError('Glossary must be local and unique')
        if anchor and heading(anchor) not in {heading(h) for h in re.findall(r'^#+ (.+)$', notes[dest], re.M)}:
            raise ValueError(f'Invalid heading in {path.relative_to(ROOT)} to {link}')
        yield dest


def diagrams(path, text):
    """Check diagram blocks and require an ER diagram with cardinalities in every domain."""
    blocks = MERMAID.findall(text)
    if text.count('```mermaid') != len(blocks):
        raise ValueError('Malformed diagram in ' + path.name)
    if path.parent.name == 'domains' and not any(b.startswith('erDiagram') for b in blocks):
        raise ValueError('No domain diagram in ' + path.name)
    for block in blocks:
        kind, *edges = [line for line in block.splitlines() if line.strip()]
        if not edges:
            raise ValueError('Empty diagram in ' + path.name)
        if kind == 'erDiagram':
            if not all(CARDINALITY.match(edge) for edge in edges):
                raise ValueError('Missing relationship cardinality in ' + path.name)
        elif not kind.startswith(('flowchart ', 'sequenceDiagram', 'stateDiagram-v2')):
            raise ValueError('Unsupported diagram in ' + path.name)
    return len(blocks)


def dictionary(objects, notes):
    """Check that the application reference is complete and every operation has a reviewed example."""
    seen = set()
    for key, row in objects.items():
        if 'parent' in row:
            continue
        file = DOCS / 'database/inventory' / slug(key)
        if file not in notes or file.name.casefold() in seen:
            raise ValueError('Missing or colliding page ' + key)
        seen.add(file.name.casefold())
        if key.startswith(('routine:', 'table:', 'view:')) and not row.get('comment'):
            raise ValueError('Missing purpose ' + key)
        if any(not field.get('comment') for field in row.get('columns', [])):
            raise ValueError('Unexplained fields ' + key)
        if key.startswith('routine:api.'):
            call = key[8:].split('(')[0]
            markers = ('## Caller contract', '### Example', 'SELECT * FROM ' + call, '42501', row['arguments'])
            if not all(m in notes[file] for m in markers):
                raise ValueError('Incomplete caller contract ' + key)
    return len(seen)


def check(write=False):
    """Regenerate owned notes explicitly and verify all in-vault navigation without database access."""
    objects = json.loads((DOCS / 'database/inventory/inventory.json').read_text())['objects']
    for name, content in [('glossary.md', glossary()), ('roles.md', roles(objects))]:
        file = DOCS / name
        if write:
            file.write_text(content)
        if not file.exists() or file.read_text() != content:
            raise ValueError('Regenerate ' + name + ' with scripts/vault.py --write')
    handoff_check(write)
    notes = {p: p.read_text() for p in DOCS.rglob('*.md') if '.obsidian' not in p.parts}
    graph = {}
    count = 0
    for path, body in sorted(notes.items()):
        graph[path] = set(targets(path, body, notes))
        count += diagrams(path, body)
    distance = graph_distance(graph, HOME)
    orphaned = sorted(str(p.relative_to(DOCS)) for p in notes.keys() - distance.keys())
    if orphaned:
        raise ValueError(f'Unreachable notes {orphaned[:15]}')
    for key in objects:
        if key.startswith('schema:'):
            domain = DOCS / 'domains' / (key[7:] + '.md')
            if distance.get(domain, 3) > 2:
                raise ValueError('Missing direct domain route for ' + key)
    return {'notes': len(notes), 'objects': dictionary(objects, notes), 'links': sum(map(len, graph.values())),
            'diagrams': count, 'unreachable': len(orphaned), 'terms': notes[DOCS / 'glossary.md'].count('\n## ')}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true', help='Refresh glossary, role list and reviewed scenario table')
    print(json.dumps(check(parser.parse_args().write), sort_keys=True))
