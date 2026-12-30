-- Reuse the two approved 018 candidates verbatim. Check a fresh restore
-- too. A refusal must leave the previous public pointer intact.
\ir helpers.sql
BEGIN;
SELECT c.catalogue_id AS cid,c.active_release AS active,c.revision,r.release_id AS candidate,a.approval_id AS review
    FROM catalogue.catalogues c JOIN catalogue.releases r USING(catalogue_id)
    JOIN catalogue.release_approvals a USING(release_id)
    WHERE c.slug=:'slug' AND r.previous=c.active_release \gset
SELECT pg_temp.assert_true(EXISTS(SELECT FROM catalogue.release_evidence(:'candidate')
    WHERE source_id IS NULL AND acquisition_id IS NULL)
    AND NOT EXISTS(SELECT FROM catalogue.release_origins(:'candidate')),
    'unapproved historical pin remains distinct from source admission');
SET LOCAL SESSION AUTHORIZATION legacy_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.preparation_create(:'cid','Prior title') AS legacy_sheet \gset
SELECT pg_temp.assert_true(api.preparation_rename(:'legacy_sheet',:'cid',0,E'\t','Legacy request')=1,
    'an exact retry keeps its previous receipt across validation changes');
SELECT pg_temp.expect_error(format('SELECT api.preparation_rename(%L,gen_random_uuid(),1,%L,''New request'')',
    :'legacy_sheet',E'\t'),'22023','invalid_rename');
SELECT api.public_sequence(:'cid') AS previous \gset
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''Retry'')',
    :'cid',:'candidate',:'review',:'active'),'42501');
SELECT api.release_freeze(:'cid',gen_random_uuid(),:revision,:'active','Restore',:'active') AS restored \gset
SELECT api.release_review(:'cid',:'restored',true,'Restore') AS approval \gset
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''Restore'')',
    :'cid',:'restored',:'approval',:'active'),'42501');
SELECT pg_temp.assert_true(api.public_sequence(:'cid')=:'previous'::jsonb,'no implicit withdrawal or activation');
ROLLBACK;
