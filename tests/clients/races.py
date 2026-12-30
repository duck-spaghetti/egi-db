"""Prove concurrent consumer operations serialize at the intended resource."""
import json
from fixture import ROOT, check_target, literal, pair, scalar

EDITOR = 'fixture_editor'
WORKER = 'fixture_worker'
IMPORTER = 'fixture_importer'
ADMIN = "BEGIN; SELECT api.verify_session(repeat('a',64),'write'); "
OTHER = "BEGIN; SELECT api.verify_session(repeat('b',64),'write'); "


def assert_result(actual, expected):
    """Report a mismatched fixture value even with Python optimizations enabled."""
    if actual != expected:
        raise AssertionError(f'Expected {expected!r}, got {actual!r}')


def setup():
    """Grant separate editor and importer roles a single synthetic workspace."""
    info = scalar(r"\i '" + str(ROOT / 'tests/contract/ai-fixture.sql') + "'\n"
                  "SELECT :'prep',:'source',:'acq',:'run',:'fact',:'alt',:'third',:'admin';")
    prep, source, acq, run, fact, alt, third, admin = info.splitlines()[-1].split('|')
    other = scalar("SELECT actor_id FROM access.accounts WHERE login_name='testeditor';")
    machine = scalar("SELECT actor_id FROM access.actors WHERE database_role='fixture_importer';")
    scalar(ADMIN + f"""
        SELECT api.set_grants('preparation','{prep}','{other}','{{read,edit,adopt}}');
        SELECT api.set_grants('preparation','{prep}','{machine}','{{read,edit,run,evidence}}');
        SELECT api.set_grants('source','{source}','{machine}','{{read,evidence}}');
        COMMIT;""", EDITOR)
    return prep, acq, run, fact, alt, third, admin, other


def budget(prep, fact, alt):
    """Two live leases each fit the budget individually but cannot both reserve."""
    limits = {'max_input': 1000000, 'max_output': 1000000, 'input_rate': 3000000,
              'output_rate': 3000000, 'cached_rate': 0}
    config = scalar("SELECT configuration_id FROM ai.settings;") or None
    scalar(f"SELECT api.ai_configure({literal(config)},'budget-race','fixture',{literal(limits)},true);", 'fixture_ops')
    scalar(ADMIN + f"""
        SELECT api.ai_request('{prep}','{fact}',gen_random_uuid());
        SELECT api.ai_request('{prep}','{alt}',gen_random_uuid());
        COMMIT;""", EDITOR)
    with pair(WORKER, WORKER) as (first, second):
        a = json.loads(first.query('SELECT api.ai_claim(gen_random_uuid());'))
        b = json.loads(second.query('SELECT api.ai_claim(gen_random_uuid());'))
        if a['job_id'] == b['job_id']:
            raise AssertionError('The same lease was claimed twice')
        dispatch = first.query(f"BEGIN; SELECT api.ai_dispatch('{a['job_id']}','{a['lease']}');")
        second.start(f"BEGIN; SELECT api.ai_dispatch('{b['job_id']}','{b['lease']}');")
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('54000')
        assert_result(scalar("SELECT sum(reserved) FROM ai.budget_periods;"), '6000000')
        assert_result(scalar(f"SELECT count(*) FROM ai.budget_reservations WHERE job_id='{b['job_id']}';"), '0')
        scalar(f"SELECT api.ai_fail('{b['job_id']}','{b['lease']}',NULL,'budget');", WORKER)
        usage = {'input_tokens': 1, 'output_tokens': 1, 'cached_input_tokens': 0}
        first.query(f"SELECT api.ai_finish('{a['job_id']}','{a['lease']}','{dispatch}',{literal(usage)},'[]');")
        assert_result(scalar("SELECT sum(reserved) FROM ai.budget_periods;"), '0')
    print('PASS competing reservations and settlement')


def revoke(prep, claim, admin):
    """A dispatch waiting on a revoked grant cannot charge or send after commit."""
    job = scalar(ADMIN + f"SELECT api.ai_request('{prep}','{claim}',gen_random_uuid()); COMMIT;",
                 EDITOR).splitlines()[-1]
    lease = json.loads(scalar('SELECT api.ai_claim(gen_random_uuid());', WORKER))
    assert_result(lease['job_id'], job)
    with pair(EDITOR, WORKER) as (first, second):
        first.query(ADMIN + f"""
            SELECT api.registry_begin(gen_random_uuid());
            SELECT api.set_grants('preparation','{prep}','{admin}','{{read,manage,edit,evidence}}');""")
        second.start(f"SELECT api.ai_dispatch('{job}','{lease['lease']}');")
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('42501')
    assert_result(scalar(f"SELECT count(*) FROM ai.budget_reservations WHERE job_id='{job}';"), '0')
    head = json.loads(scalar('SELECT api.registry_export();', 'fixture_backup'))
    scalar(f"SELECT api.registry_ack('{head['nonce']}','{head['digest']}');", 'fixture_backup')
    scalar(ADMIN + f"SELECT api.ai_cancel('{prep}','{job}'); COMMIT;", EDITOR)
    print('PASS loss of permission during dispatch')


def competing_edits(prep, acq, run):
    """The first writer wins and an in-flight importer comparison also expires."""
    row = {'key': 'race', 'expected': None, 'kind': 'organization', 'state': 'ready',
           'body': {'name': 'Start', 'original_language': 'it'}}

    def save():
        """Use a fresh request handle with the same exact prior version."""
        return f"SELECT api.preparation_save('{prep}',gen_random_uuid(),{literal([row])},'edit');"

    saved = scalar(ADMIN + save() + ' COMMIT;', EDITOR)
    row['expected'] = json.loads(saved.splitlines()[-1])['items'][0]['item_version']
    with pair(EDITOR, EDITOR) as (first, second):
        row['body']['name'] = 'Winner'
        newer = json.loads(first.query(ADMIN + save()).splitlines()[-1])
        row['body']['name'] = 'Rejected'
        second.start(OTHER + save())
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('40001')
    row['expected'] = newer['items'][0]['item_version']
    batch = {'acquisition_id': acq, 'run_id': run, 'complete': True, 'items': []}
    token = scalar(f"SELECT api.sync_stage('{prep}',gen_random_uuid(),{literal(batch)})->>'token';", IMPORTER)
    with pair(EDITOR, IMPORTER) as (first, second):
        row['body']['name'] = 'Final'
        first.query(ADMIN + save())
        second.start(f"SELECT api.sync_confirm('{prep}','{token}');")
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('40001')
    assert_result(scalar(f"SELECT count(*) FROM preparation.item_versions WHERE preparation_id='{prep}';"), '3')
    assert_result(scalar(f"SELECT count(*) FROM preparation.sync_versions WHERE token='{token}';"), '0')
    assert_result(scalar(f"SELECT api.preparation_read('{prep}')#>>'{{items,0,body,name}}';", IMPORTER), 'Final')
    print('PASS competing edits and stale importer confirmation')


if __name__ == '__main__':
    check_target()
    workspace, capture, batch_run, first_fact, second_fact, third_fact, principal, moderator = setup()
    budget(workspace, first_fact, second_fact)
    revoke(workspace, third_fact, principal)
    competing_edits(workspace, capture, batch_run)
