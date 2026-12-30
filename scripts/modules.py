"""Preview compatible function edits on an explicitly selected private Sqitch database."""
import argparse
import os
from pathlib import Path
import re
import subprocess

from plan import modules, plan_changes

ROOT = Path(__file__).resolve().parents[1]
# A deliberately narrow input format for trusted project code. Reject mixed DDL.
NAME = r'([a-z][a-z0-9_]*\.[a-z][a-z0-9_]*)'
START = r'CREATE (?:OR REPLACE )?FUNCTION ' + NAME + r'\('
FUNCTION = re.compile(START + r'[^;\\$]*?\bAS \$\$.*?\$\$;', re.S)
PADDING = re.compile(r'(?:\s+|--[^\n]*)*')


def replacements(body):
    """Extract whole dollar-quoted function declarations in their original order."""
    result = []
    pos = PADDING.match(body).end()
    while pos < len(body):
        match = FUNCTION.match(body, pos)
        if not match:
            return []
        statement = re.sub('^CREATE FUNCTION ', 'CREATE OR REPLACE FUNCTION ', match[0])
        result.append((match[1], statement))
        pos = PADDING.match(body, match.end()).end()
    return result


def candidates(root, names):
    """Exclude partial modules and earlier definitions superseded by later changes."""
    sources = modules(root, names)
    last = {key: path for path, body in sources.items()
            for key in re.findall('^' + START, body, re.M)}
    result = {}
    for path, body in sources.items():
        functions = replacements(body)
        if functions and all(last[key] == path for key, _ in functions):
            result[path] = '\n\n'.join(statement for _, statement in functions)
    return result


def preview(root, commands, names, args):
    """Run one transaction and allow only existing function bodies to differ."""
    binary = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))
    env = {k: v for k, v in os.environ.items() if not k.startswith('PG')}
    if not args.socket.is_absolute() or not args.data.is_absolute():
        raise ValueError('Specify absolute private socket and cluster data directories')
    if not re.fullmatch('[a-zA-Z0-9_-]+', args.database):
        raise ValueError('Expected a local database name')
    # proargdefaults contains parser positions. Compare its deparsed expression.
    metadata = """SELECT jsonb_agg((to_jsonb(p) - 'prosrc' - 'proargdefaults')
        || jsonb_build_object('defaults', pg_get_expr(p.proargdefaults,0)) ORDER BY p.oid)
        FROM pg_proc p WHERE p.proowner = 'egi_core_owner'::regrole"""
    sql = r"""
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL lock_timeout = '3s';
SELECT current_database() = :'db' AND current_setting('data_directory') = :'data'
   AND inet_server_addr() IS NULL AND current_setting('listen_addresses') = ''
   AND (SELECT string_agg(change, ',' ORDER BY committed_at) FROM sqitch.changes
        WHERE project = 'egi_catalogue') = :'plan' AS matches \gset
\if :matches
\else
    DO $ BEGIN RAISE EXCEPTION 'Unexpected cluster, database or change list'; END $;
\endif
SET LOCAL ROLE egi_core_owner;
-- Register pg_trgm's user-settable parameters in this new backend.
SELECT public.similarity('','');
DO $reload$
DECLARE before_change jsonb;
BEGIN
    before_change := (""" + metadata + ');\n'
    for statement in commands:
        if '$reload$' in statement or '$definition$' in statement:
            raise ValueError('Reserved quoting delimiter in module')
        sql += '    EXECUTE $definition$' + statement + '$definition$;\n'
    sql += """    IF before_change IS DISTINCT FROM (""" + metadata + """) THEN
        RAISE EXCEPTION 'Only edits to existing function bodies are allowed';
    END IF;
END $reload$;
""" + ('COMMIT;' if args.apply else 'ROLLBACK;')
    subprocess.run([binary / 'psql', '-Xw', '-h', args.socket, '-p', str(args.port),
                    '-U', args.owner, '-d', args.database, '-v', 'ON_ERROR_STOP=1',
                    '-v', 'db=' + args.database, '-v', 'data=' + str(args.data.resolve()),
                    '-v', 'plan=' + ','.join(n.split('@')[0] for n in names), '-f', '-'],
                   input=sql, text=True, cwd=root, env=env, check=True, timeout=60)


def protect(root, revision):
    """Match every released script and included SQL byte against an exact Git commit."""
    if not re.fullmatch('[a-f0-9]{40}', revision):
        raise ValueError('Provide the full released Git commit')
    env = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}

    def git(*args, data=None):
        """Read Git objects without modifying the index or consulting another checkout."""
        return subprocess.check_output(['git', *args], cwd=root, env=env, input=data)

    old_plan = git('show', revision + ':sqitch.plan')
    if not (root / 'sqitch.plan').read_bytes().startswith(old_plan):
        raise ValueError('Released plan prefix changed')
    names = plan_changes(root)
    modules(root, names)
    count = sum(bool(line.strip()) and not line.lstrip().startswith(('%', '#', '@'))
                for line in old_plan.decode().splitlines())
    released = {}
    for entry in git('ls-tree', '-r', revision, '--', 'sql', 'deploy', 'verify', 'revert').decode().splitlines():
        details, path = entry.split('\t', 1)
        if path.endswith('.sql'):
            released[path] = details.split()[-1]
    # The latest script at release time may now be a tagged copy. Earlier
    # snapshots retain their existing filenames, including the original tag.
    paths = {path: path for path in released}
    for name in names[:count]:
        if '@' in name and f'deploy/{name}.sql' not in released:
            for phase in ('deploy', 'verify', 'revert'):
                paths[f'{phase}/{name.split("@")[0]}.sql'] = f'{phase}/{name}.sql'
    if set(paths) != set(released):
        raise ValueError('Incomplete triplet in released tree')
    actual = git('hash-object', '--no-filters', '--stdin-paths',
                 data=''.join(path + '\n' for path in paths.values()).encode()).decode().splitlines()
    changed = [path for path, digest in zip(paths, actual, strict=True) if released[path] != digest]
    if changed:
        raise ValueError(f'Released SQL changed: {changed}')
    print(f'PASS {len(released)} released files at {revision}')


def main(root=ROOT):
    """List, render or trial one module without discovering a target from the environment."""
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_subparsers(dest='mode', required=True)
    modes.add_parser('protect').add_argument('revision')
    modes.add_parser('list')
    modes.add_parser('render').add_argument('module')
    trial = modes.add_parser('trial')
    trial.add_argument('module')
    trial.add_argument('--socket', type=Path, required=True)
    trial.add_argument('--data', type=Path, required=True)
    trial.add_argument('--database', required=True)
    trial.add_argument('--port', type=int, required=True)
    trial.add_argument('--owner', required=True)
    trial.add_argument('--apply', action='store_true', help='commit local changes instead of rolling back')
    args = parser.parse_args()
    if args.mode == 'protect':
        protect(root, args.revision)
        return
    names = plan_changes(root)
    available = candidates(root, names)
    if args.mode == 'list':
        print('\n'.join(available))
        return
    if args.module not in available:
        parser.error('Expected an active function-only module from list')
    if args.mode == 'render':
        print(available[args.module])
        return
    preview(root, [statement for _, statement in replacements(available[args.module])], names, args)


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        raise SystemExit(str(error)) from error
