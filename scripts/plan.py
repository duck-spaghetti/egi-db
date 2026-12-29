"""Read the supported EGI change names for all native checks."""
import re


def plan_changes(root):
    """Preserve Sqitch order, reject unsupported entries instead of skipping them."""
    names = []
    for line in (root / 'sqitch.plan').read_text().splitlines():
        if line.strip() and not line.lstrip().startswith(('%', '#')):
            name = line.split()[0]
            if not re.fullmatch(r'[0-9]{3}_[A-Za-z0-9_][A-Za-z0-9_-]*', name) or name in names:
                raise ValueError(f'Unsupported or duplicate plan entry: {name}')
            names.append(name)
    if not names:
        raise ValueError('Empty plan')
    return names
