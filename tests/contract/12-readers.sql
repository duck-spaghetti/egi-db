BEGIN;
\set slug reader-12
\ir release-fixture.sql
COMMIT;
SET SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.expect_error(format('SELECT api.catalogue_snapshot(%L)',:'cat'),'25001');
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.catalogues() c WHERE c->>'catalogue_id'=:'cat'),'public selection');
SELECT api.catalogue_snapshot(:'cat','public',NULL,NULL,:'zone','en','2026-03-30 10:00+02') AS snapshot \gset
SELECT pg_temp.assert_true(api.catalogue_check(:'snapshot'),'fresh');
SELECT api.catalogue_header(:'snapshot') AS header \gset
SELECT pg_temp.assert_true(:'header'::jsonb->>'count'='2' AND :'header'::jsonb->>'sites'='2'
    AND :'header'::jsonb->>'located'='1','coherent header');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_rows(:'snapshot'))=2
    AND (SELECT count(*) FROM api.catalogue_rows(:'snapshot','{}',1,1,'summary'))=1,'map and compact pages');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_rows(:'snapshot',
    '{"prestations":["food"],"conditions":["any"]}'))=0,'no cross-site match');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_rows(:'snapshot','{"position":true}'))=1,
    'located service');
SELECT api.catalogue_detail(:'snapshot',:'listing',:'version',
    '{"prestations":["food"],"conditions":["local"]}') AS detail \gset
SELECT pg_temp.assert_true(:'detail'::jsonb->>'name'='Help Centre'
    AND :'detail'::jsonb#>>'{wording,description,fallback}'='true' AND :'detail'::jsonb->>'place' IS NULL
    AND :'detail'::jsonb->>'site_count'='2' AND :'detail'::jsonb#>>'{matching_binding_ids,0}'=:'first_site'
    AND jsonb_array_length(:'detail'::jsonb->'matching_binding_ids')=1
    AND :'detail'::jsonb#>'{places,1,specific,contacts}'='[]'
    AND :'detail'::jsonb#>>'{verification,status}'='verified'
    AND :'detail'::jsonb#>>'{places,0,place,point,longitude}'='12.5'
    AND :'detail' NOT LIKE '%private%' AND :'detail' NOT LIKE '%not for visitors%'
    AND :'detail' NOT LIKE '%actor_id%' AND :'detail' NOT LIKE '%request_key%'
    AND jsonb_array_length(:'detail'::jsonb->'contacts')=1,'field allowlist and fallback');
SELECT pg_temp.assert_true(:'detail'::jsonb#>>'{places,0,specific,schedules,0,contact_id}'=:'component'
    AND NOT (:'detail'::jsonb#>'{places,0,specific}')?'contacts'
    AND api.catalogue_opening(:'snapshot',:'listing',:'first_site','contact',:'component')->>'status'='open',
    'site hours for an inherited common contact');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_opening(%L,%L,%L,''contact'',%L)',
    :'snapshot',:'listing',:'last_site',:'component'),'42501');
SELECT pg_temp.assert_true(api.catalogue_facets(:'snapshot')#>>'{prestations,food}'='1'
    AND api.catalogue_facets(:'snapshot','{"conditions":["local"]}')#>>'{prestations,clothing}' IS NULL,
    'distinct facets');
SELECT pg_temp.assert_true((SELECT x#>>'{linked_contacts,0,value}' FROM api.catalogue_supplements(:'snapshot',
    ARRAY[:'listing']::uuid[]) x)='06 12345678','supplements');
SELECT jsonb_build_array(jsonb_build_object('id',:'listing','version',:'version','binding_id',:'first_site')) AS pairs \gset
SELECT pg_temp.assert_true((SELECT x#>>'{site,binding_id}' FROM api.catalogue_export(:'snapshot',:'pairs') x)
    =:'first_site','pair export');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_export(%L,%L)',:'snapshot',
    jsonb_set(:'pairs'::jsonb,'{0,binding_id}',to_jsonb(gen_random_uuid()))),'40001');
SELECT pg_temp.assert_true(api.catalogue_detail(:'snapshot',:'remote')->'places'='[]','remote service');
SELECT pg_temp.assert_true(api.catalogue_opening(:'snapshot',:'listing',:'first_site')->>'status'='unknown','no schedule');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_rows(%L)',(:'snapshot'::jsonb||'{"mode":"history"}')::text),'42501');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_snapshot(%L,''public'',NULL,NULL,gen_random_uuid())',:'cat'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_rows(%L)',(:'snapshot'::jsonb||'{"language":"it"}')::text),'40001');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_detail(%L,%L,gen_random_uuid())',:'snapshot',:'listing'),'40001');
WITH services AS (SELECT x FROM api.hsds_rows(:'snapshot','service') x),
    locations AS (SELECT x FROM api.hsds_rows(:'snapshot','location') x),
    organizations AS (SELECT x FROM api.hsds_rows(:'snapshot','organization') x),
    links AS (SELECT x FROM api.hsds_rows(:'snapshot','service_at_location') x),
    addresses AS (SELECT x FROM api.hsds_rows(:'snapshot','address') x),
    providers AS (SELECT x FROM api.hsds_rows(:'snapshot','service_provider') x)
