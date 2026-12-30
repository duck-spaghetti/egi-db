-- The only difference between the two runs is the editorial conversion.
SELECT api.release_freeze(:'cat',gen_random_uuid(),:revision,:'r1','Sync') AS candidate \gset
SELECT api.release_review(:'cat',:'candidate',true,'Review') AS review \gset
\if :suppress
SELECT api.registry_begin(gen_random_uuid());
SELECT api.evidence_suppress(:'own_source',:'capture','Suppress');
\endif
SELECT api.public_sequence(:'cat') AS before_activation \gset
\if :publish
SELECT api.release_activate(:'cat',:'candidate',:'review',:'r1','Select');
SELECT pg_temp.assert_true(api.public_sequence(:'cat')->>'release_id'=:'candidate','exact release selected');
\else
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''Select'')',
    :'cat',:'candidate',:'review',:'r1'),'42501');
SELECT pg_temp.assert_true(api.public_sequence(:'cat')=:'before_activation'::jsonb
    AND :'before_activation'::jsonb->>'release_id'=:'r1','unchanged release and generations');
\endif
