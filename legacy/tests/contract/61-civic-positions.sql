-- EGI-166. Two offers at one site, two different entrances and an explicitly uncertain pin.
BEGIN;
\ir helpers.sql
\ir fixtures.sql
SELECT pg_temp.assert_true(NOT EXISTS(
 SELECT FROM pg_roles WHERE rolname IN ('egi_reader','egi_editorial','egi_preparation_worker','egi_sync','egi_intake')
 AND has_function_privilege(rolname,'editorial.lookup_civic_points(text,text,text)','EXECUTE')
),'application roles cannot call the internal civic lookup');
SELECT pg_temp.assert_true(
 NOT has_function_privilege('egi_preparation_worker','editorial.lookup_civic(text,text,text)','EXECUTE')
 AND NOT has_table_privilege('egi_preparation_worker','editorial.civic_positions','SELECT'),
 'worker cannot query an arbitrary civic or read the registry');
CREATE ROLE egi_probe61 LOGIN IN ROLE egi_editorial;
SELECT access.bootstrap_admin('geo61','Geography admin',repeat('a',64)) AS admin_account \gset
SET LOCAL SESSION AUTHORIZATION egi_probe61;
SELECT pg_temp.expect_error($q$SELECT editorial.lookup_civic('IT','Roma','Via Esempio 12A')$q$,'42501','session_required');
SELECT access.accept_invitation(repeat('a',64),'oidc',NULL,'issuer','geo61',NULL);
SELECT access.open_session(:'admin_account',repeat('b',64),'oidc',true);
SELECT access.verify_session(repeat('b',64));
DO $$
DECLARE
 body jsonb:='{"name":"Shared site","location_kind":"building","coordinate_state":"known","latitude":41.9,"longitude":12.5,
 "addresses":[{"address_kind":"physical","formatted":"Via Esempio 12/A, Roma","line1":"Via Esempio 12/A","locality":"Roma","country_code":"IT"}]}';
 lrev uuid; site uuid; second_rev uuid; other_site uuid; component uuid; first_rev uuid; second_offer uuid;
 offer jsonb; preview jsonb; patch jsonb; corrected uuid; moved uuid; first_id uuid;
BEGIN
 lrev:=pg_temp.save('location',body);
 PERFORM pg_temp.publish(lrev);
 SELECT entity_id,component_id INTO site,component FROM data.addresses WHERE revision_id=lrev;
 PERFORM editorial.verify_position(lrev,component,'approximate','map pin','Approximate building');
 PERFORM pg_temp.assert_true(editorial.lookup_civic('IT','Roma','Via Esempio 12A')->>'status'='missing','approximate excluded');
 PERFORM editorial.verify_position(lrev,component,'civic','site visit','Observed civic sign');
 PERFORM pg_temp.assert_true(editorial.lookup_civic('IT',' Roma ',' VIA  ESEMPIO 12a')=
  '{"status":"verified","points":[{"latitude":41.9,"longitude":12.5}]}'::jsonb,'unique exact point including suffix');
 PERFORM pg_temp.assert_true(editorial.lookup_civic('IT','Roma','Via Esempio 12')->>'status'='missing'
  AND editorial.lookup_civic('IT','Roma','Via Esempio 12/B')->>'status'='missing'
  AND editorial.lookup_civic('IT','Latina','Via Esempio 12A')->>'status'='missing'
  AND editorial.lookup_civic('IT','Roma','Via Differente 12A')->>'status'='missing'
  AND editorial.lookup_civic('ES','Roma','Via Esempio 12A')->>'status'='missing','no partial matches');
 second_rev:=pg_temp.save('location',body||'{"latitude":41.91}');
 SELECT entity_id,component_id INTO other_site,component FROM data.addresses WHERE revision_id=second_rev;
 PERFORM editorial.verify_position(second_rev,component,'civic','site visit','Second entrance');
 PERFORM pg_temp.assert_true(editorial.lookup_civic('IT','Roma','Via Esempio 12/A')->>'status'='ambiguous','distinct points require resolution');
 PERFORM pg_temp.publish(second_rev);

 offer:=jsonb_build_object('name','One','description','A distinct offering','delivery_mode','in_person','place',jsonb_build_object('location_id',site));
 first_rev:=pg_temp.save('service',offer);
 PERFORM pg_temp.publish(first_rev);
 SELECT entity_id INTO first_id FROM governance.entity_revisions WHERE revision_id=first_rev;
 second_offer:=pg_temp.save('service',offer||'{"name":"Two"}');
 PERFORM pg_temp.publish(second_offer);
 preview:=editorial.site_impact(site);
 PERFORM pg_temp.assert_true(jsonb_array_length(preview)=2,'preview both services');
 -- Single-offer move follows the existing canonical service write, retaining original site identity.
 moved:=governance.save_revision('service',first_id,first_rev,first_rev,
  jsonb_set(editorial.revision_body(first_rev),'{place}',jsonb_build_object('location_id',other_site,'evidence','[]'::jsonb)),'Move only one');
 PERFORM pg_temp.assert_true((SELECT location_id=other_site FROM data.service_places WHERE revision_id=moved)
  AND (SELECT location_id=site FROM data.service_places WHERE revision_id=second_offer),'independent association');
 patch:=jsonb_build_object('addresses',editorial.revision_body(lrev)->'addresses','latitude',42,'longitude',12.6,'coordinate_state','known');
 PERFORM pg_temp.expect_error(format('SELECT editorial.correct_shared_site(%L,%L,%L,%L,%L,%L)',site,lrev,lrev,preview,patch,'Correction'),'40001','site_impact_changed');
 preview:=editorial.site_impact(site);
 corrected:=editorial.correct_shared_site(site,lrev,lrev,preview,patch,'Surveyed pin for this site');
 PERFORM pg_temp.assert_true((SELECT revision_id=lrev FROM governance.published_heads WHERE entity_id=site),'draft leaves public site intact');
 PERFORM pg_temp.assert_true(editorial.revision_body(corrected)->'addresses'=editorial.revision_body(lrev)->'addresses',
  'point-only correction preserves each address and evidence');
 corrected:=governance.restore_revision(corrected,corrected,lrev,'Retain shared correction in a derived revision');
 PERFORM set_config('egi.test_corrected',corrected::text,true);
 PERFORM set_config('egi.test_prior',lrev::text,true);
 PERFORM set_config('egi.test_site',site::text,true);
