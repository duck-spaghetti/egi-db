"""Rehearse loss of the primary after a database dump using only synthetic rows."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
from uuid import uuid4

from baseline import EXPECTED, READ
from fixture import ROOT, Session, check_target, command, literal, scalar


BACKUP = 'fixture_backup'
RECOVERY = 'egi_restored'
ADMIN = "BEGIN; SELECT api.verify_session(repeat('a',64),'write'); "


def require(ok, message):
    """Raise unconditionally when the recovery invariant is false."""
    if not ok:
        raise AssertionError(message)


def restored(sql, user=None, error=None):
    """Address only the second database in the verified cluster."""
    data = subprocess.run(command(user) + ['-d', RECOVERY], input=sql, text=True,
                          capture_output=True, timeout=30)
    if error is not None:
        require(data.returncode and f'ERROR:  {error}:' in data.stderr, data.stderr[-1200:] or 'Unexpected success')
    elif data.returncode:
        raise AssertionError(data.stderr[-1400:])
    return data.stdout.strip()


def secondary():
    """Publish a registry head and acknowledge its committed high-water mark."""
    data = json.loads(scalar('SELECT api.registry_export();', BACKUP))
    require(data['nonce'] is not None, 'Expected a revocation marker')
    scalar(f"SELECT api.registry_ack('{data['nonce']}','{data['digest']}');", BACKUP)
    return data


def prepare():
    """Only these synthetic actors and captures are used by the loss scenario."""
    test = ROOT / 'tests/contract'
    data = scalar(r"\i '" + str(test / 'ai-fixture.sql') + "'\n"
                  "SELECT :'source',:'acq',:'prep';")
    source, acq, prep = data.splitlines()[-1].split('|')
    data = scalar("BEGIN;\n\\set slug restore-13\n" + r"\i '" + str(test / 'release-fixture.sql') + "'\n"
                  "SELECT :'cat',:'listing',:'version',:'component'; COMMIT;")
    cat, listing, version, phone = data.splitlines()[-1].split('|')
    importer = scalar("SELECT actor_id FROM access.actors WHERE database_role='fixture_importer';")
    other = scalar("SELECT actor_id FROM access.actors WHERE database_role='fixture_reference';")
    scalar(ADMIN + f"""
        SELECT api.set_grants('source','{source}','{importer}','{{read,evidence}}');
        SELECT api.set_grants('preparation','{prep}','{importer}','{{read}}');
        COMMIT;""", 'fixture_editor')
    return source, acq, prep, cat, listing, version, phone, importer, other


def freeze(binary, database=None):
    """Dump the very snapshot used to read the manifest, before finalization."""
    execute = restored if database else scalar
    backup = execute("SELECT api.backup_begin(now()+interval '2 days');", BACKUP)
    keeper = Session(BACKUP, database)
    try:
        frozen, snapshot = keeper.query(f"""BEGIN ISOLATION LEVEL REPEATABLE READ;
            SELECT api.backup_manifest('{backup}'); SELECT pg_export_snapshot();""").splitlines()
        dump = subprocess.run([binary / 'pg_dump', '-Fc', '--snapshot', snapshot] + (['-d', database] if database else []),
                              timeout=75, capture_output=True)
        require(not dump.returncode, dump.stderr[-1200:])
        keeper.query('COMMIT;')
    finally:
        keeper.close()
    execute(f"SELECT api.backup_finish('{backup}',{literal(frozen)},'secondary-copy-1');", BACKUP)
    return backup, json.loads(frozen), dump.stdout


def checked(sql, error=None, database=RECOVERY):
    """Check a fresh connection, then commit a distinct write on that backend."""
    client = Session(BACKUP, database)
    try:
        if scalar("SELECT to_regclass('sqitch.changes') IS NOT NULL;") == 't':
            require(client.query(READ) == EXPECTED, 'Unexpected recovery baseline')
        client.start("BEGIN; " + sql + " COMMIT;")
        return client.finish(error)
    finally:
        client.close()


def closed_checks(close, nonce):
    """Check owner-only preflight, denial of normal activity and live-lease replacement."""
    registered = scalar("SELECT to_regclass('sqitch.changes') IS NOT NULL;") == 't'
    if registered:
        require(restored(READ, BACKUP) == EXPECTED, 'Closed backup login')
    else:
        restored(READ, BACKUP, '55000')
    for role in ('broker', 'editor', 'worker', 'submitter', 'map', 'read', 'importer',
                 'reference', 'load', 'evidence', 'ops', 'denied'):
        restored(READ, 'fixture_' + role, '42501')
    for stmt in ('SELECT * FROM api.adapter_baseline();', 'SELECT api.registry_export();',
                 "SELECT api.backup_begin(now()+interval '1 day');", 'SELECT * FROM access.actors;'):
        restored(stmt, BACKUP, '42501')
    restored("CREATE ROLE other_backup LOGIN IN ROLE egi_evidence_backup;")
    restored(READ, 'other_backup', '42501')
    restored("SELECT access.register_machine('other_backup','Other operator');")
    restored(READ, 'other_backup', '42501')
    replacement = close.replace(nonce, str(uuid4()))
    restored(replacement, 'other_backup', '42501')
    restored(replacement, BACKUP, '40001')
    # Change only the disposable restored fixture. A disabled owner must
    # fail even when the name, role OID, membership and nonce all match.
    restored("UPDATE access.actors SET enabled=false WHERE database_role='fixture_backup';")
    restored(READ, BACKUP, '42501')
    restored("UPDATE access.actors SET enabled=true WHERE database_role='fixture_backup';")
    restored("GRANT egi_importer TO fixture_backup;")
    restored(READ, BACKUP, '42501')
    restored("REVOKE egi_importer FROM fixture_backup;")
    if registered:
        restored("ALTER SCHEMA sqitch RENAME TO isolated_registry;")
        restored(READ, BACKUP, '55000')
        restored("ALTER SCHEMA isolated_registry RENAME TO sqitch;")
        restored("UPDATE sqitch.changes SET change='unexpected' WHERE change='002_access';")
        restored(READ, BACKUP, '0A000')
        restored("UPDATE sqitch.changes SET change='002_access' WHERE change='unexpected';")
    # Change only the restored fixture clock data. Expiry permits renewal, never opening.
    restored("UPDATE sources.restore_attempts SET created_at=now()-interval '2 hours', "
             "expires_at=now()-interval '1 hour' WHERE completed_at IS NULL;")
    checked(f"SELECT api.restore_open('{nonce}','{{}}','bad','{{}}','[]');", '40001')
    restored(replacement, 'other_backup', '42501')


def repeat_restore(binary, prior):
    """Take a second exported snapshot of the recovered DB and open its independent copy."""
    backup, frozen, dump = freeze(binary, RECOVERY)
    head = json.loads(checked('SELECT api.registry_export();'))
    require(head['nonce'] is None and head['digest'] == prior['digest'], 'Unacknowledged secondary')
    database = 'egi_restored_again'
    scalar('CREATE DATABASE ' + database + ' TEMPLATE template0;')
    scalar('REVOKE TEMPORARY, CREATE ON DATABASE ' + database + ' FROM PUBLIC;')
    subprocess.run([binary / 'pg_restore', '--exit-on-error', '--single-transaction',
                    '--dbname', database], input=dump, check=True, timeout=75)
    nonce = uuid4()
    checked(f"SELECT api.restore_close('{backup}','{nonce}','{head['digest']}',now()+interval '20 minutes');",
            database=database)
    copies = [dict(x, region='second', bucket='synthetic', key='second/' + x['content_id'],
                   media_type='application/octet-stream') for x in frozen['contents']]
    checked(f"SELECT api.restore_open('{nonce}',{literal(frozen)},'secondary-copy-1',"
            f"{literal(head['registry'])},{literal(copies)});", database=database)
    published = json.loads(checked('SELECT api.registry_export();', database=database))
    require(published['registry']['high'] == prior['registry']['high'] + 1, 'Second high-water mark')
    require(published['registry']['suppressed'] == prior['registry']['suppressed'], 'Suppression lost')
    checked(f"SELECT api.registry_ack('{nonce}','{published['digest']}');", database=database)


def exercise():
    """Verify closure, failed replays, manifest fidelity and least-authority restoration."""
    check_target()
    binary = Path(command()[0]).parent
    source, acq, prep, cat, listing, version, phone, importer, other = prepare()
    # The independent registry does not encode the intake policy. Keep
    # one otherwise unchanged catalogue enabled across the backup.
    intake = scalar(ADMIN + "SELECT api.catalogue_create(gen_random_uuid(),'restore-intake','Recovery'); COMMIT;",
                    'fixture_editor').splitlines()[-1]
    scalar(ADMIN + f"SELECT api.intake_setting('{intake}',true,'Open'); COMMIT;", 'fixture_editor')
    backup, frozen, dump = freeze(binary)
    scalar(ADMIN + f"SELECT api.intake_setting('{intake}',false,'Closed'); COMMIT;", 'fixture_editor')
    protect = f"SELECT api.contact_protect('{cat}','{listing}','{version}','{phone}',0,'after backup');"
    scalar(ADMIN + protect, 'fixture_editor', '55000')
    scalar(ADMIN + f"""
        SELECT api.registry_begin(gen_random_uuid());
        SELECT api.set_grants('source','{source}','{importer}','{{read}}');
        SELECT api.set_grants('source','{source}','{other}','{{read}}');
        {protect}
        COMMIT;""", 'fixture_editor')
    secondary()
    scalar(f"""BEGIN; SELECT api.registry_begin(gen_random_uuid());
        SELECT api.evidence_suppress('{source}','{acq}','suppress after backup'); COMMIT;""", 'fixture_evidence')
    head = secondary()
    scalar('CREATE DATABASE ' + RECOVERY + ' TEMPLATE template0;')
    scalar('REVOKE TEMPORARY, CREATE ON DATABASE ' + RECOVERY + ' FROM PUBLIC;')
    scalar("ALTER DATABASE " + RECOVERY + " SET track_functions TO 'all';")
    recovered = subprocess.run([binary / 'pg_restore', '--exit-on-error', '--single-transaction',
                                '--dbname', RECOVERY], input=dump, capture_output=True, timeout=75)
    require(not recovered.returncode, recovered.stderr[-1600:])
    require(restored("SELECT current_setting('data_directory'),current_database(),inet_server_addr() IS NULL;")
            == str(Path(os.environ['PGHOST']) / 'data') + '|' + RECOVERY + '|t', 'Wrong temporary target')
    require(restored(f"SELECT manifest IS NULL FROM sources.backup_sets WHERE backup_id='{backup}';") == 't',
            'Pending manifest scenario required')
    nonce = str(uuid4())
    close = f"SELECT api.restore_close('{backup}','{nonce}','{head['digest']}',now()+interval '20 minutes');"
    restored(close, 'fixture_importer', '42501')
    restored(close.replace('20 minutes', '-1 hour'), BACKUP, '22023')
    checked(close)
    closed_checks(close, nonce)
    # Roles are cluster-wide. Remove this restored-only synthetic login before
    # verifying role membership on the original database.
    restored('DROP ROLE other_backup; CREATE ROLE other_backup LOGIN IN ROLE egi_evidence_backup;')
    restored(READ, 'other_backup', '42501')
    restored('DROP ROLE other_backup;')
    prior = nonce
    nonce = str(uuid4())
    close = close.replace(prior, nonce)
    checked(close)
    restored(close, BACKUP, '40001')
    restored('SELECT api.public_sequence();', 'fixture_map', '42501')
    restored(f"SELECT api.evidence_read('{source}','{acq}');", 'fixture_evidence', '42501')
    restored("SELECT api.verify_session(repeat('a',64),'read');", 'fixture_editor', '42501')
    require(not restored("SELECT * FROM api.password_material('testadmin');", 'fixture_broker'), 'Broker open')
    # Rehearse a known secondary byte copy. The other fixtures exercise
    # manifest descriptors only, including synthetic multi-gigabyte lengths.
    document = b'Pasti Test Altro Penne +39 06 1234 5678 test@example.invalid'
    with tempfile.TemporaryDirectory(dir=os.environ['PGHOST']) as tmp:
        snapshot = Path(tmp) / 'secondary'
        snapshot.write_bytes(document)
        replacement = Path(tmp) / 'recovered'
        replacement.write_bytes(snapshot.read_bytes())
        payload = replacement.read_bytes()
        digest = hashlib.sha256(payload).hexdigest()
        require(any(x['sha256'] == digest and x['size'] == len(payload) for x in frozen['contents']),
                'Cannot match recovered original to frozen manifest')
    copies = [dict(x, region='recovery', bucket='synthetic', key='secondary/' + x['content_id'],
                   media_type='application/octet-stream') for x in frozen['contents']]

    def reopen(registry, locations):
        """Pass documents through the same command after each failed validation."""
        return (f"SELECT api.restore_open('{nonce}',{literal(frozen)},'secondary-copy-1',"
                f"{literal(registry)},{literal(locations)});")

    restored(reopen(dict(head['registry'], high=0), copies), BACKUP, '40001')
    restored(reopen(head['registry'], copies[:-1]), BACKUP, '22023')
    bad = copies[:-1] + [dict(copies[-1], size=copies[-1]['size'] + 1)]
    restored(reopen(head['registry'], bad), BACKUP, '22000')
    bad_digest = copies[:-1] + [dict(copies[-1], sha256='e' * 64)]
    restored(reopen(head['registry'], bad_digest), BACKUP, '22000')
    require(restored('SELECT count(*) FROM sources.storage_locations WHERE recovered;') == '0',
            'Partial recovered paths escaped rollback')
    restored('SELECT api.public_sequence();', 'fixture_map', '42501')
    checked(reopen(head['registry'], copies).replace(nonce, prior), '40001')
    # Force a failure on the last write, after location and grant changes.
    restored("""CREATE FUNCTION public.inject_late_failure() RETURNS trigger LANGUAGE plpgsql
             AS $$ BEGIN RAISE EXCEPTION 'fixture failure'; END $$;
             CREATE TRIGGER late_failure BEFORE INSERT ON access.events FOR EACH ROW
             WHEN (NEW.action='restored') EXECUTE FUNCTION public.inject_late_failure();""")
    checked(reopen(head['registry'], copies), 'P0001')
    restored("DROP TRIGGER late_failure ON access.events; DROP FUNCTION public.inject_late_failure();")
    require(restored("SELECT count(*) FROM sources.storage_locations WHERE recovered;") == '0',
            'Late failure leaked changes')
    restored(READ, 'fixture_importer', '42501')
    result = json.loads(checked(reopen(head['registry'], copies)))
    require(restored("SELECT count(*)>0 AND bool_and(code_hash IS NULL) FROM catalogue.visitor_receipts;")
            == 't', 'Restored visitor credential survived')
    require(restored("SELECT bool_or(state='quarantined') AND bool_and(state IN "
                     "('quarantined','admitted','disposed')) FROM sources.visitor_uploads;")
            == 't', 'Restored temporary evidence accessible')
    require(result['quarantined'] >= 1 and result['revoked'] >= 1 and result['suppressed'] >= 1, result)
    restored(reopen(head['registry'], copies), BACKUP, '40001')
    restored(f"SELECT api.evidence_read('{source}','{acq}');", 'fixture_evidence', '42501')
    restored("SELECT api.verify_session(repeat('a',64),'read');", 'fixture_editor', '42501')
    require(restored(f"""SELECT access.allowed('{importer}','source','{source}','read'),
            access.allowed('{importer}','source','{source}','evidence'),
            access.allowed('{other}','source','{source}','read'),sources.available('{acq}'),
            (SELECT enabled FROM catalogue.catalogues WHERE catalogue_id='{cat}'),
            EXISTS(SELECT FROM catalogue.catalogues WHERE active_release IS NOT NULL);""") == 't|f|f|f|f|f',
            'Recovered rights or exposure exceeded the secondary ceiling')
    require(restored("SELECT bool_and(x->>'region'='recovery') FROM jsonb_array_elements(sources.content_manifest()) x;")
            == 't', 'Primary locations still used')
    policy = json.loads(restored(f"SELECT api.visitor_policy('{intake}');", 'fixture_submitter'))
    require(not any(policy[key] for key in ('enabled', 'general', 'new_service', 'attachments'))
            and policy['max_files'] == policy['max_bytes'] == policy['reports_hour'] == 1,
            'Restored visitor collection must remain closed')
    published = json.loads(checked('SELECT api.registry_export();'))
    require(published['nonce'] == nonce and published['registry']['high'] == head['registry']['high'] + 1,
            'Registry high-water mark lost')
    checked(f"SELECT api.registry_ack('{nonce}','{published['digest']}');")
    repeat_restore(binary, published)
    print('PASS exported snapshot, closed restore, rollback, registry replay, quarantine and expired lease')
    print('PASS synthetic copies', len(copies), 'dump bytes', len(dump))


if __name__ == '__main__':
    exercise()
