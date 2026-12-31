"""Exercise attestation over separate real connections on the owned fixture."""
import sys

from fixture import check_target, scalar

READ = "BEGIN READ ONLY; SELECT * FROM api.adapter_baseline(); COMMIT;"
EXPECTED = "egi_catalogue|020_retained_decisions|4d472cb80eb825efc35ae5030dea3bd6b4de8e5c"
EDITOR_EXPECTED = "egi_catalogue|021_preparation_purge|2aac7ffe6c3095d423b3f14806472863a7a1351f"


def exercise():
    """Require the registry and check all login bindings before consumer work."""
    check_target()
    installed = scalar("SELECT to_regclass('sqitch.changes') IS NOT NULL;") == 't'
    if sys.argv[1:] != (['sqitch'] if installed else ['native']):
        raise AssertionError('Unexpected registry mode')
    for suffix in ('importer', 'evidence', 'reference', 'load', 'broker', 'editor',
                   'map', 'submitter', 'worker', 'read', 'backup', 'ops'):
        login = 'fixture_' + suffix
        if installed:
            if scalar(READ, login) != (EDITOR_EXPECTED if suffix == "editor" else EXPECTED):
                raise AssertionError(login)
            scalar("SELECT change_id FROM sqitch.changes;", login, '42501')
        else:
            if 'adapter_registry_missing' not in scalar(READ, login, '55000'):
                raise AssertionError(login)
        scalar('SELECT * FROM access.actors;', login, '42501')
    scalar('CREATE ROLE fixture_unbound LOGIN IN ROLE egi_importer;')
    scalar(READ, 'fixture_unbound', '42501')
    scalar('DROP ROLE fixture_unbound; GRANT egi_reference_writer TO fixture_importer;')
    scalar(READ, 'fixture_importer', '42501')
    scalar('REVOKE egi_reference_writer FROM fixture_importer;')
    if installed:
        # Simulate damaged registry rows only inside transactions that abort.
        for mutation, code in [
            ("DELETE FROM sqitch.changes WHERE change='021_preparation_purge'", '55000'),
            ("UPDATE sqitch.changes SET change='unexpected' WHERE change='002_access'", '0A000'),
        ]:
            scalar(f"BEGIN; {mutation}; SET LOCAL SESSION AUTHORIZATION fixture_importer; "
                   "SELECT * FROM api.adapter_baseline();", error=code)
        if scalar(READ, 'fixture_importer') != EXPECTED:
            raise AssertionError('Registry changed')
    print('PASS 12 read-only login checks, registry present', installed)


if __name__ == '__main__':
    exercise()
