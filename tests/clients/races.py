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


def evidence_fence():
    """Both acquisition orders use a controlled retry without losing the intent."""
    writer = 'fixture_evidence'
    src = literal({'name': 'Fence fixture', 'source_kind': 'fixture'})
    source = scalar(f"SELECT api.source_register(gen_random_uuid(),{src});", writer)
    actor = scalar("SELECT actor_id FROM access.actors WHERE database_role='fixture_evidence';")
    acquire = "SELECT api.registry_begin(gen_random_uuid());"
    revoke = f"SELECT api.set_grants('source','{source}','{actor}','{{read}}');"
    for action in ('ROLLBACK', 'COMMIT'):
        body = literal(dict(operation='original', resource=action, sha256='d' * 64, byte_length=2,
                            media_type='text/plain', acquired_at=None, provenance={}))
        op = scalar(f"SELECT api.evidence_begin('{source}',gen_random_uuid(),{body});", writer)
        desc = literal(dict(region='test', bucket='test', key=op, sha256='d' * 64, size=2, media_type='text/plain'))
        finish = f"SELECT api.evidence_finish('{op}',{desc});"
        with pair(EDITOR, writer) as (admin, producer):
            admin.query(ADMIN + acquire)
            producer.start(finish)
            if 'registry_busy' not in producer.finish('40001'):
                raise AssertionError('Writer must not wait behind the registry')
            admin.query(revoke + action + ';')
        assert_result(json.loads(scalar(f"SELECT api.evidence_status('{op}');", writer))['status']
                      if action == 'ROLLBACK' else scalar(
                          f"SELECT status FROM sources.intents WHERE operation_id='{op}';"), 'pending')
        if action == 'ROLLBACK':
            with pair(EDITOR, writer) as (admin, producer):
                original = producer.query('BEGIN; ' + finish)
                admin.start(ADMIN + acquire)
                if 'registry_busy' not in admin.finish('40001'):
                    raise AssertionError('Coordinator must retry in a fresh transaction')
                producer.query('COMMIT;')
            assert_result(scalar(finish, writer), original)
        else:
            head = json.loads(scalar('SELECT api.registry_export();', 'fixture_backup'))
            scalar(f"SELECT api.registry_ack('{head['nonce']}','{head['digest']}');", 'fixture_backup')
            scalar(finish, writer, '42501')
        assert_result(scalar(f"SELECT count(*) FROM sources.acquisitions WHERE operation_id='{op}';"),
                      '1' if action == 'ROLLBACK' else '0')
    print('PASS registry first, writer first, committed and rolled back revocation')


def visitor_retries():
    """Overlapping retries share the report and its tracking receipt."""
    cat = scalar("SELECT catalogue_id FROM catalogue.catalogues WHERE slug='visitor16';")
    request = scalar("SELECT gen_random_uuid();")
    form = literal({'kind': 'general', 'text': 'Overlapping submissions'})
    statement = f"SELECT api.visitor_submit('{cat}','{request}',repeat('9',64),{form},'{{}}');"
    with pair('fixture_submitter', 'fixture_submitter') as (first, second):
        first.query("BEGIN; " + statement)
        second.start(statement)
        first.wait_for(second)
        first.query("COMMIT;")
        second.finish()
    assert_result(scalar(f"SELECT count(*) FROM catalogue.reports WHERE request_key='{request}';"), '1')
    print('PASS concurrent visitor submission replay')


def visitor_limits():
    """A submission waiting on a policy change must recheck the selected slot."""
    row = scalar("SELECT u.catalogue_id,u.request_key,u.upload_id,v.revision "
                 "FROM sources.visitor_uploads u JOIN catalogue.visitor_settings v USING(catalogue_id) "
                 "JOIN catalogue.catalogues c USING(catalogue_id) WHERE c.slug='visitor16' "
                 "AND u.slot=5 AND u.state='clean' AND u.report_id IS NULL;")
    cat, request, upload, revision = row.split('|')
    form = literal({'kind': 'general'})
    limit = literal({'max_files': 1})
    with pair(EDITOR, 'fixture_submitter') as (manager, intake):
        manager.query(ADMIN + f"SELECT api.visitor_configure('{cat}',{revision},{limit},'Reduce');")
        intake.start(f"SELECT api.visitor_submit('{cat}','{request}',repeat('c',64),{form},"
                     f"ARRAY['{upload}']::uuid[]);")
        manager.wait_for(intake)
        manager.query("COMMIT;")
        if 'invalid_file_set' not in intake.finish('22023'):
            raise AssertionError('Expected rejection on the new slot limit')
    assert_result(scalar(f"SELECT count(*) FROM catalogue.reports WHERE request_key='{request}';"), '0')
    print('PASS concurrent reduction rejects an earlier high slot')


