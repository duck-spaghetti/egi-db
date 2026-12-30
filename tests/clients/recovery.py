"""Rehearse loss of the primary after a database dump using only synthetic rows."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
from uuid import uuid4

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


def freeze(binary):
    """Dump the very snapshot used to read the manifest, before finalization."""
    backup = scalar("SELECT api.backup_begin(now()+interval '2 days');", BACKUP)
    keeper = Session(BACKUP)
    try:
        frozen, snapshot = keeper.query(f"""BEGIN ISOLATION LEVEL REPEATABLE READ;
            SELECT api.backup_manifest('{backup}'); SELECT pg_export_snapshot();""").splitlines()
        dump = subprocess.run([binary / 'pg_dump', '-Fc', '--snapshot', snapshot],
                              timeout=75, capture_output=True)
        require(not dump.returncode, dump.stderr[-1200:])
        keeper.query('COMMIT;')
    finally:
        keeper.close()
    scalar(f"SELECT api.backup_finish('{backup}',{literal(frozen)},'secondary-copy-1');", BACKUP)
    return backup, json.loads(frozen), dump.stdout


def exercise():
    """Verify closure, failed replays, manifest fidelity and least-authority restoration."""
    check_target()
    binary = Path(command()[0]).parent
    source, acq, prep, cat, listing, version, phone, importer, other = prepare()
    backup, frozen, dump = freeze(binary)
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
    restored(close, BACKUP)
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
    result = json.loads(restored(reopen(head['registry'], copies), BACKUP))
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
    published = json.loads(restored('SELECT api.registry_export();', BACKUP))
    require(published['nonce'] == nonce and published['registry']['high'] == head['registry']['high'] + 1,
            'Registry high-water mark lost')
    restored(f"SELECT api.registry_ack('{nonce}','{published['digest']}');", BACKUP)
    print('PASS exported snapshot, closed restore, rollback, registry replay, quarantine and expired lease')
    print('PASS synthetic copies', len(copies), 'dump bytes', len(dump))


if __name__ == '__main__':
    exercise()
