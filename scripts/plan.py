"""Resolve ordered Sqitch script names and validate the local SQL include layout."""
import re

CHANGE = re.compile(r'[0-9]{3}_[A-Za-z0-9_][A-Za-z0-9_-]*')
TAG = re.compile(r'@[A-Za-z0-9_][A-Za-z0-9_.-]*')
INCLUDE = re.compile(r'\\ir \.\./(sql/[a-z][a-z0-9_]*/[a-z][a-z0-9_]*\.sql)')


def plan_changes(root):
    """Match Sqitch's archived filenames for tagged, reworked changes."""
    names, tags = [], []
    positions = {}
    for line in (root / 'sqitch.plan').read_text().splitlines():
        if not line.strip() or line.lstrip().startswith(('%', '#')):
            continue
        name = line.split()[0]
        if TAG.fullmatch(name):
            if not names or name in tags:
                raise ValueError(f'Invalid tag position or duplicate: {name}')
            tags.append(name)
            continue
        if not CHANGE.fullmatch(name):
            raise ValueError(f'Unsupported change: {name}')
        if name in positions:
            index, offset = positions[name]
            matches = [name + tag for tag in tags[offset:]
                       if (root / 'deploy' / (name + tag + '.sql')).is_file()]
            if len(matches) != 1:
                raise ValueError(f'Expected one tagged deployment for {name}, found {matches}')
            names[index] = matches[0]
        positions[name] = len(names), len(tags)
        names.append(name)
    if not names:
        raise ValueError('Empty plan')
    return names


def current_changes(names):
    """After deployment only the final definition of a rework remains installed."""
    return [name for name in names if '@' not in name]


def modules(root, names):
    """Validate single-level relative includes and return ordered deploy modules."""
    deployed = {}
    referenced = set()
    for phase in ('deploy', 'revert', 'verify'):
        for name in names:
            script = root / phase / (name + '.sql')
            seen = set()
            for line in script.read_text().splitlines():
                if phase == 'deploy' and re.match(r'^\s*CREATE\s+(?:OR\s+REPLACE\s+)?FUNCTION\b', line, re.I):
                    raise ValueError(f'Put function definitions in sql/ modules: {script}')
                if not line.lstrip().startswith('\\'):
                    continue
                match = INCLUDE.fullmatch(line)
                if not match:
                    raise ValueError(f'Unsupported directive in {script}: {line}')
                module = match[1]
                path = root / module
                if path.resolve() != root.resolve() / module or module in seen:
                    raise ValueError(f'Indirect or repeated include: {module}')
                body = path.read_text()
                if not body.strip() or re.search(r'^\s*\\', body, re.M):
                    raise ValueError(f'Empty or nested module: {module}')
                if re.search(r'^\s*(BEGIN|COMMIT|ROLLBACK)\s*;', body, re.I | re.M):
                    raise ValueError(f'Transaction control belongs in the wrapper: {module}')
                seen.add(module)
                referenced.add(module)
                if phase == 'deploy':
                    if module in deployed:
                        raise ValueError(f'Module belongs to two deployments: {module}')
                    deployed[module] = body
    unused = {str(p.relative_to(root)) for p in (root / 'sql').rglob('*.sql')} - referenced
    if unused:
        raise ValueError(f'Unreferenced SQL modules: {sorted(unused)}')
    return deployed
