-- Common published catalogue for the release and reader contracts.
-- The caller owns the transaction and chooses the unique slug.
\ir offer-fixture.sql
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.register_language('en','English','English','ltr');
SELECT api.territory_save(:'slug',NULL,'Area',NULL)->>'territory_id' AS zone \gset
SELECT api.catalogue_create(gen_random_uuid(),:'slug','Local services',ARRAY[:'zone']::uuid[]) AS cat \gset
SELECT api.catalogue_settings(:'cat',0,'{it,en}','[]',ARRAY[:'zone']::uuid[],'Italian, English');
SELECT api.preparation_create(gen_random_uuid(),'Services') AS prep \gset
SELECT api.preparation_save(:'prep',gen_random_uuid(),'[
    {"key":"A","kind":"organization","state":"ready","expected":null,"body":{"name":"Office","original_language":"it","description":"Advice provider",
        "contacts":[{"channel":"phone","value":"06 12345678","is_public":true}]}},
    {"key":"L1","kind":"location","state":"ready","expected":null,"body":{"name":"North","original_language":"it","location_type":"physical",
        "addresses":[{"address_id":"00000000-0000-0000-0000-000000000001","line1":"Via Roma 1","city":"Roma","province":"RM","country":"IT","postal_code":"00100"}]}},
    {"key":"L2","kind":"location","state":"ready","expected":null,"body":{"name":"South","original_language":"it","location_type":"physical",
        "addresses":[{"address_id":"00000000-0000-0000-0000-000000000002","line1":"Via Roma 2","city":"Roma"}]}}
]','Save provider and sites') AS refs \gset
SELECT :'refs'::jsonb#>>'{items,0,revision_id}' AS org,:'refs'::jsonb#>>'{items,1,revision_id}' AS north,
    :'refs'::jsonb#>>'{items,2,revision_id}' AS south \gset
RESET SESSION AUTHORIZATION;
SELECT component_id AS linked FROM cards.contact_entries WHERE revision_id=:'org' \gset
SELECT entity_id AS n_id FROM cards.entity_revisions WHERE revision_id=:'north' \gset
SELECT '00000000-0000-0000-0000-000000000001' AS addr,'10000000-0000-0000-0000-000000000001' AS first_site,
    '10000000-0000-0000-0000-000000000002' AS last_site \gset
SELECT jsonb_build_object('name','Centro','original_language','it','description','A place to ask for help',
    'delivery_mode','in_person','languages',jsonb_build_array('it','en'),
    'organizations',jsonb_build_array(jsonb_build_object('revision_id',:'org','role','provider')),
    'linked_contacts',jsonb_build_array(jsonb_build_object('owner_revision',:'org','component_id',:'linked')),
    'contacts','[{"component_id":"70000000-0000-0000-0000-000000000022","channel":"phone","value":"+39 06 1234 5678","is_public":true},
        {"channel":"email","value":"private@example.invalid","is_public":false}]'::jsonb,
    'extensions','{"private":"not for visitors"}'::jsonb,
    'places',jsonb_build_array(jsonb_build_object('binding_id',:'first_site','location_revision',:'north',
            'specific','{"prestations":[{"code":"food"}],"conditions":[{"type":"local"}],
                "schedules":[{"scope":"contact","contact_id":"70000000-0000-0000-0000-000000000022",
                "timezone":"Europe/Rome","days":[{"weekday":1,"state":"intervals",
                "intervals":[{"opens":"09:00","closes":"12:00"}]}]}]}'::jsonb),
        jsonb_build_object('binding_id',:'last_site','location_revision',:'south',
            'specific','{"contacts":[],"prestations":[{"code":"clothing"}],"conditions":[{"type":"any"}]}'::jsonb))) AS doc \gset
SELECT pg_temp.offer(:'prep',:'admin','offer',:'doc') AS a,
    pg_temp.offer(:'prep',:'admin','web','{"name":"Remote","original_language":"it","delivery_mode":"online",
        "contacts":[{"channel":"web","value":"https://example.invalid","is_public":true}]}') AS web \gset
SELECT preparation.freeze(:'prep',:'admin','Initial') AS frozen \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.adoption_stage(:'cat',:'prep',:'frozen',gen_random_uuid(),1) AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Install working set');
RESET SESSION AUTHORIZATION;
SELECT listing_id AS listing,head AS version FROM catalogue.listings WHERE catalogue_id=:'cat'
    AND anchor=(:'a'::jsonb->>'item_id')::uuid \gset
SELECT listing_id AS remote FROM catalogue.listings WHERE catalogue_id=:'cat' AND anchor=(:'web'::jsonb->>'item_id')::uuid \gset
SELECT component_id AS component FROM cards.contact_entries
    WHERE revision_id=(:'a'::jsonb->>'revision_id')::uuid AND channel='phone' \gset
SELECT content_id AS unit FROM i18n.revision_content_links
    WHERE revision_id=(:'a'::jsonb->>'revision_id')::uuid AND field='name' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_listing(:'cat',:'listing',:'version','verified','phone','Call confirmed') AS verification \gset
SELECT api.service_area(:'cat',:'listing',:'version',:'zone',true,'Eligible') AS membership \gset
SELECT api.position_request('catalogue',:'cat',:'listing',:'version',:'first_site',:'addr',
    'operator',NULL,gen_random_uuid())->>'job_id' AS job \gset
SELECT api.position_observe(:'cat',:'listing',:'job',12.5,41.9,'manual','Synthetic') AS observation \gset
SELECT api.position_review(:'cat',:'listing',:'job',:'observation',true,'Verified') AS review \gset
SELECT api.translation_propose(:'cat',:'unit','en','Help Centre','human',NULL,'Official name') AS tr \gset
SELECT api.translation_review(:'cat',:'tr',true,'Approved') AS checked \gset
SELECT api.translation_publish(:'cat',:'tr',:'checked',NULL) AS en \gset
SELECT pg_temp.assert_true(api.catalogue_overview(:'cat')->>'revision'='6','four distinct work events');
SELECT gen_random_uuid() AS freeze_key \gset
SELECT api.release_freeze(:'cat',:'freeze_key',6,NULL,'Initial') AS r1 \gset
SELECT api.release_review(:'cat',:'r1',true,'Reviewed') AS yes \gset
SELECT api.release_activate(:'cat',:'r1',:'yes',NULL,'First public version') AS activated \gset
