"""Rehearse sanitized r0.22 draft conversion and replay against only an owned synthetic database."""
from copy import deepcopy
import json
import sys

from fixture import ROOT, check_target, literal, scalar
sys.path.insert(0, str(ROOT / 'scripts'))
from trial import from_preparation, from_snapshot


def save(plan, error=None):
    """Submit only the two fixture operations over the real editor connection."""
    if not plan['rows']:
        raise AssertionError('No accepted drafts')
    query = rf"""
        BEGIN;
        SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
        SELECT api.preparation_create({literal(plan['create_request'])},'Private rehearsal') AS pid \gset
        SELECT api.preparation_save(:'pid',{literal(plan['save_request'])},{literal(plan['rows'])},
            'Review manually') AS receipt \gset
        SELECT api.preparation_read(:'pid');
        COMMIT;
    """
    result = scalar(query, 'fixture_editor', error)
    if not error:
        return json.loads(result)


def rejected(func, *args, **kwargs):
    """Reject an invalid envelope before any SQL call."""
    try:
        func(*args, **kwargs)
    except ValueError:
        return
    raise AssertionError('Ambiguous input accepted')


def rehearse():
    """Verify both selected inputs, losses, key stability and private-only effects."""
    check_target()
    current = {'id': 'A', 'rev': 2, 'pending': False, 'rows': [
        {'key': 'A:1', 'name': "Ufficio d'aiuto", 'organization': 'Nord', 'description': 'Caffè',
         'street': 'omit', 'email': 'omit', 'phone': 'omit', 'anchors': ['omit'], 'point': [1, 2]},
        {'key': 'A:2', 'name': 'omit', 'protected': True},
        {'key': 'A:3', 'name': 'duplicate'}, {'key': 'A:3', 'name': 'duplicate'}]}
    origin = {'id': 'A', 'body': current}
    history = [{'id': 'A', 'rev': 1, 'ordinal': 6, 'body': {'id': 'A', 'rev': 1, 'rows': []}},
               {'id': 'A', 'rev': 2, 'ordinal': 7, 'body': current}]
    cat = {'id': 'B', 'active': True, 'public_version': 3}
    release = {'id': 'B', 'version': 3, 'items': [{'key': 'A:1', 'name': 'Desk', 'prep': 'A'}]}
    pin = {'id': 'B', 'version': 3, 'high': 7}
    rejected(from_snapshot, cat, release, pin, preparation_missing=False)
    rejected(from_snapshot, cat, dict(release, version=4), pin, preparation_missing=True)
    rejected(from_snapshot, cat, release, dict(pin, high=None), preparation_missing=True)
    rejected(from_snapshot, cat, release, dict(pin, id='A'), preparation_missing=True)
    rejected(from_preparation, origin, [dict(history[1], body=dict(current, rows=[]))])
    rejected(from_preparation, dict(origin, body=dict(current, trashed=True)), [])
    rejected(from_preparation, dict(origin, body=dict(current, rows=[{}] * 1001)), [])
    primary = from_preparation(origin, history)
    fallback = from_snapshot(cat, release, pin, preparation_missing=True)
    assert primary['counts'] == {'accepted': 1, 'ambiguous': 2, 'rejected': 1}
    assert fallback['counts'] == {'accepted': 1, 'ambiguous': 0, 'rejected': 0}
    assert 'omit' not in json.dumps(primary)
    assert primary['rows'][0]['key'] != fallback['rows'][0]['key']
    assert primary['rows'][0]['body']['extensions']['legacy']['history'] == [7]
    assert fallback['rows'][0]['body']['extensions']['legacy']['high'] == 7
    print('Dry run', primary['counts'], fallback['counts'], flush=True)
    inspect = ('SELECT (SELECT count(*) FROM catalogue.releases),'
               '(SELECT count(*) FROM catalogue.activations),(SELECT count(*) FROM cards.entity_revisions);')
    before = scalar(inspect)
    for planned in (primary, fallback):
        first = save(planned)
        assert save(planned) == first
        assert first['current_revision'] == 1 and len(first['items']) == 1
        item = first['items'][0]
        assert item['state'] == 'partial' and item['entity_id'] is None and item['source_id'] is None
        assert item['body'] == planned['rows'][0]['body']
        changed = deepcopy(planned)
        changed['rows'][0]['body']['name'] = 'Unexpected overwrite'
        save(changed, '40001')
        assert save(planned) == first
        scalar(f"SELECT api.preparation_read({literal(first['preparation_id'])});", 'fixture_map', '42501')
    assert before == scalar(inspect)
    print('PASS private drafts, no publication, stable aliases and replay')


if __name__ == '__main__':
    rehearse()