SELECT pg_temp.assert_true((SELECT count(*) FROM services)=2 AND (SELECT count(*) FROM locations)=2
    AND (SELECT count(*) FROM organizations)=1 AND (SELECT count(*) FROM links)=2
    AND (SELECT count(*) FROM addresses)=1 AND (SELECT count(*) FROM providers)=1
    AND (SELECT count(DISTINCT (x->>'id')::uuid) FROM links)=2
    AND NOT EXISTS(SELECT FROM links b WHERE NOT EXISTS(SELECT FROM services s WHERE s.x->>'id'=b.x->>'service_id')
        OR NOT EXISTS(SELECT FROM locations l WHERE l.x->>'id'=b.x->>'location_id'))
    AND NOT EXISTS(SELECT FROM addresses a WHERE NOT EXISTS(SELECT FROM locations l WHERE l.x->>'id'=a.x->>'location_id'))
    AND NOT EXISTS(SELECT FROM providers p WHERE NOT EXISTS(SELECT FROM organizations o WHERE o.x->>'id'=p.x->>'organization_id')
        OR NOT EXISTS(SELECT FROM services s WHERE s.x->>'id'=p.x->>'service_id'))
    AND (SELECT x->>'reason' FROM api.hsds_rows(:'snapshot','exclusion') x)='incomplete_address',
    'HSDS closed references, exclusions, remote offer');
SELECT pg_temp.expect_error('SELECT * FROM hsds.graph(''{}'')','42501');
SELECT pg_temp.expect_error('UPDATE catalogue.release_entries SET verification_id=NULL','42501');
COMMIT;
RESET SESSION AUTHORIZATION;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'cat','trial',NULL,:'prep',NULL,'it',now(),:'frozen') AS trial \gset
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_rows(:'trial'))=2,'private preview');
SELECT api.catalogue_snapshot(:'cat','public',NULL,:'prep') AS scoped \gset
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_rows(:'scoped'))=2,'release contributors');
SELECT pg_temp.assert_true(jsonb_array_length(api.catalogue_lineage(:'scoped',:'listing',:'version')->'support')=1
    AND (SELECT count(*) FROM api.contributions(:'cat',:'prep',:'r1'))=5,'exact contributors');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.activity('-infinity'))>0,'joint administrative activity');
SELECT api.catalogue_snapshot(:'cat','working') AS working \gset
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_rows(:'working'))=2,'working preview');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.contact_protect(:'cat',:'listing',:'version',:'component',0,'Privacy') AS holds \gset
SELECT api.visibility_set(:'cat','address',:'addr',true,1,'Withhold address');
SELECT api.visibility_set(:'cat','location',(SELECT (:'detail'::jsonb#>>'{places,1,place,location_id}')::uuid),
    true,2,'Private site');
SELECT api.release_freeze(:'cat',gen_random_uuid(),6,:'r1','Restore',:'r1') AS fresh \gset
SELECT api.release_review(:'cat',:'fresh',true,'Under current restrictions') AS decision \gset
SELECT api.release_activate(:'cat',:'fresh',:'decision',:'r1','Restore');
COMMIT;

BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'cat','history',:'r1') AS older,api.catalogue_snapshot(:'cat','public') AS latest,
    api.catalogue_snapshot(:'cat','working') AS working,api.catalogue_snapshot(:'cat','preview',:'fresh') AS preview,
    api.catalogue_snapshot(:'cat','trial',NULL,:'prep') AS trial \gset
-- A random UUID can contain 1234. Check both rendered phone formats.
SELECT pg_temp.assert_true(bool_and(doc::text !~ '06 1234 ?5678' AND doc::text NOT LIKE '%Via Roma%'
    AND doc::text NOT LIKE '%12.5%' AND doc->>'site_count'='1' AND doc->'contacts'='[]'
    AND doc->'linked_contacts'='[]'),'single privacy rule in historical, working and restored views')
    FROM (SELECT api.catalogue_detail(x,:'listing') doc FROM unnest(ARRAY[:'older',:'latest',:'working',:'preview']::jsonb[]) x) q;
SELECT pg_temp.assert_true(api.catalogue_detail(:'trial',(:'a'::jsonb->>'item_id')::uuid)->'contacts'='[]',
    'private trial projection respects active protection');
SELECT pg_temp.assert_true((SELECT x->'linked_contacts' FROM api.catalogue_supplements(:'latest',ARRAY[:'listing']::uuid[]) x)='[]',
    'fresh supplements');
SELECT pg_temp.assert_true((SELECT x::text !~ '06 1234 ?5678' AND x::text NOT LIKE '%Via Roma%'
    FROM api.catalogue_export(:'latest',:'pairs') x),'protected export');
SELECT pg_temp.assert_true(api.catalogue_header(:'latest')->>'located'='0','address suppresses points');
SELECT pg_temp.assert_true((SELECT count(*) FROM api.hsds_rows(:'latest','location'))=1
    AND (SELECT count(*) FROM api.hsds_rows(:'latest','address'))=0
    AND (SELECT count(*) FROM api.hsds_rows(:'older','service_at_location'))=1
    AND NOT EXISTS(SELECT FROM api.hsds_rows(:'older','service') x WHERE x::text ~ '06 1234 ?5678'),'HSDS redaction');
SELECT pg_temp.expect_error(format('SELECT api.hsds_rows(%L,''service'')',:'working'),'42501');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.expect_error(format('SELECT api.catalogue_check(%L)',:'snapshot'),'40001');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read') AS verified \gset
SELECT pg_temp.expect_error(format('SELECT api.catalogue_snapshot(%L,''working'')',:'cat'),'42501');
COMMIT;
