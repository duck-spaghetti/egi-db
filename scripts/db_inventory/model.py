"""Resolve dependencies and apply reviewed usage to structural metadata."""
from collections import Counter, defaultdict
import re

CLASSES = ('active', 'internal', 'planned', 'legacy', 'retirement_candidate', 'unknown')
QUALIFIED = re.compile(r'\b([a-z_]\w*\.[a-z_]\w*)\b', re.I)
WRITE = re.compile(r'\b(insert\s+into|update|delete\s+from|merge\s+into|truncate)\s+(?:only\s+)?$', re.I)
READ = re.compile(r'\b(from|join|using)\s+(?:only\s+)?$', re.I)


def references(body, lookup):
    """Report lexical candidates conservatively, without resolving SQL dynamically."""
    body = re.sub(r'--[^\n]*|/\*.*?\*/', ' ', body, flags=re.S)
    for match in QUALIFIED.finditer(body):
        name = match[1].lower()
        candidates = lookup.get(name, [])
        if not candidates:
            continue
        lead = body[:match.start()].rstrip()[-50:] + ' '
        if candidates[0].startswith('routine:'):
            if not body[match.end():].lstrip().startswith('('):
                continue
            relation = 'calls'
        elif WRITE.search(lead):
            relation = 'writes'
        elif READ.search(lead):
            relation = 'reads'
        else:
            relation = 'mentions'
        for target in candidates:
            yield relation, target, 'ambiguous' if len(candidates) > 1 else 'inferred'


def dependencies(objects):
    """Keep structural facts separate from routine-body inferences."""
    lookup = defaultdict(list)
    for key in objects:
        kind, name = key.split(':', 1)
        if kind in ('table', 'view', 'routine', 'materialized-view'):
            lookup[name.split('(')[0]].append(key)
    for key, row in objects.items():
        edges = set()
        if 'parent' in row:
            edges.add(('on', lookup[row['parent']][0], 'catalogue'))
        if 'routine' in row:
            edges.add(('invokes', 'routine:' + row['routine'], 'catalogue'))
        if 'references' in row:
            edges.add(('references', 'table:' + row['references'], 'catalogue'))
        if 'owned_by' in row:
            edges.add(('owned by', 'table:' + row['owned_by'][0], 'catalogue'))
        for handler in row.pop('handlers', []):
            edges.add(('dispatches', 'routine:' + handler, 'registration'))
        for target in row.pop('restores', []):
            edges.add(('restores', 'table:' + target, 'registration'))
        if key.startswith('table:'):
            for column in row['columns']:
                for name in QUALIFIED.findall(column.get('expression', '')):
                    if 'sequence:' + name in objects:
                        edges.add(('uses', 'sequence:' + name, 'catalogue'))
        for routine in row.pop('calls', []):
            edges.add(('calls', 'routine:' + routine, 'catalogue'))
        for name in row.pop('uses', []):
            edges.add(('reads', lookup[name][0] if name in lookup else name, 'catalogue'))
        for member in row.get('memberships', []):
            edges.add(('member of', 'role:' + member['role'], 'catalogue'))
        for match in references(row.pop('_body', ''), lookup):
            edges.add(match)
        row['links'] = sorted(edges)


def inherited(objects):
    """Propagate only inheritable role privileges. PUBLIC stays explicit."""
    recipients = defaultdict(set)
    for key, row in objects.items():
        if not key.startswith('role:'):
            continue
        queue = [row]
        name = key.split(':')[1]
        while queue:
            for grant in queue.pop().get('memberships', []):
                role = grant['role']
                if grant['inherit'] and name not in recipients[role]:
                    recipients[role].add(name)
                    queue.append(objects.get('role:' + role, {}))
    for row in objects.values():
        for item in [row, *row.get('columns', [])]:
            if isinstance(item, dict) and 'acl' in item:
                grants = {(member, privilege, role) for role, privilege, _ in item['acl']
                          for member in recipients[role]}
                if grants:
                    item['inherited'] = sorted(grants)


def decision_reason(objects, key, status, reason):
    """Validate a reviewed edge against the current graph before explaining it."""
    if isinstance(reason, str):
        if reason.strip() and ' this object (' not in reason:
            return reason
        raise ValueError(f'Invalid rationale: {key}')
    if (status != 'internal' or not isinstance(reason, dict)
            or set(reason) != {'source', 'relation', 'confidence'}
            or not all(isinstance(v, str) and v for v in reason.values())):
        raise ValueError(f'Invalid dependency evidence: {key}')
    source, relation, confidence = reason['source'], reason['relation'], reason['confidence']
    if (relation, key, confidence) not in objects.get(source, {}).get('links', []):
        raise ValueError(f'Stale dependency: {source} {relation} {key} ({confidence})')
    return f'{source} {relation} this object ({confidence})'


def valid_calls(calls, sources):
    """Require known consumer pins, supported modes and nonempty source locations."""
    if not isinstance(calls, dict) or not calls:
        return False
    for source, modes in calls.items():
        if source not in sources or not isinstance(modes, dict) or not modes:
            return False
        for mode, location in modes.items():
            if mode not in ('read', 'write', 'call', 'optional call'):
                return False
            if not isinstance(location, str) or not location.strip():
                return False
    return True


def annotate(objects, review):
    """Collect all evidence failures before refusing an incomplete inventory."""
    direct, decisions = review['calls'], review['decisions']
    orphaned = (direct.keys() | decisions.keys()) - objects.keys()
    issues = [f'Orphaned annotations: {key}' for key in sorted(orphaned)]
    for key, row in objects.items():
        if key in direct and key in decisions:
            issues.append(f'Two classifications for the same object: {key}')
        elif key in direct:
            if not valid_calls(direct[key], review['sources']):
                issues.append(f'Invalid consumer evidence: {key}')
                continue
            row.update(status='active', evidence=direct[key])
        elif key in decisions:
            decision = decisions[key]
            if not isinstance(decision, list) or len(decision) != 2 or decision[0] not in CLASSES[1:]:
                issues.append(f'Invalid classification: {key}')
                continue
            status, reason = decision
            try:
                row.update(status=status, reason=decision_reason(objects, key, status, reason))
            except ValueError as error:
                issues.append(str(error))
        elif row.get('parent') or row.get('owned_by'):
            row.update(status='internal', reason='Structural support for ' +
                       (row.get('parent') or row['owned_by'][0]))
        else:
            issues.append(f'Missing classification: {key}')
    if issues:
        raise ValueError('\n'.join(issues))


def inventory(rows, review):
    """Build the single versioned model consumed by both output formats."""
    objects = {row['id']: row for row in rows}
    dependencies(objects)
    inherited(objects)
    annotate(objects, review)
    counts = Counter(row['status'] for row in rows)
    return {'version': 1, 'sources': review['sources'], 'gaps': review['gaps'],
            'totals': {s: counts[s] for s in CLASSES}, 'objects': objects}