def visitor_fence():
    """Admission must not hold the registry lock while waiting for the catalogue."""
    row = scalar("SELECT u.catalogue_id,u.report_id,u.upload_id FROM sources.visitor_uploads u "
                 "JOIN catalogue.catalogues c USING(catalogue_id) WHERE c.slug='visitor16' "
                 "AND u.state='clean' AND u.report_id IS NOT NULL ORDER BY u.slot LIMIT 1;")
    cat, report, upload = row.split('|')
    account = scalar("SELECT account_id FROM access.accounts WHERE login_name='testadmin';")
    scalar(f"SELECT api.open_session('{account}',repeat('8',64),'password',true);", 'fixture_broker')
    policy = literal({'public': False, 'ai_allowed': False})
    admission = (f"BEGIN; SELECT api.verify_session(repeat('8',64),'write','{cat}'); "
                 f"SELECT api.visitor_admit('{cat}','{report}','{upload}',0,{policy},'Review');")
    with pair(EDITOR, EDITOR) as (manager, editor):
        manager.query(ADMIN + f"SELECT api.intake_setting('{cat}',true,'Open');")
        editor.start(admission)
        manager.wait_for(editor)
        manager.query("SELECT api.registry_begin(gen_random_uuid()); ROLLBACK;")
        editor.finish()
        editor.query('ROLLBACK;')
    # A coordinator can also start first, before attempting any grant change.
    with pair('fixture_ops', EDITOR) as (coordinator, editor):
        coordinator.query("BEGIN; SELECT api.registry_begin(gen_random_uuid());")
        editor.start(admission)
        if 'registry_busy' not in editor.finish('40001'):
            raise AssertionError('Expected retry on an exclusive registry operation')
        coordinator.query('ROLLBACK;')
    scalar(admission + " ROLLBACK;", EDITOR)
    print('PASS visitor admission and registry coordination in both lock orders')


def expired_file():
    """An attachment reserved for storage removal cannot also be admitted."""
    row = scalar("SELECT u.catalogue_id,u.report_id,u.upload_id FROM sources.visitor_uploads u "
                 "WHERE u.state='clean' AND u.report_id IS NOT NULL LIMIT 1;")
    cat, report, upload = row.split('|')
    scalar(f"UPDATE catalogue.visitor_receipts SET closed_at=now()-interval '31 days' "
           f"WHERE report_id='{report}';")
    policy = literal({'public': False, 'ai_allowed': False})
    with pair('fixture_ops', EDITOR) as (first, second):
        first.query("BEGIN; SELECT api.visitor_cleanup(100,true);")
        second.start(ADMIN + f"SELECT api.visitor_admit('{cat}','{report}','{upload}',0,{policy},'Review');")
        first.wait_for(second)
        first.query("COMMIT;")
        second.finish('40001')
    assert_result(scalar("SELECT state FROM sources.visitor_uploads "
                         f"WHERE upload_id='{upload}' AND acquisition_id IS NULL;"), 'disposal')
    print('PASS cleanup excludes concurrent attachment admission')