END $$;
RESET SESSION AUTHORIZATION;
UPDATE access.accounts SET role='moderator' WHERE login_name='geo61';
SET LOCAL SESSION AUTHORIZATION egi_probe61;
SELECT pg_temp.expect_error(format('SELECT pg_temp.publish(%L,%L)',current_setting('egi.test_corrected'),
 current_setting('egi.test_prior')),'42501','admin_required');
RESET SESSION AUTHORIZATION;
UPDATE access.accounts SET role='admin' WHERE login_name='geo61';
SET LOCAL SESSION AUTHORIZATION egi_probe61;
DO $$ DECLARE corrected uuid:=current_setting('egi.test_corrected')::uuid; lrev uuid:=current_setting('egi.test_prior')::uuid;
 site uuid:=current_setting('egi.test_site')::uuid; baseline uuid; restored uuid; renamed uuid;
BEGIN
 PERFORM pg_temp.publish(corrected,lrev);
 PERFORM pg_temp.assert_true((SELECT latitude=42 FROM governance.published_heads h JOIN data.location_revisions l USING(revision_id)
  WHERE h.entity_id=site),'shared correction on admin publication');
 baseline:=editorial.correct_shared_site(site,corrected,corrected,editorial.site_impact(site),
  jsonb_build_object('addresses',editorial.revision_body(corrected)->'addresses','latitude',41,'longitude',12,'coordinate_state','known'),'Later site survey');
 PERFORM pg_temp.publish(baseline,corrected);
 restored:=governance.restore_revision(corrected,baseline,baseline,'Restore historical site');
 renamed:=pg_temp.save('location',editorial.revision_body(restored)||'{"name":"Updated title"}'::jsonb,site,restored,baseline);
 PERFORM set_config('egi.test_prior',baseline::text,true);
 PERFORM set_config('egi.test_corrected',renamed::text,true);
END $$;
RESET SESSION AUTHORIZATION;
UPDATE access.accounts SET role='moderator' WHERE login_name='geo61';
SET LOCAL SESSION AUTHORIZATION egi_probe61;
SELECT pg_temp.expect_error(format('SELECT pg_temp.publish(%L,%L)',current_setting('egi.test_corrected'),
 current_setting('egi.test_prior')),'42501','admin_required');
RESET SESSION AUTHORIZATION;
ROLLBACK;
