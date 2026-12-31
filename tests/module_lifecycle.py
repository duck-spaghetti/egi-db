"""Prove module replacement and real Sqitch rework on a private copy and socket."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from probe import OwnedCluster, PG, execute, run
from plan import current_changes, modules, plan_changes

MODULE = 'sql/transports/trips.sql'
NAME = '999_trip_example'
DATABASE = 'egi_probe'
TARGET = 'db:pg:' + DATABASE


def exercise(cluster, root):
    """Check dry run, atomic failure, replacement, archived replay and reversal."""
    environment = {k: v for k, v in cluster.environment.items() if not k.startswith('GIT_')}
    sqitch = environment.get('EGI_SQITCH') or 'sqitch'

    def command(*args, refusal=None):
        """Check status and the expected failure cause, without an ambient target."""
        result = subprocess.run(args, cwd=root, env=environment, timeout=90,
                                capture_output=True, text=True)
        if refusal:
            if not result.returncode or refusal not in result.stderr:
                raise AssertionError((args, result.stderr, result.stdout))
        elif result.returncode:
            raise AssertionError((args, result.stderr, result.stdout))
        return result.stdout

    def registry(action, *args):
        """Use the registry client against the one owned database."""
        command(sqitch, action, '--db-client', PG / 'psql', *args, TARGET)

    def verify(expected):
        """Read a retained row through the same login and check the stable routine OID."""
        actual = run(cluster, """
            SELECT 'api.transport_trip_patterns(text,text,text[])'::regprocedure::oid;
            SET SESSION AUTHORIZATION fixture_read;
            SELECT headsign FROM api.transport_trip_patterns('roma_mobilita',
                repeat('d',64)||'-6',ARRAY['007']);""")
        if actual != oid + '\n' + expected:
            raise AssertionError(actual)

    def version(label):
        """Make a visible, signature-preserving test edit only in the temporary copy."""
        return original.replace('t.headsign\n', "t.headsign || '" + label + "'\n")

    def snapshot(label, prior):
        """Use distinct immutable paths for every released body and its inverse."""
        folder = root / 'sql' / 'example'
        folder.mkdir(exist_ok=True)
        filename = 'trips_' + label + '.sql'
        (folder / filename).write_text(version(label).replace('CREATE FUNCTION ', 'CREATE OR REPLACE FUNCTION ', 1))
        for phase, path in [('deploy', filename), ('revert', prior)]:
            (root / phase / (NAME + '.sql')).write_text(
                'BEGIN;\nSET LOCAL search_path=pg_catalog,pg_temp;\nSET LOCAL ROLE egi_core_owner;\n'
                + '\\ir ../sql/example/' + path + '\nCOMMIT;\n')
        (root / 'verify' / (NAME + '.sql')).write_text(
            "SELECT 1 / (position('''" + label + "''' in prosrc)>0)::int FROM pg_proc "
            "WHERE oid='api.transport_trip_patterns(text,text,text[])'::regprocedure;\n")
        return filename

    identity = run(cluster, "SELECT current_setting('data_directory') WHERE "
                    "current_database()='egi_probe' AND inet_server_addr() IS NULL;")
    if identity != str(cluster.data):
        raise RuntimeError('Unexpected server')
    # On a database with no catalogues the 016 backfill check alone is vacuous.
    registry('deploy', '--verify')
    for fault, failure in [
        ('DROP TRIGGER visitor_origin ON catalogue.catalogues;', 'Invalid visitor trigger visitor_origin'),
        ('ALTER TABLE catalogue.reports DISABLE TRIGGER visitor_limits;', 'Invalid visitor trigger visitor_limits'),
        ('CREATE OR REPLACE TRIGGER reserved_key BEFORE INSERT ON sources.storage_locations '
         'FOR EACH ROW EXECUTE FUNCTION sources.check_visitor_origin();', 'Invalid visitor trigger reserved_key'),
        ('CREATE OR REPLACE TRIGGER isolate_visitors AFTER UPDATE OF opened_at ON access.restore_gate '
         'FOR EACH ROW WHEN (NEW.opened_at IS NULL) EXECUTE FUNCTION catalogue.isolate_visitor_restore();',
         'Invalid visitor trigger isolate_visitors'),
        ('DROP INDEX transports.departures_by_stop;', 'Invalid departure stop index'),
    ]:
        # The failed verify closes this connection and rolls back the injected DDL.
        command(PG / 'psql', '-Xq', '-v', 'ON_ERROR_STOP=1', '-d', DATABASE,
                '-c', 'BEGIN; ' + fault, '-f', 'verify/017_review_fixes.sql',
                refusal=failure)
    command(PG / 'psql', '-Xq', '-v', 'ON_ERROR_STOP=1', '-d', DATABASE,
            '-c', 'BEGIN; ALTER TABLE catalogue.activations DISABLE TRIGGER visitor_release;',
            '-f', 'verify/020_retained_decisions.sql', refusal='Invalid visitor trigger visitor_release')
    registry('verify')
    registry('revert', '-y', '--to', '016_visitor_contributions')
    registry('verify', '--to', '016_visitor_contributions')
    if run(cluster, "SELECT to_regclass('transports.departures_by_stop') IS NULL;") != 't':
        raise AssertionError('Stop index survived 017 revert')
    registry('revert', '-y', '--to', '013_operations')
    oid = run(cluster, "SELECT 'api.transport_trip_patterns(text,text,text[])'::regprocedure::oid;")
    run(cluster, r"""
        CREATE ROLE fixture_load LOGIN IN ROLE egi_transport_loader;
        CREATE ROLE fixture_read LOGIN IN ROLE egi_transport_reader;
        SELECT access.register_machine('fixture_load','Module loader');
        SELECT access.register_machine('fixture_read','Module reader');
        SET SESSION AUTHORIZATION fixture_load;
        BEGIN;
        SELECT api.transport_begin_load('roma_mobilita',repeat('d',64)||'-6',
            repeat('d',64),'egi-transport/6',
            '{"patterns":1,"trips":1,"departure_rows":0,"minute_count":0}') AS h \gset
        SELECT api.transport_append(:'h','patterns',
            '[{"pattern":1,"route_id":"001","direction_id":"","headsign":"West"}]');
        SELECT api.transport_append(:'h','trips','[{"pattern":1,"trip_id":"007"}]');
        SELECT api.transport_finish(:'h');
        COMMIT;""")
    verify('West')
    preflight = [PG / 'psql', '-XqAt', '-U', 'fixture_load', '-d', DATABASE,
                 '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=verbose', '-c',
                 'BEGIN READ ONLY; SELECT * FROM api.adapter_baseline(); COMMIT;']
    command(*preflight, refusal='42883')
    registry('deploy', '--verify', '--to', '014_adapter_baseline')
    if command(*preflight).strip() != 'egi_catalogue|014_adapter_baseline|6cb9cee01d76ee50eef7bd652f1a796a69cbf3b6':
        raise AssertionError('Previous prefix did not attest')
    run(cluster, """
        CREATE ROLE legacy_editor LOGIN IN ROLE egi_app_editor;
        CREATE ROLE legacy_broker LOGIN IN ROLE egi_session_broker;
        SELECT access.bootstrap_admin('existing','Existing account',repeat('1',64));
        SET SESSION AUTHORIZATION legacy_broker;
        SELECT api.accept_invitation(repeat('1',64),'password','fixture',NULL,NULL,'totp');
        SELECT api.open_session((SELECT account_id FROM api.password_material('existing')),
            repeat('a',64),'password',true);
        SET SESSION AUTHORIZATION legacy_editor;
        BEGIN;
        SELECT api.verify_session(repeat('a',64),'write')->>'actor_id' AS creator \\gset
        SELECT api.catalogue_create(gen_random_uuid(),'existing','Preserved') AS cat \\gset
        SELECT api.set_grants('catalogue',:'cat',:'creator','{}');
        COMMIT;""")
    # Include the Sqitch registry in a populated 014 export. Keep the
    # registered roles on this private cluster and upgrade only the copy.
    archive = root / 'prefix.dump'
    command(PG / 'pg_dump', '-Fc', '-f', archive, DATABASE)
    command(PG / 'createdb', '-T', 'template0', 'prefix_copy')
    command(PG / 'pg_restore', '--exit-on-error', '--single-transaction', '-d', 'prefix_copy', archive)
    command(PG / 'psql', '-X', '-v', 'ON_ERROR_STOP=1', '-d', 'prefix_copy', '-c',
            'REVOKE TEMPORARY, CREATE ON DATABASE prefix_copy FROM PUBLIC')
    for action in ('deploy', 'verify'):
        command(sqitch, action, '--db-client', PG / 'psql', 'db:pg:prefix_copy')
    copy_check = ['prefix_copy' if str(arg) == DATABASE else arg for arg in preflight]
    registry('deploy', '--verify', '--to', '015_recovery_attestation')
    if command(*preflight).strip() != 'egi_catalogue|015_recovery_attestation|9826cd93100baf9eb43b7cbc0e5559cb6c0e49eb':
        raise AssertionError('Recovery prefix did not attest')
    registry('deploy', '--verify', '--to', '016_visitor_contributions')
    if command(*preflight).strip() != 'egi_catalogue|016_visitor_contributions|1d3502181654b935a7c12d9d74713369f36e1748':
        raise AssertionError('Visitor prefix did not attest')
    registry('deploy', '--verify', '--to', '017_review_fixes')
    if command(*preflight).strip() != 'egi_catalogue|017_review_fixes|ad9ae9e16250894b8fe54c94eefd75ec04107a27':
        raise AssertionError('Review prefix did not attest')
    registry('deploy', '--verify', '--to', '018_editorial_safeguards')
    if command(*preflight).strip() != 'egi_catalogue|018_editorial_safeguards|d047d404b86bc34dc0c9aaa15a6657201a48bea5':
        raise AssertionError('Editorial prefix did not attest')
    run(cluster, r'\i tests/contract/retained-before-019.sql')
    registry('deploy', '--verify', '--to', '019_editorial_lineage')
    if command(*preflight).strip() != 'egi_catalogue|019_editorial_lineage|f0675aac175556a72c318a6de4999ab9df89b8af':
        raise AssertionError('Lineage prefix did not attest')
    run(cluster, "\\set editor legacy_editor\n\\set submitter legacy_intake\n\\set legacy_title true\n"
                 "\\i tests/contract/retained-empty.sql")
    editor_preflight = ['legacy_editor' if arg == 'fixture_load' else arg for arg in preflight]
    registry('deploy', '--verify', '--to', '020_retained_decisions')
    if command(*editor_preflight).strip() != 'egi_catalogue|020_retained_decisions|4d472cb80eb825efc35ae5030dea3bd6b4de8e5c':
        raise AssertionError('Previous editorial baseline did not attest')
    run(cluster, "\\set editor legacy_editor\n\\set legacy_title true\n\\i tests/contract/recheck-empty.sql")
    print('PASS 019 repeated empty decisions after upgrade to 020')
    for slug in ('prior-correction', 'prior-resolution'):
        run(cluster, f"\\set slug {slug}\n\\i tests/contract/retained-after-019.sql")
    run(cluster, r'\i tests/contract/retained-replay.sql')
    print('PASS retained 018 field origins, detached reports, restoration and receipt replay')
    registry('deploy', '--verify')
    if command(*editor_preflight).strip() != 'egi_catalogue|021_preparation_purge|2aac7ffe6c3095d423b3f14806472863a7a1351f':
        raise AssertionError('Upgraded editorial baseline did not attest')
    if run(cluster, "SELECT count(*) FROM catalogue.catalogues JOIN catalogue.visitor_settings "
                    "USING(catalogue_id) WHERE slug='existing';") != '1':
        raise AssertionError('Visitor policy missing for existing catalogue')
    if command(*copy_check) != command(*preflight):
        raise AssertionError('Upgraded 014 dump differs from live upgrade')
    if command(*preflight).strip() != 'egi_catalogue|020_retained_decisions|4d472cb80eb825efc35ae5030dea3bd6b4de8e5c':
        raise AssertionError('Upgrade did not attest')
    # Provisioning the new source must never reinstate lost catalogue grants.
    if run(cluster, """
        SELECT access.allowed(c.created_by,'source',v.source_id,'evidence'),
            EXISTS(SELECT FROM access.grants g WHERE g.actor_id=c.created_by
                AND g.kind='catalogue' AND g.resource_id=c.catalogue_id)
        FROM catalogue.catalogues c JOIN catalogue.visitor_settings v USING(catalogue_id)
        WHERE c.slug='existing';""") != 't|f':
        raise AssertionError('Unexpected visitor source or catalogue grants')
    cat = run(cluster, "SELECT catalogue_id FROM catalogue.catalogues WHERE slug='existing';")
    command(PG / 'psql', '-Xq', '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=verbose',
            '-d', DATABASE, '-U', 'legacy_editor', '-c',
            f"BEGIN; SELECT api.verify_session(repeat('a',64),'read','{cat}'); "
            f"SELECT api.visitor_policy('{cat}');", refusal='42501')
    print('PASS trigger faults, existing origin, lost catalogue rights and exact 014 through 021 pins')
    verify('West')
    original = (root / MODULE).read_text()
    trial = [sys.executable, 'scripts/modules.py', 'trial', MODULE, '--database', DATABASE,
             '--owner', run(cluster, 'SELECT session_user;'), '--port', environment['PGPORT'],
             '--socket', cluster.path, '--data']
    (root / MODULE).write_text(version('local'))
    command(*trial, cluster.data)
    verify('West')
    command(*trial, cluster.path, '--apply', refusal='Unexpected cluster')
    verify('West')
    command(*trial, cluster.data, '--apply')
    verify('Westlocal')
    # A new overload after a successful replacement must roll back both statements.
    (root / MODULE).write_text(original + '\n' + original.replace('p_trip_ids text[]',
                              'p_trip_ids text[], extra integer'))
    command(*trial, cluster.data, '--apply', refusal='Only edits to existing function bodies')
    verify('Westlocal')
    (root / MODULE).write_text(original.replace('SECURITY DEFINER', 'SECURITY INVOKER'))
    command(*trial, cluster.data, '--apply', refusal='Only edits to existing function bodies')
    verify('Westlocal')
    (root / MODULE).write_text(original)
    command(*trial, cluster.data, '--apply')
    verify('West')

    rendered = command(sys.executable, 'scripts/modules.py', 'render', MODULE)
    command(sqitch, 'add', NAME, '-r', '021_preparation_purge', '--without', 'deploy', '--without', 'revert',
            '--without', 'verify', '-n', 'Exercise a reversible module')
    (root / 'sql/example').mkdir()
    (root / 'sql/example/original.sql').write_text(rendered)
    v1 = snapshot('first', 'original.sql')
    command(sqitch, 'tag', 'module_v1', '-n', 'Freeze the first reader')
    registry('deploy', '--verify')
    verify('Westfirst')
    run(cluster, """
        SET SESSION AUTHORIZATION fixture_load;
        DO $$
        BEGIN
            PERFORM api.adapter_baseline();
            RAISE EXCEPTION 'Unapproved later change accepted';
        EXCEPTION WHEN SQLSTATE '0A000' THEN
            IF SQLERRM <> 'adapter_baseline_incompatible' THEN RAISE; END IF;
        END $$;""")
    command('git', 'init', '--quiet')
    command('git', 'add', 'sqitch.plan', 'deploy', 'verify', 'revert', 'sql')
    tree = command('git', 'write-tree').strip()
    release = command('git', '-c', 'user.name=Test', '-c', 'user.email=test@example.invalid',
                      'commit-tree', tree, '-m', 'Private temporary snapshot').strip()
    command(sqitch, 'rework', NAME, '-n', 'Exercise the second version')
    snapshot('second', v1)
    guard = [sys.executable, 'scripts/modules.py', 'protect', release]
    command(*guard)
    archived = root / 'sql' / 'example' / v1
    old_body = archived.read_text()
    archived.write_text(old_body + '-- mutated\n')
    command(*guard, refusal='Released SQL changed')
    archived.write_text(old_body)
    names = plan_changes(root)
    modules(root, names)
    if names[-2:] != [NAME + '@module_v1', NAME] or current_changes(names)[-1] != NAME:
        raise AssertionError(names)
    registry('deploy', '--verify')
    verify('Westsecond')
    registry('verify')
    active = 'sql/example/trips_second.sql'
    command(*trial, cluster.data, refusal='Expected an active function-only module')
    command(*trial[:3], active, *trial[4:], cluster.data)
    registry('revert', '-y', '--to', '@module_v1')
    verify('Westfirst')
    registry('revert', '-y', '--to', '021_preparation_purge')
    verify('West')
    registry('deploy', '--verify')
    verify('Westsecond')
    print('PASS local trial, guarded body edits, tagged rework, historical replay and retained data')


def check_historical_automation():
    """Relabel a cited field with the 018 writer and upgrade its unchanged decisions."""
    with OwnedCluster(ROOT, PG, 65432, DATABASE) as cluster:
        names = plan_changes(ROOT)
        execute(cluster, ROOT, names[:18])
        upgrade = '\n'.join(r'\i deploy/' + name + '.sql' for name in names[18:])
        run(cluster, '\\i tests/contract/actors.sql\n\\i tests/contract/automation-relabel.sql\n'
            + upgrade + '\n\\i tests/contract/automation-recheck.sql')
    print('PASS automation of retained 018 field after native upgrade')


def check():
    """Keep tag, change, login and fixture creation in an owned temporary environment."""
    check_historical_automation()
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for folder in ('deploy', 'revert', 'verify', 'sql'):
            shutil.copytree(ROOT / folder, root / folder)
        (root / 'scripts').mkdir()
        for filename in ('sqitch.conf', 'sqitch.plan', 'scripts/plan.py', 'scripts/modules.py'):
            shutil.copy(ROOT / filename, root / filename)
        with OwnedCluster(ROOT, PG, 65432, DATABASE) as cluster:
            exercise(cluster, root)
        with OwnedCluster(ROOT, PG, 65432, DATABASE) as cluster:
            execute(cluster, root, plan_changes(root))
            print('PASS native verification of both prefixes and final reworked definition')


if __name__ == '__main__':
    check()