def invitations():
    """Two independent administrator sessions cannot leave two invitations valid."""
    target = scalar(ADMIN + "SELECT api.create_account('newmember','New','moderator',repeat('3',64)); COMMIT;",
                    EDITOR).splitlines()[-1]
    account = scalar("SELECT account_id FROM access.accounts WHERE login_name='testadmin';")
    scalar(f"SELECT api.open_session('{account}',repeat('9',64),'password',true);", 'fixture_broker')
    with pair(EDITOR, EDITOR) as (first, second):
        first.query(ADMIN + f"SELECT api.reissue_invitation('{target}',repeat('4',64));")
        second.start("BEGIN; SELECT api.verify_session(repeat('9',64),'write'); "
                     f"SELECT api.reissue_invitation('{target}',repeat('5',64));")
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish()
        second.query('COMMIT;')
    assert_result(scalar(f"SELECT count(*) FROM access.invitations WHERE account_id='{target}' "
                         "AND used_at IS NULL AND revoked_at IS NULL;"), '1')
    assert_result(scalar("SELECT count(*) FROM api.read_invitation(repeat('4',64));", 'fixture_broker'), '0')
    assert_result(scalar("SELECT account_id FROM api.read_invitation(repeat('5',64));", 'fixture_broker'), target)
    print('PASS serialized invitation replacement')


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


def competing_adoptions(other):
    """Two moderators cannot install the same candidate or create extra listings."""
    data = scalar(ADMIN + """
        SELECT api.catalogue_create(gen_random_uuid(),'concurrent','Concurrent'),
            api.preparation_create(gen_random_uuid(),'Shared');
        COMMIT;""", EDITOR)
    cat, prep = data.splitlines()[-1].split('|')
    body = [{'key': 'where', 'kind': 'location', 'expected': None, 'state': 'ready',
             'body': {'name': 'West', 'original_language': 'it',
                      'addresses': [{'line1': 'First', 'address_id': 'a0000000-0000-0000-0000-000000000001'}]}}]
    data = scalar(ADMIN + f"""
        SELECT api.set_grants('catalogue','{cat}','{other}','{{read,adopt,moderate,publish,approve}}');
        SELECT api.set_grants('preparation','{prep}','{other}','{{read,edit,verify,adopt}}');
        SELECT api.preparation_save('{prep}',gen_random_uuid(),{literal(body)},'shared');
        SELECT api.preparation_freeze('{prep}',gen_random_uuid(),1,'first');
        COMMIT;""", EDITOR)
    item, version = data.splitlines()[-2:]
    location = json.loads(item)['items'][0]
    stage = f"SELECT api.adoption_stage('{cat}','{prep}','{version}',gen_random_uuid(),0);"
    with pair(EDITOR, EDITOR) as (first, second):
        selected = json.loads(first.query(ADMIN + stage).splitlines()[-1])
        second.start(OTHER + stage)
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('40001')
    apply = f"SELECT api.adoption_apply('{cat}','{selected['adoption_id']}','{selected['token']}','select');"
    with pair(EDITOR, EDITOR) as (first, second):
        first.query(ADMIN + apply)
        second.start(OTHER + apply)
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('40001')
    assert_result(scalar(f"SELECT revision FROM catalogue.catalogues WHERE catalogue_id='{cat}';"), '1')
    assert_result(scalar(f"SELECT count(*) FROM catalogue.adoptions WHERE preparation_id='{prep}';"), '1')
    print('PASS competing selection and installation')
    addr = body[0]['body']['addresses'][0]
    req = f"""SELECT api.position_request('preparation','{prep}','{location['item_id']}',
        '{location['item_version']}',NULL,'{addr['address_id']}','v1',NULL,gen_random_uuid())->>'job_id';"""
    job = scalar(OTHER + req + ' COMMIT;', EDITOR).splitlines()[-1]
    addr['line1'] = 'Moved'
    body[0]['expected'] = location['item_version']
    with pair(EDITOR, EDITOR) as (first, second):
        first.query(ADMIN + f"SELECT api.preparation_save('{prep}',gen_random_uuid(),{literal(body)},'moved');")
        second.start(OTHER + f"""SELECT api.position_observe('{prep}','{location['item_id']}',
                      '{job}',12.5,41.9,'entrance','too late');""")
        first.wait_for(second)
        first.query('COMMIT;')
        second.finish('40001')
    assert_result(scalar(f"SELECT count(*) FROM geo.observations WHERE job_id='{job}';"), '0')
    print('PASS late observation lost to changed address')
    return cat


