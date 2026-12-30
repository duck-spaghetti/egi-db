"""Run selected SQL against a single isolated cluster for development checks."""
import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from devtools_source import source
from plan import current_changes, plan_changes

source(ROOT)
from devchecks.resources import OwnedCluster

PG = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))


def lookup_plans(log, scope):
    """Check nested API lookups after timing, including the actual generic transport plans."""
    targets, minimum = {
        'release': ({'release_entries', 'service_revisions'}, 3),
        'timetable': ({'departures', 'trips'}, 8),
        'address': ({'civic_numbers'}, 1),
    }[scope]

    def walk(node):
        """Yield all plan nodes in depth-first order."""
        yield node
        for child in node.get('Plans', ()):
            yield from walk(child)

    count = 0
    observed = []
    for part in log.split(' ms  plan:\n')[1:]:
        data, _ = json.JSONDecoder().raw_decode(part.lstrip())
        nodes = list(walk(data['Plan']))
        if not any(node.get('Relation Name') in targets for node in nodes):
            continue
        if scope == 'release' and 'FROM catalogue.release_entries e JOIN cards.service_revisions' not in data['Query Text']:
            continue
        count += 1
        scans = []
        for node in nodes:
            relation = node.get('Relation Name')
            if not relation and 'Index Name' not in node:
                continue
            scans.append([relation, node['Node Type'], node.get('Index Name'),
                          node['Actual Rows'], node['Actual Loops']])
            if relation in targets:
                if node['Node Type'] == 'Seq Scan':
                    raise AssertionError(f'Unbounded {scope} scan {scans}')
                observed.append((relation, node['Actual Rows']))
        print(json.dumps(dict(case=scope + '-plan', ordinal=count, scans=scans)))
    if count < minimum:
        raise AssertionError(f'Expected {minimum} {scope} lookups. Found {count}')
    if scope == 'timetable':
        expected = [('departures', 10), ('departures', 400), ('departures', 1), ('trips', 500)]
        if sorted(observed) != sorted(expected * 2):
            raise AssertionError(f'Unexpected nested row counts {observed}')


def run(cluster, sql, directory=ROOT):
    """Stop at the first SQL failure with file and line information."""
    result = subprocess.run([PG / 'psql', '-XqAt', '-v', 'ON_ERROR_STOP=1', '-f', '-'],
                            cwd=directory, env=cluster.environment, input=sql,
                            timeout=480, text=True, capture_output=True)
    if result.returncode:
        print(result.stdout[-1000:], result.stderr[-3000:], file=sys.stderr)
        raise SystemExit(result.returncode)
    for scope in ('release', 'timetable', 'address'):
        if f'inspect_{scope}_plans' in result.stdout:
            lookup_plans(result.stderr, scope)
    if 'summary size|' in result.stdout and 'summary size|4' not in result.stdout.splitlines():
        raise AssertionError('Expected four summaries from the small comparison')
    if 'WARNING:' in result.stderr:
        print(result.stderr[-600:], file=sys.stderr)
    return result.stdout.strip()


def execute(cluster, directory, changes, verify=True):
    """Run each triplet prefix and the final installation checks."""
    identity = run(cluster, "SELECT current_database(),current_setting('data_directory'),inet_server_addr() IS NULL;")
    if identity != 'egi_probe|' + str(cluster.data) + '|t':
        raise RuntimeError('Test target mismatch')
    script = []
    for name in changes:
        script.append(r'\i deploy/' + name + '.sql')
        if verify:
            script.append(r'\i verify/' + name + '.sql')
    if verify:
        script.extend(r'\i verify/' + name + '.sql' for name in current_changes(changes))
    run(cluster, '\n'.join(script), directory)


def main(args):
    """Create, exercise and tear down an isolated target for the selected probes."""
    old = '--legacy' in args
    directory = ROOT / 'legacy' if old and (ROOT / 'legacy').is_dir() else ROOT
    names = plan_changes(directory)
    with OwnedCluster(ROOT, PG, 65432, 'egi_probe') as cluster:
        started = time.monotonic()
        execute(cluster, directory, names, verify=not old)
        print(f'{len(names)} changes deployed in {time.monotonic()-started:.2f}s')
        for path in args:
            if path == '--legacy':
                continue
            if path == '--cycle':
                run(cluster, '\n'.join(r'\i revert/' + n + '.sql' for n in reversed(names)), directory)
                execute(cluster, directory, names)
                print('reverted and redeployed')
            elif path.endswith('.py'):
                subprocess.run([sys.executable, path], env={**cluster.environment, 'EGI_PSQL': str(PG / 'psql')},
                               cwd=ROOT, timeout=360, check=True)
            else:
                output = run(cluster, r'\i ' + str(Path(path).resolve()), directory)
                if 'performance' in Path(path).parts:
                    print(output, flush=True)
                print('pass', path)
    if cluster.path.exists():
        raise RuntimeError('Test target was not removed')


if __name__ == '__main__':
    main(sys.argv[1:])
