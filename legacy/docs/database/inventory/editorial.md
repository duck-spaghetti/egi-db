# editorial

[Inventory](README.md) · [editorial](../../contracts/editorial.md) · [community-acceptance](../../contracts/community-acceptance.md) · [geographic-reviews](../../contracts/geographic-reviews.md) · [catalogue-reads](../../contracts/catalogue-reads.md) · [map-projections](../../contracts/map-projections.md) · [map-field-evidence](../../contracts/map-field-evidence.md) · [contextual-map-reports](../../contracts/contextual-map-reports.md) · [preparation-library](../../contracts/preparation-library.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-a2af68aaaac9534c"></a>

### routine `editorial.accept_community_item(uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/review.py:73`

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, decision jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.apply_community_facts(editorial.community_snapshots,jsonb,jsonb)`](editorial.md#obj-f99c671d4db09964), [`routine:editorial.bind_community_body(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text)`](editorial.md#obj-112eb197fee051fb), [`routine:editorial.community_identity(uuid)`](editorial.md#obj-deb2cea95ded65dc), [`routine:editorial.community_patch(jsonb,jsonb)`](editorial.md#obj-e279e587728e4402), [`routine:editorial.community_without_evidence(jsonb)`](editorial.md#obj-2f88a38f9576a654), [`routine:editorial.locked(uuid)`](editorial.md#obj-e530bfd802ef7739), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.validate_body(jsonb,text)`](preparation.md#obj-f5c045996e66752f)

Mentions (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Reads (inferred) · [`table:data.locations`](data.md#obj-177aac8ba1b74225), [`table:editorial.community_evidence`](editorial.md#obj-99c02fa288843018), [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

Writes (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84)

<a id="obj-4ad9b181a391d426"></a>

### routine `editorial.activate_preparation_run(uuid,text,text,bigint,uuid)`

**active** · importer-dev call `sync/library.py:217`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid, archive text, run text, expected bigint, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.catalogue_findings`](editorial.md#obj-3b693043fffb54d7), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

Writes (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-a2fee6a70b3fb64b"></a>

### routine `editorial.admit_community_source(uuid,text)`

**active** · app call `app/backend/api/preparations/router.py:197`

[016_community_sources](../../../deploy/016_community_sources.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(source uuid, reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Mentions (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Reads (inferred) · [`table:governance.community_source_admissions`](governance.md#obj-07866a5574af7cb4), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

Writes (inferred) · [`table:governance.community_source_admissions`](governance.md#obj-07866a5574af7cb4)

<a id="obj-4929d6ba04468714"></a>

### routine `editorial.advance_geographic_catalogue_revision()`

**internal** · Trigger target of trigger:editorial.civic_positions.civic_positions_catalogue_revision

[094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Writes (inferred) · [`table:editorial.geographic_catalogue_clock`](editorial.md#obj-a96295b1b10cf256)

<a id="obj-f99c671d4db09964"></a>

### routine `editorial.apply_community_facts(editorial.community_snapshots,jsonb,jsonb)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(s editorial.community_snapshots, decision jsonb, body jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.materialize_community_locator(editorial.community_snapshots,uuid)`](editorial.md#obj-195e8e6feff9c4b6), [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_reference(jsonb,jsonb,jsonb)`](preparation.md#obj-e17a98616fd78442)

Mentions (inferred) · [`table:editorial.community_fact_resolutions`](editorial.md#obj-32b1537d1ed0e0f5)

Reads (inferred) · [`table:editorial.community_fact_resolutions`](editorial.md#obj-32b1537d1ed0e0f5), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1)

Writes (inferred) · [`table:editorial.community_evidence`](editorial.md#obj-99c02fa288843018), [`table:editorial.community_fact_resolutions`](editorial.md#obj-32b1537d1ed0e0f5)

<a id="obj-e32902961a91d98e"></a>

### routine `editorial.authorize_community_closure(uuid,text,uuid)`

**internal** · routine:editorial.close_contribution(uuid,text,text,uuid) calls this object (inferred)

[019_community_submissions](../../../deploy/019_community_submissions.sql) → [020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, outcome text, publication uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

Reads (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-50b5301cd0f45583"></a>

### routine `editorial.authorize_site_receipt(uuid,uuid,jsonb)`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, value jsonb) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.read_item_before_sites(uuid,uuid,uuid)`](editorial.md#obj-bab9fed406f93fa2)

<a id="obj-112eb197fee051fb"></a>

### routine `editorial.bind_community_body(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[021_community_component_evidence](../../../deploy/021_community_component_evidence.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(s editorial.community_snapshots, old_body jsonb, new_body jsonb, prefix text[], selected uuid[], observations jsonb, reason text) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text)`](editorial.md#obj-f3ea802dfae74ffe), [`routine:editorial.community_align_baseline(jsonb,jsonb)`](editorial.md#obj-a148b5deea542424)

<a id="obj-f3ea802dfae74ffe"></a>

### routine `editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text)`

**internal** · routine:editorial.bind_community_body(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [021_community_component_evidence](../../../deploy/021_community_component_evidence.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(s editorial.community_snapshots, old_body jsonb, new_body jsonb, prefix text[], selected uuid[], observations jsonb, reason text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_claim_key(text[],jsonb)`](editorial.md#obj-d268359550f7cfda), [`routine:editorial.community_evidence_slot(text[])`](editorial.md#obj-8921a70d78b775e6), [`routine:editorial.community_inherit_evidence(jsonb,jsonb)`](editorial.md#obj-3f7ecba3e14fb8df), [`routine:editorial.community_leaves(jsonb,text[])`](editorial.md#obj-337d5a906d5bb566), [`routine:editorial.community_locator_supports(jsonb,jsonb,text[],text[],jsonb)`](editorial.md#obj-ad28c352e58ef31b), [`routine:editorial.community_observe(editorial.community_snapshots,text[],jsonb,jsonb)`](editorial.md#obj-9468861dc7f53413), [`routine:editorial.community_path(text)`](editorial.md#obj-a9c35467c8f71e0d), [`routine:editorial.community_without_evidence(jsonb)`](editorial.md#obj-2f88a38f9576a654), [`routine:editorial.materialize_community_locator(editorial.community_snapshots,uuid)`](editorial.md#obj-195e8e6feff9c4b6), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-36d1e9fc91036529"></a>

### routine `editorial.bump_catalogue_read_revision()`

**internal** · Trigger target of trigger:editorial.catalogue_archives.catalogue_read_revision

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Writes (inferred) · [`table:editorial.catalogue_read_revisions`](editorial.md#obj-fb4d7de52c659599)

<a id="obj-faa55a2110926e4b"></a>

### routine `editorial.catalogue_active_proposals(uuid,text)`

**internal** · routine:editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

`(preparation uuid, k text) → bigint`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:editorial.catalogue_events`](editorial.md#obj-265a8395f4154d6a), [`table:editorial.catalogue_findings`](editorial.md#obj-3b693043fffb54d7), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-27a19b6aff07f030"></a>

### routine `editorial.catalogue_base_snapshot(text,uuid)`

**internal** · routine:editorial.catalogue_snapshot(text,uuid) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

`(mode text, preparation uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_geo_revision()`](editorial.md#obj-223430f0f76bb8e0), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.catalogue_read_revisions`](editorial.md#obj-fb4d7de52c659599), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2), [`table:editorial.catalogue_read_revisions`](editorial.md#obj-fb4d7de52c659599)

<a id="obj-e10b4758fcc28728"></a>

### routine `editorial.catalogue_binding_matches(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(site jsonb, filters jsonb) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_site_matches(jsonb,jsonb)`](editorial.md#obj-d2c68933d0573b9a)

<a id="obj-aa769870321359d0"></a>

### routine `editorial.catalogue_canonical_detail(uuid,text,timestamp with time zone,interval)`

**internal** · routine:editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(service uuid, preferred text DEFAULT NULL::text, instant timestamp with time zone DEFAULT statement_timestamp(), review_after interval DEFAULT NULL::interval) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.opening(uuid,timestamp with time zone,text,uuid)`](api.md#obj-5151a9d8451074cd), [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`](governance.md#obj-45fc3c7ddb50c759), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13)

Reads (inferred) · [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_languages`](data.md#obj-65bad7e8c3b8caf9), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:geo.service_coverage`](geo.md#obj-7aee2a216ec6c0bd), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.verifications`](governance.md#obj-64c229afa04133cd), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`view:api.public_sequence`](api.md#obj-f34fba034eb47834), [`view:api.source_attributions`](api.md#obj-818f3a037d065a30), [`view:api.weekly_hours`](api.md#obj-6c14e964adf64f2b)

<a id="obj-b5f7ef2076487eb5"></a>

### routine `editorial.catalogue_categories(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

`(summary jsonb, draft jsonb) → text[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-78edcc0517b23683"></a>

### routine `editorial.catalogue_compact_places(jsonb)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(places jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-f302e57394598c5e"></a>

### routine `editorial.catalogue_contributors(uuid,uuid,jsonb,integer,integer)`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[111_publication_contributors](../../../deploy/111_publication_contributors.sql)

`(preparation uuid, service uuid, expected jsonb, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_rows(text,uuid,text)`](editorial.md#obj-f547e90e6081421a), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee)

Reads (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_library_grants`](editorial.md#obj-155f542727e2f302), [`table:editorial.publication_contributors`](editorial.md#obj-9084f22305f28f48)

<a id="obj-12d56ff289724394"></a>

### routine `editorial.catalogue_detail(text,uuid,uuid,jsonb,text)`

**active** · map call `app/backend/api/community/catalogue_reads.py:231`

[116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(mode text, preparation uuid, entry uuid, expected jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text)`](editorial.md#obj-37d0228f8a1bf298), [`routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`](governance.md#obj-45fc3c7ddb50c759), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13)

Reads (inferred) · [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-37d0228f8a1bf298"></a>

### routine `editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text)`

**internal** · routine:editorial.catalogue_detail(text,uuid,uuid,jsonb,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [116_published_site_facts](../../../deploy/116_published_site_facts.sql) → [120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(mode text, preparation uuid, entry uuid, expected jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_active_proposals(uuid,text)`](editorial.md#obj-faa55a2110926e4b), [`routine:editorial.catalogue_canonical_detail(uuid,text,timestamp with time zone,interval)`](editorial.md#obj-aa769870321359d0), [`routine:editorial.catalogue_categories(jsonb,jsonb)`](editorial.md#obj-b5f7ef2076487eb5), [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.catalogue_row_document(jsonb,text,uuid,text)`](editorial.md#obj-65217c1bea943aa4), [`routine:editorial.catalogue_rows(text,uuid,text)`](editorial.md#obj-f547e90e6081421a), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.catalogue_summary(jsonb,jsonb)`](editorial.md#obj-ad96e7b736badfe4), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-1e3778510fede50e"></a>

### routine `editorial.catalogue_detail_before_sites(text,uuid,uuid,jsonb,text)`

**legacy** · revert/113_catalogue_site_reads.sql restores the earlier function name.

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(mode text, preparation uuid, entry uuid, expected jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.service_detail(uuid,text,timestamp with time zone,interval)`](api.md#obj-11b0cab331e88caf), [`routine:editorial.catalogue_rows(text,uuid,text)`](editorial.md#obj-f547e90e6081421a), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.catalogue_summary(jsonb,jsonb)`](editorial.md#obj-ad96e7b736badfe4), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

<a id="obj-c3d1cf6b8a315667"></a>

### routine `editorial.catalogue_display_before_sites(jsonb)`

**internal** · routine:editorial.catalogue_display_fields(jsonb) calls this object (inferred)

[112_catalogue_display_fields](../../../deploy/112_catalogue_display_fields.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(row_value jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-696a51c9179d9b71"></a>

### routine `editorial.catalogue_display_fields(jsonb)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(row_value jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:editorial.catalogue_display_before_sites(jsonb)`](editorial.md#obj-c3d1cf6b8a315667)

Reads (inferred) · [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576), [`view:api.source_attributions`](api.md#obj-818f3a037d065a30)

<a id="obj-7abf6727f9898f6b"></a>

### routine `editorial.catalogue_facets(text,uuid,jsonb,jsonb,text)`

**active** · map call `app/backend/api/community/catalogue_reads.py:256`

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(mode text, preparation uuid, expected jsonb, filters jsonb DEFAULT '{}'::jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_filter(jsonb)`](editorial.md#obj-9279a7f0a6348a3c), [`routine:editorial.catalogue_filter_documents(text,uuid,text,text)`](editorial.md#obj-68629d0aeeb9f1c6), [`routine:editorial.catalogue_matches(jsonb,jsonb)`](editorial.md#obj-26f5b99ef3dceef1), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb)

<a id="obj-d31a696251185546"></a>

### routine `editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text)`

**active** · map optional call `app/backend/api/community/catalogue_reads.py:208`

[123_map_field_evidence](../../../deploy/123_map_field_evidence.sql)

`(mode text, pid uuid, item uuid, viewed uuid, binding uuid, expected jsonb, language text DEFAULT 'it'::text, reference text DEFAULT NULL::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_detail(text,uuid,uuid,jsonb,text)`](editorial.md#obj-12d56ff289724394), [`routine:editorial.map_original_supports(jsonb,jsonb,text)`](editorial.md#obj-a36ab64c33726e36), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Reads (inferred) · [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:editorial.offering_citations`](editorial.md#obj-d2398ccd9f1539ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b), [`table:sources.registry`](sources.md#obj-eff53128c3da564b), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0)

<a id="obj-19257310cab5b3c9"></a>

### routine `editorial.catalogue_fields(jsonb)`

**active** · app call `app/backend/api/community/decisions.py:115` · importer-dev call `sync/community.py:81`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

`(detail jsonb) → jsonb`

sql · invoker · `session defaults`

Owner `OWNER` · No additional grants

<a id="obj-9279a7f0a6348a3c"></a>

### routine `editorial.catalogue_filter(jsonb)`

**internal** · routine:editorial.catalogue_facets(text,uuid,jsonb,jsonb,text) calls this object (inferred)

[116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(filters jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_filter_before_published(jsonb)`](editorial.md#obj-5fa917bf42fdbbb6)

<a id="obj-5fa917bf42fdbbb6"></a>

### routine `editorial.catalogue_filter_before_published(jsonb)`

**internal** · routine:editorial.catalogue_filter(jsonb) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(filters jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_filter_before_sites(jsonb)`](editorial.md#obj-610912e462c99a08)

<a id="obj-610912e462c99a08"></a>

### routine `editorial.catalogue_filter_before_sites(jsonb)`

**internal** · routine:editorial.catalogue_filter_before_published(jsonb) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(filters jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-d4930163828afda1"></a>

### routine `editorial.catalogue_filter_document(jsonb,text,uuid,text)`

**internal** · routine:editorial.catalogue_filter_documents(text,uuid,text,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(row_value jsonb, mode text, pid uuid, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_compact_places(jsonb)`](editorial.md#obj-78edcc0517b23683), [`routine:editorial.catalogue_root_filter_places(uuid,uuid,uuid)`](editorial.md#obj-6b9fd994234b70f9), [`routine:editorial.catalogue_row_document(jsonb,text,uuid,text)`](editorial.md#obj-65217c1bea943aa4), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

<a id="obj-68629d0aeeb9f1c6"></a>

### routine `editorial.catalogue_filter_documents(text,uuid,text,text)`

**internal** · routine:editorial.catalogue_facets(text,uuid,jsonb,jsonb,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(mode text, pid uuid, language text DEFAULT 'it'::text, query text DEFAULT NULL::text) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_active_proposals(uuid,text)`](editorial.md#obj-faa55a2110926e4b), [`routine:editorial.catalogue_categories(jsonb,jsonb)`](editorial.md#obj-b5f7ef2076487eb5), [`routine:editorial.catalogue_compact_places(jsonb)`](editorial.md#obj-78edcc0517b23683), [`routine:editorial.catalogue_filter_document(jsonb,text,uuid,text)`](editorial.md#obj-d4930163828afda1), [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.catalogue_root_filter_site_rows(uuid,uuid,uuid[])`](editorial.md#obj-c727e1d553530582), [`routine:editorial.catalogue_root_query_ids(uuid,text)`](editorial.md#obj-3fa0e75d1c2349ab), [`routine:editorial.catalogue_row_document(jsonb,text,uuid,text)`](editorial.md#obj-65217c1bea943aa4), [`routine:editorial.catalogue_rows(text,uuid,text)`](editorial.md#obj-f547e90e6081421a), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-223430f0f76bb8e0"></a>

### routine `editorial.catalogue_geo_revision()`

**internal** · routine:editorial.catalogue_base_snapshot(text,uuid) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

`() → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_catalogue_revision()`](editorial.md#obj-1b2ee1ec190b69a0), [`routine:editorial.read_item_geography(uuid,uuid)`](editorial.md#obj-e24f7e05ad1de3a3)

<a id="obj-b4f572cdff318cd9"></a>

### routine `editorial.catalogue_map_check(text,uuid,jsonb)`

**active** · app call `app/backend/api/community/catalogue_routes.py:117` · map call `app/backend/api/community/map_projection_routes.py:56`

[121_map_projection](../../../deploy/121_map_projection.sql)

`(mode text, pid uuid, expected jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb)

<a id="obj-da4bca43536de379"></a>

### routine `editorial.catalogue_map_geography(jsonb,boolean)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[121_map_projection](../../../deploy/121_map_projection.sql)

`(value jsonb, staged boolean) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-91ab154f4eebae32"></a>

### routine `editorial.catalogue_map_header(text,uuid,jsonb,text)`

**active** · map call `app/backend/api/community/map_projection_routes.py:74`

[121_map_projection](../../../deploy/121_map_projection.sql)

`(mode text, pid uuid, expected jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.catalogue_rows(text,uuid,text)`](editorial.md#obj-f547e90e6081421a), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.catalogue_taxonomy(text,uuid,jsonb,text)`](editorial.md#obj-dcbcc634912e3a44), [`routine:editorial.catalogue_taxonomy_before_sites(text,uuid,jsonb,text)`](editorial.md#obj-0386716ab9411ba8), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-4959bbfb7eb53b8a"></a>

### routine `editorial.catalogue_map_published_prestations(jsonb,text)`

**internal** · routine:editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text) calls this object (inferred)

[116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(values_in jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_released_alias(text,text,text,text)`](editorial.md#obj-9953389b1cd14532)

<a id="obj-ab4a2ad96e99089a"></a>

### routine `editorial.catalogue_map_refinement(jsonb)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[122_map_refinement_facts](../../../deploy/122_map_refinement_facts.sql)

`(value jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-98ba9e4218a26238"></a>

### routine `editorial.catalogue_map_root_rows(uuid)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[121_map_projection](../../../deploy/121_map_projection.sql) → [122_map_refinement_facts](../../../deploy/122_map_refinement_facts.sql)

`(pid uuid) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_active_proposals(uuid,text)`](editorial.md#obj-faa55a2110926e4b), [`routine:editorial.catalogue_categories(jsonb,jsonb)`](editorial.md#obj-b5f7ef2076487eb5), [`routine:editorial.catalogue_compact_places(jsonb)`](editorial.md#obj-78edcc0517b23683), [`routine:editorial.catalogue_map_geography(jsonb,boolean)`](editorial.md#obj-da4bca43536de379), [`routine:editorial.catalogue_map_refinement(jsonb)`](editorial.md#obj-ab4a2ad96e99089a), [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)`](editorial.md#obj-93a42162fd8b0955), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-ca5338caac5e3abe"></a>

### routine `editorial.catalogue_map_rows(text,uuid,jsonb,text)`

**active** · map call `app/backend/api/community/map_projection_routes.py:81`

[121_map_projection](../../../deploy/121_map_projection.sql) → [122_map_refinement_facts](../../../deploy/122_map_refinement_facts.sql)

`(mode text, pid uuid, expected jsonb, language text DEFAULT 'it'::text) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_compact_places(jsonb)`](editorial.md#obj-78edcc0517b23683), [`routine:editorial.catalogue_display_fields(jsonb)`](editorial.md#obj-696a51c9179d9b71), [`routine:editorial.catalogue_filter_documents(text,uuid,text,text)`](editorial.md#obj-68629d0aeeb9f1c6), [`routine:editorial.catalogue_map_geography(jsonb,boolean)`](editorial.md#obj-da4bca43536de379), [`routine:editorial.catalogue_map_refinement(jsonb)`](editorial.md#obj-ab4a2ad96e99089a), [`routine:editorial.catalogue_map_root_rows(uuid)`](editorial.md#obj-98ba9e4218a26238), [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.catalogue_published_refinement(uuid,text)`](editorial.md#obj-b285f5bec8e08bcc), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb), [`routine:editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)`](editorial.md#obj-93a42162fd8b0955), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Reads (inferred) · [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99)

<a id="obj-26f5b99ef3dceef1"></a>

### routine `editorial.catalogue_matches(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_facets(text,uuid,jsonb,jsonb,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(row_value jsonb, filters jsonb) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_binding_matches(jsonb,jsonb)`](editorial.md#obj-e10b4758fcc28728), [`routine:editorial.catalogue_matches_before_sites(jsonb,jsonb)`](editorial.md#obj-1711f50d174b035b), [`routine:editorial.catalogue_site_matches(jsonb,jsonb)`](editorial.md#obj-d2c68933d0573b9a)

<a id="obj-1711f50d174b035b"></a>

### routine `editorial.catalogue_matches_before_sites(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_matches(jsonb,jsonb) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(row_value jsonb, filters jsonb) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-5cb74498677eb784"></a>

### routine `editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text)`

**internal** · routine:editorial.catalogue_row_document(jsonb,text,uuid,text) calls this object (inferred)

[116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(mode text, pid uuid, entry uuid, revision uuid, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:editorial.catalogue_map_published_prestations(jsonb,text)`](editorial.md#obj-4959bbfb7eb53b8a), [`routine:editorial.catalogue_released_alias(text,text,text,text)`](editorial.md#obj-9953389b1cd14532), [`routine:editorial.catalogue_sites_before_published(text,uuid,uuid,uuid,text)`](editorial.md#obj-1c6917b635731422)

Reads (inferred) · [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576)

<a id="obj-00e25cc447491288"></a>

### routine `editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text)`

**active** · map call `app/backend/api/community/catalogue_reads.py:135`

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [116_published_site_facts](../../../deploy/116_published_site_facts.sql) → [120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(mode text, preparation uuid, expected jsonb, filters jsonb DEFAULT '{}'::jsonb, skip integer DEFAULT 0, lim integer DEFAULT 50, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_binding_matches(jsonb,jsonb)`](editorial.md#obj-e10b4758fcc28728), [`routine:editorial.catalogue_filter(jsonb)`](editorial.md#obj-9279a7f0a6348a3c), [`routine:editorial.catalogue_filter_documents(text,uuid,text,text)`](editorial.md#obj-68629d0aeeb9f1c6), [`routine:editorial.catalogue_matches(jsonb,jsonb)`](editorial.md#obj-26f5b99ef3dceef1), [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.catalogue_root_unfiltered(uuid,jsonb,integer,integer,text)`](editorial.md#obj-21944c7f87093a50), [`routine:editorial.catalogue_row_document(jsonb,text,uuid,text)`](editorial.md#obj-65217c1bea943aa4), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.catalogue_summary(jsonb,jsonb)`](editorial.md#obj-ad96e7b736badfe4), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-a832a715a6be88c2"></a>

### routine `editorial.catalogue_plain_root(uuid)`

**internal** · routine:editorial.catalogue_map_header(text,uuid,jsonb,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(pid uuid) → boolean`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-b285f5bec8e08bcc"></a>

### routine `editorial.catalogue_published_refinement(uuid,text)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[122_map_refinement_facts](../../../deploy/122_map_refinement_facts.sql)

`(revision uuid, language text) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.opening(uuid,timestamp with time zone,text,uuid)`](api.md#obj-5151a9d8451074cd), [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f)

Reads (inferred) · [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576), [`view:api.weekly_hours`](api.md#obj-6c14e964adf64f2b)

<a id="obj-c42a448c5bce4edb"></a>

### routine `editorial.catalogue_record(text,integer,uuid,jsonb,uuid,text,jsonb)`

**active** · app call `app/backend/api/community/decisions.py:139` · operations call `scripts/community/repair_delivery_mode.sql:20`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

`(k text, expected integer, revision uuid, body jsonb, token uuid, fingerprint text, decisions jsonb) → integer`

plpgsql · invoker · `session defaults`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.catalogue_findings`](editorial.md#obj-3b693043fffb54d7), [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

Writes (inferred) · [`table:editorial.catalogue_events`](editorial.md#obj-265a8395f4154d6a), [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-9953389b1cd14532"></a>

### routine `editorial.catalogue_released_alias(text,text,text,text)`

**internal** · routine:editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text) calls this object (inferred)

[116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(axis text, code text, need text DEFAULT NULL::text, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f)

Reads (inferred) · [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576)

<a id="obj-6b9fd994234b70f9"></a>

### routine `editorial.catalogue_root_filter_places(uuid,uuid,uuid)`

**internal** · routine:editorial.catalogue_filter_document(jsonb,text,uuid,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(pid uuid, item uuid, target_revision uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_root_filter_site_rows(uuid,uuid,uuid[])`](editorial.md#obj-c727e1d553530582), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-c727e1d553530582"></a>

### routine `editorial.catalogue_root_filter_site_rows(uuid,uuid,uuid[])`

**internal** · routine:editorial.catalogue_filter_documents(text,uuid,text,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(pid uuid, item uuid DEFAULT NULL::uuid, candidates uuid[] DEFAULT NULL::uuid[]) → TABLE(entry_id uuid, item_revision uuid, places jsonb)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-3fa0e75d1c2349ab"></a>

### routine `editorial.catalogue_root_query_ids(uuid,text)`

**internal** · routine:editorial.catalogue_filter_documents(text,uuid,text,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(pid uuid, query text) → uuid[]`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-21944c7f87093a50"></a>

### routine `editorial.catalogue_root_unfiltered(uuid,jsonb,integer,integer,text)`

**internal** · routine:editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text) calls this object (inferred)

[120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(pid uuid, snapshot jsonb, skip integer, lim integer, language text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_active_proposals(uuid,text)`](editorial.md#obj-faa55a2110926e4b), [`routine:editorial.catalogue_categories(jsonb,jsonb)`](editorial.md#obj-b5f7ef2076487eb5), [`routine:editorial.catalogue_plain_root(uuid)`](editorial.md#obj-a832a715a6be88c2), [`routine:editorial.catalogue_row_document(jsonb,text,uuid,text)`](editorial.md#obj-65217c1bea943aa4), [`routine:editorial.catalogue_summary(jsonb,jsonb)`](editorial.md#obj-ad96e7b736badfe4), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-65217c1bea943aa4"></a>

### routine `editorial.catalogue_row_document(jsonb,text,uuid,text)`

**internal** · routine:editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(row_value jsonb, mode text, pid uuid, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text)`](editorial.md#obj-5cb74498677eb784)

<a id="obj-f547e90e6081421a"></a>

### routine `editorial.catalogue_rows(text,uuid,text)`

**internal** · routine:editorial.catalogue_map_header(text,uuid,jsonb,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(mode text, preparation uuid, language text DEFAULT 'it'::text) → TABLE(entry_id uuid, item_id uuid, service_id uuid, item_version_id uuid, service_revision_id uuid, publication_id uuid, name text, address text, status text, categories text[], longitude double precision, latitude double precision, place_key text, proposal_count bigint)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_rows_before_sites(text,uuid,text)`](editorial.md#obj-16c9c3d744bc5abf)

Reads (inferred) · [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576)

<a id="obj-16c9c3d744bc5abf"></a>

### routine `editorial.catalogue_rows_before_sites(text,uuid,text)`

**internal** · routine:editorial.catalogue_rows(text,uuid,text) calls this object (inferred)

[111_publication_contributors](../../../deploy/111_publication_contributors.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(mode text, preparation uuid, language text DEFAULT 'it'::text) → TABLE(entry_id uuid, item_id uuid, service_id uuid, item_version_id uuid, service_revision_id uuid, publication_id uuid, name text, address text, status text, categories text[], longitude double precision, latitude double precision, place_key text, proposal_count bigint)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_unfiltered_rows(text,uuid,text)`](editorial.md#obj-53e3ea1a6cfac555)

Reads (inferred) · [`table:editorial.publication_contributors`](editorial.md#obj-9084f22305f28f48)

<a id="obj-4bc3f3322926c045"></a>

### routine `editorial.catalogue_safe_geography(jsonb,uuid)`

**legacy** · revert/113_catalogue_site_reads.sql restores a caller.

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

`(snapshot jsonb, item uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.read_item_geography(uuid,uuid)`](editorial.md#obj-e24f7e05ad1de3a3)

<a id="obj-d2c68933d0573b9a"></a>

### routine `editorial.catalogue_site_matches(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_matches(jsonb,jsonb) calls this object (inferred)

[116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(site jsonb, filters jsonb) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_site_matches_before_published(jsonb,jsonb)`](editorial.md#obj-6252a277c85491c9)

<a id="obj-6252a277c85491c9"></a>

### routine `editorial.catalogue_site_matches_before_published(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_site_matches(jsonb,jsonb) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(site jsonb, filters jsonb) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-1c6917b635731422"></a>

### routine `editorial.catalogue_sites_before_published(text,uuid,uuid,uuid,text)`

**internal** · routine:editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text) calls this object (inferred)

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [116_published_site_facts](../../../deploy/116_published_site_facts.sql)

`(mode text, pid uuid, entry uuid, revision uuid, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.read_geographic_site(uuid,uuid,uuid)`](editorial.md#obj-59b8eef610601849), [`routine:editorial.read_item_geography(uuid,uuid)`](editorial.md#obj-e24f7e05ad1de3a3), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-a41c9577e2bcc6bf"></a>

### routine `editorial.catalogue_snapshot(text,uuid)`

**active** · map call `app/backend/api/community/catalogue_reads.py:107`

[111_publication_contributors](../../../deploy/111_publication_contributors.sql)

`(mode text, preparation uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_base_snapshot(text,uuid)`](editorial.md#obj-27a19b6aff07f030), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-ad96e7b736badfe4"></a>

### routine `editorial.catalogue_summary(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [112_catalogue_display_fields](../../../deploy/112_catalogue_display_fields.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(row_value jsonb, snapshot jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_compact_places(jsonb)`](editorial.md#obj-78edcc0517b23683), [`routine:editorial.catalogue_display_fields(jsonb)`](editorial.md#obj-696a51c9179d9b71), [`routine:editorial.catalogue_row_document(jsonb,text,uuid,text)`](editorial.md#obj-65217c1bea943aa4)

<a id="obj-dcbcc634912e3a44"></a>

### routine `editorial.catalogue_taxonomy(text,uuid,jsonb,text)`

**active** · map call `app/backend/api/community/catalogue_reads.py:252` · app call `app/backend/api/community/catalogue_routes.py:113`

[113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql) → [120_catalogue_compaction](../../../deploy/120_catalogue_compaction.sql)

`(mode text, preparation uuid, expected jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:editorial.catalogue_filter_documents(text,uuid,text,text)`](editorial.md#obj-68629d0aeeb9f1c6), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.catalogue_taxonomy_before_sites(text,uuid,jsonb,text)`](editorial.md#obj-0386716ab9411ba8), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb)

Reads (inferred) · [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576)

<a id="obj-0386716ab9411ba8"></a>

### routine `editorial.catalogue_taxonomy_before_sites(text,uuid,jsonb,text)`

**internal** · routine:editorial.catalogue_map_header(text,uuid,jsonb,text) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [112_catalogue_display_fields](../../../deploy/112_catalogue_display_fields.sql) → [113_catalogue_site_reads](../../../deploy/113_catalogue_site_reads.sql)

`(mode text, preparation uuid, expected jsonb, language text DEFAULT 'it'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:editorial.catalogue_snapshot(text,uuid)`](editorial.md#obj-a41c9577e2bcc6bf), [`routine:editorial.check_catalogue_snapshot(jsonb,jsonb)`](editorial.md#obj-efd88defc09ab7fb)

Reads (inferred) · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2), [`view:api.public_taxonomy`](api.md#obj-85bb5f197bf71576)

<a id="obj-53e3ea1a6cfac555"></a>

### routine `editorial.catalogue_unfiltered_rows(text,uuid,text)`

**internal** · routine:editorial.catalogue_rows_before_sites(text,uuid,text) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql) → [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

`(mode text, preparation uuid, language text DEFAULT 'it'::text) → TABLE(entry_id uuid, item_id uuid, service_id uuid, item_version_id uuid, service_revision_id uuid, publication_id uuid, name text, address text, status text, categories text[], longitude double precision, latitude double precision, place_key text, proposal_count bigint)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.resolve_text(uuid,text)`](api.md#obj-128b36cd27f07a2f), [`routine:editorial.catalogue_active_proposals(uuid,text)`](editorial.md#obj-faa55a2110926e4b), [`routine:editorial.catalogue_categories(jsonb,jsonb)`](editorial.md#obj-b5f7ef2076487eb5)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`view:api.service_contacts`](api.md#obj-b244f309b6793c8a), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-efd88defc09ab7fb"></a>

### routine `editorial.check_catalogue_snapshot(jsonb,jsonb)`

**internal** · routine:editorial.catalogue_facets(text,uuid,jsonb,jsonb,text) calls this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

`(expected jsonb, current_snapshot jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-6082bd4dd20cf62c"></a>

### routine `editorial.check_site_publication()`

**internal** · Trigger target of trigger:governance.publications.shared_site_publication

[041_civic_positions](../../../deploy/041_civic_positions.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2), [`routine:editorial.site_impact(uuid)`](editorial.md#obj-6252ec6594f6afe9)

Reads (inferred) · [`table:editorial.shared_site_corrections`](editorial.md#obj-251ae4578fa41413), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-765f88d362466184"></a>

### routine `editorial.civic_key(text,text)`

**active** · app call `app/backend/geocoding/registry.py:15`

[041_civic_positions](../../../deploy/041_civic_positions.sql)

`(municipality text, line1 text) → text[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

<a id="obj-fee2d61cb5a3e02f"></a>

### routine `editorial.claim(uuid,text,uuid)`

**active** · app call `app/backend/api/moderation/queue.py:116`

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, action text DEFAULT 'claim'::text, assignee uuid DEFAULT NULL::uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.locked(uuid)`](editorial.md#obj-e530bfd802ef7739), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Mentions (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e)

Writes (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73)

<a id="obj-96d8ca6aeaec8c44"></a>

### routine `editorial.claim_visitor_analysis()`

**active** · app call `app/backend/api/preparations/draft_worker.py:16`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8)

Mentions (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

Reads (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Writes (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

<a id="obj-3f4c1584af490960"></a>

### routine `editorial.clock(time without time zone)`

**internal** · routine:editorial.revision_body_before_offering_facts(uuid) calls this object (inferred)

[012_revision_body](../../../deploy/012_revision_body.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(value time without time zone) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-b68cc5d5a8839b96"></a>

### routine `editorial.close_community_item(uuid,text,text,uuid)`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, outcome text, reason text, publication uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.close_contribution(uuid,text,text,uuid)`](editorial.md#obj-b2717f7447a65fe6), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Reads (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-b2717f7447a65fe6"></a>

### routine `editorial.close_contribution(uuid,text,text,uuid)`

**active** · app call `app/backend/api/moderation/decisions.py:217`

[011_editorial](../../../deploy/011_editorial.sql) → [019_community_submissions](../../../deploy/019_community_submissions.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, outcome text, reason text DEFAULT NULL::text, publication uuid DEFAULT NULL::uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.authorize_community_closure(uuid,text,uuid)`](editorial.md#obj-e32902961a91d98e), [`routine:editorial.locked(uuid)`](editorial.md#obj-e530bfd802ef7739), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Mentions (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Reads (inferred) · [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

Writes (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73), [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7)

<a id="obj-5454a35d79c7aadc"></a>

### routine `editorial.cm_preparation_descriptor(uuid)`

**internal** · routine:editorial.preparation_descriptor_before_intake(uuid) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql) → [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.preparation_library_grants`](editorial.md#obj-155f542727e2f302), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-ff65c60f8221f27e"></a>

### routine `editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid)`

**internal** · routine:editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) calls this object (inferred)

[117_private_site_identity](../../../deploy/117_private_site_identity.sql) → [104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, expected uuid, sites jsonb, next_draft jsonb, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_record(text,integer,uuid,jsonb,uuid,text,jsonb)`](editorial.md#obj-c42a448c5bce4edb), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.normalise_private_sites(uuid,jsonb)`](editorial.md#obj-bf97454e3b498c23), [`routine:editorial.preparation_sites_body(jsonb,jsonb,text,text)`](editorial.md#obj-a94aa574bd0117a5), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Writes (inferred) · [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-39094be8cc2e40fb"></a>

### routine `editorial.commit_sites_before_owned_identity(uuid,uuid,uuid,jsonb,jsonb,text,uuid)`

**legacy** · revert/117_private_site_identity.sql restores the earlier function name.

[115_preparation_sites](../../../deploy/115_preparation_sites.sql) → [117_private_site_identity](../../../deploy/117_private_site_identity.sql)

`(pid uuid, item uuid, expected uuid, sites jsonb, next_draft jsonb, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_record(text,integer,uuid,jsonb,uuid,text,jsonb)`](editorial.md#obj-c42a448c5bce4edb), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Writes (inferred) · [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-a148b5deea542424"></a>

### routine `editorial.community_align_baseline(jsonb,jsonb)`

**internal** · routine:editorial.bind_community_body(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[021_community_component_evidence](../../../deploy/021_community_component_evidence.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(old_body jsonb, new_body jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_align_baseline(jsonb,jsonb)`](editorial.md#obj-a148b5deea542424), [`routine:editorial.community_without_evidence(jsonb)`](editorial.md#obj-2f88a38f9576a654)

<a id="obj-d268359550f7cfda"></a>

### routine `editorial.community_claim_key(text[],jsonb)`

**internal** · routine:editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(path text[], value jsonb) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_normal_path(text[])`](editorial.md#obj-23fb6fe8a229d17c)

<a id="obj-c8cd933c5905a718"></a>

### routine `editorial.community_context_matches(jsonb,jsonb,text[],text[])`

**internal** · routine:editorial.community_locator_supports(jsonb,jsonb,text[],text[],jsonb) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [022_community_evidence_context](../../../deploy/022_community_evidence_context.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(source jsonb, target jsonb, source_path text[], target_path text[]) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-e17cf2f8660f8680"></a>

### routine `editorial.community_diagnostics(jsonb,jsonb)`

**internal** · routine:editorial.read_community_snapshot(uuid) calls this object (inferred)

[019_community_submissions](../../../deploy/019_community_submissions.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(proposed jsonb, evidence jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-747da89019d9a7af"></a>

### routine `editorial.community_evidence_guard()`

**internal** · Trigger target of trigger:editorial.community_evidence.evidence_source

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1), [`table:sources.records`](sources.md#obj-0c253c9adce5f954)

<a id="obj-8921a70d78b775e6"></a>

### routine `editorial.community_evidence_slot(text[])`

**internal** · routine:editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(path text[]) → text[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-deb2cea95ded65dc"></a>

### routine `editorial.community_identity(uuid)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[019_community_submissions](../../../deploy/019_community_submissions.sql) → [020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(parent uuid) → uuid`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-3f7ecba3e14fb8df"></a>

### routine `editorial.community_inherit_evidence(jsonb,jsonb)`

**internal** · routine:editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(old_body jsonb, new_body jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_inherit_evidence(jsonb,jsonb)`](editorial.md#obj-3f7ecba3e14fb8df), [`routine:editorial.community_without_evidence(jsonb)`](editorial.md#obj-2f88a38f9576a654)

<a id="obj-337d5a906d5bb566"></a>

### routine `editorial.community_leaves(jsonb,text[])`

**internal** · routine:preparation.workbench_interpreted_context(uuid,jsonb,jsonb,text,jsonb,jsonb) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(node jsonb, prefix text[] DEFAULT ARRAY[]::text[]) → TABLE(path text[], value jsonb)`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_leaves(jsonb,text[])`](editorial.md#obj-337d5a906d5bb566)

<a id="obj-ad28c352e58ef31b"></a>

### routine `editorial.community_locator_supports(jsonb,jsonb,text[],text[],jsonb)`

**internal** · routine:editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(snapshot jsonb, combined jsonb, source_path text[], target_path text[], locator jsonb) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_context_matches(jsonb,jsonb,text[],text[])`](editorial.md#obj-c8cd933c5905a718), [`routine:editorial.community_evidence_slot(text[])`](editorial.md#obj-8921a70d78b775e6), [`routine:editorial.community_path(text)`](editorial.md#obj-a9c35467c8f71e0d)

<a id="obj-23fb6fe8a229d17c"></a>

### routine `editorial.community_normal_path(text[])`

**internal** · routine:editorial.community_claim_key(text[],jsonb) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(path text[]) → text[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-9468861dc7f53413"></a>

### routine `editorial.community_observe(editorial.community_snapshots,text[],jsonb,jsonb)`

**internal** · routine:editorial.bind_community_body_unaligned(editorial.community_snapshots,jsonb,jsonb,text[],uuid[],jsonb,text) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(s editorial.community_snapshots, path text[], value jsonb, observation jsonb) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Reads (inferred) · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1)

Writes (inferred) · [`table:editorial.community_evidence`](editorial.md#obj-99c02fa288843018)

<a id="obj-e279e587728e4402"></a>

### routine `editorial.community_patch(jsonb,jsonb)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(body jsonb, operation jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_path(text)`](editorial.md#obj-a9c35467c8f71e0d), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-a9c35467c8f71e0d"></a>

### routine `editorial.community_path(text)`

**internal** · routine:editorial.community_patch(jsonb,jsonb) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(path text) → text[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-c9a6c83ce279d905"></a>

### routine `editorial.community_resolution_guard()`

**internal** · Trigger target of trigger:editorial.community_resolutions.resolution_identity

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1)

Reads (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-2f88a38f9576a654"></a>

### routine `editorial.community_without_evidence(jsonb)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(value jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_without_evidence(jsonb)`](editorial.md#obj-2f88a38f9576a654)

<a id="obj-ec320f427513eb28"></a>

### routine `editorial.compare_preparation_item_versions(uuid,uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:160`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, left_version uuid, right_version uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.preparation_version_fields(uuid,uuid,uuid)`](editorial.md#obj-96f1c1c7ea5f0a60)

<a id="obj-8f4a10a26ba32ded"></a>

### routine `editorial.configure_local_operator(uuid)`

**active** · app call `app/backend/api/community/session.py:34`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(expected_actor uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee)

Mentions (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

Writes (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

<a id="obj-16aa3c4f84feb523"></a>

### routine `editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:209`

[104_preparation_history](../../../deploy/104_preparation_history.sql) → [118_recovery_detachment](../../../deploy/118_recovery_detachment.sql)

`(pid uuid, item uuid, expected uuid, id uuid, expected_digest text, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_fields(jsonb)`](editorial.md#obj-19257310cab5b3c9), [`routine:editorial.catalogue_record(text,integer,uuid,jsonb,uuid,text,jsonb)`](editorial.md#obj-c42a448c5bce4edb), [`routine:editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid)`](editorial.md#obj-ff65c60f8221f27e), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5), [`routine:editorial.preparation_recovery_geography_current(uuid,uuid,jsonb)`](editorial.md#obj-805f977c5b0a6e9e), [`routine:editorial.preparation_sites_body(jsonb,jsonb,text,text)`](editorial.md#obj-a94aa574bd0117a5), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:editorial.recovery_detachment_current(uuid,uuid,uuid,jsonb,jsonb,jsonb)`](editorial.md#obj-a8ef953b6540d000), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

Writes (inferred) · [`table:editorial.preparation_recovery_origins`](editorial.md#obj-91ee4ab9eaaba456)

<a id="obj-d78f0ebd2753d09a"></a>

### routine `editorial.confirm_preparation_union(uuid,text,uuid)`

**active** · app call `app/backend/api/community/library.py:130`

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(id uuid, digest text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Mentions (inferred) · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.preparation_derivation_inputs`](editorial.md#obj-46472f0061557681), [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

Writes (inferred) · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_lineage`](editorial.md#obj-1a7f3112f6379be1), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-e1730a3113d38719"></a>

### routine `editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text)`

**active** · app call `app/backend/api/moderation/shared_sites.py:80`

[041_civic_positions](../../../deploy/041_civic_positions.sql) → [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(site uuid, expected_work uuid, expected_public uuid, expected_impact jsonb, changes jsonb, reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.local_geographic_actor(uuid,boolean)`](editorial.md#obj-c5cc0f8bca9efd03), [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:editorial.site_impact(uuid)`](editorial.md#obj-6252ec6594f6afe9), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Writes (inferred) · [`table:editorial.shared_site_corrections`](editorial.md#obj-251ae4578fa41413)

<a id="obj-369355990be6fff7"></a>

### routine `editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid)`

**active** · app call `app/backend/geocoding/reviews.py:182`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(review uuid, expected_heads jsonb, impact jsonb, decision jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid)`](editorial.md#obj-49073d11459108f2), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-fcdb8a4c5ee9e4b5"></a>

### routine `editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid)`

**active** · app call `app/backend/geocoding/site_reviews.py:168`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(review uuid, expected_heads jsonb, impact jsonb, decision jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.authorize_site_receipt(uuid,uuid,jsonb)`](editorial.md#obj-50b5301cd0f45583), [`routine:editorial.geographic_site_heads(jsonb)`](editorial.md#obj-7a98db5331fa767a), [`routine:editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)`](editorial.md#obj-93a42162fd8b0955), [`routine:editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-b40c6997bcf080e9), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-371adc7d705acec0), [`routine:editorial.validate_site_geography(jsonb)`](editorial.md#obj-e3fffbcfb86223b0), [`routine:editorial.verify_position(uuid,uuid,text,text,text)`](editorial.md#obj-a94fb7f81bc2952d), [`routine:editorial.write_preparation_site_geography(uuid,uuid,uuid,uuid,uuid,uuid,text,jsonb,jsonb,uuid)`](editorial.md#obj-ea354338532324e8), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb), [`table:editorial.geographic_site_receipts`](editorial.md#obj-56e79c5d68e6d876)

Writes (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_site_receipts`](editorial.md#obj-56e79c5d68e6d876)

<a id="obj-d4063d5619041eda"></a>

### routine `editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid)`

**active** · map optional call `app/backend/api/community/report_management.py:124`

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(pid uuid, id uuid, entry integer, expected integer, outcome text, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_management_context(uuid,uuid,boolean)`](editorial.md#obj-d53f2f0d326c7e2f), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_entry_events`](editorial.md#obj-ce936b9f5652a03f)

Reads (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268), [`table:editorial.private_report_entry_events`](editorial.md#obj-ce936b9f5652a03f)

Writes (inferred) · [`table:editorial.private_report_entry_events`](editorial.md#obj-ce936b9f5652a03f)

<a id="obj-3b8292933c1842db"></a>

### routine `editorial.decide_proposal(uuid,text,jsonb,text)`

**active** · app call `app/backend/api/moderation/decisions.py:186`

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(proposal uuid, decision text, decided_value jsonb DEFAULT NULL::jsonb, note text DEFAULT NULL::text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.locked(uuid)`](editorial.md#obj-e530bfd802ef7739), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7)

Writes (inferred) · [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73), [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7)

<a id="obj-14a0456c444f4d8f"></a>

### routine `editorial.derivation_identity_guard()`

**internal** · Trigger target of trigger:editorial.preparation_derivations.derivation_identity

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-15ad1030ea7c94d3"></a>

### routine `editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text)`

**active** · app call `app/backend/api/preparations/review_schedules.py:81`

[042_offering_facts](../../../deploy/042_offering_facts.sql)

`(service uuid, locator uuid, lo integer, hi integer, permit_excerpt boolean, reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.read_edition_fact(uuid)`](preparation.md#obj-b65a083b88a80292)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

Reads (inferred) · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

Writes (inferred) · [`table:editorial.offering_citations`](editorial.md#obj-d2398ccd9f1539ec)

<a id="obj-0ec78f979a18cd6a"></a>

### routine `editorial.finish_visitor_analysis(uuid,uuid,jsonb)`

**active** · app call `app/backend/api/preparations/draft_worker.py:25`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(job uuid, token uuid, response jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8)

Mentions (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

Reads (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Writes (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

<a id="obj-aba8f2960f179d28"></a>

### routine `editorial.fork_address(text,integer,text)`

**active** · app call `app/backend/api/community/decisions.py:123`

[083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

`(k text, expected integer, address_text text) → uuid`

plpgsql · invoker · `session defaults`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

Writes (inferred) · [`table:editorial.catalogue_jobs`](editorial.md#obj-52e1fee1433a4807)

<a id="obj-1b2ee1ec190b69a0"></a>

### routine `editorial.geographic_catalogue_revision()`

**internal** · routine:editorial.catalogue_geo_revision() calls this object (inferred)

[094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

`() → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7)

Mentions (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4)

Reads (inferred) · [`table:editorial.geographic_catalogue_clock`](editorial.md#obj-a96295b1b10cf256), [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

<a id="obj-fc84cb95826a73b6"></a>

### routine `editorial.geographic_choice_projection(uuid,uuid,uuid)`

**internal** · routine:editorial.geographic_projection(uuid,uuid,uuid) calls this object (inferred)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(service uuid, service_revision uuid, location_revision uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.civic_positions`](editorial.md#obj-2f0e2d006d4c2c82), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-d0193aa28ff3a53d"></a>

### routine `editorial.geographic_civic_evidence(uuid,uuid,text,text,text)`

**active** · app call `app/backend/geocoding/registry.py:118`

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

`(preparation uuid, item uuid, country text, municipality text, line1 text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.civic_key(text,text)`](editorial.md#obj-765f88d362466184), [`routine:editorial.lookup_civic_points(text,text,text)`](editorial.md#obj-57936da9ecdbf4fa), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.civic_positions`](editorial.md#obj-2f0e2d006d4c2c82), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-e48cc276e283499a"></a>

### routine `editorial.geographic_decide_before_reaffirmation(uuid,jsonb,jsonb,jsonb,uuid)`

**internal** · routine:editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(review uuid, expected_heads jsonb, impact jsonb, decision jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_root_decide(uuid,jsonb,jsonb,jsonb,uuid)`](editorial.md#obj-d1d9a3fbcf6994b1), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid)`](editorial.md#obj-2271f1c029a7c5ee), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

<a id="obj-49073d11459108f2"></a>

### routine `editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid)`

**internal** · routine:editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql) → [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(review uuid, expected_heads jsonb, impact jsonb, decision jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_decide_before_reaffirmation(uuid,jsonb,jsonb,jsonb,uuid)`](editorial.md#obj-e48cc276e283499a), [`routine:editorial.geographic_heads(uuid,uuid)`](editorial.md#obj-0c66b41d58cf8d18), [`routine:editorial.geographic_reaffirmation_source(uuid,jsonb)`](editorial.md#obj-97bb6c0a47d0ce18), [`routine:editorial.geographic_review_conflict(uuid)`](editorial.md#obj-dd61a6027adcbabf), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.site_impact(uuid)`](editorial.md#obj-6252ec6594f6afe9), [`routine:editorial.verify_position(uuid,uuid,text,text,text)`](editorial.md#obj-a94fb7f81bc2952d), [`routine:editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid)`](editorial.md#obj-2271f1c029a7c5ee), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

<a id="obj-0c66b41d58cf8d18"></a>

### routine `editorial.geographic_heads(uuid,uuid)`

**internal** · routine:editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

`(service uuid, location uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-0f351e3e89d01f43"></a>

### routine `editorial.geographic_item_before_reaffirmation(uuid,uuid)`

**internal** · routine:editorial.read_item_geography(uuid,uuid) calls this object (inferred)

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(preparation uuid, item uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_root_item(uuid,uuid)`](editorial.md#obj-8b8fd0962f3c9724), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Mentions (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80)

Reads (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80)

<a id="obj-30ce97604ba121ca"></a>

### routine `editorial.geographic_list_before_reaffirmation(uuid,uuid,integer,integer)`

**legacy** · revert/092_geographic_reaffirmation.sql restores the earlier function name.

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(preparation uuid, item uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Reads (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-8b689043456cd28a"></a>

### routine `editorial.geographic_projection(uuid,uuid,uuid)`

**internal** · routine:editorial.geographic_root_item(uuid,uuid) calls this object (inferred)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(service uuid, service_revision uuid, location_revision uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_choice_projection(uuid,uuid,uuid)`](editorial.md#obj-fc84cb95826a73b6)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-17651fd163a2dd06"></a>

### routine `editorial.geographic_projection_before_reaffirmation(uuid,uuid,uuid)`

**legacy** · revert/092_geographic_reaffirmation.sql restores the earlier function name.

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(service uuid, service_revision uuid, location_revision uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-97bb6c0a47d0ce18"></a>

### routine `editorial.geographic_reaffirmation_source(uuid,jsonb)`

**internal** · routine:editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(review uuid, resolved jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.civic_positions`](editorial.md#obj-2f0e2d006d4c2c82), [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-87dea6aae14ac032"></a>

### routine `editorial.geographic_rekey(jsonb,jsonb,text)`

**internal** · routine:editorial.geographic_root_decide(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

`(value jsonb, keys jsonb, field text DEFAULT ''::text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_rekey(jsonb,jsonb,text)`](editorial.md#obj-87dea6aae14ac032)

<a id="obj-dd61a6027adcbabf"></a>

### routine `editorial.geographic_review_conflict(uuid)`

**internal** · routine:editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(review uuid) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-d1d9a3fbcf6994b1"></a>

### routine `editorial.geographic_root_decide(uuid,jsonb,jsonb,jsonb,uuid)`

**internal** · routine:editorial.geographic_decide_before_reaffirmation(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

`(review uuid, expected_heads jsonb, impact jsonb, decision jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.catalogue_record(text,integer,uuid,jsonb,uuid,text,jsonb)`](editorial.md#obj-c42a448c5bce4edb), [`routine:editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text)`](editorial.md#obj-e1730a3113d38719), [`routine:editorial.geographic_heads(uuid,uuid)`](editorial.md#obj-0c66b41d58cf8d18), [`routine:editorial.geographic_rekey(jsonb,jsonb,text)`](editorial.md#obj-87dea6aae14ac032), [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:editorial.site_impact(uuid)`](editorial.md#obj-6252ec6594f6afe9), [`routine:editorial.verify_position(uuid,uuid,text,text,text)`](editorial.md#obj-a94fb7f81bc2952d), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:data.components`](data.md#obj-88852667414105f6), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

Writes (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

<a id="obj-8b8fd0962f3c9724"></a>

### routine `editorial.geographic_root_item(uuid,uuid)`

**internal** · routine:editorial.geographic_item_before_reaffirmation(uuid,uuid) calls this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

`(preparation uuid, item uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_projection(uuid,uuid,uuid)`](editorial.md#obj-8b689043456cd28a), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

<a id="obj-8ad328404887a899"></a>

### routine `editorial.geographic_root_read(uuid,integer,integer)`

**internal** · routine:editorial.read_geographic_review(uuid,integer,integer) calls this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

`(review uuid, after_sequence integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_heads(uuid,uuid)`](editorial.md#obj-0c66b41d58cf8d18), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-e3e0b5aab0df8bd2"></a>

### routine `editorial.geographic_root_start(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)`

**legacy** · revert/091_geographic_item_reviews.sql restores the earlier function name.

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

`(context jsonb, service uuid, location uuid, expected_heads jsonb, question jsonb, plan jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_heads(uuid,uuid)`](editorial.md#obj-0c66b41d58cf8d18), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-7a98db5331fa767a"></a>

### routine `editorial.geographic_site_heads(jsonb)`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(resolved jsonb) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-93a42162fd8b0955"></a>

### routine `editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)`

**internal** · routine:editorial.catalogue_map_rows(text,uuid,jsonb,text) calls this object (inferred)

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(preparation uuid, item uuid, binding uuid, site uuid, site_version uuid, body jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb), [`table:editorial.geographic_site_receipts`](editorial.md#obj-56e79c5d68e6d876)

<a id="obj-a9c7d9c2a5213f14"></a>

### routine `editorial.geographic_start_before_reaffirmation(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)`

**legacy** · revert/092_geographic_reaffirmation.sql restores the earlier function name.

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(context jsonb, service uuid, location uuid, expected_heads jsonb, question jsonb, plan jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_heads(uuid,uuid)`](editorial.md#obj-0c66b41d58cf8d18), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-286230f90a6590ae"></a>

### routine `editorial.geographic_start_before_sites(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)`

**internal** · routine:editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql) → [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(context jsonb, service uuid, location uuid, expected_heads jsonb, question jsonb, plan jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_heads(uuid,uuid)`](editorial.md#obj-0c66b41d58cf8d18), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-bbe51a1d57f68f9a"></a>

### routine `editorial.intake_actor(uuid,boolean)`

**internal** · routine:preparation.actor() calls this object (inferred)

[140_library_intake](../../../deploy/140_library_intake.sql)

`(wid uuid DEFAULT NULL::uuid, writing boolean DEFAULT false) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7)

Mentions (inferred) · [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b), [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

Reads (inferred) · [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b), [`table:editorial.library_workspaces`](editorial.md#obj-d788676d4bc072bf), [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

<a id="obj-2784e77cdefa3bbf"></a>

### routine `editorial.invalidate_local_epoch()`

**internal** · Trigger target of trigger:editorial.preparation_library_grants.local_library_epoch

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Writes (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

<a id="obj-d69db3c8d11840ee"></a>

### routine `editorial.library_actor()`

**internal** · routine:editorial.configure_local_operator(uuid) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-6e0fe0104bbddd21"></a>

### routine `editorial.library_authorize(uuid,text,boolean)`

**internal** · routine:editorial.activate_preparation_run(uuid,text,text,bigint,uuid) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql) → [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(pid uuid, cap text DEFAULT 'read'::text, locking boolean DEFAULT false) → editorial.preparation_library`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_library_grants`](editorial.md#obj-155f542727e2f302), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-30d6700bce2cc5f2"></a>

### routine `editorial.library_creator()`

**internal** · Trigger target of trigger:editorial.preparation_library.library_creator

[140_library_intake](../../../deploy/140_library_intake.sql) → [141_library_creator_bootstrap](../../../deploy/141_library_creator_bootstrap.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee)

Reads (inferred) · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-c7d0191b5afd3bc5"></a>

### routine `editorial.library_identity_guard()`

**internal** · Trigger target of trigger:editorial.preparation_library.preparation_library_identity

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-9e20bcbeeed7697b"></a>

### routine `editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb)`

**active** · app call `app/backend/api/community/intake.py:64`

[140_library_intake](../../../deploy/140_library_intake.sql)

`(pid uuid, action text, body jsonb DEFAULT '{}'::jsonb, rkey uuid DEFAULT NULL::uuid, original bytea DEFAULT NULL::bytea, manifest jsonb DEFAULT NULL::jsonb, indexes jsonb DEFAULT NULL::jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5), [`routine:preparation.add_worksheet_row(uuid,uuid,integer,uuid)`](preparation.md#obj-31be95e373e4bf29), [`routine:preparation.apply_remap(uuid,uuid,jsonb,jsonb,uuid)`](preparation.md#obj-598f196f09f44294), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid)`](preparation.md#obj-bcb32d0e312c0eda), [`routine:preparation.list_workspace_editions(uuid)`](preparation.md#obj-99563fedc66d5f6b), [`routine:preparation.preview_remap(uuid,jsonb,jsonb)`](preparation.md#obj-947a694ef7774178), [`routine:preparation.put_input(uuid,bigint,text,bytea,jsonb,uuid)`](preparation.md#obj-390a043ca272723b), [`routine:preparation.read_edition_fact(uuid)`](preparation.md#obj-b65a083b88a80292), [`routine:preparation.read_edition_member(uuid,uuid)`](preparation.md#obj-0a33f5a48f28ab22), [`routine:preparation.read_worksheet(uuid,integer,integer)`](preparation.md#obj-f854a2a281772a47), [`routine:preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb)`](preparation.md#obj-9780d1f0e30bc904), [`routine:preparation.save_items(uuid,jsonb,uuid)`](preparation.md#obj-e3039d31ec54e3bd), [`routine:preparation.save_worksheet_rows(uuid,jsonb,uuid)`](preparation.md#obj-9c18062528363a7b), [`routine:preparation.submit_item(uuid,uuid,uuid,uuid)`](preparation.md#obj-f031b2b7f74a888b)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b), [`table:editorial.library_workspaces`](editorial.md#obj-d788676d4bc072bf), [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

Writes (inferred) · [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b), [`table:editorial.library_workspaces`](editorial.md#obj-d788676d4bc072bf), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-a5147ba71b825202"></a>

### routine `editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`

**internal** · routine:editorial.activate_preparation_run(uuid,text,text,bigint,uuid) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid, kind text, body jsonb, rkey uuid, value jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Writes (inferred) · [`table:editorial.preparation_library_requests`](editorial.md#obj-db2c6bba60622372)

<a id="obj-f161cfc09a57cda5"></a>

### routine `editorial.library_replay(uuid,text,jsonb,uuid)`

**internal** · routine:editorial.activate_preparation_run(uuid,text,text,bigint,uuid) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid, kind text, body jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_library_requests`](editorial.md#obj-db2c6bba60622372)

Reads (inferred) · [`table:editorial.preparation_library_requests`](editorial.md#obj-db2c6bba60622372)

<a id="obj-8ee1f6a52813f1a3"></a>

### routine `editorial.list_cm_preparation_items(uuid,integer,integer)`

**internal** · routine:editorial.list_preparation_items(uuid,integer,integer) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql) → [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-0c64a30ee3361918"></a>

### routine `editorial.list_contextual_private_reports(uuid,uuid,integer,integer)`

**active** · map optional call `app/backend/api/community/report_management.py:131`

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(pid uuid, item uuid DEFAULT NULL::uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.list_managed_private_reports(uuid,uuid,integer,integer)`](editorial.md#obj-27d43881c79ca13e)

Reads (inferred) · [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

<a id="obj-9baa1f2d37c1d578"></a>

### routine `editorial.list_contributions(boolean)`

**active** · app call `app/backend/api/moderation/queue.py:46`

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(include_closed boolean DEFAULT false) → TABLE(contribution_id uuid, kind text, category text, service_id uuid, public_revision_id uuid, author_kind text, state text, waiting_reason text, claimed_by uuid, claimed_by_name text, has_contact boolean, proposals bigint, outcome text, created_at timestamp with time zone, closed_at timestamp with time zone)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-c11ef54cae563616"></a>

### routine `editorial.list_geographic_reviews(uuid,uuid,integer,integer)`

**active** · app call `app/backend/geocoding/reviews.py:150`

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(preparation uuid, item uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Reads (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-bedf4f1e5a3e5393"></a>

### routine `editorial.list_geographic_site_reviews(uuid,uuid,uuid,integer,integer)`

**active** · app call `app/backend/geocoding/site_reviews.py:116`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(preparation uuid, item uuid, binding uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-27d43881c79ca13e"></a>

### routine `editorial.list_managed_private_reports(uuid,uuid,integer,integer)`

**active** · map optional call `app/backend/api/community/report_management.py:145`

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(pid uuid, item uuid DEFAULT NULL::uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.list_private_item_reports(uuid,uuid,integer,integer)`](editorial.md#obj-a3e59b466dc6fda2), [`routine:editorial.private_report_current(uuid)`](editorial.md#obj-3b4730d10f5fc2af)

<a id="obj-627764889c564b8e"></a>

### routine `editorial.list_moderators()`

**active** · app call `app/backend/api/moderation/queue.py:77`

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → TABLE(actor_id uuid, display_name text, role text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-74d33b22bd86623f"></a>

### routine `editorial.list_preparation_item_versions(uuid,uuid,integer,integer)`

**active** · app call `app/backend/api/community/preparation_history.py:132`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

Reads (inferred) · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-7737ad21fd6e28bf"></a>

### routine `editorial.list_preparation_items(uuid,integer,integer)`

**active** · app call `app/backend/api/community/intake.py:144`

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.list_cm_preparation_items(uuid,integer,integer)`](editorial.md#obj-8ee1f6a52813f1a3)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-7a35d88fec74d169"></a>

### routine `editorial.list_preparations(integer,integer)`

**active** · map call `app/backend/api/community/catalogue_reads.py:114` · app call `app/backend/api/community/library.py:88`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.preparation_descriptor(uuid)`](editorial.md#obj-afbc697a1a4a31ae)

Reads (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_library_grants`](editorial.md#obj-155f542727e2f302)

<a id="obj-a3e59b466dc6fda2"></a>

### routine `editorial.list_private_item_reports(uuid,uuid,integer,integer)`

**active** · app call `app/backend/api/community/private_reports.py:61`

[114_private_item_reports](../../../deploy/114_private_item_reports.sql)

`(pid uuid, item uuid DEFAULT NULL::uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_context(uuid,uuid,boolean)`](editorial.md#obj-db84c98c3790c888)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

<a id="obj-ae223b3deb8f6302"></a>

### routine `editorial.list_private_report_entry_events(uuid,uuid,integer,integer,integer)`

**active** · map optional call `app/backend/api/community/report_management.py:117`

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(pid uuid, id uuid, entry integer, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_entry_history(uuid,integer,integer,integer)`](editorial.md#obj-5ec94a942181c8f3), [`routine:editorial.read_private_report_management(uuid,uuid,integer,integer)`](editorial.md#obj-808a24027a14547a)

Reads (inferred) · [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

<a id="obj-370063a9d9451bfb"></a>

### routine `editorial.list_ready_handoffs(integer,integer)`

**active** · app call `app/backend/api/preparations/moderation_stages.py:234`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(page_offset integer, page_limit integer) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Reads (inferred) · [`table:editorial.handoff_reopenings`](editorial.md#obj-a99c60818bd80fa0), [`table:editorial.ready_handoffs`](editorial.md#obj-2862605003efa17c)

<a id="obj-c5cc0f8bca9efd03"></a>

### routine `editorial.local_geographic_actor(uuid,boolean)`

**internal** · routine:editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text) calls this object (inferred)

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql) → [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(location uuid, writing boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Mentions (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

<a id="obj-57ebaecaeccb41f7"></a>

### routine `editorial.local_operator_actor()`

**internal** · routine:editorial.open_local_session(uuid,text) calls this object (inferred)

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c)

Mentions (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-e530bfd802ef7739"></a>

### routine `editorial.locked(uuid)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid) → editorial.contributions`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Reads (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

<a id="obj-69e7e2eed8c1f870"></a>

### routine `editorial.lookup_civic(text,text,text)`

**active** · app call `app/backend/geocoding/registry.py:12`

[041_civic_positions](../../../deploy/041_civic_positions.sql) → [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(country text, municipality text, line1 text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.local_geographic_actor(uuid,boolean)`](editorial.md#obj-c5cc0f8bca9efd03), [`routine:editorial.lookup_civic_points(text,text,text)`](editorial.md#obj-57936da9ecdbf4fa)

<a id="obj-57936da9ecdbf4fa"></a>

### routine `editorial.lookup_civic_points(text,text,text)`

**active** · app call `app/backend/api/community/publication.py:88`

[041_civic_positions](../../../deploy/041_civic_positions.sql)

`(country text, municipality text, line1 text) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.civic_key(text,text)`](editorial.md#obj-765f88d362466184)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.civic_positions`](editorial.md#obj-2f0e2d006d4c2c82), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-6494dd2853d3c0bd"></a>

### routine `editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid)`

**active** · map optional call `app/backend/api/community/report_management.py:156`

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(pid uuid, id uuid, expected integer, action text, classification jsonb, resolution uuid, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_classification(uuid,uuid,uuid,jsonb)`](editorial.md#obj-9f69b0ad6386fd7a), [`routine:editorial.private_report_current(uuid)`](editorial.md#obj-3b4730d10f5fc2af), [`routine:editorial.private_report_management_context(uuid,uuid,boolean)`](editorial.md#obj-d53f2f0d326c7e2f), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_events`](editorial.md#obj-9d8b84a7495ecd71)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_events`](editorial.md#obj-9d8b84a7495ecd71)

Writes (inferred) · [`table:editorial.private_report_events`](editorial.md#obj-9d8b84a7495ecd71)

<a id="obj-a36ab64c33726e36"></a>

### routine `editorial.map_original_supports(jsonb,jsonb,text)`

**internal** · routine:editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) calls this object (inferred)

[123_map_field_evidence](../../../deploy/123_map_field_evidence.sql)

`(original jsonb, current_value jsonb, field text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-edf17237ecedcb37"></a>

### routine `editorial.map_report_targets(uuid,uuid,uuid,uuid)`

**active** · map optional call `app/backend/api/community/report_management.py:84`

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(pid uuid, item uuid, viewed uuid, binding uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.catalogue_display_fields(jsonb)`](editorial.md#obj-696a51c9179d9b71), [`routine:editorial.map_report_value(text,jsonb)`](editorial.md#obj-4e28bf410d764249), [`routine:editorial.preparation_version_fields(uuid,uuid,uuid)`](editorial.md#obj-96f1c1c7ea5f0a60), [`routine:editorial.private_report_context(uuid,uuid,boolean)`](editorial.md#obj-db84c98c3790c888), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

<a id="obj-4e28bf410d764249"></a>

### routine `editorial.map_report_value(text,jsonb)`

**internal** · routine:editorial.map_report_targets(uuid,uuid,uuid,uuid) calls this object (inferred)

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(field text, value jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-f704da447307277c"></a>

### routine `editorial.match_geographic_candidates(uuid,uuid,text,text,text,jsonb)`

**active** · app call `app/backend/geocoding/registry.py:184`

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(preparation uuid, item uuid, country text, municipality text, line1 text, candidates jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.civic_key(text,text)`](editorial.md#obj-765f88d362466184), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

<a id="obj-195e8e6feff9c4b6"></a>

### routine `editorial.materialize_community_locator(editorial.community_snapshots,uuid)`

**internal** · routine:editorial.apply_community_facts(editorial.community_snapshots,jsonb,jsonb) calls this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql) → [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(s editorial.community_snapshots, locator uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_leaves(jsonb,text[])`](editorial.md#obj-337d5a906d5bb566), [`routine:editorial.community_path(text)`](editorial.md#obj-a9c35467c8f71e0d)

Reads (inferred) · [`table:editorial.community_evidence`](editorial.md#obj-99c02fa288843018), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec)

Writes (inferred) · [`table:editorial.community_evidence`](editorial.md#obj-99c02fa288843018), [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.capture_records`](sources.md#obj-2cef9aec7411b4e8), [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b), [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1), [`table:sources.records`](sources.md#obj-0c253c9adce5f954)

<a id="obj-bf97454e3b498c23"></a>

### routine `editorial.normalise_private_sites(uuid,jsonb)`

**internal** · routine:editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid) calls this object (inferred)

[117_private_site_identity](../../../deploy/117_private_site_identity.sql)

`(item uuid, sites jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-574456c065acd1c4"></a>

### routine `editorial.open_local_session(uuid,text)`

**active** · app call `app/backend/api/community/session.py:151`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(instance uuid, hash text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7)

Mentions (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

Writes (inferred) · [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

<a id="obj-afbc697a1a4a31ae"></a>

### routine `editorial.preparation_descriptor(uuid)`

**active** · map call `app/backend/api/community/catalogue_reads.py:104` · app call `app/backend/api/community/intake.py:143` · importer-dev call `sync/catalogue_provenance.py:29`

[140_library_intake](../../../deploy/140_library_intake.sql)

`(pid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.preparation_descriptor_before_intake(uuid)`](editorial.md#obj-ddd1ee5001da6959)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.library_workspaces`](editorial.md#obj-d788676d4bc072bf), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ddd1ee5001da6959"></a>

### routine `editorial.preparation_descriptor_before_intake(uuid)`

**internal** · routine:editorial.preparation_descriptor(uuid) calls this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql) → [140_library_intake](../../../deploy/140_library_intake.sql)

`(pid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.cm_preparation_descriptor(uuid)`](editorial.md#obj-5454a35d79c7aadc)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-cdd558b0b4205a51"></a>

### routine `editorial.preparation_history_geography(uuid,uuid,uuid,uuid)`

**internal** · routine:editorial.preparation_version_fields(uuid,uuid,uuid) calls this object (inferred)

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, version uuid, binding uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)`](editorial.md#obj-93a42162fd8b0955), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

<a id="obj-805f977c5b0a6e9e"></a>

### routine `editorial.preparation_recovery_geography_current(uuid,uuid,jsonb)`

**internal** · routine:editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) calls this object (inferred)

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, dependencies jsonb) → boolean`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.preparation_history_geography(uuid,uuid,uuid,uuid)`](editorial.md#obj-cdd558b0b4205a51)

<a id="obj-a94aa574bd0117a5"></a>

### routine `editorial.preparation_sites_body(jsonb,jsonb,text,text)`

**internal** · routine:editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) calls this object (inferred)

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(body jsonb, sites jsonb, source_key text, note text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-96f1c1c7ea5f0a60"></a>

### routine `editorial.preparation_version_fields(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:136` · map optional call `app/backend/api/community/report_management.py:49`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, version uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.preparation_history_geography(uuid,uuid,uuid,uuid)`](editorial.md#obj-cdd558b0b4205a51), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

<a id="obj-28bd63235a12775d"></a>

### routine `editorial.prepare_preparation_recovery(uuid,uuid,uuid,jsonb,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:195`

[104_preparation_history](../../../deploy/104_preparation_history.sql) → [118_recovery_detachment](../../../deploy/118_recovery_detachment.sql)

`(pid uuid, item uuid, expected uuid, selection jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.preparation_version_fields(uuid,uuid,uuid)`](editorial.md#obj-96f1c1c7ea5f0a60), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.read_preparation_recovery_preview(uuid,uuid,uuid)`](editorial.md#obj-c9e948557db9b613), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.root_recovery_detachment(uuid,uuid,uuid,jsonb,jsonb)`](editorial.md#obj-9ac0df8b8eec0c05), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

Reads (inferred) · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

Writes (inferred) · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1), [`table:editorial.preparation_recovery_sources`](editorial.md#obj-bef215d8fbe9e3d5)

<a id="obj-5fd378b93cb45752"></a>

### routine `editorial.prepare_preparation_union(jsonb,text,uuid)`

**active** · app call `app/backend/api/community/library.py:115`

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(parents jsonb, label text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.preparation_derivation_inputs`](editorial.md#obj-46472f0061557681), [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Writes (inferred) · [`table:editorial.preparation_derivation_inputs`](editorial.md#obj-46472f0061557681), [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

<a id="obj-2836c103bd328445"></a>

### routine `editorial.present(jsonb)`

**internal** · routine:editorial.revision_body(uuid) calls this object (inferred)

[012_revision_body](../../../deploy/012_revision_body.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(item jsonb) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-9f69b0ad6386fd7a"></a>

### routine `editorial.private_report_classification(uuid,uuid,uuid,jsonb)`

**internal** · routine:editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid) calls this object (inferred)

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(pid uuid, item uuid, viewed uuid, value jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.preparation_version_fields(uuid,uuid,uuid)`](editorial.md#obj-96f1c1c7ea5f0a60), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

<a id="obj-db84c98c3790c888"></a>

### routine `editorial.private_report_context(uuid,uuid,boolean)`

**internal** · routine:editorial.list_private_item_reports(uuid,uuid,integer,integer) calls this object (inferred)

[114_private_item_reports](../../../deploy/114_private_item_reports.sql)

`(pid uuid, item uuid, writing boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4)

<a id="obj-3b4730d10f5fc2af"></a>

### routine `editorial.private_report_current(uuid)`

**active** · app call `app/backend/api/community/moderation.py:26`

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.private_report_classifications`](editorial.md#obj-318e005822fe827d), [`table:editorial.private_report_events`](editorial.md#obj-9d8b84a7495ecd71)

Reads (inferred) · [`table:editorial.private_report_classifications`](editorial.md#obj-318e005822fe827d), [`table:editorial.private_report_events`](editorial.md#obj-9d8b84a7495ecd71)

<a id="obj-5ec94a942181c8f3"></a>

### routine `editorial.private_report_entry_history(uuid,integer,integer,integer)`

**internal** · routine:editorial.list_private_report_entry_events(uuid,uuid,integer,integer,integer) calls this object (inferred)

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(id uuid, entry integer, skip integer, lim integer) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:editorial.private_report_entry_events`](editorial.md#obj-ce936b9f5652a03f)

<a id="obj-d53f2f0d326c7e2f"></a>

### routine `editorial.private_report_management_context(uuid,uuid,boolean)`

**internal** · routine:editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid) calls this object (inferred)

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(pid uuid, item uuid, writing boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4)

Reads (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4)

<a id="obj-510bb3b9f50cc54d"></a>

### routine `editorial.publish_card(text,integer,uuid,uuid)`

**active** · app call `app/backend/api/community/publication.py:57`

[084_catalogue_publication](../../../deploy/084_catalogue_publication.sql)

`(k text, expected integer, expected_revision uuid, expected_public uuid) → uuid`

plpgsql · invoker · `session defaults`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.publish_revision(uuid,uuid,uuid)`](governance.md#obj-a371da23b2cc8a8c), [`routine:governance.review_revision(uuid,uuid,text,text)`](governance.md#obj-88416d55b021384b)

Mentions (inferred) · [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052), [`view:editorial.catalogue_queue`](editorial.md#obj-5e9b1d2374fe68bd)

<a id="obj-30417cc2bf71f8f1"></a>

### routine `editorial.purge_contributions_before_visitor_evidence()`

**internal** · routine:editorial.purge_expired_contributions() calls this object (inferred)

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Writes (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7)

<a id="obj-8f8581b1187bf8b0"></a>

### routine `editorial.purge_expired_contributions()`

**active** · operations call `scripts/retention/egi-retention.service:10`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_retention EXECUTE

Calls (inferred) · [`routine:editorial.purge_contributions_before_visitor_evidence()`](editorial.md#obj-30417cc2bf71f8f1)

Mentions (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Reads (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

Writes (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_citations`](editorial.md#obj-bbe4f68d4d305c41), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

<a id="obj-d170ebddc28150f0"></a>

### routine `editorial.read_cm_preparation_item(uuid,uuid,uuid)`

**internal** · routine:editorial.read_item_before_sites(uuid,uuid,uuid) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql) → [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, item uuid, version_id uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-00594258a5129878"></a>

### routine `editorial.read_community_snapshot(uuid)`

**active** · app call `app/backend/api/preparations/catalog.py:92`

[019_community_submissions](../../../deploy/019_community_submissions.sql) → [021_community_component_evidence](../../../deploy/021_community_component_evidence.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.community_diagnostics(jsonb,jsonb)`](editorial.md#obj-e17cf2f8660f8680), [`routine:editorial.community_identity(uuid)`](editorial.md#obj-deb2cea95ded65dc), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Mentions (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

Reads (inferred) · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-cd063eb3b256dcff"></a>

### routine `editorial.read_contextual_private_report(uuid,uuid,integer,integer)`

**active** · map optional call `app/backend/api/community/report_management.py:98`

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(pid uuid, id uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_entry_history(uuid,integer,integer,integer)`](editorial.md#obj-5ec94a942181c8f3), [`routine:editorial.read_private_report_management(uuid,uuid,integer,integer)`](editorial.md#obj-808a24027a14547a)

Reads (inferred) · [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

<a id="obj-d30f4a9796c8d355"></a>

### routine `editorial.read_contribution(uuid)`

**active** · app call `app/backend/api/moderation/decisions.py:38`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.read_contribution_before_visitor_evidence(uuid)`](editorial.md#obj-caf36c9cc16b2f72)

Reads (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.visitor_citations`](editorial.md#obj-bbe4f68d4d305c41), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

<a id="obj-caf36c9cc16b2f72"></a>

### routine `editorial.read_contribution_before_visitor_evidence(uuid)`

**internal** · routine:editorial.read_contribution(uuid) calls this object (inferred)

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73), [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-8c3821aaa3dc9d98"></a>

### routine `editorial.read_geographic_item_details(uuid,uuid,uuid)`

**active** · app call `app/backend/geocoding/reviews.py:124`

[093_geographic_item_details](../../../deploy/093_geographic_item_details.sql)

`(preparation uuid, item uuid, version uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-537726725aade4b7"></a>

### routine `editorial.read_geographic_review(uuid,integer,integer)`

**active** · app call `app/backend/geocoding/reviews.py:172`

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

`(review uuid, after_sequence integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_root_read(uuid,integer,integer)`](editorial.md#obj-8ad328404887a899), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_applications`](editorial.md#obj-24c9e2fa9e4a4f80), [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-59b8eef610601849"></a>

### routine `editorial.read_geographic_site(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_sites.py:46`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(preparation uuid, item uuid, binding uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_site_heads(jsonb)`](editorial.md#obj-7a98db5331fa767a), [`routine:editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)`](editorial.md#obj-93a42162fd8b0955), [`routine:editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-371adc7d705acec0)

Reads (inferred) · [`table:editorial.civic_positions`](editorial.md#obj-2f0e2d006d4c2c82)

<a id="obj-6beb88690e12357f"></a>

### routine `editorial.read_geographic_site_review(uuid,integer,integer)`

**active** · app call `app/backend/geocoding/site_reviews.py:129`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(review uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_site_heads(jsonb)`](editorial.md#obj-7a98db5331fa767a), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-371adc7d705acec0)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb), [`table:editorial.geographic_site_receipts`](editorial.md#obj-56e79c5d68e6d876)

<a id="obj-78508f22d3be46ab"></a>

### routine `editorial.read_intake()`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → editorial.intake_settings`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Mentions (inferred) · [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08)

Reads (inferred) · [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08)

<a id="obj-bab9fed406f93fa2"></a>

### routine `editorial.read_item_before_sites(uuid,uuid,uuid)`

**internal** · routine:editorial.read_preparation_item(uuid,uuid,uuid) calls this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql) → [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, version_id uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.read_cm_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d170ebddc28150f0)

Mentions (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-e24f7e05ad1de3a3"></a>

### routine `editorial.read_item_geography(uuid,uuid)`

**active** · app call `app/backend/geocoding/reviews.py:109`

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

`(preparation uuid, item uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_item_before_reaffirmation(uuid,uuid)`](editorial.md#obj-0f351e3e89d01f43)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-9a88ff995051e773"></a>

### routine `editorial.read_preparation_archive(uuid)`

**active** · app call `app/backend/api/community/library.py:110`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2)

<a id="obj-d9345070af390142"></a>

### routine `editorial.read_preparation_item(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/intake.py:147`

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, version_id uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_item_before_sites(uuid,uuid,uuid)`](editorial.md#obj-bab9fed406f93fa2), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

<a id="obj-a6f055bf3e9d1af4"></a>

### routine `editorial.read_preparation_item_lineage(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:150`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, version uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

Mentions (inferred) · [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb)

Reads (inferred) · [`table:editorial.preparation_identity_decisions`](editorial.md#obj-e2cd71d18733a918), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb)

<a id="obj-ded405288c7a3125"></a>

### routine `editorial.read_preparation_recovery_origins(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:151`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, version uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

Reads (inferred) · [`table:editorial.preparation_recovery_origins`](editorial.md#obj-91ee4ab9eaaba456), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-c9e948557db9b613"></a>

### routine `editorial.read_preparation_recovery_preview(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:201`

[104_preparation_history](../../../deploy/104_preparation_history.sql) → [118_recovery_detachment](../../../deploy/118_recovery_detachment.sql)

`(pid uuid, item uuid, id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.preparation_recovery_geography_current(uuid,uuid,jsonb)`](editorial.md#obj-805f977c5b0a6e9e), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.recovery_detachment_current(uuid,uuid,uuid,jsonb,jsonb,jsonb)`](editorial.md#obj-a8ef953b6540d000), [`routine:editorial.recovery_detachment_display(jsonb)`](editorial.md#obj-b8aae631fdfd7be7)

Mentions (inferred) · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

Reads (inferred) · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

<a id="obj-b40c6997bcf080e9"></a>

### routine `editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text)`

**active** · app call `app/backend/geocoding/site_reviews.py:137`

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, expected_item_version uuid, binding uuid, expected_binding_version uuid, expected_site_version uuid, scope text DEFAULT 'single'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-371adc7d705acec0)

Reads (inferred) · [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-e84d7c9f4a78c2b2"></a>

### routine `editorial.read_preparation_sites(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/preparation_history.py:165` · map optional call `app/backend/api/community/report_management.py:50`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, version uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_item_before_sites(uuid,uuid,uuid)`](editorial.md#obj-bab9fed406f93fa2), [`routine:editorial.read_sites_before_history(uuid,uuid,uuid)`](editorial.md#obj-79fdbaa701949022)

Reads (inferred) · [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99)

<a id="obj-3fa57a06cc53530c"></a>

### routine `editorial.read_preparation_union(uuid,integer,integer)`

**active** · app call `app/backend/api/community/library.py:122`

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(id uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

Reads (inferred) · [`table:editorial.preparation_derivation_inputs`](editorial.md#obj-46472f0061557681), [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

<a id="obj-808a24027a14547a"></a>

### routine `editorial.read_private_report_management(uuid,uuid,integer,integer)`

**active** · map optional call `app/backend/api/community/report_management.py:98`

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(pid uuid, id uuid, skip integer DEFAULT 0, lim integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_current(uuid)`](editorial.md#obj-3b4730d10f5fc2af), [`routine:editorial.private_report_management_context(uuid,uuid,boolean)`](editorial.md#obj-d53f2f0d326c7e2f), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

Mentions (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

Reads (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_classifications`](editorial.md#obj-318e005822fe827d), [`table:editorial.private_report_events`](editorial.md#obj-9d8b84a7495ecd71)

<a id="obj-79fdbaa701949022"></a>

### routine `editorial.read_sites_before_history(uuid,uuid,uuid)`

**internal** · routine:editorial.read_preparation_sites(uuid,uuid,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql) → [104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, version uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.read_item_before_sites(uuid,uuid,uuid)`](editorial.md#obj-bab9fed406f93fa2)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-89fa1e63d5ae8b84"></a>

### routine `editorial.read_visitor_draft_result(uuid,text)`

**active** · app call `app/backend/api/contribute/visitor.py:144`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(draft uuid, secret text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_intake EXECUTE

Calls (inferred) · [`routine:editorial.visitor_draft(uuid,text)`](editorial.md#obj-67b8392e8fecce7f)

Mentions (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Reads (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

<a id="obj-68eac19f76d92bb1"></a>

### routine `editorial.read_visitor_evidence(uuid,uuid)`

**active** · app call `app/backend/api/moderation/queue.py:100`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, evidence uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25), [`routine:editorial.read_contribution(uuid)`](editorial.md#obj-d30f4a9796c8d355), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

<a id="obj-8b2f7c5be761eafc"></a>

### routine `editorial.record_geographic_observation(uuid,integer,jsonb)`

**active** · app call `app/backend/geocoding/reviews.py:225`

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

`(review uuid, generation integer, observation jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7), [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a), [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_observations`](editorial.md#obj-1d89f3c3af410b2a)

<a id="obj-0aade622baa1c958"></a>

### routine `editorial.record_observation(text,jsonb,text,text)`

**active** · app call `app/backend/api/moderation/places.py:76`

[013_editorial_observations](../../../deploy/013_editorial_observations.sql) → [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(subject_kind text, observed jsonb, method text, note text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

Writes (inferred) · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.capture_records`](sources.md#obj-2cef9aec7411b4e8), [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b), [`table:sources.record_versions`](sources.md#obj-1483b3938a181cb1), [`table:sources.records`](sources.md#obj-0c253c9adce5f954), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-c7afd75c685fdd84"></a>

### routine `editorial.record_publication_contributor(uuid,uuid,uuid,uuid,uuid,uuid)`

**active** · importer-dev call `sync/catalogue_provenance.py:127`

[111_publication_contributors](../../../deploy/111_publication_contributors.sql)

`(pid uuid, item uuid, version uuid, publication uuid, contribution uuid, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8), [`table:editorial.publication_contributors`](editorial.md#obj-9084f22305f28f48), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

Reads (inferred) · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84), [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8), [`table:editorial.publication_contributors`](editorial.md#obj-9084f22305f28f48), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

Writes (inferred) · [`table:editorial.publication_contributors`](editorial.md#obj-9084f22305f28f48)

<a id="obj-a8ef953b6540d000"></a>

### routine `editorial.recovery_detachment_current(uuid,uuid,uuid,jsonb,jsonb,jsonb)`

**internal** · routine:editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) calls this object (inferred)

[118_recovery_detachment](../../../deploy/118_recovery_detachment.sql)

`(pid uuid, item uuid, expected uuid, candidate jsonb, origins jsonb, dependencies jsonb) → boolean`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.root_recovery_detachment(uuid,uuid,uuid,jsonb,jsonb)`](editorial.md#obj-9ac0df8b8eec0c05)

<a id="obj-b8aae631fdfd7be7"></a>

### routine `editorial.recovery_detachment_display(jsonb)`

**internal** · routine:editorial.read_preparation_recovery_preview(uuid,uuid,uuid) calls this object (inferred)

[118_recovery_detachment](../../../deploy/118_recovery_detachment.sql)

`(dependencies jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142)

<a id="obj-e6787adf50cfc208"></a>

### routine `editorial.reference_catalog(uuid,jsonb)`

**active** · app call `app/backend/api/preparations/catalog.py:25`

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, query jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.catalog(jsonb)`](preparation.md#obj-5f7c167a5e696b9b)

Reads (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-a8b69c0f730c21c3"></a>

### routine `editorial.register_community_source(jsonb,uuid)`

**active** · app call `app/backend/api/preparations/router.py:187`

[016_community_sources](../../../deploy/016_community_sources.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(metadata jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Mentions (inferred) · [`table:editorial.community_source_requests`](editorial.md#obj-a6dcb396c8d291fd)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:editorial.community_source_requests`](editorial.md#obj-a6dcb396c8d291fd), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

Writes (inferred) · [`table:editorial.community_source_requests`](editorial.md#obj-a6dcb396c8d291fd), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-8e94cbe2359c7ae9"></a>

### routine `editorial.register_preparation(uuid,text,text,text,text,text,jsonb,uuid)`

**active** · importer-dev call `sync/library.py:205`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid, label text, kind text, ref text, archive text, digest text, details jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Reads (inferred) · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

Writes (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-de05adbe46fb7f5d"></a>

### routine `editorial.register_preparation_member(uuid,uuid,text,bigint,uuid)`

**active** · importer-dev call `sync/library.py:213`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid, item uuid, k text, expected bigint, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364)

Writes (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-92f789d11bdb1835"></a>

### routine `editorial.remap_site_components(jsonb,jsonb)`

**internal** · routine:editorial.write_preparation_site_geography(uuid,uuid,uuid,uuid,uuid,uuid,text,jsonb,jsonb,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(value jsonb, mapping jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.remap_site_components(jsonb,jsonb)`](editorial.md#obj-92f789d11bdb1835)

<a id="obj-144978e56e4c3126"></a>

### routine `editorial.reopen_ready_handoff(uuid,text)`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(hid uuid, reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Reads (inferred) · [`table:editorial.handoff_reopenings`](editorial.md#obj-a99c60818bd80fa0), [`table:editorial.ready_handoffs`](editorial.md#obj-2862605003efa17c)

Writes (inferred) · [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:editorial.handoff_reopenings`](editorial.md#obj-a99c60818bd80fa0), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

<a id="obj-c3b897b52065b0dd"></a>

### routine `editorial.request_visitor_draft_analysis(uuid,text,bigint,uuid)`

**active** · app call `app/backend/api/contribute/visitor.py:133`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(draft uuid, secret text, expected bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_intake EXECUTE

Calls (inferred) · [`routine:editorial.visitor_draft(uuid,text)`](editorial.md#obj-67b8392e8fecce7f), [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad)

Mentions (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Reads (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

Writes (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f)

<a id="obj-8906afa2392c4db9"></a>

### routine `editorial.resolve_catalogue_job(uuid,double precision,double precision,text)`

**active** · app call `app/backend/api/community/publication.py:109`

[083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

`(token uuid, lat double precision, lon double precision, evidence text) → uuid`

plpgsql · invoker · `session defaults`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57)

Mentions (inferred) · [`table:editorial.catalogue_jobs`](editorial.md#obj-52e1fee1433a4807)

Reads (inferred) · [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.catalogue_jobs`](editorial.md#obj-52e1fee1433a4807), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

Writes (inferred) · [`table:editorial.catalogue_jobs`](editorial.md#obj-52e1fee1433a4807)

<a id="obj-cbbd746b0979587e"></a>

### routine `editorial.resolve_cm_preparation_item(uuid,uuid,uuid,text)`

**internal** · routine:editorial.resolve_item_before_sites(uuid,uuid,uuid,text) calls this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql) → [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, item uuid, expected_version uuid, cap text DEFAULT 'read'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1)

Mentions (inferred) · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

Reads (inferred) · [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`view:editorial.catalogue_heads`](editorial.md#obj-22a19019c28ba052)

<a id="obj-6e33758fb03218c7"></a>

### routine `editorial.resolve_item_before_sites(uuid,uuid,uuid,text)`

**internal** · routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text) calls this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql) → [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, expected_version uuid, cap text DEFAULT 'read'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.resolve_cm_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-cbbd746b0979587e), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-14621338c7d7a29d"></a>

### routine `editorial.resolve_preparation_identity(uuid,uuid,uuid,uuid,uuid,text,uuid)`

**active** · app call `app/backend/api/community/library.py:142`

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, kept uuid, retired uuid, expected_kept uuid, expected_retired uuid, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Writes (inferred) · [`table:editorial.preparation_identity_decisions`](editorial.md#obj-e2cd71d18733a918), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-1cc93b46404f8d29"></a>

### routine `editorial.resolve_preparation_item(uuid,uuid,uuid,text)`

**active** · app call `app/backend/api/community/library.py:160`

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, expected_version uuid, cap text DEFAULT 'read'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.resolve_item_before_sites(uuid,uuid,uuid,text)`](editorial.md#obj-6e33758fb03218c7)

Reads (inferred) · [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a)

<a id="obj-371adc7d705acec0"></a>

### routine `editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, expected_item_version uuid, binding uuid, expected_binding_version uuid, expected_site_version uuid, cap text DEFAULT 'read'::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-07534a6a41acd4b5"></a>

### routine `editorial.revision_body(uuid)`

**active** · app call `app/backend/api/community/decisions.py:113` · operations call `scripts/community/repair_delivery_mode.sql:15`

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(revision uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.present(jsonb)`](editorial.md#obj-2836c103bd328445), [`routine:editorial.revision_body_before_sites(uuid)`](editorial.md#obj-f701e9f54e5165ac)

Reads (inferred) · [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-20098fc5ded80c9c"></a>

### routine `editorial.revision_body_before_offering_facts(uuid)`

**internal** · routine:editorial.revision_body_before_sites(uuid) calls this object (inferred)

[012_revision_body](../../../deploy/012_revision_body.sql) → [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql) → [042_offering_facts](../../../deploy/042_offering_facts.sql)

`(revision uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.clock(time without time zone)`](editorial.md#obj-3f4c1584af490960), [`routine:editorial.present(jsonb)`](editorial.md#obj-2836c103bd328445), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:preparation.organization_visible(uuid)`](preparation.md#obj-e13f033fc8ff8339)

Reads (inferred) · [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:data.location_organizations`](data.md#obj-8f93247f87a43e38), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_languages`](data.md#obj-65bad7e8c3b8caf9), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:geo.service_coverage`](geo.md#obj-7aee2a216ec6c0bd), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0)

<a id="obj-f701e9f54e5165ac"></a>

### routine `editorial.revision_body_before_sites(uuid)`

**internal** · routine:editorial.revision_body(uuid) calls this object (inferred)

[042_offering_facts](../../../deploy/042_offering_facts.sql) → [115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(revision uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.revision_body_before_offering_facts(uuid)`](editorial.md#obj-20098fc5ded80c9c)

Reads (inferred) · [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:data.offering_matches`](data.md#obj-d741ff6450576cc2)

<a id="obj-6de3b99d2f3cf778"></a>

### routine `editorial.revoke_local_sessions()`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`() → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

Writes (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

<a id="obj-9ac0df8b8eec0c05"></a>

### routine `editorial.root_recovery_detachment(uuid,uuid,uuid,jsonb,jsonb)`

**internal** · routine:editorial.prepare_preparation_recovery(uuid,uuid,uuid,jsonb,uuid) calls this object (inferred)

[118_recovery_detachment](../../../deploy/118_recovery_detachment.sql)

`(pid uuid, item uuid, expected uuid, candidate jsonb, origins jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-b40c6997bcf080e9), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Reads (inferred) · [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-854041e2d54168f5"></a>

### routine `editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid)`

**active** · app call `app/backend/api/community/preparation_sites.py:112`

[104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, expected_item_version uuid, operations jsonb, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.save_sites_before_history(uuid,uuid,uuid,jsonb,text,uuid)`](editorial.md#obj-ec0b39c93166328a)

<a id="obj-aeefd1238ffbf5f9"></a>

### routine `editorial.save_preparation_work(uuid,uuid,uuid,jsonb,text,text,uuid)`

**active** · app call `app/backend/api/community/library.py:136`

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, item uuid, expected uuid, changes jsonb, review text, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Reads (inferred) · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364), [`table:editorial.preparation_item_origins`](editorial.md#obj-c1500b94546928fb), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Writes (inferred) · [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-ec0b39c93166328a"></a>

### routine `editorial.save_sites_before_history(uuid,uuid,uuid,jsonb,text,uuid)`

**internal** · routine:editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql) → [104_preparation_history](../../../deploy/104_preparation_history.sql)

`(pid uuid, item uuid, expected_item_version uuid, operations jsonb, note text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.authorize_site_receipt(uuid,uuid,jsonb)`](editorial.md#obj-50b5301cd0f45583), [`routine:editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid)`](editorial.md#obj-ff65c60f8221f27e), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5), [`routine:editorial.read_item_before_sites(uuid,uuid,uuid)`](editorial.md#obj-bab9fed406f93fa2), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.validate_site_fields(jsonb)`](editorial.md#obj-d3d97188abf22828), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.components`](data.md#obj-88852667414105f6), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-fe634e293060c38a"></a>

### routine `editorial.set_intake(boolean,integer,integer)`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(open boolean, window_limit integer, daily_limit integer) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2)

Writes (inferred) · [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08)

<a id="obj-466118dd34329963"></a>

### routine `editorial.set_preparation_grants(uuid,uuid,text[],bigint,uuid)`

**unknown** · No direct call confirmed. Check external operator and maintenance workflows against the editorial grants and contract.

[100_preparation_library](../../../deploy/100_preparation_library.sql)

`(pid uuid, person uuid, caps text[], expected bigint, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5)

Mentions (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

Writes (inferred) · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:editorial.preparation_library_grants`](editorial.md#obj-155f542727e2f302)

<a id="obj-82820bc939d02774"></a>

### routine `editorial.set_waiting(uuid,text)`

**active** · app call `app/backend/api/moderation/queue.py:133`

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(contribution uuid, reason text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.locked(uuid)`](editorial.md#obj-e530bfd802ef7739), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Mentions (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

Writes (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73)

<a id="obj-6252ec6594f6afe9"></a>

### routine `editorial.site_impact(uuid)`

**active** · app call `app/backend/api/moderation/shared_sites.py:23`

[041_civic_positions](../../../deploy/041_civic_positions.sql) → [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(site uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.local_geographic_actor(uuid,boolean)`](editorial.md#obj-c5cc0f8bca9efd03)

Reads (inferred) · [`table:data.locations`](data.md#obj-177aac8ba1b74225), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-cf788a179b66caf3"></a>

### routine `editorial.snapshot_interpretation_support()`

**internal** · Trigger target of trigger:editorial.community_snapshots.interpretation_support

[030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [035_interpretation_verification](../../../deploy/035_interpretation_verification.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.interpretation_basis(uuid,jsonb)`](preparation.md#obj-93ca217f8f2d6d3e)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-4efe30ff0d06e4ad"></a>

### routine `editorial.stage_visitor_draft(text,uuid,jsonb,bytea,text)`

**active** · app call `app/backend/api/contribute/visitor.py:86`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(secret text, key uuid, single_input jsonb, attachment bytea DEFAULT NULL::bytea, media_type text DEFAULT NULL::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_intake EXECUTE

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Reads (inferred) · [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

Writes (inferred) · [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b), [`table:editorial.visitor_stage_keys`](editorial.md#obj-c83a7839f26b6b68)

<a id="obj-e7b7fd2f08b374b3"></a>

### routine `editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)`

**active** · app call `app/backend/geocoding/reviews.py:93`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(context jsonb, service uuid, location uuid, expected_heads jsonb, question jsonb, plan jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_start_before_sites(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid)`](editorial.md#obj-286230f90a6590ae), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2)

Reads (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-fd41669bca0f6979"></a>

### routine `editorial.start_geographic_site_review(jsonb,jsonb,jsonb,jsonb,uuid)`

**active** · app call `app/backend/geocoding/site_reviews.py:109`

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

`(context jsonb, expected_heads jsonb, question jsonb, plan jsonb, request_key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.geographic_site_heads(jsonb)`](editorial.md#obj-7a98db5331fa767a), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-371adc7d705acec0), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Reads (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

Writes (inferred) · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-889099bcb742ea81"></a>

### routine `editorial.start_local_instance(uuid)`

**active** · app call `app/backend/api/community/session.py:35`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(instance uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

Writes (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc)

<a id="obj-55141274fa83aadc"></a>

### routine `editorial.store_visitor_contribution(text,uuid,text,text,text,boolean,jsonb,text)`

**internal** · routine:editorial.submit_contribution(text,uuid,text,text,text,boolean,jsonb,text) calls this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(kind text, service uuid, category text, message text, contact text, contact_consent boolean, proposals jsonb, trap text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08)

Reads (inferred) · [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.intake_settings`](editorial.md#obj-50cf9b5c69956b08), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Writes (inferred) · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73), [`table:editorial.proposals`](editorial.md#obj-e020e14d88eeadd7)

<a id="obj-2c95120db7b26aa6"></a>

### routine `editorial.submit_classified_private_report(uuid,uuid,uuid,text,jsonb,uuid)`

**active** · map optional call `app/backend/api/community/report_management.py:64`

[119_private_report_management](../../../deploy/119_private_report_management.sql)

`(pid uuid, item uuid, viewed uuid, body text, classification jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_classification(uuid,uuid,uuid,jsonb)`](editorial.md#obj-9f69b0ad6386fd7a), [`routine:editorial.private_report_context(uuid,uuid,boolean)`](editorial.md#obj-db84c98c3790c888), [`routine:editorial.submit_private_item_report(uuid,uuid,uuid,text,uuid)`](editorial.md#obj-cca5e756ae328471), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.private_report_classifications`](editorial.md#obj-318e005822fe827d)

Reads (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_classifications`](editorial.md#obj-318e005822fe827d)

Writes (inferred) · [`table:editorial.private_report_classifications`](editorial.md#obj-318e005822fe827d)

<a id="obj-a05770db96e831c9"></a>

### routine `editorial.submit_contextual_private_report(uuid,uuid,uuid,jsonb,uuid)`

**active** · map optional call `app/backend/api/community/report_management.py:91`

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

`(pid uuid, item uuid, viewed uuid, payload jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.map_report_targets(uuid,uuid,uuid,uuid)`](editorial.md#obj-edf17237ecedcb37), [`routine:editorial.private_report_context(uuid,uuid,boolean)`](editorial.md#obj-db84c98c3790c888), [`routine:editorial.submit_classified_private_report(uuid,uuid,uuid,text,jsonb,uuid)`](editorial.md#obj-2c95120db7b26aa6), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

Reads (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7), [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

Writes (inferred) · [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

<a id="obj-b5bc9f68daa09ea2"></a>

### routine `editorial.submit_contribution(text,uuid,text,text,text,boolean,jsonb,text)`

**active** · app call `app/backend/api/contribute/intake.py:27`

[011_editorial](../../../deploy/011_editorial.sql) → [019_community_submissions](../../../deploy/019_community_submissions.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(kind text, service uuid, category text, message text, contact text, contact_consent boolean, proposals jsonb, trap text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_intake EXECUTE

Calls (inferred) · [`routine:editorial.store_visitor_contribution(text,uuid,text,text,text,boolean,jsonb,text)`](editorial.md#obj-55141274fa83aadc)

<a id="obj-cca5e756ae328471"></a>

### routine `editorial.submit_private_item_report(uuid,uuid,uuid,text,uuid)`

**active** · app call `app/backend/api/community/private_reports.py:79`

[114_private_item_reports](../../../deploy/114_private_item_reports.sql)

`(pid uuid, item uuid, viewed uuid, body text, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.private_report_context(uuid,uuid,boolean)`](editorial.md#obj-db84c98c3790c888), [`routine:editorial.read_preparation_item(uuid,uuid,uuid)`](editorial.md#obj-d9345070af390142), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

Reads (inferred) · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2), [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

Writes (inferred) · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

<a id="obj-c7ea88d2aeb2f908"></a>

### routine `editorial.submit_visitor_draft(uuid,text,bigint,uuid,jsonb,jsonb)`

**active** · app call `app/backend/api/contribute/visitor.py:114`

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(draft uuid, secret text, expected bigint, key uuid, form jsonb, selected jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_intake EXECUTE

Calls (inferred) · [`routine:editorial.store_visitor_contribution(text,uuid,text,text,text,boolean,jsonb,text)`](editorial.md#obj-55141274fa83aadc), [`routine:editorial.visitor_draft(uuid,text)`](editorial.md#obj-67b8392e8fecce7f), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Reads (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

Writes (inferred) · [`table:editorial.visitor_analysis`](editorial.md#obj-fffa36850149054f), [`table:editorial.visitor_citations`](editorial.md#obj-bbe4f68d4d305c41), [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4), [`table:editorial.visitor_evidence`](editorial.md#obj-e6507cbaaeaf8c6b)

<a id="obj-d3d97188abf22828"></a>

### routine `editorial.validate_site_fields(jsonb)`

**internal** · routine:editorial.save_sites_before_history(uuid,uuid,uuid,jsonb,text,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(fields jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-e3fffbcfb86223b0"></a>

### routine `editorial.validate_site_geography(jsonb)`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(changes jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-b3f5f3c9244ed28e"></a>

### routine `editorial.verify_local_session(uuid,text,text,uuid,uuid,boolean)`

**active** · app call `app/backend/api/community/session.py:117`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(instance uuid, hash text, purpose text, pid uuid DEFAULT NULL::uuid, item uuid DEFAULT NULL::uuid, mutation boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.local_operator_actor()`](editorial.md#obj-57ebaecaeccb41f7), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1)

Mentions (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

Reads (inferred) · [`table:editorial.local_operator`](editorial.md#obj-6592170b3b3b96fc), [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4), [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2), [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

Writes (inferred) · [`table:editorial.local_request_context`](editorial.md#obj-449d7bf08842d9d4)

<a id="obj-a94fb7f81bc2952d"></a>

### routine `editorial.verify_position(uuid,uuid,text,text,text)`

**active** · app call `app/backend/api/moderation/places.py:141`

[041_civic_positions](../../../deploy/041_civic_positions.sql) → [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

`(revision uuid, address uuid, pin_precision text, method text, evidence text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:editorial.civic_key(text,text)`](editorial.md#obj-765f88d362466184), [`routine:editorial.local_geographic_actor(uuid,boolean)`](editorial.md#obj-c5cc0f8bca9efd03), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.verify_revision(uuid,text,text,uuid,timestamp with time zone,text,text,text)`](governance.md#obj-11fbb54b309c73ff)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

Writes (inferred) · [`table:editorial.civic_positions`](editorial.md#obj-2f0e2d006d4c2c82)

<a id="obj-67b8392e8fecce7f"></a>

### routine `editorial.visitor_draft(uuid,text)`

**internal** · routine:editorial.read_visitor_draft_result(uuid,text) calls this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

`(draft uuid, secret text) → editorial.visitor_drafts`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

Reads (inferred) · [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

<a id="obj-2271f1c029a7c5ee"></a>

### routine `editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid)`

**internal** · routine:editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

`(pid uuid, item uuid, expected uuid, changes jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5), [`routine:editorial.resolve_preparation_item(uuid,uuid,uuid,text)`](editorial.md#obj-1cc93b46404f8d29), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1)

Mentions (inferred) · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Reads (inferred) · [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

Writes (inferred) · [`table:editorial.preparation_work_heads`](editorial.md#obj-29db88d05a88406e), [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-ea354338532324e8"></a>

### routine `editorial.write_preparation_site_geography(uuid,uuid,uuid,uuid,uuid,uuid,text,jsonb,jsonb,uuid)`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) calls this object (inferred)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(pid uuid, item uuid, expected_item_version uuid, binding uuid, expected_binding_version uuid, expected_site_version uuid, scope text, expected_impact jsonb, changes jsonb, rkey uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.authorize_site_receipt(uuid,uuid,jsonb)`](editorial.md#obj-50b5301cd0f45583), [`routine:editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid)`](editorial.md#obj-ff65c60f8221f27e), [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee), [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb)`](editorial.md#obj-a5147ba71b825202), [`routine:editorial.library_replay(uuid,text,jsonb,uuid)`](editorial.md#obj-f161cfc09a57cda5), [`routine:editorial.read_item_before_sites(uuid,uuid,uuid)`](editorial.md#obj-bab9fed406f93fa2), [`routine:editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-b40c6997bcf080e9), [`routine:editorial.read_preparation_sites(uuid,uuid,uuid)`](editorial.md#obj-e84d7c9f4a78c2b2), [`routine:editorial.record_observation(text,jsonb,text,text)`](editorial.md#obj-0aade622baa1c958), [`routine:editorial.remap_site_components(jsonb,jsonb)`](editorial.md#obj-92f789d11bdb1835), [`routine:editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)`](editorial.md#obj-371adc7d705acec0), [`routine:editorial.revision_body(uuid)`](editorial.md#obj-07534a6a41acd4b5), [`routine:editorial.validate_site_geography(jsonb)`](editorial.md#obj-e3fffbcfb86223b0), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.components`](data.md#obj-88852667414105f6), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-27d5c5a88c2c2a39"></a>

### schema `editorial`

**internal** · Namespace for its listed objects

[011_editorial](../../../deploy/011_editorial.sql) → [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql) → [100_preparation_library](../../../deploy/100_preparation_library.sql)

Owner `OWNER` · egi_editorial USAGE · egi_intake USAGE · egi_preparation_worker USAGE · egi_retention USAGE · egi_writer USAGE · egi_editorial via egi_writer USAGE · egi_library_operator via egi_writer USAGE · egi_sync via egi_writer USAGE

<a id="obj-71633021f0c42025"></a>

### sequence `editorial.events_event_id_seq`

**internal** · Structural support for editorial.events

[011_editorial](../../../deploy/011_editorial.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73)

<a id="obj-f3041e5816e15779"></a>

### sequence `editorial.geographic_activity_order`

**internal** · table:editorial.geographic_decisions uses this object (catalogue)

[092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

Owner `OWNER` · No additional grants

<a id="obj-1fd935ca0c9596d2"></a>

### table `editorial.catalogue_archives`

**active** · app read `app/backend/api/community/candidates.py:17` · app write `app/backend/api/community/candidates.py:44` · importer-dev read `sync/archive.py:68` · importer-dev write `sync/community.py:111`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `archive` | `text` | no |  |
| `digest` | `text` | no |  |
| `payload` | `jsonb` | no |  |
| `imported_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-ee6128ab2a15b615"></a>

- `catalogue_archives_archive_not_null` · `NOT NULL archive` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-4f8a6c6a29a1f921"></a>

- `catalogue_archives_digest_not_null` · `NOT NULL digest` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-8f2dd83f059207f5"></a>

- `catalogue_archives_imported_at_not_null` · `NOT NULL imported_at` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-5f3c72961fa92f78"></a>

- `catalogue_archives_payload_not_null` · `NOT NULL payload` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-33a71b909797e61a"></a>

- `catalogue_archives_pkey` · `PRIMARY KEY (archive)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-08b0db8b2b1a26ce"></a>

- `catalogue_archives_pkey` · `CREATE UNIQUE INDEX catalogue_archives_pkey ON editorial.catalogue_archives USING btree (archive)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-ff074d72448f344b"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.catalogue_archives FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('vocabulary')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-d7910c1290440480"></a>

### table `editorial.catalogue_captures`

**active** · app read `app/backend/api/community/candidates.py:38` · importer-dev read `sync/archive.py:72` · importer-dev write `sync/community.py:141`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `archive` | `text` | no |  |
| `source_key` | `text` | no |  |
| `original` | `bytea` | no |  |
| `extracted` | `text` | no |  |

<a id="obj-c7b6e5d60257e5d2"></a>

- `catalogue_captures_archive_fkey` · `FOREIGN KEY (archive) REFERENCES editorial.catalogue_archives(archive)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2)

<a id="obj-bd5b9021101605b7"></a>

- `catalogue_captures_archive_not_null` · `NOT NULL archive` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-3c0ecb4a5210909a"></a>

- `catalogue_captures_extracted_not_null` · `NOT NULL extracted` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-0a0c04fcf9357fa5"></a>

- `catalogue_captures_original_not_null` · `NOT NULL original` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-ece66e0ab72d41b3"></a>

- `catalogue_captures_pkey` · `PRIMARY KEY (archive, source_key)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-7f4babf9681695f0"></a>

- `catalogue_captures_source_key_not_null` · `NOT NULL source_key` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-87506b013880db87"></a>

- `catalogue_captures_pkey` · `CREATE UNIQUE INDEX catalogue_captures_pkey ON editorial.catalogue_captures USING btree (archive, source_key)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-337c4aa1ce897364"></a>

### table `editorial.catalogue_cards`

**active** · app read `app/backend/api/community/candidates.py:34` · importer-dev read `sync/catalogue_provenance.py:35` · importer-dev write `sync/community.py:93` · operations read `scripts/community/repair_delivery_mode.sql:7`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `source_key` | `text` | no |  |
| `service_id` | `uuid` | no |  |
| `assertion_id` | `uuid` | no |  |
| `collection` | `text` | no |  |
| `original` | `jsonb` | no |  |
| `summary` | `jsonb` | no |  |

<a id="obj-080d14689a04aa1c"></a>

- `catalogue_cards_assertion_id_fkey` · `FOREIGN KEY (assertion_id) REFERENCES sources.assertions(assertion_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4)

<a id="obj-1c3a97309fa03c5d"></a>

- `catalogue_cards_assertion_id_not_null` · `NOT NULL assertion_id` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-c5c05055b4e344ed"></a>

- `catalogue_cards_check` · `CHECK (((original ->> 'id'::text) = source_key))` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-c135aa78bcee22cb"></a>

- `catalogue_cards_collection_check` · `CHECK ((collection = ANY (ARRAY['working'::text, 'pending'::text, 'new'::text])))` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-9d708fedd8cae3a9"></a>

- `catalogue_cards_collection_not_null` · `NOT NULL collection` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-4eff7bf7c7e56364"></a>

- `catalogue_cards_original_not_null` · `NOT NULL original` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-69a2fbe4c4a0b143"></a>

- `catalogue_cards_pkey` · `PRIMARY KEY (source_key)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-201ad8ec529b6494"></a>

- `catalogue_cards_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..1 children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-4c0ac954e1f96afc"></a>

- `catalogue_cards_service_id_key` · `UNIQUE (service_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-4358917a5c8564ab"></a>

- `catalogue_cards_service_id_not_null` · `NOT NULL service_id` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-d9ab73d0eb65d886"></a>

- `catalogue_cards_source_key_not_null` · `NOT NULL source_key` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-a9b35e1a2aeb7cfc"></a>

- `catalogue_cards_summary_not_null` · `NOT NULL summary` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-51731fc1a2cafb17"></a>

- `catalogue_cards_pkey` · `CREATE UNIQUE INDEX catalogue_cards_pkey ON editorial.catalogue_cards USING btree (source_key)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-ede2a032a4e7d18a"></a>

- `catalogue_cards_service_id_key` · `CREATE UNIQUE INDEX catalogue_cards_service_id_key ON editorial.catalogue_cards USING btree (service_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-7465f71428f74ca4"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.catalogue_cards FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-265a8395f4154d6a"></a>

### table `editorial.catalogue_events`

**active** · app read `app/backend/api/community/catalogue.py:70` · importer-dev read `sync/catalogue_provenance.py:105`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `archive` | `text` | no |  |
| `run` | `text` | no |  |
| `finding` | `text` | no |  |
| `version` | `integer` | no |  |
| `source_key` | `text` | yes |  |
| `decision` | `jsonb` | no |  |
| `actor` | `uuid` | no |  |
| `recorded_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-f0ad5a50c6903252"></a>

- `catalogue_events_actor_fkey` · `FOREIGN KEY (actor) REFERENCES governance.actors(actor_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-5a3809b1f87f11f0"></a>

- `catalogue_events_actor_not_null` · `NOT NULL actor` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-fa3328815ee1940b"></a>

- `catalogue_events_archive_not_null` · `NOT NULL archive` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-a299c569c361ef24"></a>

- `catalogue_events_archive_run_finding_fkey` · `FOREIGN KEY (archive, run, finding) REFERENCES editorial.catalogue_findings(archive, run, finding)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_findings`](editorial.md#obj-3b693043fffb54d7)

<a id="obj-79b97c15471d9778"></a>

- `catalogue_events_decision_not_null` · `NOT NULL decision` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-1cafaf46d5c7bb15"></a>

- `catalogue_events_finding_not_null` · `NOT NULL finding` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-e0a4d3931305ad23"></a>

- `catalogue_events_pkey` · `PRIMARY KEY (archive, run, finding, version)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-de6cb5f82a4c0469"></a>

- `catalogue_events_recorded_at_not_null` · `NOT NULL recorded_at` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-b4f2617583c03a1c"></a>

- `catalogue_events_run_not_null` · `NOT NULL run` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-44596b7c9d97867b"></a>

- `catalogue_events_source_key_version_fkey` · `FOREIGN KEY (source_key, version) REFERENCES editorial.catalogue_versions(source_key, version)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-ab078de32668728a"></a>

- `catalogue_events_version_not_null` · `NOT NULL version` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-288ef53c3af90e23"></a>

- `catalogue_events_pkey` · `CREATE UNIQUE INDEX catalogue_events_pkey ON editorial.catalogue_events USING btree (archive, run, finding, version)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-fff0e14e464990a1"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.catalogue_events FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-3b693043fffb54d7"></a>

### table `editorial.catalogue_findings`

**active** · app read `app/backend/api/community/catalogue.py:69` · importer-dev write `sync/community.py:138` · importer-dev read `sync/library.py:87`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `archive` | `text` | no |  |
| `run` | `text` | no |  |
| `finding` | `text` | no |  |
| `source_key` | `text` | no |  |
| `payload` | `jsonb` | no |  |

<a id="obj-7dbedd83e6b04085"></a>

- `catalogue_findings_archive_fkey` · `FOREIGN KEY (archive) REFERENCES editorial.catalogue_archives(archive)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2)

<a id="obj-100722f46e4d1c72"></a>

- `catalogue_findings_archive_not_null` · `NOT NULL archive` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-d084769a6a59ff3f"></a>

- `catalogue_findings_finding_not_null` · `NOT NULL finding` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-952dbe0ef983abc3"></a>

- `catalogue_findings_payload_not_null` · `NOT NULL payload` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-6df9fe552a295368"></a>

- `catalogue_findings_pkey` · `PRIMARY KEY (archive, run, finding)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-5cb7d4734cd0d61f"></a>

- `catalogue_findings_run_not_null` · `NOT NULL run` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-b37e92d8ba75ebef"></a>

- `catalogue_findings_source_key_fkey` · `FOREIGN KEY (source_key) REFERENCES editorial.catalogue_cards(source_key)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364)

<a id="obj-309e2763be68bf5f"></a>

- `catalogue_findings_source_key_not_null` · `NOT NULL source_key` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-07fd861f29e409ae"></a>

- `catalogue_findings_owned_run` · `CREATE INDEX catalogue_findings_owned_run ON editorial.catalogue_findings USING btree (source_key, archive, run)` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-1f77638096dd5ecd"></a>

- `catalogue_findings_pkey` · `CREATE UNIQUE INDEX catalogue_findings_pkey ON editorial.catalogue_findings USING btree (archive, run, finding)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-6b9da799d00d9fac"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.catalogue_findings FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-52e1fee1433a4807"></a>

### table `editorial.catalogue_jobs`

**active** · app read `app/backend/api/community/catalogue.py:55`

[083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `job` | `uuid` | no | gen_random_uuid() |
| `source_key` | `text` | no |  |
| `location_id` | `uuid` | no |  |
| `address` | `text` | no |  |
| `stage` | `text` | no | 'pending'::text |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `completed_at` | `timestamp with time zone` | yes |  |

<a id="obj-05f490d0be55a894"></a>

- `catalogue_jobs_address_check` · `CHECK ((btrim(address) <> ''::text))` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-3739362bc50273c6"></a>

- `catalogue_jobs_address_not_null` · `NOT NULL address` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-85d39586c11f3ac2"></a>

- `catalogue_jobs_created_at_not_null` · `NOT NULL created_at` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-758e13722449fc56"></a>

- `catalogue_jobs_job_not_null` · `NOT NULL job` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-9fffa41673ce0aeb"></a>

- `catalogue_jobs_location_id_fkey` · `FOREIGN KEY (location_id) REFERENCES data.locations(entity_id)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)
  - 0..1 children to 1 parent · [`table:data.locations`](data.md#obj-177aac8ba1b74225)

<a id="obj-4f7e61199bb0f035"></a>

- `catalogue_jobs_location_id_key` · `UNIQUE (location_id)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-e91b3fe849948fb3"></a>

- `catalogue_jobs_location_id_not_null` · `NOT NULL location_id` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-bf797126c2156dd6"></a>

- `catalogue_jobs_pkey` · `PRIMARY KEY (job)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-9663d77a351a4d98"></a>

- `catalogue_jobs_source_key_fkey` · `FOREIGN KEY (source_key) REFERENCES editorial.catalogue_cards(source_key)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364)

<a id="obj-1b3376750623a555"></a>

- `catalogue_jobs_source_key_not_null` · `NOT NULL source_key` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-3c47ce9e49a3df6e"></a>

- `catalogue_jobs_stage_check` · `CHECK ((stage = ANY (ARRAY['pending'::text, 'cancelled'::text, 'resolved'::text])))` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-0419d22f6978f9a2"></a>

- `catalogue_jobs_stage_not_null` · `NOT NULL stage` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-7b65fb6e808ad43a"></a>

- `catalogue_jobs_location_id_key` · `CREATE UNIQUE INDEX catalogue_jobs_location_id_key ON editorial.catalogue_jobs USING btree (location_id)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-25b55694aa4452b9"></a>

- `catalogue_jobs_pkey` · `CREATE UNIQUE INDEX catalogue_jobs_pkey ON editorial.catalogue_jobs USING btree (job)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-dd80b32faf333c20"></a>

- `catalogue_one_pending` · `CREATE UNIQUE INDEX catalogue_one_pending ON editorial.catalogue_jobs USING btree (source_key) WHERE (stage = 'pending'::text)` · [083_catalogue_positions](../../../deploy/083_catalogue_positions.sql)

<a id="obj-fb4d7de52c659599"></a>

### table `editorial.catalogue_read_revisions`

**internal** · routine:editorial.bump_catalogue_read_revision() writes this object (inferred)

[110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `epoch` | `uuid` | no | gen_random_uuid() |
| `data_revision` | `bigint` | no | 1 |
| `metadata_revision` | `bigint` | no | 1 |
| `vocabulary_revision` | `bigint` | no | 1 |

<a id="obj-f3501b980bb00d1f"></a>

- `catalogue_read_revisions_data_revision_not_null` · `NOT NULL data_revision` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-200e7aa9fc901811"></a>

- `catalogue_read_revisions_epoch_not_null` · `NOT NULL epoch` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-a4d4e20da64c0d9e"></a>

- `catalogue_read_revisions_metadata_revision_not_null` · `NOT NULL metadata_revision` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-960e7a7b44ebace8"></a>

- `catalogue_read_revisions_pkey` · `PRIMARY KEY (singleton)` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-d24ea651d3740e54"></a>

- `catalogue_read_revisions_singleton_check` · `CHECK (singleton)` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-b574379b030b8e73"></a>

- `catalogue_read_revisions_singleton_not_null` · `NOT NULL singleton` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-6dd71ae49720430a"></a>

- `catalogue_read_revisions_vocabulary_revision_not_null` · `NOT NULL vocabulary_revision` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-f67d0de8e5a48315"></a>

- `catalogue_read_revisions_pkey` · `CREATE UNIQUE INDEX catalogue_read_revisions_pkey ON editorial.catalogue_read_revisions USING btree (singleton)` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)

<a id="obj-17eef0a4aa01ac13"></a>

### table `editorial.catalogue_versions`

**active** · app read `app/backend/api/community/decisions.py:95` · importer-dev read `sync/catalogue_provenance.py:61` · importer-dev write `sync/community.py:94`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `source_key` | `text` | no |  |
| `version` | `integer` | no |  |
| `revision_id` | `uuid` | no |  |
| `draft` | `jsonb` | no |  |
| `receipt` | `uuid` | no |  |
| `request_hash` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-15ee77045fe283c5"></a>

- `catalogue_key_revision` · `UNIQUE (source_key, revision_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-d7d7c2131e577a32"></a>

- `catalogue_versions_created_at_not_null` · `NOT NULL created_at` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-270f8de8643cb3ed"></a>

- `catalogue_versions_draft_not_null` · `NOT NULL draft` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-d1f49eb71b347fb8"></a>

- `catalogue_versions_pkey` · `PRIMARY KEY (source_key, version)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-7d20595467e560d4"></a>

- `catalogue_versions_receipt_key` · `UNIQUE (receipt)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-8f5673f66eab930f"></a>

- `catalogue_versions_receipt_not_null` · `NOT NULL receipt` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-3e86ebd62c48788f"></a>

- `catalogue_versions_request_hash_not_null` · `NOT NULL request_hash` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-5641c85084646e0f"></a>

- `catalogue_versions_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.service_revisions(revision_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..1 children to 1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-bd63c5514c0be87f"></a>

- `catalogue_versions_revision_id_key` · `UNIQUE (revision_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-f31e99b62bd7bb72"></a>

- `catalogue_versions_revision_id_not_null` · `NOT NULL revision_id` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-74b1de2f8e10c48c"></a>

- `catalogue_versions_source_key_fkey` · `FOREIGN KEY (source_key) REFERENCES editorial.catalogue_cards(source_key)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364)

<a id="obj-4e2346672328cb7c"></a>

- `catalogue_versions_source_key_not_null` · `NOT NULL source_key` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-e16c4c17eed2c10f"></a>

- `catalogue_versions_version_check` · `CHECK ((version >= 0))` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-523a0c883d5e6908"></a>

- `catalogue_versions_version_not_null` · `NOT NULL version` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-a454cb0792a741ee"></a>

- `catalogue_key_revision` · `CREATE UNIQUE INDEX catalogue_key_revision ON editorial.catalogue_versions USING btree (source_key, revision_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-2e27e0cdb68f2d81"></a>

- `catalogue_versions_pkey` · `CREATE UNIQUE INDEX catalogue_versions_pkey ON editorial.catalogue_versions USING btree (source_key, version)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-20877ea0a8a36b72"></a>

- `catalogue_versions_receipt_key` · `CREATE UNIQUE INDEX catalogue_versions_receipt_key ON editorial.catalogue_versions USING btree (receipt)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-734c635108b9f3fa"></a>

- `catalogue_versions_revision_id_key` · `CREATE UNIQUE INDEX catalogue_versions_revision_id_key ON editorial.catalogue_versions USING btree (revision_id)` · [082_community_catalogue](../../../deploy/082_community_catalogue.sql)

<a id="obj-4b1bc463e16b9361"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.catalogue_versions FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-2f0e2d006d4c2c82"></a>

### table `editorial.civic_positions`

**internal** · routine:editorial.geographic_civic_evidence(uuid,uuid,text,text,text) reads this object (inferred)

[041_civic_positions](../../../deploy/041_civic_positions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `address_id` | `uuid` | no |  |
| `address_key` | `text[]` | yes |  |
| `precision` | `text` | no |  |
| `verification_id` | `uuid` | no |  |

<a id="obj-418ae9d1261b9a33"></a>

- `civic_positions_address_id_not_null` · `NOT NULL address_id` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-73e3eea3debf97ed"></a>

- `civic_positions_check` · `CHECK ((("precision" <> 'civic'::text) OR (address_key IS NOT NULL)))` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-92b2208d6af0dd5a"></a>

- `civic_positions_pkey` · `PRIMARY KEY (revision_id, address_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-005c1d936964b1e8"></a>

- `civic_positions_precision_check` · `CHECK (("precision" = ANY (ARRAY['civic'::text, 'approximate'::text])))` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-4d8475ebbcf8ad18"></a>

- `civic_positions_precision_not_null` · `NOT NULL "precision"` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-60af0fa7ae1eed15"></a>

- `civic_positions_revision_id_address_id_fkey` · `FOREIGN KEY (revision_id, address_id) REFERENCES data.addresses(revision_id, component_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)
  - 0..1 children to 1 parent · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0)

<a id="obj-6a4795203bd3e3cb"></a>

- `civic_positions_revision_id_not_null` · `NOT NULL revision_id` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-a8ea32e0331771e1"></a>

- `civic_positions_verification_id_fkey` · `FOREIGN KEY (verification_id) REFERENCES governance.verifications(verification_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)
  - 0..1 children to 1 parent · [`table:governance.verifications`](governance.md#obj-64c229afa04133cd)

<a id="obj-d83d6c0b5ba3572b"></a>

- `civic_positions_verification_id_key` · `UNIQUE (verification_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-bfbb4e7d8d55aa84"></a>

- `civic_positions_verification_id_not_null` · `NOT NULL verification_id` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-42bef1a63aeda852"></a>

- `civic_position_lookup` · `CREATE INDEX civic_position_lookup ON editorial.civic_positions USING btree (address_key) WHERE ("precision" = 'civic'::text)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-c5d4608ec28edf1e"></a>

- `civic_positions_pkey` · `CREATE UNIQUE INDEX civic_positions_pkey ON editorial.civic_positions USING btree (revision_id, address_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-d55f808ede745dbf"></a>

- `civic_positions_verification_id_key` · `CREATE UNIQUE INDEX civic_positions_verification_id_key ON editorial.civic_positions USING btree (verification_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-791d8ad9e8f84750"></a>

- `civic_positions_catalogue_revision` · `CREATE TRIGGER civic_positions_catalogue_revision AFTER INSERT OR DELETE OR UPDATE OR TRUNCATE ON editorial.civic_positions FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision()` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)
  - [`routine:editorial.advance_geographic_catalogue_revision()`](editorial.md#obj-4929d6ba04468714)

<a id="obj-99c02fa288843018"></a>

### table `editorial.community_evidence`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) reads this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `contribution_id` | `uuid` | no |  |
| `assertion_id` | `uuid` | no |  |
| `field_path` | `text` | no |  |
| `locator_id` | `uuid` | yes |  |
| `source_id` | `uuid` | no |  |

<a id="obj-9dd055a4c6e47d53"></a>

- `community_evidence_assertion_id_fkey` · `FOREIGN KEY (assertion_id) REFERENCES sources.assertions(assertion_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..many children to 1 parent · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4)

<a id="obj-226e33ebb0c7ebd6"></a>

- `community_evidence_assertion_id_not_null` · `NOT NULL assertion_id` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-66c20235020e7092"></a>

- `community_evidence_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.community_snapshots(contribution_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..many children to 1 parent · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-1c33105cb9b57ed0"></a>

- `community_evidence_contribution_id_locator_id_key` · `UNIQUE (contribution_id, locator_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-8ffd4b37c16540cc"></a>

- `community_evidence_contribution_id_not_null` · `NOT NULL contribution_id` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-c1184f4c7e6016f0"></a>

- `community_evidence_field_path_not_null` · `NOT NULL field_path` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-4f57334b93d819ea"></a>

- `community_evidence_pkey` · `PRIMARY KEY (contribution_id, assertion_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-2b6f45b0b7e5436f"></a>

- `community_evidence_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-6ca4785a4485b29b"></a>

- `community_evidence_source_id_not_null` · `NOT NULL source_id` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-9e82dd9ea1115a42"></a>

- `community_evidence_contribution_id_locator_id_key` · `CREATE UNIQUE INDEX community_evidence_contribution_id_locator_id_key ON editorial.community_evidence USING btree (contribution_id, locator_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-f869946c60dade88"></a>

- `community_evidence_pkey` · `CREATE UNIQUE INDEX community_evidence_pkey ON editorial.community_evidence USING btree (contribution_id, assertion_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-350bcaaa5ddab9dd"></a>

- `evidence_immutable` · `CREATE TRIGGER evidence_immutable BEFORE DELETE OR UPDATE ON editorial.community_evidence FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7bce91b427de547b"></a>

- `evidence_source` · `CREATE TRIGGER evidence_source BEFORE INSERT ON editorial.community_evidence FOR EACH ROW EXECUTE FUNCTION editorial.community_evidence_guard()` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - [`routine:editorial.community_evidence_guard()`](editorial.md#obj-747da89019d9a7af)

<a id="obj-32b1537d1ed0e0f5"></a>

### table `editorial.community_fact_resolutions`

**internal** · routine:editorial.apply_community_facts(editorial.community_snapshots,jsonb,jsonb) reads this object (inferred)

[026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `contribution_id` | `uuid` | no |  |
| `fact_id` | `uuid` | no |  |
| `organization_id` | `uuid` | yes |  |
| `organization_revision_id` | `uuid` | yes |  |
| `selection` | `jsonb` | no |  |
| `subject` | `text` | no |  |
| `fact_value` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `item_version_id` | `uuid` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-e42c8c2d57a4b800"></a>

- `community_fact_resolutions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-16ce50f43ca00b18"></a>

- `community_fact_resolutions_actor_id_not_null` · `NOT NULL actor_id` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-44619e17356dfb1e"></a>

- `community_fact_resolutions_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.community_snapshots(contribution_id)` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)
  - 0..many children to 1 parent · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-2cde4ac0313944d9"></a>

- `community_fact_resolutions_contribution_id_not_null` · `NOT NULL contribution_id` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-a00ce050cbe82bdf"></a>

- `community_fact_resolutions_decided_at_not_null` · `NOT NULL decided_at` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-44836f51e96b66cd"></a>

- `community_fact_resolutions_fact_id_not_null` · `NOT NULL fact_id` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-0b314b39e782d4a9"></a>

- `community_fact_resolutions_fact_value_not_null` · `NOT NULL fact_value` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-b1b37330cddc136d"></a>

- `community_fact_resolutions_item_version_id_not_null` · `NOT NULL item_version_id` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-cca5200ed4eb43d5"></a>

- `community_fact_resolutions_organization_id_fkey` · `FOREIGN KEY (organization_id) REFERENCES data.organizations(entity_id)` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)
  - 0..many children to 0..1 parent · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c)

<a id="obj-bb4b834a973d35ce"></a>

- `community_fact_resolutions_organization_revision_id_organi_fkey` · `FOREIGN KEY (organization_revision_id, organization_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)
  - 0..many children to 0..1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-56e12dd950ff3d33"></a>

- `community_fact_resolutions_pkey` · `PRIMARY KEY (contribution_id, fact_id)` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-e85ac53e7f6d0ab7"></a>

- `community_fact_resolutions_selection_not_null` · `NOT NULL selection` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-4b3e1d8b6ca18322"></a>

- `community_fact_resolutions_subject_not_null` · `NOT NULL subject` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-c4dc2b887264afbc"></a>

- `community_fact_resolutions_pkey` · `CREATE UNIQUE INDEX community_fact_resolutions_pkey ON editorial.community_fact_resolutions USING btree (contribution_id, fact_id)` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)

<a id="obj-e3e1056eb913da46"></a>

- `fact_resolutions_immutable` · `CREATE TRIGGER fact_resolutions_immutable BEFORE DELETE OR UPDATE ON editorial.community_fact_resolutions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [026_community_reference_acceptance](../../../deploy/026_community_reference_acceptance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a322ae1e8cd10a84"></a>

### table `editorial.community_resolutions`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) reads this object (inferred)

[020_community_acceptance](../../../deploy/020_community_acceptance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `contribution_id` | `uuid` | no |  |
| `service_id` | `uuid` | no |  |
| `initial_revision_id` | `uuid` | no |  |
| `accepted_by` | `uuid` | no |  |
| `accepted_at` | `timestamp with time zone` | no | clock_timestamp() |
| `request_key` | `uuid` | no |  |
| `decision_digest` | `text` | no |  |

<a id="obj-1a634903905cf86b"></a>

- `community_resolutions_accepted_at_not_null` · `NOT NULL accepted_at` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-bb48453f137b4dcc"></a>

- `community_resolutions_accepted_by_fkey` · `FOREIGN KEY (accepted_by) REFERENCES governance.actors(actor_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-9daff494a156c46c"></a>

- `community_resolutions_accepted_by_not_null` · `NOT NULL accepted_by` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-62fe37d3946b6d32"></a>

- `community_resolutions_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.community_snapshots(contribution_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..1 children to 1 parent · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-cc4d3c094a20d2bb"></a>

- `community_resolutions_contribution_id_not_null` · `NOT NULL contribution_id` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-083a37028c7bfe28"></a>

- `community_resolutions_decision_digest_not_null` · `NOT NULL decision_digest` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-76b81862f257a208"></a>

- `community_resolutions_initial_revision_id_not_null` · `NOT NULL initial_revision_id` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-edc271805446d835"></a>

- `community_resolutions_initial_revision_id_service_id_fkey` · `FOREIGN KEY (initial_revision_id, service_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-60a764d47914d4d9"></a>

- `community_resolutions_pkey` · `PRIMARY KEY (contribution_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-dfc17895c9c5a587"></a>

- `community_resolutions_request_key_not_null` · `NOT NULL request_key` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-c5023d4124a6f0a1"></a>

- `community_resolutions_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-ec1137d6e7c7de41"></a>

- `community_resolutions_service_id_not_null` · `NOT NULL service_id` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-baefe31eceaa39df"></a>

- `community_resolutions_pkey` · `CREATE UNIQUE INDEX community_resolutions_pkey ON editorial.community_resolutions USING btree (contribution_id)` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

<a id="obj-c4af7d27af984e27"></a>

- `resolution_identity` · `CREATE TRIGGER resolution_identity BEFORE INSERT ON editorial.community_resolutions FOR EACH ROW EXECUTE FUNCTION editorial.community_resolution_guard()` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - [`routine:editorial.community_resolution_guard()`](editorial.md#obj-c9a6c83ce279d905)

<a id="obj-49a405b4266fe079"></a>

- `resolutions_immutable` · `CREATE TRIGGER resolutions_immutable BEFORE DELETE OR UPDATE ON editorial.community_resolutions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [020_community_acceptance](../../../deploy/020_community_acceptance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-79df180cffc866aa"></a>

### table `editorial.community_snapshots`

**active** · app read `app/backend/api/community/inbox.py:17` · app write `app/backend/api/community/inbox.py:95`

[019_community_submissions](../../../deploy/019_community_submissions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `contribution_id` | `uuid` | no |  |
| `submitted_by` | `uuid` | no |  |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `item_version_id` | `uuid` | no |  |
| `source_id` | `uuid` | no |  |
| `submission_key` | `uuid` | no |  |
| `parent_contribution_id` | `uuid` | yes |  |
| `values` | `jsonb` | no |  |
| `evidence` | `jsonb` | no |  |
| `source_metadata` | `jsonb` | no |  |
| `submitted_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-537de9a2d89e766e"></a>

- `community_snapshots_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.contributions(contribution_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)
  - 0..1 children to 1 parent · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

<a id="obj-6fbcdaf67ec00520"></a>

- `community_snapshots_contribution_id_not_null` · `NOT NULL contribution_id` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-5d72656dc4f7881f"></a>

- `community_snapshots_evidence_not_null` · `NOT NULL evidence` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-4ad701f592e7f0de"></a>

- `community_snapshots_item_id_not_null` · `NOT NULL item_id` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-3488554e727afbf9"></a>

- `community_snapshots_item_version_id_key` · `UNIQUE (item_version_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-d70d59487854fd39"></a>

- `community_snapshots_item_version_id_not_null` · `NOT NULL item_version_id` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-c7bb12998fc49a24"></a>

- `community_snapshots_parent_contribution_id_fkey` · `FOREIGN KEY (parent_contribution_id) REFERENCES editorial.community_snapshots(contribution_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)
  - 0..many children to 0..1 parent · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa)

<a id="obj-c1ac2f376bfa3030"></a>

- `community_snapshots_pkey` · `PRIMARY KEY (contribution_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-c811392e6a994e0a"></a>

- `community_snapshots_preparation_id_not_null` · `NOT NULL preparation_id` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-9061e207a1d64606"></a>

- `community_snapshots_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-ed0f7ed1d928ce12"></a>

- `community_snapshots_source_id_not_null` · `NOT NULL source_id` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-3f44fc5686a2bcbf"></a>

- `community_snapshots_source_metadata_not_null` · `NOT NULL source_metadata` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-91d0541ef80dc9da"></a>

- `community_snapshots_submission_key_not_null` · `NOT NULL submission_key` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-b99e7fbcbd478b97"></a>

- `community_snapshots_submitted_at_not_null` · `NOT NULL submitted_at` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-999573bd27fb9b9f"></a>

- `community_snapshots_submitted_by_fkey` · `FOREIGN KEY (submitted_by) REFERENCES governance.actors(actor_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ad9875f58873b9b9"></a>

- `community_snapshots_submitted_by_not_null` · `NOT NULL submitted_by` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-1ae93e90f28ec70e"></a>

- `community_snapshots_values_not_null` · `NOT NULL "values"` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-376b57585db91351"></a>

- `community_snapshots_item` · `CREATE INDEX community_snapshots_item ON editorial.community_snapshots USING btree (item_id, submitted_at, contribution_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-373031e12462fa18"></a>

- `community_snapshots_item_version_id_key` · `CREATE UNIQUE INDEX community_snapshots_item_version_id_key ON editorial.community_snapshots USING btree (item_version_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-b02f7fe5ee7fe7bc"></a>

- `community_snapshots_pkey` · `CREATE UNIQUE INDEX community_snapshots_pkey ON editorial.community_snapshots USING btree (contribution_id)` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-3de667672b45ce78"></a>

- `interpretation_support` · `CREATE TRIGGER interpretation_support BEFORE INSERT ON editorial.community_snapshots FOR EACH ROW EXECUTE FUNCTION editorial.snapshot_interpretation_support()` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)
  - [`routine:editorial.snapshot_interpretation_support()`](editorial.md#obj-cf788a179b66caf3)

<a id="obj-ad4897acb8270362"></a>

- `snapshots_immutable` · `CREATE TRIGGER snapshots_immutable BEFORE DELETE OR UPDATE ON editorial.community_snapshots FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [019_community_submissions](../../../deploy/019_community_submissions.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a6dcb396c8d291fd"></a>

### table `editorial.community_source_requests`

**internal** · routine:editorial.register_community_source(jsonb,uuid) reads this object (inferred)

[016_community_sources](../../../deploy/016_community_sources.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `actor_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `request_digest` | `text` | no |  |
| `source_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-9b12adc8a2478eef"></a>

- `community_source_requests_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [016_community_sources](../../../deploy/016_community_sources.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-2e583768ab2a4448"></a>

- `community_source_requests_actor_id_not_null` · `NOT NULL actor_id` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-d04eca99cab020c1"></a>

- `community_source_requests_created_at_not_null` · `NOT NULL created_at` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-6802c0a539a193e3"></a>

- `community_source_requests_pkey` · `PRIMARY KEY (actor_id, request_key)` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-58ff302b8e627121"></a>

- `community_source_requests_request_digest_not_null` · `NOT NULL request_digest` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-c45617e6bbbdaf38"></a>

- `community_source_requests_request_key_not_null` · `NOT NULL request_key` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-9e619a5c3f0ce615"></a>

- `community_source_requests_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [016_community_sources](../../../deploy/016_community_sources.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-dfed073ce1d876c9"></a>

- `community_source_requests_source_id_not_null` · `NOT NULL source_id` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-04dfa7797fe1d41f"></a>

- `community_source_requests_pkey` · `CREATE UNIQUE INDEX community_source_requests_pkey ON editorial.community_source_requests USING btree (actor_id, request_key)` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-ed77388c3cc05383"></a>

- `community_source_requests_immutable` · `CREATE TRIGGER community_source_requests_immutable BEFORE DELETE OR UPDATE ON editorial.community_source_requests FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [016_community_sources](../../../deploy/016_community_sources.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-98c6e91fb5d87dcb"></a>

### table `editorial.contributions`

**active** · app read `app/backend/api/community/inbox.py:17` · app write `app/backend/api/community/inbox.py:80`

[011_editorial](../../../deploy/011_editorial.sql) → [019_community_submissions](../../../deploy/019_community_submissions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `contribution_id` | `uuid` | no | gen_random_uuid() |
| `kind` | `text` | no |  |
| `category` | `text` | yes |  |
| `service_id` | `uuid` | yes |  |
| `public_revision_id` | `uuid` | yes |  |
| `author_kind` | `text` | no | 'visitor'::text |
| `text` | `text` | yes |  |
| `contact` | `text` | yes |  |
| `state` | `text` | no | 'new'::text |
| `waiting_reason` | `text` | yes |  |
| `claimed_by` | `uuid` | yes |  |
| `outcome` | `text` | yes |  |
| `outcome_reason` | `text` | yes |  |
| `publication_id` | `uuid` | yes |  |
| `closed_by` | `uuid` | yes |  |
| `closed_at` | `timestamp with time zone` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `contact_deleted_at` | `timestamp with time zone` | yes |  |
| `text_deleted_at` | `timestamp with time zone` | yes |  |

<a id="obj-622343d8d95b1f7b"></a>

- `contributions_author_kind_check` · `CHECK ((author_kind = ANY (ARRAY['visitor'::text, 'reviewer'::text, 'sync'::text, 'community'::text])))` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-60e9edb33a0a4dff"></a>

- `contributions_author_kind_not_null` · `NOT NULL author_kind` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-efdf80a8af9470df"></a>

- `contributions_category_check` · `CHECK ((category = ANY (ARRAY['hours'::text, 'contacts'::text, 'address'::text, 'closed'::text, 'other'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-6db327683586efc8"></a>

- `contributions_check` · `CHECK (((kind = 'report'::text) = (category IS NOT NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-96f8b53a38f64ca6"></a>

- `contributions_check1` · `CHECK (((kind = 'new_service'::text) = (service_id IS NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-c1e37a3c380b7889"></a>

- `contributions_check3` · `CHECK (((state = 'waiting'::text) = (waiting_reason IS NOT NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-34a3db42243bdac0"></a>

- `contributions_check4` · `CHECK (((state = 'closed'::text) = ((outcome IS NOT NULL) AND (closed_at IS NOT NULL))))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-7825eba254d2c021"></a>

- `contributions_check5` · `CHECK (((outcome = 'published'::text) = (publication_id IS NOT NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-493a8b7fa2053054"></a>

- `contributions_check6` · `CHECK (((contact IS NULL) OR (contact_deleted_at IS NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-813e67d44b67c9a4"></a>

- `contributions_check7` · `CHECK (((text IS NULL) OR (text_deleted_at IS NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-ecccd1533359db10"></a>

- `contributions_claimed_by_fkey` · `FOREIGN KEY (claimed_by) REFERENCES governance.actors(actor_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-6aa8110ff9c25784"></a>

- `contributions_closed_by_fkey` · `FOREIGN KEY (closed_by) REFERENCES governance.actors(actor_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-a7dd0b95129f1655"></a>

- `contributions_contact_check` · `CHECK (((char_length(contact) >= 3) AND (char_length(contact) <= 200)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-073de3a89e40fcfa"></a>

- `contributions_contribution_id_not_null` · `NOT NULL contribution_id` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-82dfd88f3f5b15ed"></a>

- `contributions_created_at_not_null` · `NOT NULL created_at` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-edab7c570e114e6d"></a>

- `contributions_kind_check` · `CHECK ((kind = ANY (ARRAY['report'::text, 'still_valid'::text, 'new_service'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-b03370c81a2588f2"></a>

- `contributions_kind_not_null` · `NOT NULL kind` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-d713ccd3d45ab2df"></a>

- `contributions_outcome_check` · `CHECK ((outcome = ANY (ARRAY['published'::text, 'no_change'::text, 'rejected'::text, 'duplicate'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-7eeab3a48044eed4"></a>

- `contributions_outcome_reason_check` · `CHECK ((btrim(outcome_reason) <> ''::text))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-c9062f4e953365ad"></a>

- `contributions_pkey` · `PRIMARY KEY (contribution_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-391546d8818ee4ad"></a>

- `contributions_public_target` · `CHECK ((((service_id IS NULL) = (public_revision_id IS NULL)) OR ((author_kind = 'community'::text) AND (service_id IS NOT NULL) AND (public_revision_id IS NULL))))` · [019_community_submissions](../../../deploy/019_community_submissions.sql)

<a id="obj-4538f8d55eb10cc1"></a>

- `contributions_publication_id_fkey` · `FOREIGN KEY (publication_id) REFERENCES governance.publications(publication_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 0..1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-fe0e7df6e51778f3"></a>

- `contributions_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 0..1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-86d122f74395f207"></a>

- `contributions_state_check` · `CHECK ((state = ANY (ARRAY['new'::text, 'claimed'::text, 'waiting'::text, 'closed'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-7c8614e346e5bbe3"></a>

- `contributions_state_not_null` · `NOT NULL state` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-033fdf5cd32b1d55"></a>

- `contributions_text_check` · `CHECK (((char_length(text) >= 1) AND (char_length(text) <= 4000)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-dec95923329c263b"></a>

- `contributions_waiting_reason_check` · `CHECK ((waiting_reason = ANY (ARRAY['evidence'::text, 'submitter'::text, 'admin'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-dfa93a90ab280efe"></a>

- `contributions_closed` · `CREATE INDEX contributions_closed ON editorial.contributions USING btree (closed_at) WHERE (state = 'closed'::text)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-aeb25c1ce8601c0f"></a>

- `contributions_created` · `CREATE INDEX contributions_created ON editorial.contributions USING btree (created_at)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-e527d52e67fd80ea"></a>

- `contributions_open` · `CREATE INDEX contributions_open ON editorial.contributions USING btree (service_id) WHERE (state <> 'closed'::text)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-5815c279eca3bb4a"></a>

- `contributions_pkey` · `CREATE UNIQUE INDEX contributions_pkey ON editorial.contributions USING btree (contribution_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-cfa2a41d9f08d333"></a>

### table `editorial.current_ready`

**internal** · routine:preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid) reads this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `service_id` | `uuid` | no |  |
| `row_id` | `uuid` | no |  |
| `handoff_id` | `uuid` | no |  |

<a id="obj-e7ffc69536141eb0"></a>

- `current_ready_handoff_id_key` · `UNIQUE (handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-a5fd3e27059205b7"></a>

- `current_ready_handoff_id_not_null` · `NOT NULL handoff_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-b96b74e88d06aa9f"></a>

- `current_ready_handoff_id_service_id_row_id_fkey` · `FOREIGN KEY (handoff_id, service_id, row_id) REFERENCES editorial.ready_handoffs(handoff_id, service_id, row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..1 children to 1 parent · [`table:editorial.ready_handoffs`](editorial.md#obj-2862605003efa17c)

<a id="obj-26a35c8895f5674f"></a>

- `current_ready_pkey` · `PRIMARY KEY (service_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-4d5a8152ed9293d6"></a>

- `current_ready_row_id_key` · `UNIQUE (row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-4d1a4dc22ea82aa4"></a>

- `current_ready_row_id_not_null` · `NOT NULL row_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-46a90bb7e184ff41"></a>

- `current_ready_service_id_not_null` · `NOT NULL service_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-97badadabc7a7be7"></a>

- `current_ready_handoff_id_key` · `CREATE UNIQUE INDEX current_ready_handoff_id_key ON editorial.current_ready USING btree (handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-73d1cceaa748ce71"></a>

- `current_ready_pkey` · `CREATE UNIQUE INDEX current_ready_pkey ON editorial.current_ready USING btree (service_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-b5e9d23aa07f34ac"></a>

- `current_ready_row_id_key` · `CREATE UNIQUE INDEX current_ready_row_id_key ON editorial.current_ready USING btree (row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-b6aef9673de94d73"></a>

### table `editorial.events`

**active** · app write `app/backend/api/community/inbox.py:100`

[011_editorial](../../../deploy/011_editorial.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always |
| `contribution_id` | `uuid` | no |  |
| `actor_id` | `uuid` | yes |  |
| `action` | `text` | no |  |
| `details` | `jsonb` | no | '{}'::jsonb |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-7f055ab4d3e20530"></a>

- `events_action_check` · `CHECK ((action = ANY (ARRAY['submitted'::text, 'claimed'::text, 'released'::text, 'reassigned'::text, 'taken_over'::text, 'waiting'::text, 'resumed'::text, 'proposal_decided'::text, 'closed'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-6b4dff3accd89488"></a>

- `events_action_not_null` · `NOT NULL action` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-5eabfe86bce9f6d0"></a>

- `events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ef722cfdde2bf34f"></a>

- `events_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.contributions(contribution_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 1 parent · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

<a id="obj-e9444634f44f1ebe"></a>

- `events_contribution_id_not_null` · `NOT NULL contribution_id` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-7d7496f5a39c7e15"></a>

- `events_created_at_not_null` · `NOT NULL created_at` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-f3ef765ddfadfa09"></a>

- `events_details_not_null` · `NOT NULL details` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-62c7eb4abc86a6e3"></a>

- `events_event_id_not_null` · `NOT NULL event_id` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-7de6b9df58fc4634"></a>

- `events_pkey` · `PRIMARY KEY (event_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-33a0ee6f489288aa"></a>

- `events_contribution` · `CREATE INDEX events_contribution ON editorial.events USING btree (contribution_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-4c419306cf4adc38"></a>

- `events_pkey` · `CREATE UNIQUE INDEX events_pkey ON editorial.events USING btree (event_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-24c9e2fa9e4a4f80"></a>

### table `editorial.geographic_applications`

**internal** · routine:editorial.list_geographic_reviews(uuid,uuid,integer,integer) reads this object (inferred)

[091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `application_id` | `uuid` | no | gen_random_uuid() |
| `decision_id` | `uuid` | no |  |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `input_version_id` | `uuid` | no |  |
| `output_version_id` | `uuid` | no |  |
| `receipt` | `jsonb` | no |  |
| `geography` | `jsonb` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-7c658498444e8c4d"></a>

- `geographic_applications_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-8201639c3ebaafa8"></a>

- `geographic_applications_actor_id_not_null` · `NOT NULL actor_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-0b785495ea5d7ccd"></a>

- `geographic_applications_application_id_not_null` · `NOT NULL application_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-f618abb3d329ec09"></a>

- `geographic_applications_check` · `CHECK ((input_version_id <> output_version_id))` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-6d969e4502a331f8"></a>

- `geographic_applications_created_at_not_null` · `NOT NULL created_at` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-8dafafd91e8e4913"></a>

- `geographic_applications_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES editorial.geographic_decisions(decision_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)
  - 0..1 children to 1 parent · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

<a id="obj-4eb4bfaa3d678b12"></a>

- `geographic_applications_decision_id_key` · `UNIQUE (decision_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-b5e7ec6be6b25697"></a>

- `geographic_applications_decision_id_not_null` · `NOT NULL decision_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-6554fd83a2752bb5"></a>

- `geographic_applications_geography_not_null` · `NOT NULL geography` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-f8d84d7e13b6bda0"></a>

- `geographic_applications_input_version_id_not_null` · `NOT NULL input_version_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-735fa7f1d7140d92"></a>

- `geographic_applications_item_id_not_null` · `NOT NULL item_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-951002ff6be35d51"></a>

- `geographic_applications_output_version_id_key` · `UNIQUE (output_version_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-fc226bd63028ab9a"></a>

- `geographic_applications_output_version_id_not_null` · `NOT NULL output_version_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-7cf110658c20c81e"></a>

- `geographic_applications_pkey` · `PRIMARY KEY (application_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-ca4f3fb073ddd9e1"></a>

- `geographic_applications_preparation_id_not_null` · `NOT NULL preparation_id` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-d5bdf626e2f5341c"></a>

- `geographic_applications_receipt_not_null` · `NOT NULL receipt` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-554c14eb28c18937"></a>

- `geographic_applications_decision_id_key` · `CREATE UNIQUE INDEX geographic_applications_decision_id_key ON editorial.geographic_applications USING btree (decision_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-ceab00efe7188e7c"></a>

- `geographic_applications_item` · `CREATE INDEX geographic_applications_item ON editorial.geographic_applications USING btree (preparation_id, item_id, output_version_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-5b7652db1961da08"></a>

- `geographic_applications_output_version_id_key` · `CREATE UNIQUE INDEX geographic_applications_output_version_id_key ON editorial.geographic_applications USING btree (output_version_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-ff17c1ab7de25b2c"></a>

- `geographic_applications_pkey` · `CREATE UNIQUE INDEX geographic_applications_pkey ON editorial.geographic_applications USING btree (application_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-98fb12d5ad4cd993"></a>

- `geographic_applications_catalogue_revision` · `CREATE TRIGGER geographic_applications_catalogue_revision AFTER INSERT OR DELETE OR UPDATE OR TRUNCATE ON editorial.geographic_applications FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision()` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)
  - [`routine:editorial.advance_geographic_catalogue_revision()`](editorial.md#obj-4929d6ba04468714)

<a id="obj-31012ad408099289"></a>

- `geographic_applications_immutable` · `CREATE TRIGGER geographic_applications_immutable BEFORE DELETE OR UPDATE ON editorial.geographic_applications FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a96295b1b10cf256"></a>

### table `editorial.geographic_catalogue_clock`

**internal** · routine:editorial.advance_geographic_catalogue_revision() writes this object (inferred)

[094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `revision` | `uuid` | no | gen_random_uuid() |

<a id="obj-ed7f27e8b41b21b6"></a>

- `geographic_catalogue_clock_pkey` · `PRIMARY KEY (singleton)` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

<a id="obj-9bf4a7effdc58d4f"></a>

- `geographic_catalogue_clock_revision_not_null` · `NOT NULL revision` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

<a id="obj-e89f9f0fc5cc1e37"></a>

- `geographic_catalogue_clock_singleton_check` · `CHECK (singleton)` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

<a id="obj-273a3cc387f94180"></a>

- `geographic_catalogue_clock_singleton_not_null` · `NOT NULL singleton` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

<a id="obj-64ef51b1da51f74a"></a>

- `geographic_catalogue_clock_pkey` · `CREATE UNIQUE INDEX geographic_catalogue_clock_pkey ON editorial.geographic_catalogue_clock USING btree (singleton)` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)

<a id="obj-ade66c6b3660ffd7"></a>

### table `editorial.geographic_decisions`

**internal** · routine:editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) reads this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() |
| `review_id` | `uuid` | no |  |
| `action` | `text` | no |  |
| `scope` | `text` | no |  |
| `choice` | `jsonb` | no |  |
| `impact` | `jsonb` | no |  |
| `service_revision_id` | `uuid` | yes |  |
| `location_revision_id` | `uuid` | yes |  |
| `verification_id` | `uuid` | yes |  |
| `request_key` | `uuid` | no |  |
| `request_hash` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `activity_order` | `bigint` | yes | nextval('editorial.geographic_activity_order'::regclass) |

Uses (catalogue) · [`sequence:editorial.geographic_activity_order`](editorial.md#obj-f3041e5816e15779)

<a id="obj-daf733de9c398d88"></a>

- `geographic_decisions_action_check` · `CHECK ((action = ANY (ARRAY['adopt'::text, 'manual'::text, 'keep'::text, 'defer'::text, 'no_match'::text])))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-98a9bc526eab0dce"></a>

- `geographic_decisions_action_not_null` · `NOT NULL action` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-4e5566aea43576f9"></a>

- `geographic_decisions_activity_order_key` · `UNIQUE (activity_order)` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-c9ed539712b6b70f"></a>

- `geographic_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-002cfa2eaa3caa48"></a>

- `geographic_decisions_actor_id_not_null` · `NOT NULL actor_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-09f7055fdcdaa5f5"></a>

- `geographic_decisions_choice_not_null` · `NOT NULL choice` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-d91d8462e116a20c"></a>

- `geographic_decisions_created_at_not_null` · `NOT NULL created_at` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-233f0e044498d4ba"></a>

- `geographic_decisions_decision_id_not_null` · `NOT NULL decision_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-768fa0fee914f541"></a>

- `geographic_decisions_impact_not_null` · `NOT NULL impact` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-42740901731a1397"></a>

- `geographic_decisions_location_revision_id_fkey` · `FOREIGN KEY (location_revision_id) REFERENCES data.location_revisions(revision_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 0..1 parent · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-03c816c3f8455e84"></a>

- `geographic_decisions_pkey` · `PRIMARY KEY (decision_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-d1c3a97f63954f47"></a>

- `geographic_decisions_request_hash_not_null` · `NOT NULL request_hash` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-6cab79f32713e6ee"></a>

- `geographic_decisions_request_key_key` · `UNIQUE (request_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-aa74c7025680b21c"></a>

- `geographic_decisions_request_key_not_null` · `NOT NULL request_key` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-84983f8b48b43d7c"></a>

- `geographic_decisions_review_id_fkey` · `FOREIGN KEY (review_id) REFERENCES editorial.geographic_reviews(review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..1 children to 1 parent · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-0a964dd0f1177ecd"></a>

- `geographic_decisions_review_id_key` · `UNIQUE (review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-4044feb2ee17c798"></a>

- `geographic_decisions_review_id_not_null` · `NOT NULL review_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-168611a7915fdb8a"></a>

- `geographic_decisions_scope_check` · `CHECK ((scope = ANY (ARRAY['single'::text, 'shared'::text])))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-4f57b59d416ada23"></a>

- `geographic_decisions_scope_not_null` · `NOT NULL scope` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-c072ad09992124a6"></a>

- `geographic_decisions_service_revision_id_fkey` · `FOREIGN KEY (service_revision_id) REFERENCES data.service_revisions(revision_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 0..1 parent · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec)

<a id="obj-97b826e58e6a4d04"></a>

- `geographic_decisions_verification_id_fkey` · `FOREIGN KEY (verification_id) REFERENCES governance.verifications(verification_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 0..1 parent · [`table:governance.verifications`](governance.md#obj-64c229afa04133cd)

<a id="obj-ef9512c9906a50de"></a>

- `geographic_decisions_activity_order_key` · `CREATE UNIQUE INDEX geographic_decisions_activity_order_key ON editorial.geographic_decisions USING btree (activity_order)` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-dd4fb0b0a79eb493"></a>

- `geographic_decisions_location` · `CREATE INDEX geographic_decisions_location ON editorial.geographic_decisions USING btree (location_revision_id, created_at DESC)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-8c69d4bffd44f277"></a>

- `geographic_decisions_pkey` · `CREATE UNIQUE INDEX geographic_decisions_pkey ON editorial.geographic_decisions USING btree (decision_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-356c751a35f50f6b"></a>

- `geographic_decisions_request_key_key` · `CREATE UNIQUE INDEX geographic_decisions_request_key_key ON editorial.geographic_decisions USING btree (request_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-5fcdbe97bed01648"></a>

- `geographic_decisions_review_id_key` · `CREATE UNIQUE INDEX geographic_decisions_review_id_key ON editorial.geographic_decisions USING btree (review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-e23f45b64d790699"></a>

- `geographic_decisions_catalogue_revision` · `CREATE TRIGGER geographic_decisions_catalogue_revision AFTER INSERT OR DELETE OR UPDATE OR TRUNCATE ON editorial.geographic_decisions FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision()` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)
  - [`routine:editorial.advance_geographic_catalogue_revision()`](editorial.md#obj-4929d6ba04468714)

<a id="obj-9157efccad484da0"></a>

- `geographic_decisions_immutable` · `CREATE TRIGGER geographic_decisions_immutable BEFORE DELETE OR UPDATE ON editorial.geographic_decisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-1d89f3c3af410b2a"></a>

### table `editorial.geographic_observations`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) reads this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `observation_id` | `uuid` | no | gen_random_uuid() |
| `review_id` | `uuid` | no |  |
| `generation` | `integer` | no |  |
| `provider` | `text` | no |  |
| `stage` | `text` | no |  |
| `outcome` | `text` | no |  |
| `payload` | `jsonb` | no |  |
| `request_key` | `uuid` | no |  |
| `request_hash` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-1496cbfec450c181"></a>

- `geographic_observations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-206f60899bcf5249"></a>

- `geographic_observations_actor_id_not_null` · `NOT NULL actor_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-901a106918ef1cd2"></a>

- `geographic_observations_created_at_not_null` · `NOT NULL created_at` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-bda9fad38772d6f5"></a>

- `geographic_observations_generation_check` · `CHECK ((generation >= 0))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-83e1add005a41925"></a>

- `geographic_observations_generation_not_null` · `NOT NULL generation` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-77ef8d5478b12086"></a>

- `geographic_observations_observation_id_not_null` · `NOT NULL observation_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-6444b53557453cc5"></a>

- `geographic_observations_outcome_check` · `CHECK ((outcome = ANY (ARRAY['started'::text, 'succeeded'::text, 'no_match'::text, 'failed'::text, 'not_executed'::text, 'interrupted'::text])))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-1b2ddfd8eef6298d"></a>

- `geographic_observations_outcome_not_null` · `NOT NULL outcome` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-46a1c63ec9f869a4"></a>

- `geographic_observations_payload_not_null` · `NOT NULL payload` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-e3e7b1fe30b70a61"></a>

- `geographic_observations_pkey` · `PRIMARY KEY (observation_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-c0de6c98dacd3379"></a>

- `geographic_observations_provider_check` · `CHECK ((btrim(provider) <> ''::text))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-017786253cd101ed"></a>

- `geographic_observations_provider_not_null` · `NOT NULL provider` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-188d13bc7d3424a4"></a>

- `geographic_observations_request_hash_not_null` · `NOT NULL request_hash` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-46f29a2a1b11e1b2"></a>

- `geographic_observations_request_key_key` · `UNIQUE (request_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-7eb4119fd7bcb782"></a>

- `geographic_observations_request_key_not_null` · `NOT NULL request_key` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-c0e0062c028b3dc6"></a>

- `geographic_observations_review_id_fkey` · `FOREIGN KEY (review_id) REFERENCES editorial.geographic_reviews(review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 1 parent · [`table:editorial.geographic_reviews`](editorial.md#obj-e05820a8c81f84fb)

<a id="obj-6aa2d54ca9bff4ce"></a>

- `geographic_observations_review_id_generation_provider_stage_key` · `UNIQUE (review_id, generation, provider, stage)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-7fbc6b8a921fa1f1"></a>

- `geographic_observations_review_id_not_null` · `NOT NULL review_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-bf252fec4b04177e"></a>

- `geographic_observations_stage_check` · `CHECK ((stage = ANY (ARRAY['attempt'::text, 'complete'::text, 'interrupted'::text])))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-6d4fd8f604b260d7"></a>

- `geographic_observations_stage_not_null` · `NOT NULL stage` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-968cb518d700491d"></a>

- `geographic_observations_pkey` · `CREATE UNIQUE INDEX geographic_observations_pkey ON editorial.geographic_observations USING btree (observation_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-de65ccf06138739b"></a>

- `geographic_observations_request_key_key` · `CREATE UNIQUE INDEX geographic_observations_request_key_key ON editorial.geographic_observations USING btree (request_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-83562d2d436c919b"></a>

- `geographic_observations_review_id_generation_provider_stage_key` · `CREATE UNIQUE INDEX geographic_observations_review_id_generation_provider_stage_key ON editorial.geographic_observations USING btree (review_id, generation, provider, stage)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-82a8298b7191bc18"></a>

- `geographic_observations_immutable` · `CREATE TRIGGER geographic_observations_immutable BEFORE DELETE OR UPDATE ON editorial.geographic_observations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-e05820a8c81f84fb"></a>

### table `editorial.geographic_reviews`

**internal** · routine:editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) reads this object (inferred)

[090_geographic_reviews](../../../deploy/090_geographic_reviews.sql) → [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql) → [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql) → [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `review_id` | `uuid` | no | gen_random_uuid() |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `item_version_id` | `uuid` | no |  |
| `source_key` | `text` | yes |  |
| `service_id` | `uuid` | yes |  |
| `location_id` | `uuid` | yes |  |
| `expected_heads` | `jsonb` | no |  |
| `context` | `jsonb` | no |  |
| `question` | `jsonb` | no |  |
| `plan` | `jsonb` | no |  |
| `mode` | `text` | no |  |
| `request_key` | `uuid` | no |  |
| `request_hash` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `purpose` | `text` | no | 'legacy'::text |
| `activity_order` | `bigint` | yes | nextval('editorial.geographic_activity_order'::regclass) |
| `binding_id` | `uuid` | yes |  |
| `binding_version_id` | `uuid` | yes |  |
| `site_id` | `uuid` | yes |  |
| `site_version_id` | `uuid` | yes |  |

Uses (catalogue) · [`sequence:editorial.geographic_activity_order`](editorial.md#obj-f3041e5816e15779)

<a id="obj-70e5056bafa3fcff"></a>

- `geographic_reviews_activity_order_key` · `UNIQUE (activity_order)` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-74919a2e8cbe85a4"></a>

- `geographic_reviews_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-40661f643fa2e85b"></a>

- `geographic_reviews_actor_id_not_null` · `NOT NULL actor_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-41c042e8addf34cf"></a>

- `geographic_reviews_context_not_null` · `NOT NULL context` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-8f971b8b2f89d6c7"></a>

- `geographic_reviews_created_at_not_null` · `NOT NULL created_at` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-09c71a8d469b6b8a"></a>

- `geographic_reviews_expected_heads_not_null` · `NOT NULL expected_heads` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-9dae5c19f81f424b"></a>

- `geographic_reviews_item_id_not_null` · `NOT NULL item_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-11be3b0461cc3e63"></a>

- `geographic_reviews_item_version_id_not_null` · `NOT NULL item_version_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-c361215678ecc7a0"></a>

- `geographic_reviews_location_id_fkey` · `FOREIGN KEY (location_id) REFERENCES data.locations(entity_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 0..1 parent · [`table:data.locations`](data.md#obj-177aac8ba1b74225)

<a id="obj-471ce94c60ea6d3a"></a>

- `geographic_reviews_mode_check` · `CHECK ((mode = ANY (ARRAY['ordinary'::text, 'reexamine'::text, 'compare'::text])))` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-776c7a47fad5127d"></a>

- `geographic_reviews_mode_not_null` · `NOT NULL mode` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-2440f566d3e3c688"></a>

- `geographic_reviews_pkey` · `PRIMARY KEY (review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-873883ff0c9a4a54"></a>

- `geographic_reviews_plan_not_null` · `NOT NULL plan` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-da37f4fbf8c1ce36"></a>

- `geographic_reviews_preparation_id_not_null` · `NOT NULL preparation_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-f77fa4310d27cf73"></a>

- `geographic_reviews_purpose_check` · `CHECK ((purpose = ANY (ARRAY['legacy'::text, 'missing'::text, 'doubt'::text, 'comparison'::text, 'address_changed'::text])))` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-790c8221255fec0e"></a>

- `geographic_reviews_purpose_not_null` · `NOT NULL purpose` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-4a24acee95001112"></a>

- `geographic_reviews_question_not_null` · `NOT NULL question` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-6c46cc6142dece73"></a>

- `geographic_reviews_request_hash_not_null` · `NOT NULL request_hash` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-ea08d232f3f233f0"></a>

- `geographic_reviews_request_key_key` · `UNIQUE (request_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-acc9d9a6f808c8a0"></a>

- `geographic_reviews_request_key_not_null` · `NOT NULL request_key` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-36b5dbad5ecc805a"></a>

- `geographic_reviews_review_id_not_null` · `NOT NULL review_id` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-71926be4d16e1248"></a>

- `geographic_reviews_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 0..1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-7cd660dd73af4cc9"></a>

- `geographic_reviews_source_key_fkey` · `FOREIGN KEY (source_key) REFERENCES editorial.catalogue_cards(source_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364)

<a id="obj-7adef566f916ade9"></a>

- `geographic_site_target_complete` · `CHECK ((num_nonnulls(binding_id, binding_version_id, site_id, site_version_id) = ANY (ARRAY[0, 4])))` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-01f116c80e6ebc96"></a>

- `geographic_subject_kind` · `CHECK ((((service_id IS NOT NULL) AND (source_key IS NOT NULL)) OR ((service_id IS NULL) AND (source_key IS NULL) AND (location_id IS NULL) AND ((((context ->> 'target_kind'::text) = 'derived'::text) AND ((context -> 'canonical_write_allowed'::text) = 'false'::jsonb)) IS TRUE))))` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-aa8ed3c4a74e52ed"></a>

- `geographic_doubt_item` · `CREATE INDEX geographic_doubt_item ON editorial.geographic_reviews USING btree (preparation_id, item_id, activity_order) WHERE ((purpose = 'doubt'::text) AND (service_id IS NULL))` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-4fd56dec003d26ac"></a>

- `geographic_doubt_root` · `CREATE INDEX geographic_doubt_root ON editorial.geographic_reviews USING btree (service_id, location_id, activity_order) WHERE ((purpose = 'doubt'::text) AND (service_id IS NOT NULL))` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-c7618310c3ee543e"></a>

- `geographic_reviews_activity_order_key` · `CREATE UNIQUE INDEX geographic_reviews_activity_order_key ON editorial.geographic_reviews USING btree (activity_order)` · [092_geographic_reaffirmation](../../../deploy/092_geographic_reaffirmation.sql)

<a id="obj-4dcd77955e921780"></a>

- `geographic_reviews_binding` · `CREATE INDEX geographic_reviews_binding ON editorial.geographic_reviews USING btree (preparation_id, item_id, binding_id, activity_order) WHERE (binding_id IS NOT NULL)` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-a70a8e96a346a8cf"></a>

- `geographic_reviews_item` · `CREATE INDEX geographic_reviews_item ON editorial.geographic_reviews USING btree (preparation_id, item_id, created_at DESC, review_id)` · [091_geographic_item_reviews](../../../deploy/091_geographic_item_reviews.sql)

<a id="obj-833d488ef330ece2"></a>

- `geographic_reviews_pkey` · `CREATE UNIQUE INDEX geographic_reviews_pkey ON editorial.geographic_reviews USING btree (review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-0170d9c147f154a0"></a>

- `geographic_reviews_request_key_key` · `CREATE UNIQUE INDEX geographic_reviews_request_key_key ON editorial.geographic_reviews USING btree (request_key)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-607ebb9fca0fc573"></a>

- `geographic_reviews_subject` · `CREATE INDEX geographic_reviews_subject ON editorial.geographic_reviews USING btree (service_id, created_at DESC, review_id)` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)

<a id="obj-3864015d6dba802d"></a>

- `geographic_reviews_catalogue_revision` · `CREATE TRIGGER geographic_reviews_catalogue_revision AFTER INSERT OR DELETE OR UPDATE OR TRUNCATE ON editorial.geographic_reviews FOR EACH STATEMENT EXECUTE FUNCTION editorial.advance_geographic_catalogue_revision()` · [094_geographic_catalogue_revision](../../../deploy/094_geographic_catalogue_revision.sql)
  - [`routine:editorial.advance_geographic_catalogue_revision()`](editorial.md#obj-4929d6ba04468714)

<a id="obj-778074ca30066b3c"></a>

- `geographic_reviews_immutable` · `CREATE TRIGGER geographic_reviews_immutable BEFORE DELETE OR UPDATE ON editorial.geographic_reviews FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [090_geographic_reviews](../../../deploy/090_geographic_reviews.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-56e79c5d68e6d876"></a>

### table `editorial.geographic_site_receipts`

**internal** · routine:editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid) reads this object (inferred)

[095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `decision_id` | `uuid` | no |  |
| `receipt` | `jsonb` | no |  |
| `expected_impact` | `jsonb` | no |  |
| `geography` | `jsonb` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-76bba7390a93e5cb"></a>

- `geographic_site_receipts_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-61313ee4a6494fc8"></a>

- `geographic_site_receipts_actor_id_not_null` · `NOT NULL actor_id` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-3f4d06b4731a7895"></a>

- `geographic_site_receipts_created_at_not_null` · `NOT NULL created_at` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-4bc998a7fbbed40c"></a>

- `geographic_site_receipts_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES editorial.geographic_decisions(decision_id)` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)
  - 0..1 children to 1 parent · [`table:editorial.geographic_decisions`](editorial.md#obj-ade66c6b3660ffd7)

<a id="obj-075b2ec691d6f9de"></a>

- `geographic_site_receipts_decision_id_not_null` · `NOT NULL decision_id` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-8e1811c9300f2c41"></a>

- `geographic_site_receipts_expected_impact_check` · `CHECK ((jsonb_typeof(expected_impact) = 'object'::text))` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-5c2511bf7f6f4dd3"></a>

- `geographic_site_receipts_expected_impact_not_null` · `NOT NULL expected_impact` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-830dda7b926fbeab"></a>

- `geographic_site_receipts_geography_check` · `CHECK ((jsonb_typeof(geography) = 'object'::text))` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-48c382fbdf5e807c"></a>

- `geographic_site_receipts_geography_not_null` · `NOT NULL geography` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-3bcb72c7594151dc"></a>

- `geographic_site_receipts_pkey` · `PRIMARY KEY (decision_id)` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-324b0895f9335f35"></a>

- `geographic_site_receipts_receipt_check` · `CHECK (((jsonb_typeof(receipt) = 'object'::text) AND (jsonb_typeof((receipt -> 'affected'::text)) = 'array'::text)))` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-9377148c91040d7b"></a>

- `geographic_site_receipts_receipt_not_null` · `NOT NULL receipt` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-e2d87c23ac134106"></a>

- `geographic_site_receipts_pkey` · `CREATE UNIQUE INDEX geographic_site_receipts_pkey ON editorial.geographic_site_receipts USING btree (decision_id)` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)

<a id="obj-76bf6e8c17df3d43"></a>

- `geographic_site_receipts_immutable` · `CREATE TRIGGER geographic_site_receipts_immutable BEFORE DELETE OR UPDATE ON editorial.geographic_site_receipts FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [095_geographic_site_reviews](../../../deploy/095_geographic_site_reviews.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a99c60818bd80fa0"></a>

### table `editorial.handoff_reopenings`

**internal** · routine:editorial.list_ready_handoffs(integer,integer) reads this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `handoff_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `reopened_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-3b5ef096b2a7b4da"></a>

- `handoff_reopenings_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-2f93c16e4d0cd418"></a>

- `handoff_reopenings_actor_id_not_null` · `NOT NULL actor_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-df36903186147a37"></a>

- `handoff_reopenings_handoff_id_fkey` · `FOREIGN KEY (handoff_id) REFERENCES editorial.ready_handoffs(handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..1 children to 1 parent · [`table:editorial.ready_handoffs`](editorial.md#obj-2862605003efa17c)

<a id="obj-c2765105603e1ba3"></a>

- `handoff_reopenings_handoff_id_not_null` · `NOT NULL handoff_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-bfbefe124e298c3a"></a>

- `handoff_reopenings_pkey` · `PRIMARY KEY (handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-20403b2e8d9c961d"></a>

- `handoff_reopenings_reason_check` · `CHECK (((length(btrim(reason)) >= 1) AND (length(btrim(reason)) <= 1000)))` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-d01567fdbf059ebd"></a>

- `handoff_reopenings_reason_not_null` · `NOT NULL reason` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-e02197f40f4302a4"></a>

- `handoff_reopenings_reopened_at_not_null` · `NOT NULL reopened_at` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-23938302ea4a87ca"></a>

- `handoff_reopenings_pkey` · `CREATE UNIQUE INDEX handoff_reopenings_pkey ON editorial.handoff_reopenings USING btree (handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-bafdf760737d852b"></a>

- `reopenings_immutable` · `CREATE TRIGGER reopenings_immutable BEFORE DELETE OR UPDATE ON editorial.handoff_reopenings FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-50cf9b5c69956b08"></a>

### table `editorial.intake_settings`

**internal** · routine:editorial.stage_visitor_draft(text,uuid,jsonb,bytea,text) reads this object (inferred)

[011_editorial](../../../deploy/011_editorial.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `open` | `boolean` | no | true |
| `window_limit` | `integer` | no | 30 |
| `window_length` | `interval` | no | '00:10:00'::interval |
| `daily_limit` | `integer` | no | 300 |

<a id="obj-6867f2b8db92c7fb"></a>

- `intake_settings_daily_limit_check` · `CHECK ((daily_limit > 0))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-32ea3b6fe2094277"></a>

- `intake_settings_daily_limit_not_null` · `NOT NULL daily_limit` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-cf442bf7357e5db8"></a>

- `intake_settings_open_not_null` · `NOT NULL open` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-e0c6d1707e1b5f09"></a>

- `intake_settings_pkey` · `PRIMARY KEY (singleton)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-8b35d9a346b0f84b"></a>

- `intake_settings_singleton_check` · `CHECK (singleton)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-e07d3356d41822b8"></a>

- `intake_settings_singleton_not_null` · `NOT NULL singleton` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-fc5db629be443553"></a>

- `intake_settings_window_length_check` · `CHECK ((window_length > '00:00:00'::interval))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-b6ab1de7bb1ea7f4"></a>

- `intake_settings_window_length_not_null` · `NOT NULL window_length` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-2f4505545d3eb695"></a>

- `intake_settings_window_limit_check` · `CHECK ((window_limit > 0))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-0bfa71274004e72e"></a>

- `intake_settings_window_limit_not_null` · `NOT NULL window_limit` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-288866f9e39e72e1"></a>

- `intake_settings_pkey` · `CREATE UNIQUE INDEX intake_settings_pkey ON editorial.intake_settings USING btree (singleton)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-5daa0310b4dd600b"></a>

### table `editorial.library_intake_context`

**internal** · routine:editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb) reads this object (inferred)

[140_library_intake](../../../deploy/140_library_intake.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `transaction_id` | `xid8` | no |  |
| `preparation_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `mutation` | `boolean` | no |  |

<a id="obj-8d1667aa088c31b4"></a>

- `library_intake_context_mutation_not_null` · `NOT NULL mutation` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-862f426998f2f800"></a>

- `library_intake_context_pkey` · `PRIMARY KEY (transaction_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-a3372e67b447c93c"></a>

- `library_intake_context_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-f95e349ccc087362"></a>

- `library_intake_context_preparation_id_not_null` · `NOT NULL preparation_id` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-e0f52971d200a9d4"></a>

- `library_intake_context_transaction_id_not_null` · `NOT NULL transaction_id` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-613d4cc70e4c42e1"></a>

- `library_intake_context_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-5b6fa96369333f2f"></a>

- `library_intake_context_workspace_id_not_null` · `NOT NULL workspace_id` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-286bfdb5d41d2151"></a>

- `library_intake_context_pkey` · `CREATE UNIQUE INDEX library_intake_context_pkey ON editorial.library_intake_context USING btree (transaction_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-d788676d4bc072bf"></a>

### table `editorial.library_workspaces`

**internal** · routine:editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb) reads this object (inferred)

[140_library_intake](../../../deploy/140_library_intake.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `created_by` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-4cc38e7def06aec9"></a>

- `library_workspaces_created_at_not_null` · `NOT NULL created_at` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-b87066f8a880d69a"></a>

- `library_workspaces_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES governance.actors(actor_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ff21a4aa8f8e7df7"></a>

- `library_workspaces_created_by_not_null` · `NOT NULL created_by` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-6c07f464980d94d1"></a>

- `library_workspaces_pkey` · `PRIMARY KEY (preparation_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-db01915f110d6dc3"></a>

- `library_workspaces_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - 0..1 children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-25ce5f5028be7c66"></a>

- `library_workspaces_preparation_id_not_null` · `NOT NULL preparation_id` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-521573b1af5fd2e9"></a>

- `library_workspaces_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - 0..1 children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-2a6794cdbfbb06dd"></a>

- `library_workspaces_workspace_id_key` · `UNIQUE (workspace_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-53244a2a304e760f"></a>

- `library_workspaces_workspace_id_not_null` · `NOT NULL workspace_id` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-0aecf134a37ce066"></a>

- `library_workspaces_pkey` · `CREATE UNIQUE INDEX library_workspaces_pkey ON editorial.library_workspaces USING btree (preparation_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-c06a2b633f9825fd"></a>

- `library_workspaces_workspace_id_key` · `CREATE UNIQUE INDEX library_workspaces_workspace_id_key ON editorial.library_workspaces USING btree (workspace_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)

<a id="obj-6592170b3b3b96fc"></a>

### table `editorial.local_operator`

**active** · importer-dev write `sync/archive_backup.py:155`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `actor_id` | `uuid` | no |  |
| `database_role` | `name` | no |  |
| `epoch` | `bigint` | no | 1 |
| `instance_id` | `uuid` | yes |  |
| `configured_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-768b7db313111f00"></a>

- `local_operator_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - 0..1 children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-6bdbddc064137cdd"></a>

- `local_operator_actor_id_key` · `UNIQUE (actor_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-2b285aff7e17a6b2"></a>

- `local_operator_actor_id_not_null` · `NOT NULL actor_id` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-86d9c64139c8fced"></a>

- `local_operator_configured_at_not_null` · `NOT NULL configured_at` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-468d19f3c7f068c2"></a>

- `local_operator_database_role_not_null` · `NOT NULL database_role` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-e51ee70b58e1f910"></a>

- `local_operator_epoch_check` · `CHECK ((epoch > 0))` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-0bc0be1887548ffb"></a>

- `local_operator_epoch_not_null` · `NOT NULL epoch` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-2f60f26d370cb311"></a>

- `local_operator_pkey` · `PRIMARY KEY (singleton)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-c744fa1bdf7de616"></a>

- `local_operator_singleton_check` · `CHECK (singleton)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-e21b7bc553af9d6d"></a>

- `local_operator_singleton_not_null` · `NOT NULL singleton` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-1943f7357e3833a8"></a>

- `local_operator_actor_id_key` · `CREATE UNIQUE INDEX local_operator_actor_id_key ON editorial.local_operator USING btree (actor_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-2365a772bfb5df91"></a>

- `local_operator_pkey` · `CREATE UNIQUE INDEX local_operator_pkey ON editorial.local_operator USING btree (singleton)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-449d7bf08842d9d4"></a>

### table `editorial.local_request_context`

**active** · importer-dev write `sync/archive_backup.py:153`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `transaction_id` | `xid8` | no |  |
| `token_hash` | `text` | no |  |
| `purpose` | `text` | no |  |
| `preparation_id` | `uuid` | yes |  |
| `item_id` | `uuid` | yes |  |
| `mutation` | `boolean` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-bdd90106166b4da1"></a>

- `local_request_context_created_at_not_null` · `NOT NULL created_at` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-935957760f356141"></a>

- `local_request_context_mutation_not_null` · `NOT NULL mutation` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-d9b697d4520c1360"></a>

- `local_request_context_pkey` · `PRIMARY KEY (transaction_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-bec682893429304d"></a>

- `local_request_context_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-018981cb122dad1e"></a>

- `local_request_context_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-c950fbafac76b20d"></a>

- `local_request_context_purpose_check` · `CHECK ((purpose = ANY (ARRAY['library'::text, 'geography'::text, 'catalogue'::text])))` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-b06656bc2d940f25"></a>

- `local_request_context_purpose_not_null` · `NOT NULL purpose` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-39858a2380205459"></a>

- `local_request_context_token_hash_fkey` · `FOREIGN KEY (token_hash) REFERENCES editorial.local_sessions(token_hash)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - 0..many children to 1 parent · [`table:editorial.local_sessions`](editorial.md#obj-ea2e5133f3fdb3b2)

<a id="obj-3a1a5021d2e68366"></a>

- `local_request_context_token_hash_not_null` · `NOT NULL token_hash` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-8dcd65172d0b9b8c"></a>

- `local_request_context_transaction_id_not_null` · `NOT NULL transaction_id` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-08f130a02310d3d9"></a>

- `local_request_context_age` · `CREATE INDEX local_request_context_age ON editorial.local_request_context USING btree (created_at)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-dd43ba9d37981832"></a>

- `local_request_context_pkey` · `CREATE UNIQUE INDEX local_request_context_pkey ON editorial.local_request_context USING btree (transaction_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-ea2e5133f3fdb3b2"></a>

### table `editorial.local_sessions`

**active** · importer-dev write `sync/archive_backup.py:154`

[101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `token_hash` | `text` | no |  |
| `instance_id` | `uuid` | no |  |
| `epoch` | `bigint` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '08:00:00'::interval) |

<a id="obj-83660771d648a24c"></a>

- `local_sessions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-039059d8a12f57d8"></a>

- `local_sessions_actor_id_not_null` · `NOT NULL actor_id` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-2979a4cca65667a5"></a>

- `local_sessions_created_at_not_null` · `NOT NULL created_at` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-da2affbf0662b2bc"></a>

- `local_sessions_epoch_not_null` · `NOT NULL epoch` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-ffb36ac4ef37b5cd"></a>

- `local_sessions_expires_at_not_null` · `NOT NULL expires_at` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-22ee05b0694b66ee"></a>

- `local_sessions_instance_id_not_null` · `NOT NULL instance_id` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-5997a303e402671b"></a>

- `local_sessions_pkey` · `PRIMARY KEY (token_hash)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-00f5ed5e105ab3b5"></a>

- `local_sessions_token_hash_check` · `CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-1316998bd9f91ee9"></a>

- `local_sessions_token_hash_not_null` · `NOT NULL token_hash` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-879a66f4da0df8b1"></a>

- `local_sessions_pkey` · `CREATE UNIQUE INDEX local_sessions_pkey ON editorial.local_sessions USING btree (token_hash)` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)

<a id="obj-d2398ccd9f1539ec"></a>

### table `editorial.offering_citations`

**internal** · routine:editorial.catalogue_field_evidence(text,uuid,uuid,uuid,uuid,jsonb,text,text) reads this object (inferred)

[042_offering_facts](../../../deploy/042_offering_facts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `citation_id` | `uuid` | no | gen_random_uuid() |
| `service_id` | `uuid` | no |  |
| `source_id` | `uuid` | no |  |
| `edition_id` | `uuid` | no |  |
| `locator_id` | `uuid` | no |  |
| `start_char` | `integer` | no |  |
| `end_char` | `integer` | no |  |
| `attribution` | `text` | no |  |
| `excerpt` | `text` | yes |  |
| `disclosure_reason` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-5e2e28f41bfa97d5"></a>

- `offering_citations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-7473ffe48c00cfcb"></a>

- `offering_citations_actor_id_not_null` · `NOT NULL actor_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-1cbd8df918c5306b"></a>

- `offering_citations_attribution_not_null` · `NOT NULL attribution` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-1f13396421206af5"></a>

- `offering_citations_check` · `CHECK (((start_char >= 0) AND (end_char > start_char) AND ((end_char - start_char) <= 1000)))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-a5392750365ba9f5"></a>

- `offering_citations_citation_id_not_null` · `NOT NULL citation_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-4e832a224c8d9f9b"></a>

- `offering_citations_citation_id_service_id_key` · `UNIQUE (citation_id, service_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-5aa541e33b616b00"></a>

- `offering_citations_created_at_not_null` · `NOT NULL created_at` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-b9d4c9e016934f2d"></a>

- `offering_citations_disclosure_reason_check` · `CHECK (((length(btrim(disclosure_reason)) >= 1) AND (length(btrim(disclosure_reason)) <= 1000)))` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-9809690f539073dd"></a>

- `offering_citations_disclosure_reason_not_null` · `NOT NULL disclosure_reason` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-49a3923b238c2627"></a>

- `offering_citations_edition_id_not_null` · `NOT NULL edition_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-4680632239bedd0c"></a>

- `offering_citations_end_char_not_null` · `NOT NULL end_char` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-c1de88f1ce0c103d"></a>

- `offering_citations_locator_id_not_null` · `NOT NULL locator_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-7f183966da03e466"></a>

- `offering_citations_pkey` · `PRIMARY KEY (citation_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-e1825e0201e5a0cf"></a>

- `offering_citations_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-137d26a1a4fc16d6"></a>

- `offering_citations_service_id_not_null` · `NOT NULL service_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-c7157c24d314e7a7"></a>

- `offering_citations_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-c0e4a3f27ce05ee3"></a>

- `offering_citations_source_id_not_null` · `NOT NULL source_id` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-07388b0c05bd0d58"></a>

- `offering_citations_start_char_not_null` · `NOT NULL start_char` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-2bf33954884b3b3a"></a>

- `offering_citations_citation_id_service_id_key` · `CREATE UNIQUE INDEX offering_citations_citation_id_service_id_key ON editorial.offering_citations USING btree (citation_id, service_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-2e1141be2b173c1d"></a>

- `offering_citations_pkey` · `CREATE UNIQUE INDEX offering_citations_pkey ON editorial.offering_citations USING btree (citation_id)` · [042_offering_facts](../../../deploy/042_offering_facts.sql)

<a id="obj-8b1c9b5373d16bac"></a>

- `offering_citations_immutable` · `CREATE TRIGGER offering_citations_immutable BEFORE DELETE OR UPDATE ON editorial.offering_citations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-46472f0061557681"></a>

### table `editorial.preparation_derivation_inputs`

**internal** · routine:editorial.confirm_preparation_union(uuid,text,uuid) reads this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `attempt_id` | `uuid` | no |  |
| `parent_preparation_id` | `uuid` | no |  |
| `parent_item_id` | `uuid` | no |  |
| `parent_version_id` | `uuid` | no |  |
| `base_source_key` | `text` | no |  |
| `base_revision_id` | `uuid` | no |  |
| `canonical_target_id` | `uuid` | yes |  |
| `payload` | `jsonb` | no |  |

<a id="obj-53b4e2085142a5f1"></a>

- `preparation_derivation_inputs_attempt_id_fkey` · `FOREIGN KEY (attempt_id) REFERENCES editorial.preparation_derivations(attempt_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

<a id="obj-7dc996048bf27e01"></a>

- `preparation_derivation_inputs_attempt_id_not_null` · `NOT NULL attempt_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-3328320371681e46"></a>

- `preparation_derivation_inputs_base_revision_id_not_null` · `NOT NULL base_revision_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-11ab155eda949307"></a>

- `preparation_derivation_inputs_base_source_key_base_revisio_fkey` · `FOREIGN KEY (base_source_key, base_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-94b7244de2ddea41"></a>

- `preparation_derivation_inputs_base_source_key_not_null` · `NOT NULL base_source_key` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-7cc4abf833b3b000"></a>

- `preparation_derivation_inputs_canonical_target_id_fkey` · `FOREIGN KEY (canonical_target_id) REFERENCES data.services(entity_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 0..1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-07bc301f2b9cef8c"></a>

- `preparation_derivation_inputs_parent_item_id_not_null` · `NOT NULL parent_item_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-f8d01e785cb2c581"></a>

- `preparation_derivation_inputs_parent_preparation_id_not_null` · `NOT NULL parent_preparation_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-6103576497dda12c"></a>

- `preparation_derivation_inputs_parent_preparation_id_parent_fkey` · `FOREIGN KEY (parent_preparation_id, parent_item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-c51135a3f9ed0416"></a>

- `preparation_derivation_inputs_parent_version_id_not_null` · `NOT NULL parent_version_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-4269edbc16170756"></a>

- `preparation_derivation_inputs_payload_check` · `CHECK ((jsonb_typeof(payload) = 'object'::text))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-fc95b4ef465fe479"></a>

- `preparation_derivation_inputs_payload_not_null` · `NOT NULL payload` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-9630a05281c55935"></a>

- `preparation_derivation_inputs_pkey` · `PRIMARY KEY (attempt_id, parent_item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-edc1eb67ecd21e0e"></a>

- `preparation_derivation_inputs_pkey` · `CREATE UNIQUE INDEX preparation_derivation_inputs_pkey ON editorial.preparation_derivation_inputs USING btree (attempt_id, parent_item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-ae1cb92d59c0d69c"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_derivation_inputs FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-d1920c307c99abb2"></a>

### table `editorial.preparation_derivations`

**internal** · routine:editorial.confirm_preparation_union(uuid,text,uuid) reads this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `attempt_id` | `uuid` | no | gen_random_uuid() |
| `actor_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `fingerprint` | `text` | no |  |
| `title` | `text` | no |  |
| `parents` | `jsonb` | no |  |
| `compatibility` | `jsonb` | no |  |
| `child_id` | `uuid` | no | gen_random_uuid() |
| `state` | `text` | no | 'prepared'::text |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `completed_at` | `timestamp with time zone` | yes |  |

<a id="obj-b2b4cbda7fbabb61"></a>

- `preparation_derivations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-5f031c0409af7ab4"></a>

- `preparation_derivations_actor_id_not_null` · `NOT NULL actor_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-191739bb5f289e74"></a>

- `preparation_derivations_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-497c0b285bc7e23b"></a>

- `preparation_derivations_attempt_id_not_null` · `NOT NULL attempt_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-90476469c3fc17a5"></a>

- `preparation_derivations_child_id_key` · `UNIQUE (child_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-d2b110e873c21731"></a>

- `preparation_derivations_child_id_not_null` · `NOT NULL child_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-120a67d4e4d47689"></a>

- `preparation_derivations_compatibility_not_null` · `NOT NULL compatibility` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-c1af3fd023c8dcd3"></a>

- `preparation_derivations_created_at_not_null` · `NOT NULL created_at` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-5a8a64d35593239a"></a>

- `preparation_derivations_fingerprint_not_null` · `NOT NULL fingerprint` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-83873ce2c34aee69"></a>

- `preparation_derivations_parents_not_null` · `NOT NULL parents` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-9537a26d2f4b130b"></a>

- `preparation_derivations_pkey` · `PRIMARY KEY (attempt_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-14229bfc1813e42b"></a>

- `preparation_derivations_request_key_not_null` · `NOT NULL request_key` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-7dfe7327ab90d766"></a>

- `preparation_derivations_state_check` · `CHECK ((state = ANY (ARRAY['prepared'::text, 'committed'::text])))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-de1a2dee0d20f3b2"></a>

- `preparation_derivations_state_not_null` · `NOT NULL state` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-17b60950ee38ab1e"></a>

- `preparation_derivations_title_not_null` · `NOT NULL title` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-dc46c5624d315edc"></a>

- `preparation_derivations_actor_id_request_key_key` · `CREATE UNIQUE INDEX preparation_derivations_actor_id_request_key_key ON editorial.preparation_derivations USING btree (actor_id, request_key)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-1867d00e61a09652"></a>

- `preparation_derivations_child_id_key` · `CREATE UNIQUE INDEX preparation_derivations_child_id_key ON editorial.preparation_derivations USING btree (child_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-9c8a567e2a9a329b"></a>

- `preparation_derivations_pkey` · `CREATE UNIQUE INDEX preparation_derivations_pkey ON editorial.preparation_derivations USING btree (attempt_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-5bd89848dfd11920"></a>

- `derivation_identity` · `CREATE TRIGGER derivation_identity BEFORE DELETE OR UPDATE ON editorial.preparation_derivations FOR EACH ROW EXECUTE FUNCTION editorial.derivation_identity_guard()` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - [`routine:editorial.derivation_identity_guard()`](editorial.md#obj-14a0456c444f4d8f)

<a id="obj-e2cd71d18733a918"></a>

### table `editorial.preparation_identity_decisions`

**internal** · routine:editorial.read_preparation_item_lineage(uuid,uuid,uuid) reads this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() |
| `preparation_id` | `uuid` | no |  |
| `kept_item` | `uuid` | no |  |
| `retired_item` | `uuid` | no |  |
| `kept_version` | `uuid` | no |  |
| `retired_version` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `canonical_identity_resolved` | `boolean` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-a1ec5f597ea3e87f"></a>

- `preparation_identity_decisi_canonical_identity_resolve_not_null` · `NOT NULL canonical_identity_resolved` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-7e66cc9568c9ea0c"></a>

- `preparation_identity_decision_retired_version_retired_item_fkey` · `FOREIGN KEY (retired_version, retired_item) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-ee77b448c8b9b3ea"></a>

- `preparation_identity_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-8fc285a61c7e2eb6"></a>

- `preparation_identity_decisions_actor_id_not_null` · `NOT NULL actor_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-937de3aac14c75d3"></a>

- `preparation_identity_decisions_check` · `CHECK ((kept_item <> retired_item))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-f7555e37a92b4e8f"></a>

- `preparation_identity_decisions_created_at_not_null` · `NOT NULL created_at` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-4a117d502a488e8d"></a>

- `preparation_identity_decisions_decision_id_not_null` · `NOT NULL decision_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-bc3d2e08472f97f0"></a>

- `preparation_identity_decisions_kept_item_not_null` · `NOT NULL kept_item` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-2388899a173f90fc"></a>

- `preparation_identity_decisions_kept_version_kept_item_fkey` · `FOREIGN KEY (kept_version, kept_item) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-1ea6e53b3d4d968a"></a>

- `preparation_identity_decisions_kept_version_not_null` · `NOT NULL kept_version` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-89b8b6118d3578d6"></a>

- `preparation_identity_decisions_pkey` · `PRIMARY KEY (decision_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-653bd65c3ec96c6d"></a>

- `preparation_identity_decisions_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-09c2c4348ab8f084"></a>

- `preparation_identity_decisions_preparation_id_kept_item_fkey` · `FOREIGN KEY (preparation_id, kept_item) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-70912c997f5a076e"></a>

- `preparation_identity_decisions_preparation_id_not_null` · `NOT NULL preparation_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-d518401a287f6fdf"></a>

- `preparation_identity_decisions_preparation_id_retired_item_fkey` · `FOREIGN KEY (preparation_id, retired_item) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-c075502210ea13dc"></a>

- `preparation_identity_decisions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-6bbbb7f4f2eb2706"></a>

- `preparation_identity_decisions_reason_not_null` · `NOT NULL reason` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-3d618f152b8238ed"></a>

- `preparation_identity_decisions_retired_item_not_null` · `NOT NULL retired_item` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-0e68f1b4da157f8d"></a>

- `preparation_identity_decisions_retired_version_not_null` · `NOT NULL retired_version` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-ae102dc01047a84e"></a>

- `preparation_identity_decisions_pkey` · `CREATE UNIQUE INDEX preparation_identity_decisions_pkey ON editorial.preparation_identity_decisions USING btree (decision_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-02a652ddb05d82af"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_identity_decisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-c1500b94546928fb"></a>

### table `editorial.preparation_item_origins`

**internal** · routine:editorial.confirm_preparation_union(uuid,text,uuid) writes this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `item_id` | `uuid` | no |  |
| `parent_preparation_id` | `uuid` | no |  |
| `parent_item_id` | `uuid` | no |  |
| `parent_version_id` | `uuid` | no |  |
| `base_source_key` | `text` | no |  |
| `base_revision_id` | `uuid` | no |  |
| `attempt_id` | `uuid` | no |  |

<a id="obj-3c12193442dda1cb"></a>

- `preparation_item_origins_attempt_id_fkey` · `FOREIGN KEY (attempt_id) REFERENCES editorial.preparation_derivations(attempt_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

<a id="obj-6a8056bbd2e21a64"></a>

- `preparation_item_origins_attempt_id_not_null` · `NOT NULL attempt_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-361685258405bb59"></a>

- `preparation_item_origins_base_revision_id_not_null` · `NOT NULL base_revision_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-300f46d417ba5d6f"></a>

- `preparation_item_origins_base_source_key_base_revision_id_fkey` · `FOREIGN KEY (base_source_key, base_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-f007a5f8345d7d85"></a>

- `preparation_item_origins_base_source_key_not_null` · `NOT NULL base_source_key` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-459f049962071624"></a>

- `preparation_item_origins_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES editorial.preparation_members(item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..1 children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-ea6a2253f335c933"></a>

- `preparation_item_origins_item_id_not_null` · `NOT NULL item_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-351bbc9b3ab50892"></a>

- `preparation_item_origins_parent_item_id_not_null` · `NOT NULL parent_item_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-ceb6a6a36f0b7038"></a>

- `preparation_item_origins_parent_preparation_id_not_null` · `NOT NULL parent_preparation_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-964984068b294a3d"></a>

- `preparation_item_origins_parent_preparation_id_parent_item_fkey` · `FOREIGN KEY (parent_preparation_id, parent_item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-80952a68a34462ac"></a>

- `preparation_item_origins_parent_version_id_not_null` · `NOT NULL parent_version_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-1d40f5eed68a3533"></a>

- `preparation_item_origins_pkey` · `PRIMARY KEY (item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-ecad5ebddd83178d"></a>

- `preparation_item_origins_pkey` · `CREATE UNIQUE INDEX preparation_item_origins_pkey ON editorial.preparation_item_origins USING btree (item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-531de40fdfb81849"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_item_origins FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-7ea6dcb3e788dc48"></a>

### table `editorial.preparation_library`

**active** · app read `app/backend/api/community/history.py:35` · importer-dev read `sync/library.py:154`

[100_preparation_library](../../../deploy/100_preparation_library.sql) → [140_library_intake](../../../deploy/140_library_intake.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `preparation_id` | `uuid` | no | gen_random_uuid() |
| `owner_actor_id` | `uuid` | no |  |
| `title` | `text` | no |  |
| `state` | `text` | no |  |
| `binding_kind` | `text` | no |  |
| `binding_ref` | `text` | no |  |
| `archive_ref` | `text` | yes |  |
| `archive_digest` | `text` | yes |  |
| `metadata` | `jsonb` | no | '{}'::jsonb |
| `metadata_revision` | `bigint` | no | 1 |
| `active_archive` | `text` | yes |  |
| `active_run` | `text` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `updated_at` | `timestamp with time zone` | no | clock_timestamp() |
| `created_by` | `uuid` | yes |  |

<a id="obj-5a474d994783a260"></a>

- `preparation_library_active_archive_fkey` · `FOREIGN KEY (active_archive) REFERENCES editorial.catalogue_archives(archive)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2)

<a id="obj-21af189037330e46"></a>

- `preparation_library_archive_ref_fkey` · `FOREIGN KEY (archive_ref) REFERENCES editorial.catalogue_archives(archive)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_archives`](editorial.md#obj-1fd935ca0c9596d2)

<a id="obj-bbda5c08f1ea9a0d"></a>

- `preparation_library_binding_kind_binding_ref_key` · `UNIQUE (binding_kind, binding_ref)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-433649cc757846ce"></a>

- `preparation_library_binding_kind_check` · `CHECK ((binding_kind = ANY (ARRAY['cm_catalogue'::text, 'recovered_archive'::text, 'derived'::text])))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-eb0679f956ad0c9c"></a>

- `preparation_library_binding_kind_not_null` · `NOT NULL binding_kind` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-f0a839caab46e629"></a>

- `preparation_library_binding_ref_check` · `CHECK (((length(binding_ref) >= 1) AND (length(binding_ref) <= 512)))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-683615a535a319b6"></a>

- `preparation_library_binding_ref_not_null` · `NOT NULL binding_ref` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-00482d8d12d911f6"></a>

- `preparation_library_check` · `CHECK (((binding_kind = 'recovered_archive'::text) = (archive_ref IS NOT NULL)))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-a1a6a6e1a6266e96"></a>

- `preparation_library_check1` · `CHECK (((archive_ref IS NULL) = (archive_digest IS NULL)))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-235b22a5f5e16c91"></a>

- `preparation_library_check2` · `CHECK (((binding_kind <> 'recovered_archive'::text) OR (state = 'archived'::text)))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-e625d63fe55c2b67"></a>

- `preparation_library_check3` · `CHECK (((active_archive IS NULL) = (active_run IS NULL)))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-bc21af9827d7e315"></a>

- `preparation_library_created_at_not_null` · `NOT NULL created_at` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-89bc7e592db791aa"></a>

- `preparation_library_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES governance.actors(actor_id)` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-624ecd7760bbd683"></a>

- `preparation_library_metadata_check` · `CHECK ((jsonb_typeof(metadata) = 'object'::text))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-f3e76975b03ec440"></a>

- `preparation_library_metadata_not_null` · `NOT NULL metadata` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-e054b117c37cfe51"></a>

- `preparation_library_metadata_revision_check` · `CHECK ((metadata_revision > 0))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-833732a009644b18"></a>

- `preparation_library_metadata_revision_not_null` · `NOT NULL metadata_revision` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-9a62cfbd60855216"></a>

- `preparation_library_owner_actor_id_fkey` · `FOREIGN KEY (owner_actor_id) REFERENCES governance.actors(actor_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-73218ef037ef3960"></a>

- `preparation_library_owner_actor_id_not_null` · `NOT NULL owner_actor_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-43c67ac4d7e38490"></a>

- `preparation_library_pkey` · `PRIMARY KEY (preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-e7582437e8db9863"></a>

- `preparation_library_preparation_id_not_null` · `NOT NULL preparation_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-026af6e9fc3f1c3b"></a>

- `preparation_library_state_check` · `CHECK ((state = ANY (ARRAY['working'::text, 'archived'::text])))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-46f556c236891e1e"></a>

- `preparation_library_state_not_null` · `NOT NULL state` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-7e92e1172f054e5d"></a>

- `preparation_library_title_check` · `CHECK (((length(btrim(title)) >= 1) AND (length(btrim(title)) <= 200)))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-3bd4424a3068a346"></a>

- `preparation_library_title_not_null` · `NOT NULL title` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-a413b8bf2cb95cdb"></a>

- `preparation_library_updated_at_not_null` · `NOT NULL updated_at` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-e13052f4880708ed"></a>

- `preparation_library_binding_kind_binding_ref_key` · `CREATE UNIQUE INDEX preparation_library_binding_kind_binding_ref_key ON editorial.preparation_library USING btree (binding_kind, binding_ref)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-2181eb3a6cc83f33"></a>

- `preparation_library_owner` · `CREATE INDEX preparation_library_owner ON editorial.preparation_library USING btree (owner_actor_id, preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-0b69e08543550536"></a>

- `preparation_library_pkey` · `CREATE UNIQUE INDEX preparation_library_pkey ON editorial.preparation_library USING btree (preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-5aecdc560450837e"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.preparation_library FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('metadata')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-e7f136fe0451f581"></a>

- `library_creator` · `CREATE TRIGGER library_creator BEFORE INSERT ON editorial.preparation_library FOR EACH ROW EXECUTE FUNCTION editorial.library_creator()` · [140_library_intake](../../../deploy/140_library_intake.sql)
  - [`routine:editorial.library_creator()`](editorial.md#obj-30d6700bce2cc5f2)

<a id="obj-a68a98bbea201103"></a>

- `preparation_library_identity` · `CREATE TRIGGER preparation_library_identity BEFORE UPDATE ON editorial.preparation_library FOR EACH ROW EXECUTE FUNCTION editorial.library_identity_guard()` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - [`routine:editorial.library_identity_guard()`](editorial.md#obj-c7d0191b5afd3bc5)

<a id="obj-155f542727e2f302"></a>

### table `editorial.preparation_library_grants`

**active** · importer-dev write `sync/archive_backup.py:114`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `capability` | `text` | no |  |
| `granted_by` | `uuid` | no |  |
| `granted_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-de42766a25ec0afd"></a>

- `preparation_library_grants_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-c14e56ccf37bddde"></a>

- `preparation_library_grants_actor_id_not_null` · `NOT NULL actor_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-36bfc0639892d61e"></a>

- `preparation_library_grants_capability_check` · `CHECK ((capability = ANY (ARRAY['read'::text, 'edit'::text, 'merge'::text, 'moderate'::text, 'publish'::text, 'restore'::text])))` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-5c10653eeaf58374"></a>

- `preparation_library_grants_capability_not_null` · `NOT NULL capability` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-7af525eca31707bd"></a>

- `preparation_library_grants_granted_at_not_null` · `NOT NULL granted_at` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-038874485906d88b"></a>

- `preparation_library_grants_granted_by_fkey` · `FOREIGN KEY (granted_by) REFERENCES governance.actors(actor_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-29d77f021ecc7bd5"></a>

- `preparation_library_grants_granted_by_not_null` · `NOT NULL granted_by` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-eb172816bf6cbf18"></a>

- `preparation_library_grants_pkey` · `PRIMARY KEY (preparation_id, actor_id, capability)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-73cca3b6916e7ade"></a>

- `preparation_library_grants_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-af12ca8759c2fca3"></a>

- `preparation_library_grants_preparation_id_not_null` · `NOT NULL preparation_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-d6edc5443e350d72"></a>

- `preparation_library_grants_actor` · `CREATE INDEX preparation_library_grants_actor ON editorial.preparation_library_grants USING btree (actor_id, preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-762aca2debeacbbc"></a>

- `preparation_library_grants_pkey` · `CREATE UNIQUE INDEX preparation_library_grants_pkey ON editorial.preparation_library_grants USING btree (preparation_id, actor_id, capability)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-4819522dd84ce8c2"></a>

- `archive_grant_revocation` · `CREATE TRIGGER archive_grant_revocation AFTER DELETE ON editorial.preparation_library_grants FOR EACH ROW EXECUTE FUNCTION evidence_archive.registry_event()` · [133_archive_backups](../../../deploy/133_archive_backups.sql)
  - [`routine:evidence_archive.registry_event()`](evidence_archive.md#obj-f70625af6c216cf7)

<a id="obj-17b1dcafb41264e5"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.preparation_library_grants FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('metadata')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-160078ccaa679cd8"></a>

- `local_library_epoch` · `CREATE TRIGGER local_library_epoch AFTER INSERT OR DELETE OR UPDATE ON editorial.preparation_library_grants FOR EACH ROW EXECUTE FUNCTION editorial.invalidate_local_epoch()` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - [`routine:editorial.invalidate_local_epoch()`](editorial.md#obj-2784e77cdefa3bbf)

<a id="obj-db2c6bba60622372"></a>

### table `editorial.preparation_library_requests`

**internal** · routine:editorial.library_receipt(uuid,text,jsonb,uuid,jsonb) writes this object (inferred)

[100_preparation_library](../../../deploy/100_preparation_library.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `actor_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `preparation_id` | `uuid` | no |  |
| `operation` | `text` | no |  |
| `fingerprint` | `text` | no |  |
| `result` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-227d3c1682d9c1bd"></a>

- `preparation_library_requests_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-3332896d99c7dfea"></a>

- `preparation_library_requests_actor_id_not_null` · `NOT NULL actor_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-999e80e96a023701"></a>

- `preparation_library_requests_created_at_not_null` · `NOT NULL created_at` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-93fb4098bd7c72b0"></a>

- `preparation_library_requests_fingerprint_not_null` · `NOT NULL fingerprint` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-8eb4c63e85cb8f9f"></a>

- `preparation_library_requests_operation_not_null` · `NOT NULL operation` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-b25d7ad90d2e4588"></a>

- `preparation_library_requests_pkey` · `PRIMARY KEY (actor_id, request_key)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-69bb4e4759859b05"></a>

- `preparation_library_requests_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-64ffb183472408d6"></a>

- `preparation_library_requests_preparation_id_not_null` · `NOT NULL preparation_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-7b594d8297652774"></a>

- `preparation_library_requests_request_key_not_null` · `NOT NULL request_key` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-692066c018f2b71e"></a>

- `preparation_library_requests_result_not_null` · `NOT NULL result` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-f96484d3cc09af6c"></a>

- `preparation_library_requests_pkey` · `CREATE UNIQUE INDEX preparation_library_requests_pkey ON editorial.preparation_library_requests USING btree (actor_id, request_key)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-4aa1a688d6f07e36"></a>

- `preparation_library_requests_immutable` · `CREATE TRIGGER preparation_library_requests_immutable BEFORE DELETE OR UPDATE ON editorial.preparation_library_requests FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-1a7f3112f6379be1"></a>

### table `editorial.preparation_lineage`

**internal** · routine:editorial.confirm_preparation_union(uuid,text,uuid) writes this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `child_id` | `uuid` | no |  |
| `parent_id` | `uuid` | no |  |
| `parent_metadata_revision` | `bigint` | no |  |
| `attempt_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-3e5591559342b2aa"></a>

- `preparation_lineage_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ac1aa22fe3f1b9eb"></a>

- `preparation_lineage_actor_id_not_null` · `NOT NULL actor_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-f96a255967e6f393"></a>

- `preparation_lineage_attempt_id_fkey` · `FOREIGN KEY (attempt_id) REFERENCES editorial.preparation_derivations(attempt_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_derivations`](editorial.md#obj-d1920c307c99abb2)

<a id="obj-1cfe479980aedd0f"></a>

- `preparation_lineage_attempt_id_not_null` · `NOT NULL attempt_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-9f87cad027b56610"></a>

- `preparation_lineage_check` · `CHECK ((child_id <> parent_id))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-671ff65732638f28"></a>

- `preparation_lineage_child_id_fkey` · `FOREIGN KEY (child_id) REFERENCES editorial.preparation_library(preparation_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-04e05f1ab71d5eef"></a>

- `preparation_lineage_child_id_not_null` · `NOT NULL child_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-a5cf11c30aab12a6"></a>

- `preparation_lineage_created_at_not_null` · `NOT NULL created_at` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-0db855ec572978d7"></a>

- `preparation_lineage_parent_id_fkey` · `FOREIGN KEY (parent_id) REFERENCES editorial.preparation_library(preparation_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-d0ff8831fe0de11c"></a>

- `preparation_lineage_parent_id_not_null` · `NOT NULL parent_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-3cb7e6eca71126a1"></a>

- `preparation_lineage_parent_metadata_revision_not_null` · `NOT NULL parent_metadata_revision` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-6100e2ed9184b7ea"></a>

- `preparation_lineage_pkey` · `PRIMARY KEY (child_id, parent_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-8a328332075af63e"></a>

- `preparation_lineage_pkey` · `CREATE UNIQUE INDEX preparation_lineage_pkey ON editorial.preparation_lineage USING btree (child_id, parent_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-21836d5edecde420"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_lineage FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-efeaad471ac343c2"></a>

### table `editorial.preparation_members`

**active** · app read `app/backend/api/community/consulta.py:35` · importer-dev read `sync/catalogue_provenance.py:35`

[100_preparation_library](../../../deploy/100_preparation_library.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `item_id` | `uuid` | no | gen_random_uuid() |
| `preparation_id` | `uuid` | no |  |
| `source_key` | `text` | yes |  |
| `canonical_service_id` | `uuid` | yes |  |
| `created_by` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-989d9f97bc57e75d"></a>

- `preparation_members_canonical_service_id_fkey` · `FOREIGN KEY (canonical_service_id) REFERENCES data.services(entity_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 0..1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-ccf06ddbd654bba2"></a>

- `preparation_members_created_at_not_null` · `NOT NULL created_at` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-7d674fb0526d4130"></a>

- `preparation_members_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES governance.actors(actor_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-1a6becff89cb1464"></a>

- `preparation_members_created_by_not_null` · `NOT NULL created_by` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-b9ea61d549ffcefc"></a>

- `preparation_members_item_id_not_null` · `NOT NULL item_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-1251dfb847d500b5"></a>

- `preparation_members_pkey` · `PRIMARY KEY (item_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-c5d30dc5a6c9f886"></a>

- `preparation_members_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-b773b7e66fdce5b9"></a>

- `preparation_members_preparation_id_item_id_key` · `UNIQUE (preparation_id, item_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-73f141d4855258ef"></a>

- `preparation_members_preparation_id_not_null` · `NOT NULL preparation_id` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-7ea73baa09295356"></a>

- `preparation_members_source_key_fkey` · `FOREIGN KEY (source_key) REFERENCES editorial.catalogue_cards(source_key)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - 0..1 children to 0..1 parent · [`table:editorial.catalogue_cards`](editorial.md#obj-337c4aa1ce897364)

<a id="obj-78a97612c67986f8"></a>

- `preparation_members_source_key_key` · `UNIQUE (source_key)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-48612e6e17707703"></a>

- `preparation_members_canonical` · `CREATE INDEX preparation_members_canonical ON editorial.preparation_members USING btree (canonical_service_id, preparation_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-c5c4cf403e3ccfd9"></a>

- `preparation_members_owner` · `CREATE INDEX preparation_members_owner ON editorial.preparation_members USING btree (preparation_id, item_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-7cb6502ad6a88f79"></a>

- `preparation_members_pkey` · `CREATE UNIQUE INDEX preparation_members_pkey ON editorial.preparation_members USING btree (item_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-4b4685a6844bd1e5"></a>

- `preparation_members_preparation_id_item_id_key` · `CREATE UNIQUE INDEX preparation_members_preparation_id_item_id_key ON editorial.preparation_members USING btree (preparation_id, item_id)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-ec339b7ea5fcd53e"></a>

- `preparation_members_source_key_key` · `CREATE UNIQUE INDEX preparation_members_source_key_key ON editorial.preparation_members USING btree (source_key)` · [100_preparation_library](../../../deploy/100_preparation_library.sql)

<a id="obj-1a1bb6dd2b00442c"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.preparation_members FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('metadata')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-492b3b14b89c21f5"></a>

- `preparation_members_immutable` · `CREATE TRIGGER preparation_members_immutable BEFORE DELETE OR UPDATE ON editorial.preparation_members FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [100_preparation_library](../../../deploy/100_preparation_library.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-91ee4ab9eaaba456"></a>

### table `editorial.preparation_recovery_origins`

**internal** · routine:editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) writes this object (inferred)

[104_preparation_history](../../../deploy/104_preparation_history.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `output_version_id` | `uuid` | no |  |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `source_key` | `text` | yes |  |
| `cm_revision_id` | `uuid` | yes |  |
| `private_version_id` | `uuid` | yes |  |
| `preview_id` | `uuid` | no |  |
| `field_key` | `text` | no |  |
| `source_version_id` | `uuid` | no |  |
| `value_digest` | `text` | no |  |
| `present` | `boolean` | no |  |
| `actor_id` | `uuid` | no |  |
| `receipt` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-70c079227e1ca93e"></a>

- `preparation_recovery_origins_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-1837501b75d9ec81"></a>

- `preparation_recovery_origins_actor_id_not_null` · `NOT NULL actor_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-f6515d10ed682c1a"></a>

- `preparation_recovery_origins_check` · `CHECK ((output_version_id = COALESCE(cm_revision_id, private_version_id)))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-727d585e70a9c427"></a>

- `preparation_recovery_origins_check1` · `CHECK ((((cm_revision_id IS NOT NULL) AND (source_key IS NOT NULL) AND (private_version_id IS NULL)) OR ((private_version_id IS NOT NULL) AND (source_key IS NULL) AND (cm_revision_id IS NULL))))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-6c509a36abb8558a"></a>

- `preparation_recovery_origins_created_at_not_null` · `NOT NULL created_at` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-90930887c453ffa0"></a>

- `preparation_recovery_origins_field_key_not_null` · `NOT NULL field_key` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-7f589f7cff873900"></a>

- `preparation_recovery_origins_item_id_not_null` · `NOT NULL item_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-338fe75561080138"></a>

- `preparation_recovery_origins_output_version_id_not_null` · `NOT NULL output_version_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-dfc451fa9b068bea"></a>

- `preparation_recovery_origins_pkey` · `PRIMARY KEY (output_version_id, field_key)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-fd1244174b607880"></a>

- `preparation_recovery_origins_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-7796e3c69f6e9355"></a>

- `preparation_recovery_origins_preparation_id_not_null` · `NOT NULL preparation_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-4655bada1d386a47"></a>

- `preparation_recovery_origins_present_not_null` · `NOT NULL present` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-399605560cfd91f2"></a>

- `preparation_recovery_origins_preview_id_field_key_source_v_fkey` · `FOREIGN KEY (preview_id, field_key, source_version_id, value_digest, present) REFERENCES editorial.preparation_recovery_sources(preview_id, field_key, source_version_id, value_digest, present)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_recovery_sources`](editorial.md#obj-bef215d8fbe9e3d5)

<a id="obj-8e8ed4601669ee09"></a>

- `preparation_recovery_origins_preview_id_fkey` · `FOREIGN KEY (preview_id) REFERENCES editorial.preparation_recovery_previews(preview_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

<a id="obj-0c79a983b86082db"></a>

- `preparation_recovery_origins_preview_id_not_null` · `NOT NULL preview_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-2f6cbc985f6be9b3"></a>

- `preparation_recovery_origins_private_version_id_item_id_fkey` · `FOREIGN KEY (private_version_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-9adc6ecc3cc4dd3e"></a>

- `preparation_recovery_origins_receipt_not_null` · `NOT NULL receipt` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-c58ddb797d811bf3"></a>

- `preparation_recovery_origins_source_key_cm_revision_id_fkey` · `FOREIGN KEY (source_key, cm_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-5a9ac8d193eaf956"></a>

- `preparation_recovery_origins_source_version_id_not_null` · `NOT NULL source_version_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-76ebe7fc45643e53"></a>

- `preparation_recovery_origins_value_digest_not_null` · `NOT NULL value_digest` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-b25bce4cd6fee5c7"></a>

- `preparation_recovery_origins_pkey` · `CREATE UNIQUE INDEX preparation_recovery_origins_pkey ON editorial.preparation_recovery_origins USING btree (output_version_id, field_key)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-804c5aa5d6f82300"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_recovery_origins FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-ff49ef7922d4e1e1"></a>

### table `editorial.preparation_recovery_previews`

**internal** · routine:editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) reads this object (inferred)

[104_preparation_history](../../../deploy/104_preparation_history.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `preview_id` | `uuid` | no | gen_random_uuid() |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `current_version_id` | `uuid` | no |  |
| `source_key` | `text` | yes |  |
| `current_cm_revision_id` | `uuid` | yes |  |
| `current_private_version_id` | `uuid` | yes |  |
| `actor_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `selection` | `jsonb` | no |  |
| `candidate` | `jsonb` | no |  |
| `origins` | `jsonb` | no |  |
| `dependencies` | `jsonb` | no |  |
| `valid` | `boolean` | no |  |
| `digest` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '00:05:00'::interval) |

<a id="obj-7a30735f35ff1bd8"></a>

- `preparation_recovery_previews_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-d8232462a72f7c37"></a>

- `preparation_recovery_previews_actor_id_not_null` · `NOT NULL actor_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-7603d064dbdce498"></a>

- `preparation_recovery_previews_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-1403931d1d14048c"></a>

- `preparation_recovery_previews_candidate_check` · `CHECK (((jsonb_typeof(candidate) = 'object'::text) AND (pg_column_size(candidate) <= 524288)))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-a15b1e7ff551bcba"></a>

- `preparation_recovery_previews_candidate_not_null` · `NOT NULL candidate` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-6e1ff1ef74eb1bd1"></a>

- `preparation_recovery_previews_check` · `CHECK ((current_version_id = COALESCE(current_cm_revision_id, current_private_version_id)))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-860000afdd4bf84d"></a>

- `preparation_recovery_previews_check1` · `CHECK ((((source_key IS NOT NULL) AND (current_cm_revision_id IS NOT NULL) AND (current_private_version_id IS NULL)) OR ((source_key IS NULL) AND (current_cm_revision_id IS NULL) AND (current_private_version_id IS NOT NULL))))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-c8a4810a51b3efd4"></a>

- `preparation_recovery_previews_created_at_not_null` · `NOT NULL created_at` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-6fa07f7e443c6fdf"></a>

- `preparation_recovery_previews_current_private_version_id_i_fkey` · `FOREIGN KEY (current_private_version_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-2713cb2445560caa"></a>

- `preparation_recovery_previews_current_version_id_not_null` · `NOT NULL current_version_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-9dc3f9f1ed4c9297"></a>

- `preparation_recovery_previews_dependencies_check` · `CHECK ((jsonb_typeof(dependencies) = 'array'::text))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-4a0b532f328d9efe"></a>

- `preparation_recovery_previews_dependencies_not_null` · `NOT NULL dependencies` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-4a8baf081b9d48ab"></a>

- `preparation_recovery_previews_digest_not_null` · `NOT NULL digest` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-ca49c409821e4231"></a>

- `preparation_recovery_previews_expires_at_not_null` · `NOT NULL expires_at` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-f3536339fed62bf5"></a>

- `preparation_recovery_previews_item_id_not_null` · `NOT NULL item_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-f787cc42a2fe0c65"></a>

- `preparation_recovery_previews_origins_check` · `CHECK ((jsonb_typeof(origins) = 'array'::text))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-ea527b5c253ef421"></a>

- `preparation_recovery_previews_origins_not_null` · `NOT NULL origins` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-475e5b292436e651"></a>

- `preparation_recovery_previews_pkey` · `PRIMARY KEY (preview_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-b22dfd57f4cb4110"></a>

- `preparation_recovery_previews_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-0acf3abedf98e59a"></a>

- `preparation_recovery_previews_preparation_id_not_null` · `NOT NULL preparation_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-c40a34e4dc041a0c"></a>

- `preparation_recovery_previews_preview_id_not_null` · `NOT NULL preview_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-5f9343aa42919f9a"></a>

- `preparation_recovery_previews_request_key_not_null` · `NOT NULL request_key` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-c8e9b2e006257eb0"></a>

- `preparation_recovery_previews_selection_check` · `CHECK ((jsonb_typeof(selection) = 'object'::text))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-00c3b976bd88d47e"></a>

- `preparation_recovery_previews_selection_not_null` · `NOT NULL selection` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-d6ad754e44407188"></a>

- `preparation_recovery_previews_source_key_current_cm_revisi_fkey` · `FOREIGN KEY (source_key, current_cm_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-e52d08311f22bc51"></a>

- `preparation_recovery_previews_valid_not_null` · `NOT NULL valid` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-58d258b4c6b21575"></a>

- `preparation_recovery_previews_actor_id_request_key_key` · `CREATE UNIQUE INDEX preparation_recovery_previews_actor_id_request_key_key ON editorial.preparation_recovery_previews USING btree (actor_id, request_key)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-bab112349e20c727"></a>

- `preparation_recovery_previews_pkey` · `CREATE UNIQUE INDEX preparation_recovery_previews_pkey ON editorial.preparation_recovery_previews USING btree (preview_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-d0f403562d274a4f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_recovery_previews FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-bef215d8fbe9e3d5"></a>

### table `editorial.preparation_recovery_sources`

**internal** · routine:editorial.prepare_preparation_recovery(uuid,uuid,uuid,jsonb,uuid) writes this object (inferred)

[104_preparation_history](../../../deploy/104_preparation_history.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `preview_id` | `uuid` | no |  |
| `field_key` | `text` | no |  |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `source_version_id` | `uuid` | no |  |
| `source_key` | `text` | yes |  |
| `cm_revision_id` | `uuid` | yes |  |
| `private_version_id` | `uuid` | yes |  |
| `value_digest` | `text` | no |  |
| `present` | `boolean` | no |  |

<a id="obj-35987518c4d441d2"></a>

- `preparation_recovery_sources_check` · `CHECK ((source_version_id = COALESCE(cm_revision_id, private_version_id)))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-ebe18ace8cca192f"></a>

- `preparation_recovery_sources_check1` · `CHECK ((((source_key IS NOT NULL) AND (cm_revision_id IS NOT NULL) AND (private_version_id IS NULL)) OR ((source_key IS NULL) AND (cm_revision_id IS NULL) AND (private_version_id IS NOT NULL))))` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-82fcd7b929089741"></a>

- `preparation_recovery_sources_field_key_not_null` · `NOT NULL field_key` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-46027d22b2c88624"></a>

- `preparation_recovery_sources_item_id_not_null` · `NOT NULL item_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-ae5ec8b99ad78ce6"></a>

- `preparation_recovery_sources_pkey` · `PRIMARY KEY (preview_id, field_key)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-175b40e081fc8888"></a>

- `preparation_recovery_sources_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-8756231ed3a84985"></a>

- `preparation_recovery_sources_preparation_id_not_null` · `NOT NULL preparation_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-45894775099f7929"></a>

- `preparation_recovery_sources_present_not_null` · `NOT NULL present` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-4f6c968d9dac25f1"></a>

- `preparation_recovery_sources_preview_id_field_key_source_ve_key` · `UNIQUE (preview_id, field_key, source_version_id, value_digest, present)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-bb2a3ae448088c21"></a>

- `preparation_recovery_sources_preview_id_fkey` · `FOREIGN KEY (preview_id) REFERENCES editorial.preparation_recovery_previews(preview_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_recovery_previews`](editorial.md#obj-ff49ef7922d4e1e1)

<a id="obj-1280827acb6a3557"></a>

- `preparation_recovery_sources_preview_id_not_null` · `NOT NULL preview_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-9d1834a68c086312"></a>

- `preparation_recovery_sources_private_version_id_item_id_fkey` · `FOREIGN KEY (private_version_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-78724f76418d0a2d"></a>

- `preparation_recovery_sources_source_key_cm_revision_id_fkey` · `FOREIGN KEY (source_key, cm_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-a535cff33676e8c2"></a>

- `preparation_recovery_sources_source_version_id_not_null` · `NOT NULL source_version_id` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-8e089ab754c0f547"></a>

- `preparation_recovery_sources_value_digest_not_null` · `NOT NULL value_digest` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-b040cc654e52b83f"></a>

- `preparation_recovery_sources_pkey` · `CREATE UNIQUE INDEX preparation_recovery_sources_pkey ON editorial.preparation_recovery_sources USING btree (preview_id, field_key)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-e33d51ae6f43954c"></a>

- `preparation_recovery_sources_preview_id_field_key_source_ve_key` · `CREATE UNIQUE INDEX preparation_recovery_sources_preview_id_field_key_source_ve_key ON editorial.preparation_recovery_sources USING btree (preview_id, field_key, source_version_id, value_digest, present)` · [104_preparation_history](../../../deploy/104_preparation_history.sql)

<a id="obj-e45ed2c9d9f2a07a"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_recovery_sources FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [104_preparation_history](../../../deploy/104_preparation_history.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-29db88d05a88406e"></a>

### table `editorial.preparation_work_heads`

**internal** · routine:editorial.confirm_preparation_union(uuid,text,uuid) writes this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `item_id` | `uuid` | no |  |
| `version_id` | `uuid` | no |  |

<a id="obj-780b7c49d7c8fb63"></a>

- `preparation_work_heads_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES editorial.preparation_members(item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..1 children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-1f2447408e64bba6"></a>

- `preparation_work_heads_item_id_not_null` · `NOT NULL item_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-dc294cdd9811ff1d"></a>

- `preparation_work_heads_pkey` · `PRIMARY KEY (item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-717f5aa16e9b30a7"></a>

- `preparation_work_heads_version_id_item_id_fkey` · `FOREIGN KEY (version_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..1 children to 1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-3c09ea586f9c2ae2"></a>

- `preparation_work_heads_version_id_not_null` · `NOT NULL version_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-5e407919acf29a15"></a>

- `preparation_work_heads_pkey` · `CREATE UNIQUE INDEX preparation_work_heads_pkey ON editorial.preparation_work_heads USING btree (item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-c97aae11855edc81"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.preparation_work_heads FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-266344038e197fb8"></a>

### table `editorial.preparation_work_versions`

**internal** · routine:editorial.confirm_preparation_union(uuid,text,uuid) writes this object (inferred)

[102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `version_id` | `uuid` | no | gen_random_uuid() |
| `item_id` | `uuid` | no |  |
| `version_number` | `bigint` | no |  |
| `parent_id` | `uuid` | yes |  |
| `draft` | `jsonb` | no |  |
| `item_state` | `text` | no | 'active'::text |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-1ce024efb185d894"></a>

- `preparation_work_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-1a6fe2b3e7f5d901"></a>

- `preparation_work_versions_actor_id_not_null` · `NOT NULL actor_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-64915b0b5c08203c"></a>

- `preparation_work_versions_created_at_not_null` · `NOT NULL created_at` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-4ee00cd20f7e0d6d"></a>

- `preparation_work_versions_draft_check` · `CHECK ((jsonb_typeof(draft) = 'object'::text))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-224c8b3d4a557d75"></a>

- `preparation_work_versions_draft_not_null` · `NOT NULL draft` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-aed1e12aaffcadd5"></a>

- `preparation_work_versions_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES editorial.preparation_members(item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-493ee29b3ad8894d"></a>

- `preparation_work_versions_item_id_not_null` · `NOT NULL item_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-35535e844e9cc7b2"></a>

- `preparation_work_versions_item_id_version_number_key` · `UNIQUE (item_id, version_number)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-e9e7062fe5cc9335"></a>

- `preparation_work_versions_item_state_check` · `CHECK ((item_state = ANY (ARRAY['active'::text, 'retired'::text])))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-611eaecaa8f1edcf"></a>

- `preparation_work_versions_item_state_not_null` · `NOT NULL item_state` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-b6fafc1c7648020d"></a>

- `preparation_work_versions_parent_id_item_id_fkey` · `FOREIGN KEY (parent_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-ee9fef39a87aacbf"></a>

- `preparation_work_versions_pkey` · `PRIMARY KEY (version_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-ff4658d3be101c83"></a>

- `preparation_work_versions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-052d9b04b9db2c57"></a>

- `preparation_work_versions_reason_not_null` · `NOT NULL reason` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-12a002b8f7d22c04"></a>

- `preparation_work_versions_version_id_item_id_key` · `UNIQUE (version_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-c8fcf61fefed71b7"></a>

- `preparation_work_versions_version_id_not_null` · `NOT NULL version_id` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-837c3a5bab267e64"></a>

- `preparation_work_versions_version_number_check` · `CHECK ((version_number > 0))` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-e281a3d11b8c9c33"></a>

- `preparation_work_versions_version_number_not_null` · `NOT NULL version_number` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-b5ed092eb9ed67b0"></a>

- `preparation_work_versions_item_id_version_number_key` · `CREATE UNIQUE INDEX preparation_work_versions_item_id_version_number_key ON editorial.preparation_work_versions USING btree (item_id, version_number)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-84ac1a49698e7d85"></a>

- `preparation_work_versions_pkey` · `CREATE UNIQUE INDEX preparation_work_versions_pkey ON editorial.preparation_work_versions USING btree (version_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-f1629940acb965ff"></a>

- `preparation_work_versions_version_id_item_id_key` · `CREATE UNIQUE INDEX preparation_work_versions_version_id_item_id_key ON editorial.preparation_work_versions USING btree (version_id, item_id)` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)

<a id="obj-9733b44065cb9b68"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.preparation_work_versions FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-2fb90031ab56ff31"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON editorial.preparation_work_versions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [102_preparation_derivation](../../../deploy/102_preparation_derivation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-0bdfeb2ab0deeca7"></a>

### table `editorial.private_item_reports`

**active** · app read `app/backend/api/community/history.py:32`

[114_private_item_reports](../../../deploy/114_private_item_reports.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `report_id` | `uuid` | no | gen_random_uuid() |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `viewed_version_id` | `uuid` | no |  |
| `source_key` | `text` | yes |  |
| `cm_revision_id` | `uuid` | yes |  |
| `private_version_id` | `uuid` | yes |  |
| `message` | `text` | no |  |
| `submitted_by` | `uuid` | no |  |
| `submitted_at` | `timestamp with time zone` | no | clock_timestamp() |
| `request_key` | `uuid` | no |  |
| `fingerprint` | `text` | no |  |

<a id="obj-0d63bd0227af0707"></a>

- `private_item_reports_check` · `CHECK ((((source_key IS NOT NULL) AND (cm_revision_id IS NOT NULL) AND (private_version_id IS NULL)) OR ((source_key IS NULL) AND (cm_revision_id IS NULL) AND (private_version_id IS NOT NULL))))` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-a4eaef81f580d462"></a>

- `private_item_reports_check1` · `CHECK ((viewed_version_id = COALESCE(cm_revision_id, private_version_id)))` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-c1418ebbd55cf6f8"></a>

- `private_item_reports_fingerprint_not_null` · `NOT NULL fingerprint` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-464a9c0622db186e"></a>

- `private_item_reports_item_id_not_null` · `NOT NULL item_id` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-75965ec35f4b6c8a"></a>

- `private_item_reports_message_check` · `CHECK ((((length(message) >= 1) AND (length(message) <= 2000)) AND (message !~ '^[[:space:]]*$'::text)))` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-0cb20fd23f2c3321"></a>

- `private_item_reports_message_not_null` · `NOT NULL message` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-4af48ac018ca800f"></a>

- `private_item_reports_pkey` · `PRIMARY KEY (report_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-0f9001d4a75ee694"></a>

- `private_item_reports_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-fcde6f25a6c220eb"></a>

- `private_item_reports_preparation_id_not_null` · `NOT NULL preparation_id` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-61417813df40f730"></a>

- `private_item_reports_private_version_id_item_id_fkey` · `FOREIGN KEY (private_version_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-56dfea6b58e98a59"></a>

- `private_item_reports_report_id_not_null` · `NOT NULL report_id` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-a222e555e71ec442"></a>

- `private_item_reports_request_key_not_null` · `NOT NULL request_key` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-0b4deae3b0fc37f5"></a>

- `private_item_reports_source_key_cm_revision_id_fkey` · `FOREIGN KEY (source_key, cm_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-27797f29d0a1b5fb"></a>

- `private_item_reports_submitted_at_not_null` · `NOT NULL submitted_at` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-4a3c10d375460172"></a>

- `private_item_reports_submitted_by_fkey` · `FOREIGN KEY (submitted_by) REFERENCES governance.actors(actor_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-043ba0638974859f"></a>

- `private_item_reports_submitted_by_not_null` · `NOT NULL submitted_by` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-3b7fcc2552815c8b"></a>

- `private_item_reports_submitted_by_request_key_key` · `UNIQUE (submitted_by, request_key)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-bc557f33fe06e9aa"></a>

- `private_item_reports_viewed_version_id_not_null` · `NOT NULL viewed_version_id` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-0049aca900b23317"></a>

- `private_item_reports_item` · `CREATE INDEX private_item_reports_item ON editorial.private_item_reports USING btree (preparation_id, item_id, submitted_at, report_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-2532fca4acd082a7"></a>

- `private_item_reports_pkey` · `CREATE UNIQUE INDEX private_item_reports_pkey ON editorial.private_item_reports USING btree (report_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-7b4fbf41dd63ba8e"></a>

- `private_item_reports_queue` · `CREATE INDEX private_item_reports_queue ON editorial.private_item_reports USING btree (preparation_id, submitted_at, report_id)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-12a2d0c8e17176da"></a>

- `private_item_reports_submitted_by_request_key_key` · `CREATE UNIQUE INDEX private_item_reports_submitted_by_request_key_key ON editorial.private_item_reports USING btree (submitted_by, request_key)` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)

<a id="obj-c452c08205c1ed67"></a>

- `private_item_reports_immutable` · `CREATE TRIGGER private_item_reports_immutable BEFORE DELETE OR UPDATE ON editorial.private_item_reports FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [114_private_item_reports](../../../deploy/114_private_item_reports.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-5838d6ddf55c4268"></a>

### table `editorial.private_report_bundles`

**internal** · routine:editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid) reads this object (inferred)

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `report_id` | `uuid` | no |  |
| `submission` | `jsonb` | no |  |
| `fingerprint` | `text` | no |  |

<a id="obj-99cb908d3dfe8f1b"></a>

- `private_report_bundles_fingerprint_not_null` · `NOT NULL fingerprint` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-36cddf0386a52135"></a>

- `private_report_bundles_pkey` · `PRIMARY KEY (report_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-8472a6f95aa5ea32"></a>

- `private_report_bundles_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES editorial.private_item_reports(report_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)
  - 0..1 children to 1 parent · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

<a id="obj-d4f01b59d4b55994"></a>

- `private_report_bundles_report_id_not_null` · `NOT NULL report_id` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-a6527043df5c8378"></a>

- `private_report_bundles_submission_check` · `CHECK (((jsonb_typeof(submission) = 'object'::text) AND (pg_column_size(submission) <= 262144)))` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-f1b034cfecff9366"></a>

- `private_report_bundles_submission_not_null` · `NOT NULL submission` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-d9b9b02669ee63a8"></a>

- `private_report_bundles_pkey` · `CREATE UNIQUE INDEX private_report_bundles_pkey ON editorial.private_report_bundles USING btree (report_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-7e29eb7d2160bf76"></a>

- `private_report_bundles_immutable` · `CREATE TRIGGER private_report_bundles_immutable BEFORE DELETE OR UPDATE ON editorial.private_report_bundles FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-318e005822fe827d"></a>

### table `editorial.private_report_classifications`

**internal** · routine:editorial.private_report_current(uuid) reads this object (inferred)

[119_private_report_management](../../../deploy/119_private_report_management.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `report_id` | `uuid` | no |  |
| `classification` | `jsonb` | no |  |
| `submitted_by` | `uuid` | no |  |
| `submitted_at` | `timestamp with time zone` | no | clock_timestamp() |
| `fingerprint` | `text` | no |  |

<a id="obj-feebaa9b336c16c2"></a>

- `private_report_classifications_classification_check` · `CHECK ((jsonb_typeof(classification) = 'object'::text))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-347e99adac1f19d6"></a>

- `private_report_classifications_classification_not_null` · `NOT NULL classification` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-dfa66796a6344c5f"></a>

- `private_report_classifications_fingerprint_not_null` · `NOT NULL fingerprint` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-b67ae2f930a1eaea"></a>

- `private_report_classifications_pkey` · `PRIMARY KEY (report_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-e707573ae1cef7e1"></a>

- `private_report_classifications_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES editorial.private_item_reports(report_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..1 children to 1 parent · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

<a id="obj-086dc6311f7b15eb"></a>

- `private_report_classifications_report_id_not_null` · `NOT NULL report_id` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-ed7ce396b9e9adaf"></a>

- `private_report_classifications_submitted_at_not_null` · `NOT NULL submitted_at` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-947cc24c965efa1b"></a>

- `private_report_classifications_submitted_by_fkey` · `FOREIGN KEY (submitted_by) REFERENCES governance.actors(actor_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-34c17518322e4130"></a>

- `private_report_classifications_submitted_by_not_null` · `NOT NULL submitted_by` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-4da9230f49cf4f01"></a>

- `private_report_classifications_pkey` · `CREATE UNIQUE INDEX private_report_classifications_pkey ON editorial.private_report_classifications USING btree (report_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-a6875d69b3318660"></a>

- `private_report_classifications_immutable` · `CREATE TRIGGER private_report_classifications_immutable BEFORE DELETE OR UPDATE ON editorial.private_report_classifications FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-ce936b9f5652a03f"></a>

### table `editorial.private_report_entry_events`

**internal** · routine:editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid) reads this object (inferred)

[124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `uuid` | no | gen_random_uuid() |
| `report_id` | `uuid` | no |  |
| `entry_index` | `integer` | no |  |
| `event_seq` | `integer` | no |  |
| `outcome` | `text` | no |  |
| `reason` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `request_key` | `uuid` | no |  |
| `fingerprint` | `text` | no |  |

<a id="obj-4f910c437eb4c6a3"></a>

- `private_report_entry_events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-20f86da29e23771c"></a>

- `private_report_entry_events_actor_id_not_null` · `NOT NULL actor_id` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-b10eb584d60e5ab6"></a>

- `private_report_entry_events_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-bd9a160f802e8696"></a>

- `private_report_entry_events_created_at_not_null` · `NOT NULL created_at` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-374db635260b49b6"></a>

- `private_report_entry_events_entry_index_check` · `CHECK (((entry_index >= 0) AND (entry_index <= 31)))` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-de3f704a7ad48eba"></a>

- `private_report_entry_events_entry_index_not_null` · `NOT NULL entry_index` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-0d746b5d8a9ba179"></a>

- `private_report_entry_events_event_id_not_null` · `NOT NULL event_id` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-9e1745a0e7b5a0b9"></a>

- `private_report_entry_events_event_seq_check` · `CHECK ((event_seq > 0))` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-23df4aef62c245af"></a>

- `private_report_entry_events_event_seq_not_null` · `NOT NULL event_seq` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-5894363766d36bfb"></a>

- `private_report_entry_events_fingerprint_not_null` · `NOT NULL fingerprint` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-d9bb6911cc24ff61"></a>

- `private_report_entry_events_outcome_check` · `CHECK ((outcome = ANY (ARRAY['pending'::text, 'accepted'::text, 'rejected'::text, 'needs_information'::text])))` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-21a8523049a28979"></a>

- `private_report_entry_events_outcome_not_null` · `NOT NULL outcome` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-4f93dd11602cea31"></a>

- `private_report_entry_events_pkey` · `PRIMARY KEY (event_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-a710a49efb599ebe"></a>

- `private_report_entry_events_reason_check` · `CHECK ((((length(reason) >= 1) AND (length(reason) <= 1000)) AND (reason !~ '^[[:space:]]*$'::text)))` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-6332b2723d3bd3da"></a>

- `private_report_entry_events_reason_not_null` · `NOT NULL reason` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-e4473ef32fc2af30"></a>

- `private_report_entry_events_report_id_entry_index_event_seq_key` · `UNIQUE (report_id, entry_index, event_seq)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-8fee5a0e03da990a"></a>

- `private_report_entry_events_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES editorial.private_report_bundles(report_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)
  - 0..many children to 1 parent · [`table:editorial.private_report_bundles`](editorial.md#obj-5838d6ddf55c4268)

<a id="obj-613a89456522917b"></a>

- `private_report_entry_events_report_id_not_null` · `NOT NULL report_id` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-f0a13b3b704af34a"></a>

- `private_report_entry_events_request_key_not_null` · `NOT NULL request_key` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-d7bfc959955a4e46"></a>

- `private_report_entry_events_actor_id_request_key_key` · `CREATE UNIQUE INDEX private_report_entry_events_actor_id_request_key_key ON editorial.private_report_entry_events USING btree (actor_id, request_key)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-906bb9bd48c3516a"></a>

- `private_report_entry_events_pkey` · `CREATE UNIQUE INDEX private_report_entry_events_pkey ON editorial.private_report_entry_events USING btree (event_id)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-c6b65d914fa3f5aa"></a>

- `private_report_entry_events_report_id_entry_index_event_seq_key` · `CREATE UNIQUE INDEX private_report_entry_events_report_id_entry_index_event_seq_key ON editorial.private_report_entry_events USING btree (report_id, entry_index, event_seq)` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)

<a id="obj-f8c1e53c69490c94"></a>

- `private_report_entry_events_immutable` · `CREATE TRIGGER private_report_entry_events_immutable BEFORE DELETE OR UPDATE ON editorial.private_report_entry_events FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [124_contextual_map_reports](../../../deploy/124_contextual_map_reports.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-9d8b84a7495ecd71"></a>

### table `editorial.private_report_events`

**internal** · routine:editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid) reads this object (inferred)

[119_private_report_management](../../../deploy/119_private_report_management.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `uuid` | no | gen_random_uuid() |
| `report_id` | `uuid` | no |  |
| `event_seq` | `integer` | no |  |
| `action` | `text` | no |  |
| `state` | `text` | no |  |
| `classification` | `jsonb` | no |  |
| `assigned_to` | `uuid` | yes |  |
| `resolution_version_id` | `uuid` | yes |  |
| `resolution_source_key` | `text` | yes |  |
| `resolution_cm_revision_id` | `uuid` | yes |  |
| `resolution_private_version_id` | `uuid` | yes |  |
| `resolution_item_id` | `uuid` | yes |  |
| `reason` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `request_key` | `uuid` | no |  |
| `fingerprint` | `text` | no |  |

<a id="obj-50cbc512c9037fdc"></a>

- `private_report_events_action_check` · `CHECK ((action = ANY (ARRAY['classify'::text, 'take'::text, 'release'::text, 'resolve'::text, 'dismiss'::text, 'reopen'::text])))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-410d22c2d40aadeb"></a>

- `private_report_events_action_not_null` · `NOT NULL action` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-cb2c0b6a0485385d"></a>

- `private_report_events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-9961265e111fc8e9"></a>

- `private_report_events_actor_id_not_null` · `NOT NULL actor_id` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-cae1097ec447c804"></a>

- `private_report_events_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-6dff11dffdee3a59"></a>

- `private_report_events_assigned_to_fkey` · `FOREIGN KEY (assigned_to) REFERENCES governance.actors(actor_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-79b03894b9cdbd68"></a>

- `private_report_events_check` · `CHECK (((state = 'resolved'::text) = (resolution_version_id IS NOT NULL)))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-8b1b1c9c93d184db"></a>

- `private_report_events_check1` · `CHECK ((((resolution_version_id IS NULL) AND (resolution_cm_revision_id IS NULL) AND (resolution_private_version_id IS NULL)) OR ((resolution_source_key IS NOT NULL) AND (resolution_version_id = resolution_cm_revision_id) AND (resolution_private_version_id IS NULL)) OR ((resolution_source_key IS NULL) AND (resolution_version_id = resolution_private_version_id) AND (resolution_cm_revision_id IS NULL) AND (resolution_item_id IS NOT NULL))))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-44aa03127cfd295d"></a>

- `private_report_events_classification_check` · `CHECK ((jsonb_typeof(classification) = 'object'::text))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-a8dbb7717fcd8e00"></a>

- `private_report_events_classification_not_null` · `NOT NULL classification` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-694e68db94dfcc86"></a>

- `private_report_events_created_at_not_null` · `NOT NULL created_at` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-cfbffc4b7e5eb7fe"></a>

- `private_report_events_event_id_not_null` · `NOT NULL event_id` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-41038a1743f60068"></a>

- `private_report_events_event_seq_check` · `CHECK ((event_seq > 0))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-2f7ca131243db38e"></a>

- `private_report_events_event_seq_not_null` · `NOT NULL event_seq` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-fa1e5a4911bac8b3"></a>

- `private_report_events_fingerprint_not_null` · `NOT NULL fingerprint` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-04296cfd85b6068c"></a>

- `private_report_events_pkey` · `PRIMARY KEY (event_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-c4b0720cd76f692d"></a>

- `private_report_events_reason_check` · `CHECK ((((length(reason) >= 1) AND (length(reason) <= 1000)) AND (reason !~ '^[[:space:]]*$'::text)))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-45f80f5b824a2ebd"></a>

- `private_report_events_reason_not_null` · `NOT NULL reason` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-e775ca23b9c04fb6"></a>

- `private_report_events_report_id_event_seq_key` · `UNIQUE (report_id, event_seq)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-a0fcb929a7b6362c"></a>

- `private_report_events_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES editorial.private_item_reports(report_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..many children to 1 parent · [`table:editorial.private_item_reports`](editorial.md#obj-0bdfeb2ab0deeca7)

<a id="obj-85ba73300d09580c"></a>

- `private_report_events_report_id_not_null` · `NOT NULL report_id` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-6914f39f4e4916c8"></a>

- `private_report_events_request_key_not_null` · `NOT NULL request_key` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-90fa5493cccbf552"></a>

- `private_report_events_resolution_private_version_id_resolu_fkey` · `FOREIGN KEY (resolution_private_version_id, resolution_item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-3eac8b175e6174ed"></a>

- `private_report_events_resolution_source_key_resolution_cm__fkey` · `FOREIGN KEY (resolution_source_key, resolution_cm_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - 0..many children to 0..1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-db4be93f0bd954da"></a>

- `private_report_events_state_check` · `CHECK ((state = ANY (ARRAY['open'::text, 'in_progress'::text, 'resolved'::text, 'dismissed'::text])))` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-cfb6012af82dece6"></a>

- `private_report_events_state_not_null` · `NOT NULL state` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-dd25698c01698947"></a>

- `private_report_event_history` · `CREATE INDEX private_report_event_history ON editorial.private_report_events USING btree (report_id, event_seq DESC)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-73462e134eb6e1c1"></a>

- `private_report_events_actor_id_request_key_key` · `CREATE UNIQUE INDEX private_report_events_actor_id_request_key_key ON editorial.private_report_events USING btree (actor_id, request_key)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-cbc4ea8488433437"></a>

- `private_report_events_pkey` · `CREATE UNIQUE INDEX private_report_events_pkey ON editorial.private_report_events USING btree (event_id)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-0db5a8f49bec7248"></a>

- `private_report_events_report_id_event_seq_key` · `CREATE UNIQUE INDEX private_report_events_report_id_event_seq_key ON editorial.private_report_events USING btree (report_id, event_seq)` · [119_private_report_management](../../../deploy/119_private_report_management.sql)

<a id="obj-133ae48f1cbac26b"></a>

- `private_report_events_immutable` · `CREATE TRIGGER private_report_events_immutable BEFORE DELETE OR UPDATE ON editorial.private_report_events FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [119_private_report_management](../../../deploy/119_private_report_management.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-e020e14d88eeadd7"></a>

### table `editorial.proposals`

**internal** · routine:editorial.close_contribution(uuid,text,text,uuid) writes this object (inferred)

[011_editorial](../../../deploy/011_editorial.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `proposal_id` | `uuid` | no | gen_random_uuid() |
| `contribution_id` | `uuid` | no |  |
| `field` | `text` | no |  |
| `value` | `jsonb` | yes |  |
| `decision` | `text` | yes |  |
| `decided_value` | `jsonb` | yes |  |
| `decision_note` | `text` | yes |  |
| `decided_by` | `uuid` | yes |  |
| `decided_at` | `timestamp with time zone` | yes |  |

<a id="obj-20289ec9bd0d6e4e"></a>

- `proposals_check` · `CHECK (((decision IS NULL) = ((decided_by IS NULL) AND (decided_at IS NULL))))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-f4b35676a70f2542"></a>

- `proposals_check1` · `CHECK (((decision = 'amended'::text) OR (decided_value IS NULL)))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-d0f46a7c2c95dd71"></a>

- `proposals_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.contributions(contribution_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 1 parent · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

<a id="obj-6fe10db59e0fa620"></a>

- `proposals_contribution_id_not_null` · `NOT NULL contribution_id` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-acf5f49a4d832564"></a>

- `proposals_decided_by_fkey` · `FOREIGN KEY (decided_by) REFERENCES governance.actors(actor_id)` · [011_editorial](../../../deploy/011_editorial.sql)
  - 0..many children to 0..1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-2ec061e42d5377cd"></a>

- `proposals_decision_check` · `CHECK ((decision = ANY (ARRAY['accepted'::text, 'amended'::text, 'rejected'::text])))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-a986d837e36c6573"></a>

- `proposals_decision_note_check` · `CHECK ((btrim(decision_note) <> ''::text))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-bfbb339fc5800aa6"></a>

- `proposals_field_check` · `CHECK ((field ~ '^[a-z][a-z_]{1,39}$'::text))` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-1585e13117588bee"></a>

- `proposals_field_not_null` · `NOT NULL field` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-879bd3749e86ba5b"></a>

- `proposals_pkey` · `PRIMARY KEY (proposal_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-819b9f5261e74660"></a>

- `proposals_proposal_id_not_null` · `NOT NULL proposal_id` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-f2ac4f3fa6494a1d"></a>

- `proposals_contribution` · `CREATE INDEX proposals_contribution ON editorial.proposals USING btree (contribution_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-7af3e61b58872dc5"></a>

- `proposals_pkey` · `CREATE UNIQUE INDEX proposals_pkey ON editorial.proposals USING btree (proposal_id)` · [011_editorial](../../../deploy/011_editorial.sql)

<a id="obj-9084f22305f28f48"></a>

### table `editorial.publication_contributors`

**active** · importer-dev read `sync/catalogue_provenance.py:122`

[111_publication_contributors](../../../deploy/111_publication_contributors.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `lineage_id` | `uuid` | no | gen_random_uuid() |
| `publication_id` | `uuid` | no |  |
| `service_id` | `uuid` | no |  |
| `canonical_revision_id` | `uuid` | no |  |
| `preparation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `item_version_id` | `uuid` | no |  |
| `base_source_key` | `text` | no |  |
| `base_revision_id` | `uuid` | no |  |
| `private_version_id` | `uuid` | yes |  |
| `contribution_id` | `uuid` | yes |  |
| `assertion_id` | `uuid` | no |  |
| `original_digest` | `text` | no |  |
| `work_digest` | `text` | no |  |
| `registered_by` | `uuid` | no |  |
| `registered_at` | `timestamp with time zone` | no | clock_timestamp() |
| `request_key` | `uuid` | no |  |
| `fingerprint` | `text` | no |  |

<a id="obj-b526611c268fc74b"></a>

- `publication_contributors_assertion_id_fkey` · `FOREIGN KEY (assertion_id) REFERENCES sources.assertions(assertion_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 1 parent · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4)

<a id="obj-a72b3f2b9211929d"></a>

- `publication_contributors_assertion_id_not_null` · `NOT NULL assertion_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-80ab952f8d18d0c0"></a>

- `publication_contributors_base_revision_id_not_null` · `NOT NULL base_revision_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-6f4f72d09064feae"></a>

- `publication_contributors_base_source_key_base_revision_id_fkey` · `FOREIGN KEY (base_source_key, base_revision_id) REFERENCES editorial.catalogue_versions(source_key, revision_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 1 parent · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-fb82ed8c28202a91"></a>

- `publication_contributors_base_source_key_not_null` · `NOT NULL base_source_key` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-0253fb784fe45009"></a>

- `publication_contributors_canonical_revision_id_not_null` · `NOT NULL canonical_revision_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-471498f26a8fe7f9"></a>

- `publication_contributors_check` · `CHECK ((item_version_id = COALESCE(private_version_id, base_revision_id)))` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-cb43b20155dd0a6f"></a>

- `publication_contributors_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.community_resolutions(contribution_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 0..1 parent · [`table:editorial.community_resolutions`](editorial.md#obj-a322ae1e8cd10a84)

<a id="obj-8d652ffb2f37d21c"></a>

- `publication_contributors_fingerprint_not_null` · `NOT NULL fingerprint` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-8fe4b36b29fadcd9"></a>

- `publication_contributors_item_id_not_null` · `NOT NULL item_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-ca7e264050602424"></a>

- `publication_contributors_item_version_id_not_null` · `NOT NULL item_version_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-87bbbf33cf98e834"></a>

- `publication_contributors_lineage_id_not_null` · `NOT NULL lineage_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-7285308abdcf039f"></a>

- `publication_contributors_original_digest_not_null` · `NOT NULL original_digest` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-9523b785b714c2d5"></a>

- `publication_contributors_pkey` · `PRIMARY KEY (lineage_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-04149ca122ee78c1"></a>

- `publication_contributors_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES editorial.preparation_members(preparation_id, item_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_members`](editorial.md#obj-efeaad471ac343c2)

<a id="obj-1924c9d2a491feb6"></a>

- `publication_contributors_preparation_id_not_null` · `NOT NULL preparation_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-a5b413a8c41df6ab"></a>

- `publication_contributors_private_version_id_item_id_fkey` · `FOREIGN KEY (private_version_id, item_id) REFERENCES editorial.preparation_work_versions(version_id, item_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 0..1 parent · [`table:editorial.preparation_work_versions`](editorial.md#obj-266344038e197fb8)

<a id="obj-415c370f880e95ff"></a>

- `publication_contributors_publication_id_not_null` · `NOT NULL publication_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-8e32460ee9731539"></a>

- `publication_contributors_publication_id_preparation_id_item_key` · `UNIQUE (publication_id, preparation_id, item_id, item_version_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-3bc73139141251a7"></a>

- `publication_contributors_publication_id_service_id_canonic_fkey` · `FOREIGN KEY (publication_id, service_id, canonical_revision_id) REFERENCES governance.publications(publication_id, entity_id, revision_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-202d335283c3cd08"></a>

- `publication_contributors_registered_at_not_null` · `NOT NULL registered_at` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-b96d316f48dc2281"></a>

- `publication_contributors_registered_by_fkey` · `FOREIGN KEY (registered_by) REFERENCES governance.actors(actor_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-77119ee9ae780bbb"></a>

- `publication_contributors_registered_by_not_null` · `NOT NULL registered_by` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-e6ad42054472c26c"></a>

- `publication_contributors_registered_by_request_key_key` · `UNIQUE (registered_by, request_key)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-2870208add2db69f"></a>

- `publication_contributors_request_key_not_null` · `NOT NULL request_key` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-a93655469a355853"></a>

- `publication_contributors_service_id_not_null` · `NOT NULL service_id` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-52a41c444f66eccb"></a>

- `publication_contributors_work_digest_not_null` · `NOT NULL work_digest` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-5b4f00d728abb556"></a>

- `publication_contributors_pkey` · `CREATE UNIQUE INDEX publication_contributors_pkey ON editorial.publication_contributors USING btree (lineage_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-a4146fa77f36eb83"></a>

- `publication_contributors_publication_id_preparation_id_item_key` · `CREATE UNIQUE INDEX publication_contributors_publication_id_preparation_id_item_key ON editorial.publication_contributors USING btree (publication_id, preparation_id, item_id, item_version_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-06c69999cd4bd039"></a>

- `publication_contributors_registered_by_request_key_key` · `CREATE UNIQUE INDEX publication_contributors_registered_by_request_key_key ON editorial.publication_contributors USING btree (registered_by, request_key)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-564b75da049ab6d3"></a>

- `publication_contributors_scope` · `CREATE INDEX publication_contributors_scope ON editorial.publication_contributors USING btree (preparation_id, service_id)` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)

<a id="obj-83caf9e68bfefcc4"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON editorial.publication_contributors FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-ce76423f6e09896d"></a>

- `publication_contributors_immutable` · `CREATE TRIGGER publication_contributors_immutable BEFORE DELETE OR UPDATE ON editorial.publication_contributors FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [111_publication_contributors](../../../deploy/111_publication_contributors.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-2862605003efa17c"></a>

### table `editorial.ready_handoffs`

**internal** · routine:editorial.list_ready_handoffs(integer,integer) reads this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `handoff_id` | `uuid` | no | gen_random_uuid() |
| `service_id` | `uuid` | no |  |
| `revision_id` | `uuid` | no |  |
| `row_id` | `uuid` | no |  |
| `row_head` | `uuid` | no |  |
| `accepted_gaps` | `jsonb` | no |  |
| `note` | `text` | yes |  |
| `decided_by` | `uuid` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-4daa7ee6e21e1c00"></a>

- `ready_handoffs_accepted_gaps_not_null` · `NOT NULL accepted_gaps` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-c39e7d72f4c92005"></a>

- `ready_handoffs_decided_at_not_null` · `NOT NULL decided_at` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-2cdf36a75db3855d"></a>

- `ready_handoffs_decided_by_fkey` · `FOREIGN KEY (decided_by) REFERENCES governance.actors(actor_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-410135e259382bb9"></a>

- `ready_handoffs_decided_by_not_null` · `NOT NULL decided_by` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-e939e1ae481b293c"></a>

- `ready_handoffs_handoff_id_not_null` · `NOT NULL handoff_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-96ab2dfed4bd911e"></a>

- `ready_handoffs_handoff_id_service_id_row_id_key` · `UNIQUE (handoff_id, service_id, row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-4ac8746219ca0caf"></a>

- `ready_handoffs_note_check` · `CHECK ((length(note) <= 1000))` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-df4f1106207a23b7"></a>

- `ready_handoffs_pkey` · `PRIMARY KEY (handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-b8a4f01c2540e0c1"></a>

- `ready_handoffs_revision_id_not_null` · `NOT NULL revision_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-0b25f4ad8fd1dfc9"></a>

- `ready_handoffs_revision_id_service_id_fkey` · `FOREIGN KEY (revision_id, service_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-5eecac452c4a8b18"></a>

- `ready_handoffs_row_head_not_null` · `NOT NULL row_head` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-b42bffeea6cba19f"></a>

- `ready_handoffs_row_id_not_null` · `NOT NULL row_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-a0b4f6fb28cc7d6c"></a>

- `ready_handoffs_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-d2d4423b7560d63c"></a>

- `ready_handoffs_service_id_not_null` · `NOT NULL service_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-a767ef3cac8aafd6"></a>

- `ready_handoffs_handoff_id_service_id_row_id_key` · `CREATE UNIQUE INDEX ready_handoffs_handoff_id_service_id_row_id_key ON editorial.ready_handoffs USING btree (handoff_id, service_id, row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-500240141e26e377"></a>

- `ready_handoffs_pkey` · `CREATE UNIQUE INDEX ready_handoffs_pkey ON editorial.ready_handoffs USING btree (handoff_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-bf24579b05ca1ef4"></a>

- `handoffs_immutable` · `CREATE TRIGGER handoffs_immutable BEFORE DELETE OR UPDATE ON editorial.ready_handoffs FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-251ae4578fa41413"></a>

### table `editorial.shared_site_corrections`

**internal** · routine:editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text) writes this object (inferred)

[041_civic_positions](../../../deploy/041_civic_positions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `preview` | `jsonb` | no |  |

<a id="obj-3f228e5e52c50ed5"></a>

- `shared_site_corrections_pkey` · `PRIMARY KEY (revision_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-ef976108f60ed251"></a>

- `shared_site_corrections_preview_check` · `CHECK ((jsonb_typeof(preview) = 'array'::text))` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-075d2dd966a61b8b"></a>

- `shared_site_corrections_preview_not_null` · `NOT NULL preview` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-6f09df89f98a4802"></a>

- `shared_site_corrections_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES data.location_revisions(revision_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)
  - 0..1 children to 1 parent · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f)

<a id="obj-dc42ec8d0ca2654c"></a>

- `shared_site_corrections_revision_id_not_null` · `NOT NULL revision_id` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-df10a5c1bad748dd"></a>

- `shared_site_corrections_pkey` · `CREATE UNIQUE INDEX shared_site_corrections_pkey ON editorial.shared_site_corrections USING btree (revision_id)` · [041_civic_positions](../../../deploy/041_civic_positions.sql)

<a id="obj-fffa36850149054f"></a>

### table `editorial.visitor_analysis`

**internal** · routine:editorial.claim_visitor_analysis() reads this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `draft_id` | `uuid` | no |  |
| `request_id` | `uuid` | no |  |
| `eligible_text` | `text` | no |  |
| `state` | `text` | no |  |
| `lease` | `uuid` | yes |  |
| `lease_until` | `timestamp with time zone` | yes |  |
| `result` | `jsonb` | yes |  |

<a id="obj-b7d167f75fceabe2"></a>

- `visitor_analysis_draft_id_fkey` · `FOREIGN KEY (draft_id) REFERENCES editorial.visitor_drafts(id) ON DELETE CASCADE` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)
  - 0..1 children to 1 parent · [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

<a id="obj-78db067040f6c9b6"></a>

- `visitor_analysis_draft_id_key` · `UNIQUE (draft_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-79f976299fbc1d17"></a>

- `visitor_analysis_draft_id_not_null` · `NOT NULL draft_id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-fe52df8e33c292bd"></a>

- `visitor_analysis_eligible_text_not_null` · `NOT NULL eligible_text` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-f9729d45a5756aac"></a>

- `visitor_analysis_id_not_null` · `NOT NULL id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-86a5d32ebbb1543d"></a>

- `visitor_analysis_pkey` · `PRIMARY KEY (id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-d2c52efd88806bf2"></a>

- `visitor_analysis_request_id_not_null` · `NOT NULL request_id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-9ad4565554f6c685"></a>

- `visitor_analysis_state_check` · `CHECK ((state = ANY (ARRAY['queued'::text, 'running'::text, 'completed'::text, 'failed'::text])))` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-ca4e594f145360ae"></a>

- `visitor_analysis_state_not_null` · `NOT NULL state` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-88d9668dcfac2143"></a>

- `visitor_analysis_draft_id_key` · `CREATE UNIQUE INDEX visitor_analysis_draft_id_key ON editorial.visitor_analysis USING btree (draft_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-08ab50516b1d7776"></a>

- `visitor_analysis_pkey` · `CREATE UNIQUE INDEX visitor_analysis_pkey ON editorial.visitor_analysis USING btree (id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-bbe4f68d4d305c41"></a>

### table `editorial.visitor_citations`

**internal** · routine:editorial.purge_expired_contributions() writes this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `contribution_id` | `uuid` | no |  |
| `candidate_no` | `integer` | no |  |
| `citation` | `jsonb` | no |  |

<a id="obj-ee12d6a396b5e6ee"></a>

- `visitor_citations_candidate_no_not_null` · `NOT NULL candidate_no` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-b928d35d2dea7871"></a>

- `visitor_citations_citation_not_null` · `NOT NULL citation` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-cd35c0a33a464df4"></a>

- `visitor_citations_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.contributions(contribution_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)
  - 0..many children to 1 parent · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

<a id="obj-a1d46e2955d1a2db"></a>

- `visitor_citations_contribution_id_not_null` · `NOT NULL contribution_id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-000a9e46f7546b47"></a>

- `visitor_citations_pkey` · `PRIMARY KEY (contribution_id, candidate_no)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-4ca86f2b7ada1533"></a>

- `visitor_citations_pkey` · `CREATE UNIQUE INDEX visitor_citations_pkey ON editorial.visitor_citations USING btree (contribution_id, candidate_no)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-a8ca02e0f26ba7e4"></a>

### table `editorial.visitor_drafts`

**internal** · routine:editorial.claim_visitor_analysis() reads this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `secret_hash` | `bytea` | no |  |
| `stage_key` | `uuid` | no |  |
| `stage_digest` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '24:00:00'::interval) |
| `input` | `jsonb` | yes |  |
| `version` | `bigint` | no | 1 |
| `submitted_at` | `timestamp with time zone` | yes |  |
| `contribution_id` | `uuid` | yes |  |
| `submit_key` | `uuid` | yes |  |
| `submit_digest` | `text` | yes |  |

<a id="obj-8550b8577d7766ce"></a>

- `visitor_drafts_contribution_id_fkey` · `FOREIGN KEY (contribution_id) REFERENCES editorial.contributions(contribution_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)
  - 0..1 children to 0..1 parent · [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb)

<a id="obj-de77f951a9305eb1"></a>

- `visitor_drafts_contribution_id_key` · `UNIQUE (contribution_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-cb4c2578f30d4590"></a>

- `visitor_drafts_created_at_not_null` · `NOT NULL created_at` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-bd84fb9b43d64702"></a>

- `visitor_drafts_expires_at_not_null` · `NOT NULL expires_at` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-791e5bac7a9ab2f6"></a>

- `visitor_drafts_id_not_null` · `NOT NULL id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-f4395c6d058ea31b"></a>

- `visitor_drafts_pkey` · `PRIMARY KEY (id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-6f266d56604b9259"></a>

- `visitor_drafts_secret_hash_not_null` · `NOT NULL secret_hash` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-50093b857f9ec3ad"></a>

- `visitor_drafts_secret_hash_stage_key_key` · `UNIQUE (secret_hash, stage_key)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-011749d149c344a5"></a>

- `visitor_drafts_stage_digest_not_null` · `NOT NULL stage_digest` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-ba9645b7c43f198d"></a>

- `visitor_drafts_stage_key_not_null` · `NOT NULL stage_key` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-7dca7c191a75da35"></a>

- `visitor_drafts_version_not_null` · `NOT NULL version` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-3df63c94ea4bf3c6"></a>

- `visitor_draft_expiry` · `CREATE INDEX visitor_draft_expiry ON editorial.visitor_drafts USING btree (expires_at)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-1069aebf6590be38"></a>

- `visitor_drafts_contribution_id_key` · `CREATE UNIQUE INDEX visitor_drafts_contribution_id_key ON editorial.visitor_drafts USING btree (contribution_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-5c5738e171464fbd"></a>

- `visitor_drafts_pkey` · `CREATE UNIQUE INDEX visitor_drafts_pkey ON editorial.visitor_drafts USING btree (id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-dc7ad4633666a0d0"></a>

- `visitor_drafts_secret_hash_stage_key_key` · `CREATE UNIQUE INDEX visitor_drafts_secret_hash_stage_key_key ON editorial.visitor_drafts USING btree (secret_hash, stage_key)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-e6507cbaaeaf8c6b"></a>

### table `editorial.visitor_evidence`

**internal** · routine:editorial.purge_expired_contributions() reads this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `draft_id` | `uuid` | no |  |
| `original` | `bytea` | no |  |
| `digest` | `text` | no |  |
| `media_type` | `text` | no |  |
| `source` | `text` | yes |  |
| `fields` | `jsonb` | no | '[]'::jsonb |

<a id="obj-cac36b61efad52da"></a>

- `visitor_evidence_digest_not_null` · `NOT NULL digest` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-452a286872a55022"></a>

- `visitor_evidence_draft_id_fkey` · `FOREIGN KEY (draft_id) REFERENCES editorial.visitor_drafts(id) ON DELETE CASCADE` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)
  - 0..1 children to 1 parent · [`table:editorial.visitor_drafts`](editorial.md#obj-a8ca02e0f26ba7e4)

<a id="obj-6a07bdcf35dacdef"></a>

- `visitor_evidence_draft_id_key` · `UNIQUE (draft_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-f77bc5044944aa79"></a>

- `visitor_evidence_draft_id_not_null` · `NOT NULL draft_id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-ecdd14b2bd982ade"></a>

- `visitor_evidence_fields_not_null` · `NOT NULL fields` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-31815005ab33f06f"></a>

- `visitor_evidence_id_not_null` · `NOT NULL id` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-e5230d628f547311"></a>

- `visitor_evidence_media_type_not_null` · `NOT NULL media_type` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-272239de4ac645ec"></a>

- `visitor_evidence_original_not_null` · `NOT NULL original` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-1138d16c3d25d3b3"></a>

- `visitor_evidence_pkey` · `PRIMARY KEY (id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-8324334ffc2c700a"></a>

- `visitor_evidence_draft_id_key` · `CREATE UNIQUE INDEX visitor_evidence_draft_id_key ON editorial.visitor_evidence USING btree (draft_id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-9aec1c3fdf59ac4e"></a>

- `visitor_evidence_pkey` · `CREATE UNIQUE INDEX visitor_evidence_pkey ON editorial.visitor_evidence USING btree (id)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-c83a7839f26b6b68"></a>

### table `editorial.visitor_stage_keys`

**internal** · routine:editorial.stage_visitor_draft(text,uuid,jsonb,bytea,text) writes this object (inferred)

[039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `fingerprint` | `bytea` | no |  |

<a id="obj-d9aa4b70b17ebb2e"></a>

- `visitor_stage_keys_fingerprint_not_null` · `NOT NULL fingerprint` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-b0c0425f90e4a738"></a>

- `visitor_stage_keys_pkey` · `PRIMARY KEY (fingerprint)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-f6cca9f647cdcfba"></a>

- `visitor_stage_keys_pkey` · `CREATE UNIQUE INDEX visitor_stage_keys_pkey ON editorial.visitor_stage_keys USING btree (fingerprint)` · [039_visitor_evidence](../../../deploy/039_visitor_evidence.sql)

<a id="obj-22a19019c28ba052"></a>

### view `editorial.catalogue_heads`

**active** · app read `app/backend/api/community/catalogue.py:52` · operations read `scripts/community/repair_delivery_mode.sql:8`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

```sql
 SELECT DISTINCT ON (source_key) source_key,
    version,
    revision_id,
    draft,
    receipt,
    request_hash,
    created_at
   FROM editorial.catalogue_versions
  ORDER BY source_key, version DESC;
```

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `source_key` | `text` | yes |  |
| `version` | `integer` | yes |  |
| `revision_id` | `uuid` | yes |  |
| `draft` | `jsonb` | yes |  |
| `receipt` | `uuid` | yes |  |
| `request_hash` | `text` | yes |  |
| `created_at` | `timestamp with time zone` | yes |  |

Reads (catalogue) · [`table:editorial.catalogue_versions`](editorial.md#obj-17eef0a4aa01ac13)

<a id="obj-5e9b1d2374fe68bd"></a>

### view `editorial.catalogue_queue`

**active** · app read `app/backend/api/community/catalogue.py:63`

[082_community_catalogue](../../../deploy/082_community_catalogue.sql)

```sql
 SELECT f.archive,
    f.run,
    f.finding,
    f.source_key,
    f.payload,
    COALESCE(e.decision, (f.payload -> 'decision'::text)) AS decision
   FROM (editorial.catalogue_findings f
     LEFT JOIN LATERAL ( SELECT e_1.decision
           FROM editorial.catalogue_events e_1
          WHERE ((e_1.archive = f.archive) AND (e_1.run = f.run) AND (e_1.finding = f.finding) AND (e_1.source_key = f.source_key))
          ORDER BY e_1.version DESC
         LIMIT 1) e ON (true))
  WHERE ((f.archive = 'reviewer-tools-pilot/runtime'::text) AND (f.run = 'reviewer-tools-pilot'::text) AND (jsonb_array_length((f.payload -> 'options'::text)) > 0) AND ((COALESCE(e.decision, (f.payload -> 'decision'::text)) ->> 'action'::text) = ANY (ARRAY['pending'::text, 'deferred'::text])));
```

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `archive` | `text` | yes |  |
| `run` | `text` | yes |  |
| `finding` | `text` | yes |  |
| `source_key` | `text` | yes |  |
| `payload` | `jsonb` | yes |  |
| `decision` | `jsonb` | yes |  |

Reads (catalogue) · [`table:editorial.catalogue_events`](editorial.md#obj-265a8395f4154d6a), [`table:editorial.catalogue_findings`](editorial.md#obj-3b693043fffb54d7)