def competing_publications(cat):
    """A second publisher works against the same selection and old public pointer."""
    outputs = []
    for user in [ADMIN, OTHER]:
        result = scalar(user + rf"""
            SELECT api.release_freeze('{cat}',gen_random_uuid(),1,NULL,'Trial') AS version \gset
            SELECT :'version',api.release_review('{cat}',:'version',true,'Check');
            COMMIT;""", EDITOR)
        version, decision = result.splitlines()[-1].split('|')
        outputs.append((version, f"SELECT api.release_activate('{cat}','{version}','{decision}',NULL,'Trial');"))
    generation = int(scalar("SELECT api.public_sequence()->>'global';", 'fixture_map'))
    with pair(EDITOR, EDITOR) as (first, second):
        first.query(ADMIN + outputs[0][1])
        second.start(OTHER + outputs[1][1])
        first.wait_for(second)
        assert_result(scalar(f"SELECT count(*) FROM catalogue.activations WHERE catalogue_id='{cat}';"), '0')
        first.query('COMMIT;')
        second.finish('40001')
    observed = json.loads(scalar(f"SELECT api.public_sequence('{cat}');", 'fixture_map'))
    assert_result(observed['release_id'], outputs[0][0])
    assert_result(observed['public_sequence'], 1)
    assert_result(observed['global'], generation + 1)
    assert_result(scalar(f"SELECT count(*) FROM catalogue.activations WHERE catalogue_id='{cat}';"), '1')
    print('PASS competing activations and atomic cache invalidation')


def competing_report_activation(moderator):
    """Serialize report reopening with publication even after the last support was detached."""
    cat, report, entry = scalar("""
        SELECT c.catalogue_id,r.report_id,e.entry_id FROM catalogue.catalogues c
        JOIN catalogue.reports r USING(catalogue_id) JOIN catalogue.entries e USING(report_id)
        WHERE c.slug='detached-report' AND e.state='accepted';""").split('|')
    scalar(ADMIN + f"SELECT api.set_grants('catalogue','{cat}','{moderator}','{{read,moderate}}'); COMMIT;", EDITOR)
    reopen = f"SELECT api.report_action('{cat}','{report}','{entry}',2,'reopen','Check again');"
    sequence = f"SELECT api.public_sequence('{cat}');"
    for end in ('ROLLBACK', 'COMMIT'):
        old = json.loads(scalar(sequence, 'fixture_map'))
        previous = old['release_id']
        result = scalar(ADMIN + rf"""
            SELECT api.catalogue_overview('{cat}')->>'revision' AS seq \gset
            SELECT api.release_freeze('{cat}',gen_random_uuid(),:seq,'{previous}','Candidate') AS rid \gset
            SELECT :'rid',api.release_review('{cat}',:'rid',true,'Review');
            COMMIT;""", EDITOR)
        version, decision = result.splitlines()[-1].split('|')
        activate = f"SELECT api.release_activate('{cat}','{version}','{decision}','{previous}','Publish');"
        with pair(EDITOR, EDITOR) as (first, second):
            first.query(OTHER + reopen)
            second.start(ADMIN + activate + ' COMMIT;')
            first.wait_for(second)
            assert_result(json.loads(scalar(sequence, 'fixture_map')), old)
            first.query(end + ';')
            second.finish('40001' if end == 'COMMIT' else None)
        current = json.loads(scalar(sequence, 'fixture_map'))
        if end == 'ROLLBACK':
            assert_result(current['release_id'], version)
            assert_result(current['public_sequence'], old['public_sequence'] + 1)
        else:
            assert_result(current, old)
    print('PASS detached report, rolled-back reopening and stale concurrent activation')


if __name__ == '__main__':
    check_target()
    visitor_retries()
    visitor_limits()
    visitor_fence()
    evidence_fence()
    expired_file()
    invitations()
    workspace, capture, batch_run, first_fact, second_fact, third_fact, principal, moderator = setup()
    budget(workspace, first_fact, second_fact)
    revoke(workspace, third_fact, principal)
    competing_edits(workspace, capture, batch_run)
    catalogue = competing_adoptions(moderator)
    competing_publications(catalogue)
    competing_report_activation(moderator)
