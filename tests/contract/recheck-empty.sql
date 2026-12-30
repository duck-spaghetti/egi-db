\ir helpers.sql
\ir activation-check.sql
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT c.catalogue_id AS cid,c.active_release AS active,r.report_id AS rid,e.entry_id AS entry
    FROM catalogue.catalogues c JOIN catalogue.reports r USING(catalogue_id) JOIN catalogue.entries e USING(report_id)
    WHERE c.slug='empty-20' AND r.kind='new_service' \gset
SELECT a.preparation_id AS sheet,a.version_id AS frozen,m.item_id AS item,m.item_version AS accepted,
        e.listing_id AS target,e.listing_version AS pin
    FROM catalogue.release_inputs i JOIN catalogue.adoptions a USING(adoption_id)
    JOIN catalogue.adoption_members m USING(adoption_id) JOIN catalogue.release_entries e USING(release_id)
    WHERE i.release_id=:'active' \gset
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.verify_session(repeat('a',64),'read');
SELECT api.catalogue_lineage(api.catalogue_snapshot(:'cid'),:'target',:'pin') AS trail \gset
SELECT pg_temp.assert_true((SELECT count(*)=3 AND bool_and(choice->'inputs'=
    CASE WHEN choice->>'field'='website' THEN '[]'::jsonb ELSE jsonb_build_array(jsonb_build_object(
        'relationship','supports','item_version',:'accepted','item_id',:'item','preparation_id',:'sheet')) END)
    FROM jsonb_array_elements(:'trail'::jsonb->'choices') choice
    WHERE choice->>'field' IN ('contacts','description','website')),'only repeated empties retain their input');
COMMIT;
-- Remove the membership, so only the empty values can cause the denial.
BEGIN;
SET LOCAL SESSION AUTHORIZATION :editor;
SELECT api.verify_session(repeat('a',64),'write');
\if :{?legacy_title}
SELECT pg_temp.assert_true(api.preparation_create(:'cid',U&'\FE0F') IS NOT NULL,
    'an old creation receipt replays even after rename');
\endif
SELECT api.catalogue_overview(:'cid')->>'revision' AS revision \gset
SELECT api.adoption_stage(:'cid',:'sheet',:'frozen',gen_random_uuid(),:revision,NULL,true) AS detached \gset
SELECT :'detached'::jsonb->>'adoption_id' AS aid \gset
SELECT api.adoption_resolve(:'cid',:'aid',(:'detached'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'item']::uuid[],NULL,'{}','Keep the reviewed values',:'target')->>'token' AS kept \gset
SELECT api.adoption_apply(:'cid',:'aid',:'kept','Remove final supporter') AS revision \gset
SELECT api.release_freeze(:'cid',gen_random_uuid(),:revision,:'active','Detached') AS selected \gset
SELECT api.release_review(:'cid',:'selected',true,'Review') AS approval \gset
SELECT api.release_activate(:'cid',:'selected',:'approval',:'active','Accepted');
SELECT api.report_action(:'cid',:'rid',:'entry',2,'reopen','Check retained empty values');
SELECT pg_temp.expect_activation_denied(:'cid','Repeated empties',:'selected');
SELECT pg_temp.expect_activation_denied(:'cid','Restore repeated empties',:'selected',:'selected');
ROLLBACK;
