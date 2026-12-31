# governance

[Inventory](README.md) · [operations](../../contracts/operations.md) · [sync](../../contracts/sync.md) · [directory](../../contracts/directory.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-4425cb16152ee427"></a>

### routine `governance.adopt_taxonomy_release(uuid,uuid,date,date,text)`

**active** · importer call `sync/taxonomy.py:26`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(territory uuid, release uuid, date_from date, date_until date, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-8ffebda5555b1105"></a>

### routine `governance.affected_territories(uuid,uuid)`

**internal** · routine:editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target_entity uuid, target_revision uuid) → SETOF uuid`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-6a7180add1726bf3"></a>

### routine `governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Dispatches (registration) · [`routine:governance.save_calendar_event(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-a22b2ba69d4e8de9), [`routine:governance.save_calendar_links(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-13d695b73d106b08), [`routine:governance.save_classifications(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-bd619abdb4ffb748), [`routine:governance.save_offering_facts(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-21d2ef84511f20fe), [`routine:governance.save_schedules(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-707948e30350c153), [`routine:governance.save_service_sites(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-11723cd8f1b0fb85), [`routine:governance.save_taxonomy_entity(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-c95b3fef6ce7ac70)

Mentions (inferred) · [`table:governance.revision_extensions`](governance.md#obj-84f5095a9e4a3fcc)

Reads (inferred) · [`table:governance.revision_extensions`](governance.md#obj-84f5095a9e4a3fcc)

<a id="obj-f3413b40bf6d3886"></a>

### routine `governance.bind_original(uuid,uuid,text,text,text,uuid)`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, field text, text_value text, language text, component uuid DEFAULT NULL::uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

Writes (inferred) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e)

<a id="obj-4229171b9aa4d324"></a>

### routine `governance.calendar_state(uuid,text,uuid,timestamp with time zone)`

**internal** · routine:api.opening(uuid,timestamp with time zone,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, scope text, contact uuid, instant timestamp with time zone) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.eligible_schedules(uuid,text,uuid,timestamp with time zone)`](governance.md#obj-ea3b1dedc4d31664), [`routine:governance.weekly_state(uuid,text,uuid,timestamp with time zone)`](governance.md#obj-d461394ef78e180e)

Mentions (inferred) · [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

Reads (inferred) · [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-e68ed24cac6a2e2f"></a>

### routine `governance.capture_private_contact_revision(uuid,uuid)`

**internal** · routine:governance.capture_publication_contact_protections() calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(revision uuid, publication uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.protection_contact_keys(text,text,text)`](governance.md#obj-f703425b80b9629c), [`routine:governance.protection_phone_uncertain(text,text,text)`](governance.md#obj-1bc0741a98f03181)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

Writes (inferred) · [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1)

<a id="obj-9ddc49b65faae35d"></a>

### routine `governance.capture_publication_contact_protections()`

**internal** · Trigger target of trigger:governance.publications.capture_contact_protections

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.capture_private_contact_revision(uuid,uuid)`](governance.md#obj-e68ed24cac6a2e2f), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.propagate_contact_protection_scopes()`](governance.md#obj-b777b9a56e81c451)

Reads (inferred) · [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-ffa2ee038426550a"></a>

### routine `governance.check_evidence_open()`

**internal** · Trigger target of trigger:governance.value_evidence.open_evidence

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-caa14dbeffab2a6e"></a>

### routine `governance.check_offering_redirect()`

**internal** · Trigger target of trigger:governance.published_heads.published_offering_redirect

[042_offering_facts](../../../deploy/042_offering_facts.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.require_admin()`](access.md#obj-195cb18206d1f8b2), [`routine:governance.offering_destination(uuid)`](governance.md#obj-cce6d46709a1ffde)

Reads (inferred) · [`table:data.offering_matches`](data.md#obj-d741ff6450576cc2)

<a id="obj-610b570e9cfc5a1f"></a>

### routine `governance.check_open_revision()`

**internal** · Trigger target of trigger:data.access_conditions.open_revision

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-44c75143e7119f74"></a>

### routine `governance.check_open_taxonomy_release()`

**internal** · Trigger target of trigger:taxonomy.broader_links.open_release

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9)

<a id="obj-af0ee265b5d54e5d"></a>

### routine `governance.check_payload_content()`

**internal** · Trigger target of trigger:data.access_conditions.content_binding

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e)

<a id="obj-41ef6789412cf431"></a>

### routine `governance.check_schedule()`

**internal** · Trigger target of trigger:data.schedules.schedule_semantics

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-1006faa1465a4628"></a>

### routine `governance.check_schedule_interval()`

**internal** · Trigger target of trigger:data.schedule_intervals.interval_semantics

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.schedule_days`](data.md#obj-a821d66332b83fed)

<a id="obj-8c147143cb48ed4a"></a>

### routine `governance.check_taxonomy_adoption()`

**internal** · Trigger target of trigger:taxonomy.territory_adoptions.no_overlap

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.release_axes`](taxonomy.md#obj-70b6e586f47a145a), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-6c6124a7220ce86c"></a>

### routine `governance.check_taxonomy_edge()`

**internal** · Trigger target of trigger:taxonomy.broader_links.acyclic

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b)

<a id="obj-82fc0aecdfd1f81e"></a>

### routine `governance.civil_occurrences(timestamp without time zone,text)`

**internal** · routine:api.opening(uuid,timestamp with time zone,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(civil timestamp without time zone, zone text) → SETOF timestamp with time zone`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-943a847d3787ef65"></a>

### routine `governance.clock_changes(text,timestamp with time zone,timestamp with time zone)`

**internal** · routine:api.opening(uuid,timestamp with time zone,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(zone text, lo timestamp with time zone, hi timestamp with time zone) → SETOF timestamp with time zone`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-80d8f33ca2ec1ae5"></a>

### routine `governance.contact_aliases(text,text)`

**internal** · routine:api.linked_service_supplements(uuid,text) calls this object (inferred)

[008_contact_aliases](../../../deploy/008_contact_aliases.sql)

`(channel text, value text) → text[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.contact_fingerprint(text,text)`](governance.md#obj-079e23e82d8703fd)

<a id="obj-45fc3c7ddb50c759"></a>

### routine `governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`

**internal** · routine:api.linked_service_supplements(uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(state jsonb, channel text, value text, label text, secondary boolean) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_contact_keys(text,text,text)`](governance.md#obj-f703425b80b9629c), [`routine:governance.protection_phone_keys(text)`](governance.md#obj-58065806b08fcb11), [`routine:governance.protection_phone_uncertain(text,text,text)`](governance.md#obj-1bc0741a98f03181)

<a id="obj-079e23e82d8703fd"></a>

### routine `governance.contact_fingerprint(text,text)`

**internal** · routine:governance.contact_aliases(text,text) calls this object (inferred)

[007_linked_supplements](../../../deploy/007_linked_supplements.sql)

`(channel text, value text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-e4b3c96b291c04b0"></a>

### routine `governance.create_calendar(text,text,uuid)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(code text, name text, territory uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:governance.exception_calendars`](governance.md#obj-844287a05c4cc125)

<a id="obj-6876e30523fea58d"></a>

### routine `governance.create_taxonomy_axis(uuid,text)`

**active** · importer call `sync/taxonomy.py:41`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(vocabulary uuid, code text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Writes (inferred) · [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c)

<a id="obj-2f1c98a5cbed8226"></a>

### routine `governance.current_actor()`

**active** · app call `app/backend/api/community/candidates.py:45` · importer-dev call `sync/library.py:71`

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql) → [010_access](../../../deploy/010_access.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c)

Reads (inferred) · [`table:access.request_actors`](access.md#obj-7e18a0d3cfa106e6), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-4e939538b8761ddb"></a>

### routine `governance.draft_diagnostics(uuid)`

**internal** · routine:governance.prior_directory_diagnostics(uuid) calls this object (inferred)

[002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target uuid) → TABLE(code text, field text)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-efc8d90739383a13"></a>

### routine `governance.effective_contact_protections(uuid)`

**internal** · routine:api.linked_service_supplements(uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(service uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_contact_keys(text,text,text)`](governance.md#obj-f703425b80b9629c), [`routine:governance.protection_phone_uncertain(text,text,text)`](governance.md#obj-1bc0741a98f03181), [`routine:governance.protection_service_group(uuid)`](governance.md#obj-0ee00b1394aa2868)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-ea3b1dedc4d31664"></a>

### routine `governance.eligible_schedules(uuid,text,uuid,timestamp with time zone)`

**internal** · routine:api.weekly_opening(uuid,timestamp with time zone,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, scope text, contact uuid, instant timestamp with time zone) → SETOF data.schedules`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

<a id="obj-603a47e4141bfb5f"></a>

### routine `governance.fork_taxonomy_release(uuid,uuid,text,text,text)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(source_release uuid, target_territory uuid, new_code text, new_version text, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.create_taxonomy_axis(uuid,text)`](governance.md#obj-6876e30523fea58d), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.freeze_taxonomy_release(uuid,text,jsonb,jsonb,jsonb,text)`](governance.md#obj-6b701f0860c4a8ab), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.publish_revision(uuid,uuid,uuid)`](governance.md#obj-a371da23b2cc8a8c), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.review_revision(uuid,uuid,text,text)`](governance.md#obj-88416d55b021384b), [`routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`](governance.md#obj-a517744142c06c57)

Mentions (inferred) · [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9)

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b), [`table:taxonomy.release_axes`](taxonomy.md#obj-70b6e586f47a145a), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b)

<a id="obj-6b701f0860c4a8ab"></a>

### routine `governance.freeze_taxonomy_release(uuid,text,jsonb,jsonb,jsonb,text)`

**active** · importer call `sync/taxonomy.py:53`

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(vocabulary_revision uuid, version text, axes jsonb, terms jsonb, edges jsonb, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`table:taxonomy.vocabulary_revisions`](taxonomy.md#obj-583b7c38cda7dd37)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b), [`table:taxonomy.release_axes`](taxonomy.md#obj-70b6e586f47a145a), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9)

<a id="obj-9f136d96f54a35b1"></a>

### routine `governance.invalidate_calendar_consumers()`

**internal** · Trigger target of trigger:governance.published_heads.calendar_consumers

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Writes (inferred) · [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0)

<a id="obj-b545e867a5f44b9a"></a>

### routine `governance.invalidate_verification_consumers()`

**internal** · Trigger target of trigger:governance.verifications.verification_consumers

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Writes (inferred) · [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0)

<a id="obj-c7a0c28b0efdf3da"></a>

### routine `governance.link_source_services(uuid,text,uuid,text,text,text,text)`

**active** · importer call `sync/db.py:295`

[005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(a_dataset uuid, a_service_key text, b_dataset uuid, b_service_key text, kind text, principal_side text, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_sync EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:governance.source_service_links`](governance.md#obj-791f348fa33af5ad)

<a id="obj-c5bf45b7086b2649"></a>

### routine `governance.lock_expected(uuid,uuid,uuid,boolean)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(entity uuid, expected_work uuid, expected_public uuid, check_work boolean DEFAULT true) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-1047be461f1196b1"></a>

### routine `governance.lock_operation()`

**active** · app call `app/backend/api/community/library.py:158` · importer call `sync/db.py:84`

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_sync EXECUTE

<a id="obj-cce6d46709a1ffde"></a>

### routine `governance.offering_destination(uuid)`

**internal** · routine:governance.check_offering_redirect() calls this object (inferred)

[042_offering_facts](../../../deploy/042_offering_facts.sql)

`(service uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.offering_matches`](data.md#obj-d741ff6450576cc2), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-ec25b45d15ce5b43"></a>

### routine `governance.owned_component(uuid,text,uuid)`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(owner uuid, kind text, wanted uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.components`](data.md#obj-88852667414105f6)

Writes (inferred) · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-386ec283a21711cf"></a>

### routine `governance.prior_directory_diagnostics(uuid)`

**internal** · routine:governance.publication_diagnostics(uuid) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target uuid) → TABLE(code text, field text)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.draft_diagnostics(uuid)`](governance.md#obj-4e939538b8761ddb)

Reads (inferred) · [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-cf2f4710224eea3f"></a>

### routine `governance.prioritize_language(uuid,text,integer,boolean,text)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(territory uuid, language text, priority integer, enabled boolean, note text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.public_content(uuid)`](governance.md#obj-86140b1c658ebe81), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.translation_scope(uuid)`](governance.md#obj-34bf5fdd6680fb10)

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:i18n.territory_language_priorities`](i18n.md#obj-9f4bd01e53d23148), [`table:i18n.translation_update_requests`](i18n.md#obj-8cf88d098a5f548e)

<a id="obj-b777b9a56e81c451"></a>

### routine `governance.propagate_contact_protection_scopes()`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`() → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.protection_service_group(uuid)`](governance.md#obj-0ee00b1394aa2868), [`routine:governance.resolved_source_links()`](governance.md#obj-acb56eaf7969b211)

Reads (inferred) · [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1)

Writes (inferred) · [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e)

<a id="obj-6662811cd114ca38"></a>

### routine `governance.propose_translation(uuid,text,text,text,text,uuid,text)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(content uuid, language text, text_value text, class text, model text, previous uuid, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.translation_scope(uuid)`](governance.md#obj-34bf5fdd6680fb10)

Reads (inferred) · [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

<a id="obj-60dd16010645015d"></a>

### routine `governance.protect_revision()`

**internal** · Trigger target of trigger:governance.entity_revisions.protect_revision

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-261f216fb188ecf6"></a>

### routine `governance.protect_taxonomy_release()`

**internal** · Trigger target of trigger:taxonomy.releases.immutable

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-f703425b80b9629c"></a>

### routine `governance.protection_contact_keys(text,text,text)`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(channel text, value text, label text) → text[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_phone_keys(text)`](governance.md#obj-58065806b08fcb11), [`routine:governance.protection_phone_labelled(text,text)`](governance.md#obj-36736142b0a374eb), [`routine:governance.protection_phone_text(text)`](governance.md#obj-b97a16a5f1ef98ad)

<a id="obj-b4878f8277569355"></a>

### routine `governance.protection_phone_key(text)`

**internal** · routine:governance.protection_phone_keys(text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(value text) → text`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_phone_text(text)`](governance.md#obj-b97a16a5f1ef98ad)

<a id="obj-58065806b08fcb11"></a>

### routine `governance.protection_phone_keys(text)`

**internal** · routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(value text) → text[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_phone_key(text)`](governance.md#obj-b4878f8277569355), [`routine:governance.protection_phone_text(text)`](governance.md#obj-b97a16a5f1ef98ad)

<a id="obj-36736142b0a374eb"></a>

### routine `governance.protection_phone_labelled(text,text)`

**internal** · routine:governance.protection_contact_keys(text,text,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(value text, label text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_phone_whitespace(text)`](governance.md#obj-4e2d3b3b90cb3ed1)

<a id="obj-b97a16a5f1ef98ad"></a>

### routine `governance.protection_phone_text(text)`

**internal** · routine:governance.protection_contact_keys(text,text,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(value text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_phone_whitespace(text)`](governance.md#obj-4e2d3b3b90cb3ed1)

<a id="obj-1bc0741a98f03181"></a>

### routine `governance.protection_phone_uncertain(text,text,text)`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(channel text, value text, label text DEFAULT NULL::text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_contact_keys(text,text,text)`](governance.md#obj-f703425b80b9629c), [`routine:governance.protection_phone_labelled(text,text)`](governance.md#obj-36736142b0a374eb), [`routine:governance.protection_phone_text(text)`](governance.md#obj-b97a16a5f1ef98ad)

<a id="obj-4e2d3b3b90cb3ed1"></a>

### routine `governance.protection_phone_whitespace(text)`

**internal** · routine:preparation.redact_text(uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(value text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-0ee00b1394aa2868"></a>

### routine `governance.protection_service_group(uuid)`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(service uuid) → SETOF uuid`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.resolved_source_links()`](governance.md#obj-acb56eaf7969b211)

<a id="obj-86140b1c658ebe81"></a>

### routine `governance.public_content(uuid)`

**internal** · routine:api.resolve_text(uuid,text) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql) → [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(content uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:api.service_contact_visible(uuid,uuid,uuid,uuid)`](api.md#obj-117b164af64dcfa0), [`routine:governance.contact_allowed_by_protection(jsonb,text,text,text,boolean)`](governance.md#obj-45fc3c7ddb50c759), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-184d8f871d42ca8e"></a>

### routine `governance.publication_diagnostics(uuid)`

**internal** · routine:preparation.mark_offering_ready(uuid,uuid,uuid,uuid,uuid,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql) → [020_community_acceptance](../../../deploy/020_community_acceptance.sql)

`(target uuid) → TABLE(code text, field text)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.prior_directory_diagnostics(uuid)`](governance.md#obj-386ec283a21711cf)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:editorial.community_evidence`](editorial.md#obj-99c02fa288843018), [`table:governance.community_source_admissions`](governance.md#obj-07866a5574af7cb4), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b)

<a id="obj-ec63d134616516fb"></a>

### routine `governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text)`

**active** · app call `app/backend/api/moderation/decisions.py:248`

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql) → [010_access](../../../deploy/010_access.sql)

`(target uuid, approved_decision uuid, expected_public uuid, protection_ids uuid[], scope_service uuid, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE · egi_privacy_moderator EXECUTE

Calls (inferred) · [`routine:access.editorial_login()`](access.md#obj-7e36a89793f03e7c), [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.propagate_contact_protection_scopes()`](governance.md#obj-b777b9a56e81c451), [`routine:governance.protection_contact_keys(text,text,text)`](governance.md#obj-f703425b80b9629c), [`routine:governance.protection_phone_uncertain(text,text,text)`](governance.md#obj-1bc0741a98f03181), [`routine:governance.protection_service_group(uuid)`](governance.md#obj-0ee00b1394aa2868), [`routine:governance.publish_revision(uuid,uuid,uuid)`](governance.md#obj-a371da23b2cc8a8c), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Mentions (inferred) · [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:governance.actor_grants`](governance.md#obj-a89bc8f4411bc8b1), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6)

<a id="obj-a371da23b2cc8a8c"></a>

### routine `governance.publish_revision(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/publication.py:54` · importer call `sync/db.py:269`

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target uuid, approved_decision uuid, expected_public uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.require_publishable(uuid)`](governance.md#obj-b1feaaa2357ebffc)

Mentions (inferred) · [`table:governance.submissions`](governance.md#obj-61be9013dab241ce)

Reads (inferred) · [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.review_decisions`](governance.md#obj-c4e50ce45bc65e49), [`table:governance.submissions`](governance.md#obj-61be9013dab241ce)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-b4484e1a1e72d9f1"></a>

### routine `governance.publish_translation(uuid,uuid,uuid,text)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(translation uuid, review uuid, expected_publication uuid, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.public_content(uuid)`](governance.md#obj-86140b1c658ebe81), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.translation_scope(uuid)`](governance.md#obj-34bf5fdd6680fb10)

Mentions (inferred) · [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

Reads (inferred) · [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33), [`table:i18n.translation_reviews`](i18n.md#obj-9b11b9893e052bbc), [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33), [`table:i18n.translation_publications`](i18n.md#obj-4289cc72cf438d85)

<a id="obj-845551a142d24230"></a>

### routine `governance.queue_translation_updates()`

**internal** · Trigger target of trigger:governance.published_heads.translation_updates

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105)

Reads (inferred) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:i18n.territory_language_priorities`](i18n.md#obj-9f4bd01e53d23148), [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33), [`table:i18n.translation_publications`](i18n.md#obj-4289cc72cf438d85)

Writes (inferred) · [`table:i18n.translation_update_requests`](i18n.md#obj-8cf88d098a5f548e)

<a id="obj-3cc873a559c50a11"></a>

### routine `governance.read_contact_protections(uuid)`

**active** · app call `app/backend/api/moderation/workspace.py:229` · importer call `sync/db.py:123`

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql) → [010_access](../../../deploy/010_access.sql)

`(service uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE · egi_privacy_moderator EXECUTE · egi_sync EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.effective_contact_protections(uuid)`](governance.md#obj-efc8d90739383a13), [`routine:governance.protection_service_group(uuid)`](governance.md#obj-0ee00b1394aa2868), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-61f235f26c9bf6d7"></a>

### routine `governance.record_sync_version(uuid,text,boolean,uuid,uuid,jsonb)`

**active** · importer call `sync/db.py:290`

[005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(dataset uuid, digest text, publish boolean, expected_latest uuid, restores uuid, entries jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_sync EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:governance.sync_entries`](governance.md#obj-f7f0c239e2ef5986), [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-89b6b3ba8404b1fb"></a>

### routine `governance.refresh_contact_protection_scopes()`

**internal** · Trigger target of trigger:governance.source_service_links.contact_protection_links

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.propagate_contact_protection_scopes()`](governance.md#obj-b777b9a56e81c451)

<a id="obj-e5e76a00b224c786"></a>

### routine `governance.register_language(text,text,text,text,text)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(code text, native_name text, english_name text, direction text, note text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:i18n.languages`](i18n.md#obj-e40f5eb1001a6f94)

<a id="obj-7a934acd50cee414"></a>

### routine `governance.reject_mutation()`

**internal** · Trigger target of trigger:audit.events.immutable

[001_foundation](../../../deploy/001_foundation.sql) → [002_canonical](../../../deploy/002_canonical.sql) → [003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-db61c7938613d248"></a>

### routine `governance.require_capability(text,uuid[])`

**internal** · routine:editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(cap text, territories uuid[]) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:governance.actor_grants`](governance.md#obj-a89bc8f4411bc8b1)

<a id="obj-b1feaaa2357ebffc"></a>

### routine `governance.require_publishable(uuid)`

**internal** · routine:governance.publish_revision(uuid,uuid,uuid) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.publication_diagnostics(uuid)`](governance.md#obj-184d8f871d42ca8e)

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-acb56eaf7969b211"></a>

### routine `governance.resolved_source_links()`

**internal** · routine:api.linked_service_supplements(uuid,text) calls this object (inferred)

[007_linked_supplements](../../../deploy/007_linked_supplements.sql)

`() → TABLE(principal_id uuid, secondary_id uuid, relation text, link_sequence bigint)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.source_service_links`](governance.md#obj-791f348fa33af5ad), [`table:governance.sync_entries`](governance.md#obj-f7f0c239e2ef5986), [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-e0e2121b40581004"></a>

### routine `governance.restore_revision(uuid,uuid,uuid,text)`

**active** · importer call `sync/db.py:277`

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(source_revision uuid, expected_work uuid, expected_public uuid, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Mentions (inferred) · [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.location_organizations`](data.md#obj-8f93247f87a43e38), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_languages`](data.md#obj-65bad7e8c3b8caf9), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:geo.service_coverage`](geo.md#obj-7aee2a216ec6c0bd), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:geo.territory_revisions`](geo.md#obj-95f504e79ffc3595), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.revision_extensions`](governance.md#obj-84f5095a9e4a3fcc), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e)

Restores (registration) · [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:data.offering_matches`](data.md#obj-d741ff6450576cc2), [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5), [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.vocabulary_revisions`](taxonomy.md#obj-583b7c38cda7dd37)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.submissions`](governance.md#obj-61be9013dab241ce), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e)

<a id="obj-deda7d1ebc78afef"></a>

### routine `governance.retain_contact_protection_context()`

**internal** · Trigger target of trigger:governance.published_heads.retain_contact_protections

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.retain_current_contact_protections(uuid)`](governance.md#obj-8413ceb9e7152a59)

Reads (inferred) · [`table:governance.sync_entries`](governance.md#obj-f7f0c239e2ef5986), [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-8413ceb9e7152a59"></a>

### routine `governance.retain_current_contact_protections(uuid)`

**internal** · routine:governance.retain_contact_protection_context() calls this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

`(service uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.capture_private_contact_revision(uuid,uuid)`](governance.md#obj-e68ed24cac6a2e2f), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.propagate_contact_protection_scopes()`](governance.md#obj-b777b9a56e81c451), [`routine:governance.protection_service_group(uuid)`](governance.md#obj-0ee00b1394aa2868)

Reads (inferred) · [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-88416d55b021384b"></a>

### routine `governance.review_revision(uuid,uuid,text,text)`

**active** · app call `app/backend/api/community/publication.py:53` · importer call `sync/db.py:268`

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target uuid, expected_public uuid, outcome text, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.require_publishable(uuid)`](governance.md#obj-b1feaaa2357ebffc)

Mentions (inferred) · [`table:governance.submissions`](governance.md#obj-61be9013dab241ce)

Reads (inferred) · [`table:governance.submissions`](governance.md#obj-61be9013dab241ce)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:governance.review_decisions`](governance.md#obj-c4e50ce45bc65e49)

<a id="obj-ac5a787c18848eab"></a>

### routine `governance.review_translation(uuid,text,text)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(translation uuid, outcome text, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.translation_scope(uuid)`](governance.md#obj-34bf5fdd6680fb10)

Mentions (inferred) · [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

Reads (inferred) · [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

Writes (inferred) · [`table:i18n.translation_reviews`](i18n.md#obj-9b11b9893e052bbc)

<a id="obj-a22b2ba69d4e8de9"></a>

### routine `governance.save_calendar_event(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Reads (inferred) · [`table:governance.exception_calendars`](governance.md#obj-844287a05c4cc125), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e)

Writes (inferred) · [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969)

<a id="obj-13d695b73d106b08"></a>

### routine `governance.save_calendar_links(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.owned_component(uuid,text,uuid)`](governance.md#obj-ec25b45d15ce5b43), [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Reads (inferred) · [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.exception_calendars`](governance.md#obj-844287a05c4cc125), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969)

Writes (inferred) · [`table:data.exception_intervals`](data.md#obj-1c056ddc5c229f3e), [`table:data.schedule_calendar_links`](data.md#obj-bf1a6abfac4dfb01), [`table:data.schedule_exception_effects`](data.md#obj-0f1a0a934928c1c1)

<a id="obj-bd619abdb4ffb748"></a>

### routine `governance.save_classifications(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Mentions (inferred) · [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

Reads (inferred) · [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

Writes (inferred) · [`table:taxonomy.assignments`](taxonomy.md#obj-e96f0430435ae9c0)

<a id="obj-21d2ef84511f20fe"></a>

### routine `governance.save_offering_facts(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[042_offering_facts](../../../deploy/042_offering_facts.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Writes (inferred) · [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:data.offering_matches`](data.md#obj-d741ff6450576cc2)

<a id="obj-a517744142c06c57"></a>

### routine `governance.save_revision(text,uuid,uuid,uuid,jsonb,text)`

**active** · app call `app/backend/api/community/decisions.py:127` · importer call `sync/db.py:261` · operations call `scripts/community/repair_delivery_mode.sql:16`

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(kind text, entity uuid, expected_work uuid, expected_public uuid, body jsonb, note text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text)`](governance.md#obj-6a7180add1726bf3), [`routine:governance.bind_original(uuid,uuid,text,text,text,uuid)`](governance.md#obj-f3413b40bf6d3886), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.owned_component(uuid,text,uuid)`](governance.md#obj-ec25b45d15ce5b43), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Reads (inferred) · [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.revision_extensions`](governance.md#obj-84f5095a9e4a3fcc)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:data.access_conditions`](data.md#obj-581fccd44cb2b5b7), [`table:data.addresses`](data.md#obj-dd7e1e8efe9b5bc0), [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:data.location_organizations`](data.md#obj-8f93247f87a43e38), [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.locations`](data.md#obj-177aac8ba1b74225), [`table:data.organization_revisions`](data.md#obj-42a2cfe288941158), [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_languages`](data.md#obj-65bad7e8c3b8caf9), [`table:data.service_organizations`](data.md#obj-ef045402313d3b0e), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:geo.service_coverage`](geo.md#obj-7aee2a216ec6c0bd), [`table:geo.service_memberships`](geo.md#obj-e032a60af6a702ca), [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:geo.territory_revisions`](geo.md#obj-95f504e79ffc3595), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969), [`table:governance.submissions`](governance.md#obj-61be9013dab241ce), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-707948e30350c153"></a>

### routine `governance.save_schedules(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.owned_component(uuid,text,uuid)`](governance.md#obj-ec25b45d15ce5b43), [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Reads (inferred) · [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734)

Writes (inferred) · [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

<a id="obj-11723cd8f1b0fb85"></a>

### routine `governance.save_service_sites(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[115_preparation_sites](../../../deploy/115_preparation_sites.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.validate_site_fields(jsonb)`](editorial.md#obj-d3d97188abf22828), [`routine:governance.bind_original(uuid,uuid,text,text,text,uuid)`](governance.md#obj-f3413b40bf6d3886), [`routine:governance.owned_component(uuid,text,uuid)`](governance.md#obj-ec25b45d15ce5b43), [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

Writes (inferred) · [`table:data.service_place_details`](data.md#obj-3d3aa4863366ff99), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a)

<a id="obj-c95b3fef6ce7ac70"></a>

### routine `governance.save_taxonomy_entity(uuid,uuid,text,jsonb,jsonb,text)`

**internal** · routine:governance.apply_revision_extensions(uuid,uuid,text,jsonb,jsonb,text) dispatches this object (registration)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, kind text, body jsonb, evidence jsonb, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.select_value(uuid,uuid,text,uuid,jsonb,text)`](governance.md#obj-6fadd7faf48bf8b6)

Reads (inferred) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`table:taxonomy.vocabularies`](taxonomy.md#obj-c7e800df4a898a5c)

Writes (inferred) · [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`table:taxonomy.vocabularies`](taxonomy.md#obj-c7e800df4a898a5c), [`table:taxonomy.vocabulary_revisions`](taxonomy.md#obj-583b7c38cda7dd37)

<a id="obj-6fadd7faf48bf8b6"></a>

### routine `governance.select_value(uuid,uuid,text,uuid,jsonb,text)`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, owner uuid, field text, component uuid, evidence jsonb, note text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Writes (inferred) · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1), [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b)

<a id="obj-2a01c3ee0439f796"></a>

### routine `governance.supplement_provenance(uuid)`

**internal** · routine:api.linked_service_supplements(uuid,text) calls this object (inferred)

[007_linked_supplements](../../../deploy/007_linked_supplements.sql)

`(decision uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:governance.value_evidence`](governance.md#obj-b3dee45a0e8fab8b), [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4), [`table:sources.captures`](sources.md#obj-f99f6bdfb6d82130), [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec), [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f), [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-e3ee272046661889"></a>

### routine `governance.supplement_text(uuid,uuid,text)`

**internal** · routine:api.linked_service_supplements(uuid,text) calls this object (inferred)

[007_linked_supplements](../../../deploy/007_linked_supplements.sql)

`(content uuid, revision uuid, preferred text) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33), [`table:i18n.translation_publications`](i18n.md#obj-4289cc72cf438d85), [`table:i18n.translations`](i18n.md#obj-1dbcbd46d3d1e9c1)

<a id="obj-34bf5fdd6680fb10"></a>

### routine `governance.translation_scope(uuid)`

**internal** · 004_directory checks scope during translation proposals, reviews and publication.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(content uuid) → uuid[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105)

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9)

<a id="obj-e26209ef4f51603c"></a>

### routine `governance.translation_worklist(uuid)`

**unknown** · No direct call confirmed. Check manual egi_writer workflows and the directory contract for external administration.

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(territory uuid DEFAULT NULL::uuid) → SETOF governance.translation_work`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:governance.translation_scope(uuid)`](governance.md#obj-34bf5fdd6680fb10)

Reads (inferred) · [`view:governance.translation_work`](governance.md#obj-6e37e601033717c7)

<a id="obj-11fbb54b309c73ff"></a>

### routine `governance.verify_revision(uuid,text,text,uuid,timestamp with time zone,text,text,text)`

**internal** · routine:editorial.verify_position(uuid,uuid,text,text,text) calls this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(target uuid, scope text, field text, component uuid, checked timestamp with time zone, method text, evidence text, outcome text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Reads (inferred) · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:governance.verifications`](governance.md#obj-64c229afa04133cd)

<a id="obj-d461394ef78e180e"></a>

### routine `governance.weekly_state(uuid,text,uuid,timestamp with time zone)`

**internal** · routine:api.weekly_opening(uuid,timestamp with time zone,text,uuid) calls this object (inferred)

[004_directory](../../../deploy/004_directory.sql) → [005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(rev uuid, scope text, contact uuid, instant timestamp with time zone) → text`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.eligible_schedules(uuid,text,uuid,timestamp with time zone)`](governance.md#obj-ea3b1dedc4d31664)

Mentions (inferred) · [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedules`](data.md#obj-2c0bcf50e4ec29b5)

Reads (inferred) · [`table:data.schedule_days`](data.md#obj-a821d66332b83fed), [`table:data.schedule_intervals`](data.md#obj-29bc4769f87ca734)

<a id="obj-3a808242aaa26488"></a>

### routine `governance.withdraw_orphan_location(uuid,uuid,text)`

**active** · importer call `sync/db.py:285`

[006_hardening](../../../deploy/006_hardening.sql)

`(location uuid, expected_public uuid, note text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Mentions (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.locations`](data.md#obj-177aac8ba1b74225), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-2e206cffd69afdc7"></a>

### routine `governance.withdraw_service(uuid,uuid,text,text)`

**active** · importer call `sync/db.py:281`

[005_sync](../../../deploy/005_sync.sql) → [006_hardening](../../../deploy/006_hardening.sql)

`(service uuid, expected_public uuid, cause text, note text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_writer EXECUTE · egi_editorial via egi_writer EXECUTE · egi_library_operator via egi_writer EXECUTE · egi_sync via egi_writer EXECUTE

Calls (inferred) · [`routine:governance.affected_territories(uuid,uuid)`](governance.md#obj-8ffebda5555b1105), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226), [`routine:governance.lock_expected(uuid,uuid,uuid,boolean)`](governance.md#obj-c5bf45b7086b2649), [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248)

Mentions (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Reads (inferred) · [`table:data.location_revisions`](data.md#obj-2aaaa52b8937748f), [`table:data.service_contact_links`](data.md#obj-c9980143a59fc6c1), [`table:data.service_places`](data.md#obj-567f6b8d9b8e6a4a), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

Writes (inferred) · [`table:audit.events`](audit.md#obj-7741596d7d7cb94b), [`table:audit.public_changes`](audit.md#obj-941c2570bb11d2f0), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d)

<a id="obj-9e73495ca3d28095"></a>

### schema `governance`

**internal** · Namespace for its listed objects

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

Owner `OWNER` · egi_privacy_moderator USAGE · egi_writer USAGE · egi_editorial via egi_writer USAGE · egi_library_operator via egi_writer USAGE · egi_sync via egi_writer USAGE

<a id="obj-a17b53278e3d0301"></a>

### sequence `governance.review_decisions_decision_sequence_seq`

**internal** · Structural support for governance.review_decisions

[003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:governance.review_decisions`](governance.md#obj-c4e50ce45bc65e49)

<a id="obj-70d65d7eb84a14d1"></a>

### sequence `governance.source_service_links_link_sequence_seq`

**internal** · Structural support for governance.source_service_links

[005_sync](../../../deploy/005_sync.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:governance.source_service_links`](governance.md#obj-791f348fa33af5ad)

<a id="obj-05d6f7dcedb8c7aa"></a>

### sequence `governance.sync_versions_version_sequence_seq`

**internal** · Structural support for governance.sync_versions

[005_sync](../../../deploy/005_sync.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-a89bc8f4411bc8b1"></a>

### table `governance.actor_grants`

**active** · importer write `sync/bootstrap.py:62`

[003_governance](../../../deploy/003_governance.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `grant_id` | `uuid` | no | gen_random_uuid() |
| `actor_id` | `uuid` | no |  |
| `capability` | `text` | no |  |
| `territory_id` | `uuid` | yes |  |
| `valid_from` | `timestamp with time zone` | no | '-infinity'::timestamp with time zone |
| `valid_until` | `timestamp with time zone` | yes |  |

<a id="obj-509697c6cb4751b5"></a>

- `actor_grants_actor_id_capability_territory_id_key` · `UNIQUE NULLS NOT DISTINCT (actor_id, capability, territory_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-54d7fcec3cef2831"></a>

- `actor_grants_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-acabf1ea4a42e5b0"></a>

- `actor_grants_actor_id_not_null` · `NOT NULL actor_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-3394b1336158a30d"></a>

- `actor_grants_capability_check` · `CHECK ((capability = ANY (ARRAY['propose'::text, 'approve'::text, 'publish'::text, 'verify'::text, 'release_protection'::text])))` · [010_access](../../../deploy/010_access.sql)

<a id="obj-61f5439c79a45706"></a>

- `actor_grants_capability_not_null` · `NOT NULL capability` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-de6ec5d4449a151c"></a>

- `actor_grants_check` · `CHECK (((valid_until IS NULL) OR (valid_until > valid_from)))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-b034db9a0c24397b"></a>

- `actor_grants_grant_id_not_null` · `NOT NULL grant_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-5494b39acfe23129"></a>

- `actor_grants_pkey` · `PRIMARY KEY (grant_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-7cba43ad4886e240"></a>

- `actor_grants_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 0..1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-767f354d6b7f54fc"></a>

- `actor_grants_valid_from_not_null` · `NOT NULL valid_from` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-f2862906758c1f72"></a>

- `actor_grants_actor_id_capability_territory_id_key` · `CREATE UNIQUE INDEX actor_grants_actor_id_capability_territory_id_key ON governance.actor_grants USING btree (actor_id, capability, territory_id) NULLS NOT DISTINCT` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-efc212b452c4e236"></a>

- `actor_grants_pkey` · `CREATE UNIQUE INDEX actor_grants_pkey ON governance.actor_grants USING btree (grant_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-bb388308b090762d"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.actor_grants FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('metadata')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-d7d24ed755585ecb"></a>

- `local_capability_epoch` · `CREATE TRIGGER local_capability_epoch AFTER INSERT OR DELETE OR UPDATE ON governance.actor_grants FOR EACH ROW EXECUTE FUNCTION editorial.invalidate_local_epoch()` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - [`routine:editorial.invalidate_local_epoch()`](editorial.md#obj-2784e77cdefa3bbf)

<a id="obj-f623274a8f3ed847"></a>

### table `governance.actors`

**active** · importer read `sync/bootstrap.py:57` · importer write `sync/bootstrap.py:59`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `actor_id` | `uuid` | no | gen_random_uuid() |
| `database_role` | `name` | yes |  |
| `display_name` | `text` | no |  |
| `enabled` | `boolean` | no | true |

<a id="obj-aaa6e16f44198544"></a>

- `actors_actor_id_not_null` · `NOT NULL actor_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-793f162f823ea41f"></a>

- `actors_database_role_key` · `UNIQUE (database_role)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-178c995dfdaa67ab"></a>

- `actors_display_name_not_null` · `NOT NULL display_name` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6f4a6be762c4556d"></a>

- `actors_enabled_not_null` · `NOT NULL enabled` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-fdea5261332ff811"></a>

- `actors_pkey` · `PRIMARY KEY (actor_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-170e1f300eca74f2"></a>

- `actors_database_role_key` · `CREATE UNIQUE INDEX actors_database_role_key ON governance.actors USING btree (database_role)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-863845dbca523d88"></a>

- `actors_pkey` · `CREATE UNIQUE INDEX actors_pkey ON governance.actors USING btree (actor_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-eea138fee04f1323"></a>

- `archive_actor_disable` · `CREATE TRIGGER archive_actor_disable AFTER UPDATE ON governance.actors FOR EACH ROW WHEN ((old.enabled AND (NOT new.enabled))) EXECUTE FUNCTION evidence_archive.registry_event()` · [133_archive_backups](../../../deploy/133_archive_backups.sql)
  - [`routine:evidence_archive.registry_event()`](evidence_archive.md#obj-f70625af6c216cf7)

<a id="obj-32e0411b5e02b409"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.actors FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('metadata')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-6666ca368cfd4cc5"></a>

- `local_actor_epoch` · `CREATE TRIGGER local_actor_epoch AFTER UPDATE ON governance.actors FOR EACH ROW EXECUTE FUNCTION editorial.invalidate_local_epoch()` · [101_preparation_bindings](../../../deploy/101_preparation_bindings.sql)
  - [`routine:editorial.invalidate_local_epoch()`](editorial.md#obj-2784e77cdefa3bbf)

<a id="obj-deeca3ce760b4fff"></a>

### table `governance.calendar_event_versions`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) restores this object (registration)

[004_directory](../../../deploy/004_directory.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no | 'calendar_event'::text |
| `calendar_id` | `uuid` | no |  |
| `date_from` | `date` | no |  |
| `date_until` | `date` | no |  |
| `event_kind` | `text` | no | 'advisory'::text |

<a id="obj-a709bbad57910827"></a>

- `calendar_event_versions_calendar_id_fkey` · `FOREIGN KEY (calendar_id) REFERENCES governance.exception_calendars(calendar_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 1 parent · [`table:governance.exception_calendars`](governance.md#obj-844287a05c4cc125)

<a id="obj-cb34a5534d759d43"></a>

- `calendar_event_versions_calendar_id_not_null` · `NOT NULL calendar_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4ef91ea5cc233767"></a>

- `calendar_event_versions_check` · `CHECK ((date_until >= date_from))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-d558f2357761dee3"></a>

- `calendar_event_versions_date_from_not_null` · `NOT NULL date_from` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-ee4f3a67cea134c1"></a>

- `calendar_event_versions_date_until_not_null` · `NOT NULL date_until` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-1ac042c3793d6614"></a>

- `calendar_event_versions_entity_id_not_null` · `NOT NULL entity_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-52526e83ad4ba72b"></a>

- `calendar_event_versions_entity_kind_check` · `CHECK ((entity_kind = 'calendar_event'::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-36395692520b2cdc"></a>

- `calendar_event_versions_entity_kind_not_null` · `NOT NULL entity_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-42148a247986630b"></a>

- `calendar_event_versions_event_kind_check` · `CHECK ((event_kind = ANY (ARRAY['advisory'::text, 'confirmed_change'::text])))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-de68fa3b087ae7e7"></a>

- `calendar_event_versions_event_kind_not_null` · `NOT NULL event_kind` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7a52de7ece5f83e1"></a>

- `calendar_event_versions_pkey` · `PRIMARY KEY (revision_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-2f2427d6f6c5c507"></a>

- `calendar_event_versions_revision_id_calendar_id_key` · `UNIQUE (revision_id, calendar_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-52a74fb7a77f006e"></a>

- `calendar_event_versions_revision_id_entity_id_entity_kind_fkey` · `FOREIGN KEY (revision_id, entity_id, entity_kind) REFERENCES governance.entity_revisions(revision_id, entity_id, entity_kind)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-720369ea331bc98d"></a>

- `calendar_event_versions_revision_id_not_null` · `NOT NULL revision_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-efb36995698c72bf"></a>

- `calendar_event_versions_pkey` · `CREATE UNIQUE INDEX calendar_event_versions_pkey ON governance.calendar_event_versions USING btree (revision_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-29113874cc6984e8"></a>

- `calendar_event_versions_revision_id_calendar_id_key` · `CREATE UNIQUE INDEX calendar_event_versions_revision_id_calendar_id_key ON governance.calendar_event_versions USING btree (revision_id, calendar_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-fd83ca81ed596665"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.calendar_event_versions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-4f7fb5084de1c87d"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON governance.calendar_event_versions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-07866a5574af7cb4"></a>

### table `governance.community_source_admissions`

**active** · app read `app/backend/api/preparations/review.py:60`

[016_community_sources](../../../deploy/016_community_sources.sql)

Owner `OWNER` · egi_editorial SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `source_id` | `uuid` | no |  |
| `admitted_by` | `uuid` | no |  |
| `admitted_at` | `timestamp with time zone` | no | clock_timestamp() |
| `reason` | `text` | no |  |

<a id="obj-7f862389ff138a88"></a>

- `community_source_admissions_admitted_at_not_null` · `NOT NULL admitted_at` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-d4444c9f2186ded4"></a>

- `community_source_admissions_admitted_by_fkey` · `FOREIGN KEY (admitted_by) REFERENCES governance.actors(actor_id)` · [016_community_sources](../../../deploy/016_community_sources.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-96345d7f0e8c6aca"></a>

- `community_source_admissions_admitted_by_not_null` · `NOT NULL admitted_by` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-6c179bcb2e5fbdee"></a>

- `community_source_admissions_pkey` · `PRIMARY KEY (source_id)` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-d19249f0fbdeb2c9"></a>

- `community_source_admissions_reason_check` · `CHECK (((length(btrim(reason)) >= 1) AND (length(btrim(reason)) <= 2000)))` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-96e372ef0069e3aa"></a>

- `community_source_admissions_reason_not_null` · `NOT NULL reason` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-8204c47878e2d193"></a>

- `community_source_admissions_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [016_community_sources](../../../deploy/016_community_sources.sql)
  - 0..1 children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-531925374d382ada"></a>

- `community_source_admissions_source_id_not_null` · `NOT NULL source_id` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-0e3e3dbc11778bb6"></a>

- `community_source_admissions_pkey` · `CREATE UNIQUE INDEX community_source_admissions_pkey ON governance.community_source_admissions USING btree (source_id)` · [016_community_sources](../../../deploy/016_community_sources.sql)

<a id="obj-453158539d9d25ec"></a>

- `community_source_admissions_immutable` · `CREATE TRIGGER community_source_admissions_immutable BEFORE DELETE OR UPDATE ON governance.community_source_admissions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [016_community_sources](../../../deploy/016_community_sources.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-ed984fe228b50cb6"></a>

### table `governance.contact_protection_resolutions`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) reads this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `resolution_id` | `uuid` | no | gen_random_uuid() |
| `protection_id` | `uuid` | no |  |
| `scope_id` | `uuid` | yes |  |
| `scope_service_id` | `uuid` | yes |  |
| `resolution_service_id` | `uuid` | no |  |
| `resolution_revision_id` | `uuid` | no |  |
| `publication_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-37269be8bf054830"></a>

- `contact_protection_resolution_protection_id_scope_id_scope_fkey` · `FOREIGN KEY (protection_id, scope_id, scope_service_id) REFERENCES governance.contact_protection_scopes(protection_id, scope_id, service_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 0..1 parent · [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e)

<a id="obj-04e4689a6836c736"></a>

- `contact_protection_resolution_publication_id_resolution_se_fkey` · `FOREIGN KEY (publication_id, resolution_service_id, resolution_revision_id) REFERENCES governance.publications(publication_id, entity_id, revision_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-6216c6a72c69135a"></a>

- `contact_protection_resolutions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-c694b97e159d2a5d"></a>

- `contact_protection_resolutions_actor_id_not_null` · `NOT NULL actor_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-eb95b9c2a6854f2c"></a>

- `contact_protection_resolutions_check` · `CHECK (((scope_id IS NULL) = (scope_service_id IS NULL)))` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-58492ee19548ebff"></a>

- `contact_protection_resolutions_created_at_not_null` · `NOT NULL created_at` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-cec0fe05db3b3a66"></a>

- `contact_protection_resolutions_pkey` · `PRIMARY KEY (resolution_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-46ced82bb4be4236"></a>

- `contact_protection_resolutions_protection_id_fkey` · `FOREIGN KEY (protection_id) REFERENCES governance.contact_protections(protection_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1)

<a id="obj-73b2cfd8cd0c6725"></a>

- `contact_protection_resolutions_protection_id_not_null` · `NOT NULL protection_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-4da4649c01a5dcf6"></a>

- `contact_protection_resolutions_publication_id_not_null` · `NOT NULL publication_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-cea81ca32c1f6d19"></a>

- `contact_protection_resolutions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-1eaa6a728d8ebae8"></a>

- `contact_protection_resolutions_reason_not_null` · `NOT NULL reason` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-3d13c8f91bfe6f17"></a>

- `contact_protection_resolutions_resolution_id_not_null` · `NOT NULL resolution_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-0e6730842c99b174"></a>

- `contact_protection_resolutions_resolution_revision_id_not_null` · `NOT NULL resolution_revision_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-7b097f770e1bbb63"></a>

- `contact_protection_resolutions_resolution_service_id_fkey` · `FOREIGN KEY (resolution_service_id) REFERENCES data.services(entity_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-7c596567718bc3d9"></a>

- `contact_protection_resolutions_resolution_service_id_not_null` · `NOT NULL resolution_service_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-17a8a29189c018f4"></a>

- `contact_protection_resolutions_scope_service_id_fkey` · `FOREIGN KEY (scope_service_id) REFERENCES data.services(entity_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 0..1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-d4957bc9045d8a19"></a>

- `contact_protection_global_release` · `CREATE UNIQUE INDEX contact_protection_global_release ON governance.contact_protection_resolutions USING btree (protection_id) WHERE (scope_id IS NULL)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-32d290547baee5b5"></a>

- `contact_protection_resolutions_pkey` · `CREATE UNIQUE INDEX contact_protection_resolutions_pkey ON governance.contact_protection_resolutions USING btree (resolution_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-25ce1f85934e1baf"></a>

- `contact_protection_scope_release` · `CREATE UNIQUE INDEX contact_protection_scope_release ON governance.contact_protection_resolutions USING btree (scope_id) WHERE (scope_id IS NOT NULL)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-65e91fc52ddec0e9"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.contact_protection_resolutions FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-742cdfac795af28f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.contact_protection_resolutions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-2e1d9222ff9ed86e"></a>

### table `governance.contact_protection_scopes`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) reads this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `scope_id` | `uuid` | no | gen_random_uuid() |
| `protection_id` | `uuid` | no |  |
| `service_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `basis` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-83d4e7d892c79c1f"></a>

- `contact_protection_scopes_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ab65bf3f33eeb0a5"></a>

- `contact_protection_scopes_actor_id_not_null` · `NOT NULL actor_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-1f56108f91e73d90"></a>

- `contact_protection_scopes_basis_check` · `CHECK ((jsonb_typeof(basis) = 'object'::text))` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-63cf4204461a4a96"></a>

- `contact_protection_scopes_basis_not_null` · `NOT NULL basis` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-95a21761bca7d27d"></a>

- `contact_protection_scopes_created_at_not_null` · `NOT NULL created_at` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-33f48f80b3e972c1"></a>

- `contact_protection_scopes_pkey` · `PRIMARY KEY (scope_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-b5b9dfc87995ca30"></a>

- `contact_protection_scopes_protection_id_fkey` · `FOREIGN KEY (protection_id) REFERENCES governance.contact_protections(protection_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1)

<a id="obj-3046f7af44583595"></a>

- `contact_protection_scopes_protection_id_not_null` · `NOT NULL protection_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-2bef9443bc5ef028"></a>

- `contact_protection_scopes_protection_id_scope_id_service_id_key` · `UNIQUE (protection_id, scope_id, service_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-d438cb57cdb99236"></a>

- `contact_protection_scopes_scope_id_not_null` · `NOT NULL scope_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-aee84c09797018cc"></a>

- `contact_protection_scopes_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-5930d00a166b27ca"></a>

- `contact_protection_scopes_service_id_not_null` · `NOT NULL service_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-1c48604089d0fd4b"></a>

- `contact_protection_scope_service` · `CREATE INDEX contact_protection_scope_service ON governance.contact_protection_scopes USING btree (service_id, protection_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-6e3d055824f379c1"></a>

- `contact_protection_scopes_pkey` · `CREATE UNIQUE INDEX contact_protection_scopes_pkey ON governance.contact_protection_scopes USING btree (scope_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-9f58e8f0f13fa468"></a>

- `contact_protection_scopes_protection_id_scope_id_service_id_key` · `CREATE UNIQUE INDEX contact_protection_scopes_protection_id_scope_id_service_id_key ON governance.contact_protection_scopes USING btree (protection_id, scope_id, service_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-b3f10528569b0496"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.contact_protection_scopes FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-673ee07f7ef43844"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.contact_protection_scopes FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-574df964f701d9b1"></a>

### table `governance.contact_protections`

**internal** · routine:governance.publish_contact_protection_resolution(uuid,uuid,uuid,uuid[],uuid,text) reads this object (inferred)

[009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `protection_id` | `uuid` | no | gen_random_uuid() |
| `origin_service_id` | `uuid` | no |  |
| `origin_revision_id` | `uuid` | no |  |
| `origin_component_id` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `number_key` | `text` | yes |  |
| `activation_publication_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-6e2b36bb04aade3d"></a>

- `contact_protections_activation_publication_id_fkey` · `FOREIGN KEY (activation_publication_id) REFERENCES governance.publications(publication_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-54f6244ff3fda853"></a>

- `contact_protections_activation_publication_id_not_null` · `NOT NULL activation_publication_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-96ee15c9f1f1f84f"></a>

- `contact_protections_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-353f3f021359361a"></a>

- `contact_protections_actor_id_not_null` · `NOT NULL actor_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-7a1ca7e0289a713b"></a>

- `contact_protections_check` · `CHECK ((((kind = 'phone_hold'::text) AND (number_key IS NULL)) OR ((kind = 'number'::text) AND (number_key IS NOT NULL) AND (number_key ~ '^(0[0-9]{5,10}|3[0-9]{8,9}|80[0-9]{4,7}|1[0-9]{2,5})$'::text))))` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-f8c94d1f60377b64"></a>

- `contact_protections_created_at_not_null` · `NOT NULL created_at` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-09482bfa5f6239b5"></a>

- `contact_protections_kind_check` · `CHECK ((kind = ANY (ARRAY['number'::text, 'phone_hold'::text])))` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-5e500d663d9a65fe"></a>

- `contact_protections_kind_not_null` · `NOT NULL kind` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-8a185dc39f2f1adc"></a>

- `contact_protections_origin_component_id_not_null` · `NOT NULL origin_component_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-f63202cf9bb3c4cb"></a>

- `contact_protections_origin_revision_id_not_null` · `NOT NULL origin_revision_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-ddef829c34804107"></a>

- `contact_protections_origin_revision_id_origin_component_id_fkey` · `FOREIGN KEY (origin_revision_id, origin_component_id) REFERENCES data.contact_entries(revision_id, component_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f)

<a id="obj-f73eaa2011d10259"></a>

- `contact_protections_origin_revision_id_origin_service_id_fkey` · `FOREIGN KEY (origin_revision_id, origin_service_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-a83d7709d80b00d6"></a>

- `contact_protections_origin_service_id_fkey` · `FOREIGN KEY (origin_service_id) REFERENCES data.services(entity_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-8f8cbe9374dc9b56"></a>

- `contact_protections_origin_service_id_not_null` · `NOT NULL origin_service_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-1f326293dc209780"></a>

- `contact_protections_pkey` · `PRIMARY KEY (protection_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-b37379545f44612d"></a>

- `contact_protections_protection_id_not_null` · `NOT NULL protection_id` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-3617f923acc40fdf"></a>

- `contact_protections_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-71ccf0188cf73633"></a>

- `contact_protections_reason_not_null` · `NOT NULL reason` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-34989286d2e96648"></a>

- `contact_protection_origin` · `CREATE INDEX contact_protection_origin ON governance.contact_protections USING btree (origin_service_id, origin_component_id, kind, number_key)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-51084edb8275aa6c"></a>

- `contact_protections_pkey` · `CREATE UNIQUE INDEX contact_protections_pkey ON governance.contact_protections USING btree (protection_id)` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)

<a id="obj-ab5a4d4bd269379b"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.contact_protections FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-e93cd320989db25e"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.contact_protections FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-5b3cf460596e7de4"></a>

### table `governance.entity_revisions`

**active** · app read `app/backend/api/community/publication.py:20` · importer read `sync/db.py:155`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no | gen_random_uuid() |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no |  |
| `revision_number` | `bigint` | no |  |
| `parent_revision_id` | `uuid` | yes |  |
| `restored_from_revision_id` | `uuid` | yes |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `sealed_at` | `timestamp with time zone` | yes |  |

<a id="obj-8ce8fbb45dfa8adc"></a>

- `entity_revisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-33df752c902b2ded"></a>

- `entity_revisions_actor_id_not_null` · `NOT NULL actor_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-00c5449b9c15f9d3"></a>

- `entity_revisions_created_at_not_null` · `NOT NULL created_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-9f5615ab0b117066"></a>

- `entity_revisions_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-e7ef41ec0be37a4f"></a>

- `entity_revisions_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-9cfa612e2262ed34"></a>

- `entity_revisions_entity_id_revision_number_key` · `UNIQUE (entity_id, revision_number)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-53c8371de0441469"></a>

- `entity_revisions_entity_kind_not_null` · `NOT NULL entity_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-58a82ac299e0f0d0"></a>

- `entity_revisions_parent_revision_id_entity_id_fkey` · `FOREIGN KEY (parent_revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-9718d6619dd1198c"></a>

- `entity_revisions_pkey` · `PRIMARY KEY (revision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-91bedcc10ce2a201"></a>

- `entity_revisions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-a64f40899a8240a1"></a>

- `entity_revisions_reason_not_null` · `NOT NULL reason` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1d024a8d044e7c39"></a>

- `entity_revisions_restored_from_revision_id_entity_id_fkey` · `FOREIGN KEY (restored_from_revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-17439feb5e25df02"></a>

- `entity_revisions_revision_id_entity_id_entity_kind_key` · `UNIQUE (revision_id, entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-8c4b699f3aa58136"></a>

- `entity_revisions_revision_id_entity_id_key` · `UNIQUE (revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-010804db83a7207f"></a>

- `entity_revisions_revision_id_not_null` · `NOT NULL revision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b7f722939efe7677"></a>

- `entity_revisions_revision_number_check` · `CHECK ((revision_number > 0))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6309e1897c12dc0f"></a>

- `entity_revisions_revision_number_not_null` · `NOT NULL revision_number` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-738970a4b7084093"></a>

- `entity_revisions_entity_id_revision_number_key` · `CREATE UNIQUE INDEX entity_revisions_entity_id_revision_number_key ON governance.entity_revisions USING btree (entity_id, revision_number)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-85eb6deedacb4f27"></a>

- `entity_revisions_pkey` · `CREATE UNIQUE INDEX entity_revisions_pkey ON governance.entity_revisions USING btree (revision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-0e6242ae02fe2047"></a>

- `entity_revisions_revision_id_entity_id_entity_kind_key` · `CREATE UNIQUE INDEX entity_revisions_revision_id_entity_id_entity_kind_key ON governance.entity_revisions USING btree (revision_id, entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-28746687ff79082e"></a>

- `entity_revisions_revision_id_entity_id_key` · `CREATE UNIQUE INDEX entity_revisions_revision_id_entity_id_key ON governance.entity_revisions USING btree (revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7369375a957d57ae"></a>

- `protect_revision` · `CREATE TRIGGER protect_revision BEFORE DELETE OR UPDATE ON governance.entity_revisions FOR EACH ROW EXECUTE FUNCTION governance.protect_revision()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.protect_revision()`](governance.md#obj-60dd16010645015d)

<a id="obj-844287a05c4cc125"></a>

### table `governance.exception_calendars`

**internal** · routine:governance.save_calendar_event(uuid,uuid,text,jsonb,jsonb,text) reads this object (inferred)

[004_directory](../../../deploy/004_directory.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `calendar_id` | `uuid` | no | gen_random_uuid() |
| `code` | `text` | no |  |
| `name` | `text` | no |  |
| `scope_territory_id` | `uuid` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-28384ee15820bc34"></a>

- `exception_calendars_calendar_id_not_null` · `NOT NULL calendar_id` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-0fa39355da2ba497"></a>

- `exception_calendars_code_key` · `UNIQUE (code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-4c823be0c614af56"></a>

- `exception_calendars_code_not_null` · `NOT NULL code` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b777935e9ced24ee"></a>

- `exception_calendars_created_at_not_null` · `NOT NULL created_at` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-cddba08070172dc2"></a>

- `exception_calendars_name_check` · `CHECK ((btrim(name) <> ''::text))` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-7d6c9846b46aee7f"></a>

- `exception_calendars_name_not_null` · `NOT NULL name` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-b0a0eca1863b4e04"></a>

- `exception_calendars_pkey` · `PRIMARY KEY (calendar_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-04c854656a115076"></a>

- `exception_calendars_scope_territory_id_fkey` · `FOREIGN KEY (scope_territory_id) REFERENCES geo.territories(entity_id)` · [004_directory](../../../deploy/004_directory.sql)
  - 0..many children to 0..1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-d3025d85b0d52b2e"></a>

- `exception_calendars_code_key` · `CREATE UNIQUE INDEX exception_calendars_code_key ON governance.exception_calendars USING btree (code)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-393f64e3064f25bc"></a>

- `exception_calendars_pkey` · `CREATE UNIQUE INDEX exception_calendars_pkey ON governance.exception_calendars USING btree (calendar_id)` · [004_directory](../../../deploy/004_directory.sql)

<a id="obj-1cc82b5315b21cd3"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.exception_calendars FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-a888ed048b3761a4"></a>

### table `governance.identity_aliases`

**unknown** · No direct call confirmed. Check historical resolution, alias and source binding obligations before changing identity storage.

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `alias_id` | `uuid` | no | gen_random_uuid() |
| `old_entity_id` | `uuid` | no |  |
| `current_entity_id` | `uuid` | yes |  |
| `decision_id` | `uuid` | no |  |
| `alias_kind` | `text` | no |  |

<a id="obj-6650bc123d15609d"></a>

- `identity_aliases_alias_id_not_null` · `NOT NULL alias_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c8c306d6ddf71608"></a>

- `identity_aliases_alias_kind_check` · `CHECK ((alias_kind = ANY (ARRAY['redirect'::text, 'tombstone'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2fbb3e5754cf33d9"></a>

- `identity_aliases_alias_kind_not_null` · `NOT NULL alias_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e59bf7849fe8ec55"></a>

- `identity_aliases_check` · `CHECK ((old_entity_id IS DISTINCT FROM current_entity_id))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1c74919b83fc39e9"></a>

- `identity_aliases_current_entity_id_fkey` · `FOREIGN KEY (current_entity_id) REFERENCES data.entities(entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-e42153929047cd79"></a>

- `identity_aliases_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES governance.resolution_decisions(decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.resolution_decisions`](governance.md#obj-2c96b6d404982890)

<a id="obj-f16f69f2579fdb01"></a>

- `identity_aliases_decision_id_not_null` · `NOT NULL decision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cb5aac801f1ed984"></a>

- `identity_aliases_old_entity_id_fkey` · `FOREIGN KEY (old_entity_id) REFERENCES data.entities(entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-4973429075eaadf0"></a>

- `identity_aliases_old_entity_id_not_null` · `NOT NULL old_entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ef778f739c883a19"></a>

- `identity_aliases_pkey` · `PRIMARY KEY (alias_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3346a0c6fa43cb8d"></a>

- `identity_aliases_pkey` · `CREATE UNIQUE INDEX identity_aliases_pkey ON governance.identity_aliases USING btree (alias_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-0c206fcd57620649"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.identity_aliases FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-34b506e7049b539f"></a>

### table `governance.match_candidates`

**unknown** · No direct call confirmed. Check historical resolution, alias and source binding obligations before changing identity storage.

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `candidate_id` | `uuid` | no | gen_random_uuid() |
| `run_id` | `uuid` | no |  |
| `subject_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `score` | `double precision` | yes |  |
| `features` | `jsonb` | no |  |
| `status` | `text` | no |  |

<a id="obj-65ae766ea72d58a9"></a>

- `match_candidates_candidate_id_not_null` · `NOT NULL candidate_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-a9647a8809c91ac7"></a>

- `match_candidates_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.entities(entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-efbbe4445377d01f"></a>

- `match_candidates_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5a51c306ccee8633"></a>

- `match_candidates_features_not_null` · `NOT NULL features` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-a210209ac0a99e81"></a>

- `match_candidates_pkey` · `PRIMARY KEY (candidate_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5d900467fa42dc53"></a>

- `match_candidates_run_id_fkey` · `FOREIGN KEY (run_id) REFERENCES sources.processing_runs(run_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b)

<a id="obj-4fd1275d973a7c46"></a>

- `match_candidates_run_id_not_null` · `NOT NULL run_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-8caa03641525b9a0"></a>

- `match_candidates_status_check` · `CHECK ((status = ANY (ARRAY['proposed'::text, 'accepted'::text, 'rejected'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-053541f2096d8c68"></a>

- `match_candidates_status_not_null` · `NOT NULL status` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c816dfc453075075"></a>

- `match_candidates_subject_id_fkey` · `FOREIGN KEY (subject_id) REFERENCES sources.normalized_subjects(subject_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f)

<a id="obj-afebca11bc82181a"></a>

- `match_candidates_subject_id_not_null` · `NOT NULL subject_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3715b06dffde07aa"></a>

- `match_candidates_pkey` · `CREATE UNIQUE INDEX match_candidates_pkey ON governance.match_candidates USING btree (candidate_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c3d74ce6cff00a3f"></a>

### table `governance.publications`

**active** · app read `app/backend/api/moderation/decisions.py:28` · importer read `sync/db.py:170`

[003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `publication_id` | `uuid` | no | gen_random_uuid() |
| `entity_id` | `uuid` | no |  |
| `revision_id` | `uuid` | no |  |
| `review_decision_id` | `uuid` | no |  |
| `review_outcome` | `text` | no | 'approved'::text |
| `actor_id` | `uuid` | no |  |
| `published_at` | `timestamp with time zone` | no | clock_timestamp() |
| `previous_publication_id` | `uuid` | yes |  |

<a id="obj-86943250c6d135a4"></a>

- `publications_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-facc6bc1eed948c1"></a>

- `publications_actor_id_not_null` · `NOT NULL actor_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-1f72a1c7e354e03b"></a>

- `publications_entity_id_not_null` · `NOT NULL entity_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-893343b51afef0f9"></a>

- `publications_pkey` · `PRIMARY KEY (publication_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-8a418875cd6d956f"></a>

- `publications_previous_publication_id_entity_id_fkey` · `FOREIGN KEY (previous_publication_id, entity_id) REFERENCES governance.publications(publication_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 0..1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-52b6daf295d1910f"></a>

- `publications_publication_id_entity_id_key` · `UNIQUE (publication_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-6fdc2e0e67bce49c"></a>

- `publications_publication_id_entity_id_revision_id_key` · `UNIQUE (publication_id, entity_id, revision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-43d293a0dae377df"></a>

- `publications_publication_id_not_null` · `NOT NULL publication_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-fc5c02474746aa3c"></a>

- `publications_published_at_not_null` · `NOT NULL published_at` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-fd54e6f9940a5213"></a>

- `publications_review_decision_id_not_null` · `NOT NULL review_decision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-d21923eb2d56a371"></a>

- `publications_review_decision_id_revision_id_review_outcome_fkey` · `FOREIGN KEY (review_decision_id, revision_id, review_outcome) REFERENCES governance.review_decisions(decision_id, target_revision_id, outcome)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.review_decisions`](governance.md#obj-c4e50ce45bc65e49)

<a id="obj-caca882631ea0fdc"></a>

- `publications_review_outcome_check` · `CHECK ((review_outcome = 'approved'::text))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-76d49de867e3d30a"></a>

- `publications_review_outcome_not_null` · `NOT NULL review_outcome` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-e664b6d4cfd20c9a"></a>

- `publications_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-32a949a2f53f0046"></a>

- `publications_revision_id_not_null` · `NOT NULL revision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-34941135813c219a"></a>

- `publications_pkey` · `CREATE UNIQUE INDEX publications_pkey ON governance.publications USING btree (publication_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-b4809bc0a0c9797a"></a>

- `publications_publication_id_entity_id_key` · `CREATE UNIQUE INDEX publications_publication_id_entity_id_key ON governance.publications USING btree (publication_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-ee9649bd0e99d385"></a>

- `publications_publication_id_entity_id_revision_id_key` · `CREATE UNIQUE INDEX publications_publication_id_entity_id_revision_id_key ON governance.publications USING btree (publication_id, entity_id, revision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-1242674c0016935c"></a>

- `capture_contact_protections` · `CREATE TRIGGER capture_contact_protections AFTER INSERT ON governance.publications FOR EACH ROW EXECUTE FUNCTION governance.capture_publication_contact_protections()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.capture_publication_contact_protections()`](governance.md#obj-9ddc49b65faae35d)

<a id="obj-8275b769a507c4a3"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.publications FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-d9db4535fe7ae58a"></a>

- `shared_site_publication` · `CREATE TRIGGER shared_site_publication BEFORE INSERT ON governance.publications FOR EACH ROW EXECUTE FUNCTION editorial.check_site_publication()` · [041_civic_positions](../../../deploy/041_civic_positions.sql)
  - [`routine:editorial.check_site_publication()`](editorial.md#obj-6082bd4dd20cf62c)

<a id="obj-510e415272569d4d"></a>

### table `governance.published_heads`

**active** · app read `app/backend/api/community/catalogue.py:53` · importer read `sync/db.py:165`

[003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `revision_id` | `uuid` | no |  |
| `publication_id` | `uuid` | no |  |

<a id="obj-daa98bf56ec46a92"></a>

- `published_heads_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.entities(entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-dab1df3d65693fbe"></a>

- `published_heads_entity_id_not_null` · `NOT NULL entity_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-512230ace29d820a"></a>

- `published_heads_pkey` · `PRIMARY KEY (entity_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-5f2f375e52a9fd06"></a>

- `published_heads_publication_id_entity_id_revision_id_fkey` · `FOREIGN KEY (publication_id, entity_id, revision_id) REFERENCES governance.publications(publication_id, entity_id, revision_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..1 children to 1 parent · [`table:governance.publications`](governance.md#obj-c3d74ce6cff00a3f)

<a id="obj-810bbe3e134db89b"></a>

- `published_heads_publication_id_not_null` · `NOT NULL publication_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-4d94462b67b5ac97"></a>

- `published_heads_revision_id_not_null` · `NOT NULL revision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-2c1ed2da52b9913d"></a>

- `published_heads_pkey` · `CREATE UNIQUE INDEX published_heads_pkey ON governance.published_heads USING btree (entity_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-980b6ebc20311af6"></a>

- `calendar_consumers` · `CREATE TRIGGER calendar_consumers AFTER INSERT OR UPDATE ON governance.published_heads FOR EACH ROW EXECUTE FUNCTION governance.invalidate_calendar_consumers()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.invalidate_calendar_consumers()`](governance.md#obj-9f136d96f54a35b1)

<a id="obj-66b257cc2b39d51d"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.published_heads FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-3f69984b67f91bbb"></a>

- `published_offering_redirect` · `CREATE TRIGGER published_offering_redirect AFTER INSERT OR UPDATE ON governance.published_heads FOR EACH ROW EXECUTE FUNCTION governance.check_offering_redirect()` · [042_offering_facts](../../../deploy/042_offering_facts.sql)
  - [`routine:governance.check_offering_redirect()`](governance.md#obj-caa14dbeffab2a6e)

<a id="obj-2092c4aa92fd8bc3"></a>

- `retain_contact_protections` · `CREATE TRIGGER retain_contact_protections BEFORE DELETE ON governance.published_heads FOR EACH ROW EXECUTE FUNCTION governance.retain_contact_protection_context()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.retain_contact_protection_context()`](governance.md#obj-deda7d1ebc78afef)

<a id="obj-d1885337ec36a432"></a>

- `translation_updates` · `CREATE TRIGGER translation_updates AFTER INSERT OR UPDATE ON governance.published_heads FOR EACH ROW EXECUTE FUNCTION governance.queue_translation_updates()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.queue_translation_updates()`](governance.md#obj-845551a142d24230)

<a id="obj-2c96b6d404982890"></a>

### table `governance.resolution_decisions`

**active** · importer-dev read `sync/catalogue_provenance.py:103`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() |
| `operation` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `run_id` | `uuid` | yes |  |
| `reason` | `text` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |
| `previous_decision_id` | `uuid` | yes |  |

<a id="obj-5309ca563235dc5b"></a>

- `resolution_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-78c8d2088bf2bc81"></a>

- `resolution_decisions_actor_id_not_null` · `NOT NULL actor_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-711c558034e28345"></a>

- `resolution_decisions_decided_at_not_null` · `NOT NULL decided_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1831b78cfb29678d"></a>

- `resolution_decisions_decision_id_not_null` · `NOT NULL decision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6ce0e8f337c8b3c5"></a>

- `resolution_decisions_operation_check` · `CHECK ((operation = ANY (ARRAY['link'::text, 'unlink'::text, 'merge'::text, 'split'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-06d9dcaad9cfe169"></a>

- `resolution_decisions_operation_not_null` · `NOT NULL operation` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1a45732958173226"></a>

- `resolution_decisions_pkey` · `PRIMARY KEY (decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-70f1f2e13af2a8a6"></a>

- `resolution_decisions_previous_decision_id_fkey` · `FOREIGN KEY (previous_decision_id) REFERENCES governance.resolution_decisions(decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:governance.resolution_decisions`](governance.md#obj-2c96b6d404982890)

<a id="obj-b69785a46289c388"></a>

- `resolution_decisions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ad0cefaa6446694a"></a>

- `resolution_decisions_reason_not_null` · `NOT NULL reason` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-9ae1c6c0ee5a28c9"></a>

- `resolution_decisions_run_id_fkey` · `FOREIGN KEY (run_id) REFERENCES sources.processing_runs(run_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:sources.processing_runs`](sources.md#obj-b841bca1c6051c8b)

<a id="obj-90887ee47aae61cc"></a>

- `resolution_decisions_pkey` · `CREATE UNIQUE INDEX resolution_decisions_pkey ON governance.resolution_decisions USING btree (decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-2b8da0edef0bd1f3"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.resolution_decisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-aa90662401b8af5f"></a>

### table `governance.resolution_members`

**internal** · 001_foundation requires an exact member for the composite foreign key in subject_bindings.

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `decision_id` | `uuid` | no |  |
| `subject_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `entity_kind` | `text` | no |  |
| `member_role` | `text` | no |  |

<a id="obj-9fbe4983874561be"></a>

- `resolution_members_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES governance.resolution_decisions(decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.resolution_decisions`](governance.md#obj-2c96b6d404982890)

<a id="obj-8dc736424087f106"></a>

- `resolution_members_decision_id_not_null` · `NOT NULL decision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b16db9bc950b9712"></a>

- `resolution_members_decision_id_subject_id_entity_id_key` · `UNIQUE (decision_id, subject_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-a7a38ac5d3f16ebc"></a>

- `resolution_members_entity_id_entity_kind_fkey` · `FOREIGN KEY (entity_id, entity_kind) REFERENCES data.entities(entity_id, entity_kind)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-f0347ead3d9ce491"></a>

- `resolution_members_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-45d7ab83c772e957"></a>

- `resolution_members_entity_kind_not_null` · `NOT NULL entity_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cdb32bce17b02d8b"></a>

- `resolution_members_member_role_not_null` · `NOT NULL member_role` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-dfdf5b31fa4547ae"></a>

- `resolution_members_pkey` · `PRIMARY KEY (decision_id, subject_id, entity_id, member_role)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-77f0de4cd27f0c88"></a>

- `resolution_members_subject_id_entity_kind_fkey` · `FOREIGN KEY (subject_id, entity_kind) REFERENCES sources.normalized_subjects(subject_id, subject_kind)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.normalized_subjects`](sources.md#obj-9d58c1269869cb7f)

<a id="obj-056fdfc87bd9fe4f"></a>

- `resolution_members_subject_id_not_null` · `NOT NULL subject_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-e8776defb27915ed"></a>

- `resolution_members_decision_id_subject_id_entity_id_key` · `CREATE UNIQUE INDEX resolution_members_decision_id_subject_id_entity_id_key ON governance.resolution_members USING btree (decision_id, subject_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b9899b71258b97e6"></a>

- `resolution_members_pkey` · `CREATE UNIQUE INDEX resolution_members_pkey ON governance.resolution_members USING btree (decision_id, subject_id, entity_id, member_role)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b49bee900deba218"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.resolution_members FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-c4e50ce45bc65e49"></a>

### table `governance.review_decisions`

**active** · importer read `sync/db.py:118`

[003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() |
| `decision_sequence` | `bigint` | no | identity always |
| `submission_id` | `uuid` | no |  |
| `target_revision_id` | `uuid` | no |  |
| `outcome` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |
| `reason` | `text` | no |  |

<a id="obj-3ab46dd462729fd2"></a>

- `review_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-f90844981fa0fb10"></a>

- `review_decisions_actor_id_not_null` · `NOT NULL actor_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-d760f86e6c92ae80"></a>

- `review_decisions_decided_at_not_null` · `NOT NULL decided_at` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-6ec4acfb4007a1c8"></a>

- `review_decisions_decision_id_not_null` · `NOT NULL decision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-ffd2a59c7e38c930"></a>

- `review_decisions_decision_id_target_revision_id_outcome_key` · `UNIQUE (decision_id, target_revision_id, outcome)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-6228ed1f7c9b942d"></a>

- `review_decisions_decision_sequence_key` · `UNIQUE (decision_sequence)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-906935bc6ba80b3f"></a>

- `review_decisions_decision_sequence_not_null` · `NOT NULL decision_sequence` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-b8ce5d50df55d65e"></a>

- `review_decisions_outcome_check` · `CHECK ((outcome = ANY (ARRAY['approved'::text, 'needs_changes'::text, 'rejected'::text])))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-c95d95a8f376d812"></a>

- `review_decisions_outcome_not_null` · `NOT NULL outcome` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-f3473f66d4b7f19e"></a>

- `review_decisions_pkey` · `PRIMARY KEY (decision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-7b6280c7a8adba32"></a>

- `review_decisions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-6e9ac3ec32487740"></a>

- `review_decisions_reason_not_null` · `NOT NULL reason` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-8be28f807298357d"></a>

- `review_decisions_submission_id_fkey` · `FOREIGN KEY (submission_id) REFERENCES governance.submissions(submission_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.submissions`](governance.md#obj-61be9013dab241ce)

<a id="obj-66b2affca6499e58"></a>

- `review_decisions_submission_id_not_null` · `NOT NULL submission_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-d6d5a866c7beb989"></a>

- `review_decisions_submission_id_target_revision_id_fkey` · `FOREIGN KEY (submission_id, target_revision_id) REFERENCES governance.submissions(submission_id, proposed_revision_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.submissions`](governance.md#obj-61be9013dab241ce)

<a id="obj-e022c0f86552b549"></a>

- `review_decisions_target_revision_id_fkey` · `FOREIGN KEY (target_revision_id) REFERENCES governance.entity_revisions(revision_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-5c5c52b64a35b270"></a>

- `review_decisions_target_revision_id_not_null` · `NOT NULL target_revision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-f122c41cd646cf99"></a>

- `review_decisions_decision_id_target_revision_id_outcome_key` · `CREATE UNIQUE INDEX review_decisions_decision_id_target_revision_id_outcome_key ON governance.review_decisions USING btree (decision_id, target_revision_id, outcome)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-0fe63d0fb0cd848f"></a>

- `review_decisions_decision_sequence_key` · `CREATE UNIQUE INDEX review_decisions_decision_sequence_key ON governance.review_decisions USING btree (decision_sequence)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-10913ff4161a5248"></a>

- `review_decisions_pkey` · `CREATE UNIQUE INDEX review_decisions_pkey ON governance.review_decisions USING btree (decision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-a7c07bfdb3466fd5"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.review_decisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-84f5095a9e4a3fcc"></a>

### table `governance.revision_extensions`

**internal** · routine:governance.restore_revision(uuid,uuid,uuid,text) reads this object (inferred)

[003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `code` | `text` | no |  |
| `entity_kinds` | `text[]` | no |  |
| `body_fields` | `text[]` | no |  |
| `save_handler` | `regprocedure` | no |  |
| `restore_tables` | `text[]` | no |  |

<a id="obj-a43e470d7385da06"></a>

- `revision_extensions_body_fields_not_null` · `NOT NULL body_fields` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-77e0b67e820c0821"></a>

- `revision_extensions_code_not_null` · `NOT NULL code` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-2bca7045d2f0f373"></a>

- `revision_extensions_entity_kinds_not_null` · `NOT NULL entity_kinds` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-55560818b7d48830"></a>

- `revision_extensions_pkey` · `PRIMARY KEY (code)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-003b0514a0e57ee7"></a>

- `revision_extensions_restore_tables_not_null` · `NOT NULL restore_tables` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-23ae6465c8983a73"></a>

- `revision_extensions_save_handler_not_null` · `NOT NULL save_handler` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-0ee0c65d9151e8ab"></a>

- `revision_extensions_pkey` · `CREATE UNIQUE INDEX revision_extensions_pkey ON governance.revision_extensions USING btree (code)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-958ade2c34a59969"></a>

### table `governance.revision_territories`

**internal** · routine:governance.save_revision(text,uuid,uuid,uuid,jsonb,text) writes this object (inferred)

[003_governance](../../../deploy/003_governance.sql) → [006_hardening](../../../deploy/006_hardening.sql)

Owner `OWNER` · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `territory_id` | `uuid` | no |  |

<a id="obj-7faf2021d187032f"></a>

- `revision_territories_entity_id_not_null` · `NOT NULL entity_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-fcdad5f3137d3ba5"></a>

- `revision_territories_pkey` · `PRIMARY KEY (revision_id, territory_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-73ffb67501a5e079"></a>

- `revision_territories_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-6b9bbba2fa5d3258"></a>

- `revision_territories_revision_id_not_null` · `NOT NULL revision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-f8eccbd78fb46d5e"></a>

- `revision_territories_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db)

<a id="obj-d3a4cb6436e79394"></a>

- `revision_territories_territory_id_not_null` · `NOT NULL territory_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-af8a0b81be6a5856"></a>

- `revision_territories_pkey` · `CREATE UNIQUE INDEX revision_territories_pkey ON governance.revision_territories USING btree (revision_id, territory_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-a9e45e0e02555e0d"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.revision_territories FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-9a6fb5a9d49a1332"></a>

- `open_revision` · `CREATE TRIGGER open_revision BEFORE INSERT ON governance.revision_territories FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-791f348fa33af5ad"></a>

### table `governance.source_service_links`

**active** · importer read `sync/db.py:150`

[005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `link_id` | `uuid` | no | gen_random_uuid() |
| `link_sequence` | `bigint` | no | identity always |
| `a_dataset_id` | `uuid` | no |  |
| `a_key` | `text` | no |  |
| `b_dataset_id` | `uuid` | no |  |
| `b_key` | `text` | no |  |
| `relation` | `text` | no |  |
| `principal` | `text` | yes |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-93b61fda8df99342"></a>

- `source_service_links_a_dataset_id_fkey` · `FOREIGN KEY (a_dataset_id) REFERENCES sources.datasets(dataset_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 1 parent · [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec)

<a id="obj-80e120b5f3ee55a2"></a>

- `source_service_links_a_dataset_id_not_null` · `NOT NULL a_dataset_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-4f2b3e98f9a0d5cf"></a>

- `source_service_links_a_key_check` · `CHECK ((btrim(a_key) <> ''::text))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-e10eb1163bf34273"></a>

- `source_service_links_a_key_not_null` · `NOT NULL a_key` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-b0edf8c012501e91"></a>

- `source_service_links_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-748fdaef7c02817b"></a>

- `source_service_links_actor_id_not_null` · `NOT NULL actor_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-ae3f23137c7d0bcc"></a>

- `source_service_links_b_dataset_id_fkey` · `FOREIGN KEY (b_dataset_id) REFERENCES sources.datasets(dataset_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 1 parent · [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec)

<a id="obj-89b5415b7751f1d1"></a>

- `source_service_links_b_dataset_id_not_null` · `NOT NULL b_dataset_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-69c623ddcc3d080f"></a>

- `source_service_links_b_key_check` · `CHECK ((btrim(b_key) <> ''::text))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-7c470a5334bf4fa8"></a>

- `source_service_links_b_key_not_null` · `NOT NULL b_key` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-07f2e94a5b239f18"></a>

- `source_service_links_check` · `CHECK ((a_dataset_id < b_dataset_id))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-95ba5f303520cb4e"></a>

- `source_service_links_check1` · `CHECK (((relation = 'same'::text) = (principal IS NOT NULL)))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-e9159ee48e7d993c"></a>

- `source_service_links_decided_at_not_null` · `NOT NULL decided_at` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-f039a41d189b335d"></a>

- `source_service_links_link_id_not_null` · `NOT NULL link_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-d3567bdde8fabe4e"></a>

- `source_service_links_link_sequence_key` · `UNIQUE (link_sequence)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-db8600f55c11ea16"></a>

- `source_service_links_link_sequence_not_null` · `NOT NULL link_sequence` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-8fd88d4d1ffd9ce5"></a>

- `source_service_links_pkey` · `PRIMARY KEY (link_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-49e7eb5026712a38"></a>

- `source_service_links_principal_check` · `CHECK ((principal = ANY (ARRAY['a'::text, 'b'::text])))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-0d8a777cc37ea9a6"></a>

- `source_service_links_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-4e513130b318bcb8"></a>

- `source_service_links_reason_not_null` · `NOT NULL reason` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-9d01f88f371c3db2"></a>

- `source_service_links_relation_check` · `CHECK ((relation = ANY (ARRAY['same'::text, 'distinct'::text])))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-1369ee7ff63b14f0"></a>

- `source_service_links_relation_not_null` · `NOT NULL relation` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-94e28c9e1703c638"></a>

- `source_service_links_link_sequence_key` · `CREATE UNIQUE INDEX source_service_links_link_sequence_key ON governance.source_service_links USING btree (link_sequence)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-2db19a967c70df02"></a>

- `source_service_links_pkey` · `CREATE UNIQUE INDEX source_service_links_pkey ON governance.source_service_links USING btree (link_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-0fb64a48f3434cf0"></a>

- `contact_protection_links` · `CREATE TRIGGER contact_protection_links AFTER INSERT ON governance.source_service_links FOR EACH STATEMENT EXECUTE FUNCTION governance.refresh_contact_protection_scopes()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.refresh_contact_protection_scopes()`](governance.md#obj-89b6b3ba8404b1fb)

<a id="obj-eddd940c0ce73bfc"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.source_service_links FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [005_sync](../../../deploy/005_sync.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-6db451129316bd5b"></a>

- `retain_contact_protection_links` · `CREATE TRIGGER retain_contact_protection_links BEFORE INSERT ON governance.source_service_links FOR EACH ROW EXECUTE FUNCTION governance.retain_contact_protection_context()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.retain_contact_protection_context()`](governance.md#obj-deda7d1ebc78afef)

<a id="obj-be66134923875840"></a>

### table `governance.subject_bindings`

**unknown** · No direct call confirmed. Check historical resolution, alias and source binding obligations before changing identity storage.

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `subject_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `decision_id` | `uuid` | no |  |
| `binding_state` | `text` | no |  |

<a id="obj-65a0e7f057352e8b"></a>

- `subject_bindings_binding_state_check` · `CHECK ((binding_state = ANY (ARRAY['linked'::text, 'unlinked'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-733f581480d3e461"></a>

- `subject_bindings_binding_state_not_null` · `NOT NULL binding_state` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c1f8ff762b7ed7b3"></a>

- `subject_bindings_decision_id_not_null` · `NOT NULL decision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-5b2b0106b0a27d00"></a>

- `subject_bindings_decision_id_subject_id_entity_id_fkey` · `FOREIGN KEY (decision_id, subject_id, entity_id) REFERENCES governance.resolution_members(decision_id, subject_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..1 children to 1 parent · [`table:governance.resolution_members`](governance.md#obj-aa90662401b8af5f)

<a id="obj-fa6543272254fdc0"></a>

- `subject_bindings_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-68edf2f24581c9cf"></a>

- `subject_bindings_pkey` · `PRIMARY KEY (subject_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-0452c8b9fb690639"></a>

- `subject_bindings_subject_id_not_null` · `NOT NULL subject_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c7b11f96af0aee8c"></a>

- `subject_bindings_pkey` · `CREATE UNIQUE INDEX subject_bindings_pkey ON governance.subject_bindings USING btree (subject_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-61be9013dab241ce"></a>

### table `governance.submissions`

**active** · importer read `sync/db.py:212`

[003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `submission_id` | `uuid` | no | gen_random_uuid() |
| `entity_id` | `uuid` | no |  |
| `proposed_revision_id` | `uuid` | no |  |
| `base_public_revision_id` | `uuid` | yes |  |
| `actor_id` | `uuid` | no |  |
| `submitted_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-8c7045bc3eaa7f8c"></a>

- `submissions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ce61a3e7bb302aca"></a>

- `submissions_actor_id_not_null` · `NOT NULL actor_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-1cdabbfa13c3352f"></a>

- `submissions_base_public_revision_id_entity_id_fkey` · `FOREIGN KEY (base_public_revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 0..1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-f47cc4fcd9b5d99b"></a>

- `submissions_entity_id_not_null` · `NOT NULL entity_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-436ddee37a1cc233"></a>

- `submissions_pkey` · `PRIMARY KEY (submission_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-bbac535d0c062e09"></a>

- `submissions_proposed_revision_id_entity_id_fkey` · `FOREIGN KEY (proposed_revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-04b1f857606c59d3"></a>

- `submissions_proposed_revision_id_key` · `UNIQUE (proposed_revision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-039627009865ac94"></a>

- `submissions_proposed_revision_id_not_null` · `NOT NULL proposed_revision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-7a3c8b8a66a948e1"></a>

- `submissions_submission_id_not_null` · `NOT NULL submission_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-e953d50a005af97a"></a>

- `submissions_submission_id_proposed_revision_id_key` · `UNIQUE (submission_id, proposed_revision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-3829ceb7ea9ebe61"></a>

- `submissions_submitted_at_not_null` · `NOT NULL submitted_at` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-824167d6244089e0"></a>

- `submissions_pkey` · `CREATE UNIQUE INDEX submissions_pkey ON governance.submissions USING btree (submission_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-9244694e990b9e20"></a>

- `submissions_proposed_revision_id_key` · `CREATE UNIQUE INDEX submissions_proposed_revision_id_key ON governance.submissions USING btree (proposed_revision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-455f641f0baae5f5"></a>

- `submissions_submission_id_proposed_revision_id_key` · `CREATE UNIQUE INDEX submissions_submission_id_proposed_revision_id_key ON governance.submissions USING btree (submission_id, proposed_revision_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-50e6300cac22695c"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.submissions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-f7f0c239e2ef5986"></a>

### table `governance.sync_entries`

**active** · importer read `sync/db.py:132`

[005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `version_id` | `uuid` | no |  |
| `entry_number` | `integer` | no |  |
| `service_id` | `uuid` | yes |  |
| `state` | `text` | no |  |
| `identity` | `jsonb` | no |  |
| `comparable` | `jsonb` | no |  |
| `source_body` | `jsonb` | yes |  |

<a id="obj-6c17fca5f2f88e19"></a>

- `sync_entries_check` · `CHECK (((state <> 'loaded'::text) OR ((service_id IS NOT NULL) AND (source_body IS NOT NULL))))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-42cd3475d21e437f"></a>

- `sync_entries_comparable_not_null` · `NOT NULL comparable` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-df05f5864d14eb9e"></a>

- `sync_entries_entry_number_not_null` · `NOT NULL entry_number` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-5bb1d97d48433aa8"></a>

- `sync_entries_identity_not_null` · `NOT NULL identity` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-251c7ddef0d2c326"></a>

- `sync_entries_pkey` · `PRIMARY KEY (version_id, entry_number)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-520ffb72e6b46a07"></a>

- `sync_entries_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 0..1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-4e53a2d6301d59a5"></a>

- `sync_entries_state_check` · `CHECK ((state = ANY (ARRAY['loaded'::text, 'held'::text, 'waiting'::text, 'not_observed'::text])))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-c1da4c377cef7b3d"></a>

- `sync_entries_state_not_null` · `NOT NULL state` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-7fb7a2a7a1cdaeaa"></a>

- `sync_entries_version_id_fkey` · `FOREIGN KEY (version_id) REFERENCES governance.sync_versions(version_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 1 parent · [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-4411ffd8b0182722"></a>

- `sync_entries_version_id_not_null` · `NOT NULL version_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-491948f10e21ece0"></a>

- `sync_entries_version_id_service_id_key` · `UNIQUE (version_id, service_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-e6ecf2167810373f"></a>

- `sync_entries_pkey` · `CREATE UNIQUE INDEX sync_entries_pkey ON governance.sync_entries USING btree (version_id, entry_number)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-13db31c3047aaa71"></a>

- `sync_entries_service` · `CREATE INDEX sync_entries_service ON governance.sync_entries USING btree (service_id) WHERE (service_id IS NOT NULL)` · [006_hardening](../../../deploy/006_hardening.sql)

<a id="obj-00a23aa7e3d6eeee"></a>

- `sync_entries_version_id_service_id_key` · `CREATE UNIQUE INDEX sync_entries_version_id_service_id_key ON governance.sync_entries USING btree (version_id, service_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-eb451e1d3d6e9969"></a>

- `contact_protection_source_identity` · `CREATE TRIGGER contact_protection_source_identity AFTER INSERT ON governance.sync_entries FOR EACH STATEMENT EXECUTE FUNCTION governance.refresh_contact_protection_scopes()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.refresh_contact_protection_scopes()`](governance.md#obj-89b6b3ba8404b1fb)

<a id="obj-db95700b245e35e9"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.sync_entries FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [005_sync](../../../deploy/005_sync.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-fa7149fde6b46e50"></a>

- `retain_contact_protection_identity` · `CREATE TRIGGER retain_contact_protection_identity BEFORE INSERT ON governance.sync_entries FOR EACH ROW EXECUTE FUNCTION governance.retain_contact_protection_context()` · [009_contact_protection_register](../../../deploy/009_contact_protection_register.sql)
  - [`routine:governance.retain_contact_protection_context()`](governance.md#obj-deda7d1ebc78afef)

<a id="obj-c7c74c67f32d0840"></a>

### table `governance.sync_versions`

**active** · importer read `sync/db.py:127`

[005_sync](../../../deploy/005_sync.sql)

Owner `OWNER` · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `version_id` | `uuid` | no | gen_random_uuid() |
| `version_sequence` | `bigint` | no | identity always |
| `dataset_id` | `uuid` | no |  |
| `previous_version_id` | `uuid` | yes |  |
| `restores_version_id` | `uuid` | yes |  |
| `package_digest` | `text` | no |  |
| `published` | `boolean` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-797f63224c8b79ad"></a>

- `sync_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-fe75972b8866d624"></a>

- `sync_versions_actor_id_not_null` · `NOT NULL actor_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-99af19857384ef64"></a>

- `sync_versions_created_at_not_null` · `NOT NULL created_at` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-c380afc4f0ba31c3"></a>

- `sync_versions_dataset_id_fkey` · `FOREIGN KEY (dataset_id) REFERENCES sources.datasets(dataset_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 1 parent · [`table:sources.datasets`](sources.md#obj-7101cdeb08ef4dec)

<a id="obj-a9a6ec98488f2082"></a>

- `sync_versions_dataset_id_not_null` · `NOT NULL dataset_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-88bd7eb7d9a7a363"></a>

- `sync_versions_dataset_id_previous_version_id_key` · `UNIQUE NULLS NOT DISTINCT (dataset_id, previous_version_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-cbf11353ec114721"></a>

- `sync_versions_package_digest_check` · `CHECK ((package_digest ~ '^[0-9a-f]{64}$'::text))` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-f581a53728451f66"></a>

- `sync_versions_package_digest_not_null` · `NOT NULL package_digest` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-83ca5098b220bf2f"></a>

- `sync_versions_pkey` · `PRIMARY KEY (version_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-bebe24a13f75b095"></a>

- `sync_versions_previous_version_id_dataset_id_fkey` · `FOREIGN KEY (previous_version_id, dataset_id) REFERENCES governance.sync_versions(version_id, dataset_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..1 children to 0..1 parent · [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-9d49809967437e53"></a>

- `sync_versions_published_not_null` · `NOT NULL published` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-7fd1cc85469dffd1"></a>

- `sync_versions_restores_version_id_dataset_id_fkey` · `FOREIGN KEY (restores_version_id, dataset_id) REFERENCES governance.sync_versions(version_id, dataset_id)` · [005_sync](../../../deploy/005_sync.sql)
  - 0..many children to 0..1 parent · [`table:governance.sync_versions`](governance.md#obj-c7c74c67f32d0840)

<a id="obj-65c4647e4b27e954"></a>

- `sync_versions_version_id_dataset_id_key` · `UNIQUE (version_id, dataset_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-12e964c1668ec202"></a>

- `sync_versions_version_id_not_null` · `NOT NULL version_id` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-d75a2b082406659a"></a>

- `sync_versions_version_sequence_key` · `UNIQUE (version_sequence)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-0bf8f62b5486da59"></a>

- `sync_versions_version_sequence_not_null` · `NOT NULL version_sequence` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-ae70655df0fe3994"></a>

- `sync_versions_dataset_id_previous_version_id_key` · `CREATE UNIQUE INDEX sync_versions_dataset_id_previous_version_id_key ON governance.sync_versions USING btree (dataset_id, previous_version_id) NULLS NOT DISTINCT` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-23e5e8fd92b16961"></a>

- `sync_versions_pkey` · `CREATE UNIQUE INDEX sync_versions_pkey ON governance.sync_versions USING btree (version_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-2327eb62b8ce3cae"></a>

- `sync_versions_version_id_dataset_id_key` · `CREATE UNIQUE INDEX sync_versions_version_id_dataset_id_key ON governance.sync_versions USING btree (version_id, dataset_id)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-62f266d6cd2e31a4"></a>

- `sync_versions_version_sequence_key` · `CREATE UNIQUE INDEX sync_versions_version_sequence_key ON governance.sync_versions USING btree (version_sequence)` · [005_sync](../../../deploy/005_sync.sql)

<a id="obj-eee988df52602247"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.sync_versions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [005_sync](../../../deploy/005_sync.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-8f9386e3aa76ede1"></a>

### table `governance.value_decisions`

**active** · importer read `sync/db.py:252`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `value_decision_id` | `uuid` | no | gen_random_uuid() |
| `revision_id` | `uuid` | no |  |
| `entity_id` | `uuid` | no |  |
| `field_code` | `text` | no |  |
| `component_id` | `uuid` | yes |  |
| `selection_kind` | `text` | no |  |
| `policy_version` | `text` | yes |  |
| `actor_id` | `uuid` | no |  |
| `reason` | `text` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-51f0a10eeaa2759f"></a>

- `value_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-6f8ab19f0ee5f69e"></a>

- `value_decisions_actor_id_not_null` · `NOT NULL actor_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-073922ed5ed14b9e"></a>

- `value_decisions_check` · `CHECK (((selection_kind <> 'unresolved'::text) OR (policy_version IS NULL)))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-dd983968f4998f5e"></a>

- `value_decisions_component_id_entity_id_fkey` · `FOREIGN KEY (component_id, entity_id) REFERENCES data.components(component_id, owner_entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 0..1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-fd4b46c02d1e3050"></a>

- `value_decisions_decided_at_not_null` · `NOT NULL decided_at` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-497c4a2957e2dfb5"></a>

- `value_decisions_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-56f198d30039e12d"></a>

- `value_decisions_field_code_not_null` · `NOT NULL field_code` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-968886141e5c89ba"></a>

- `value_decisions_pkey` · `PRIMARY KEY (value_decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-516542e6f69fbfc7"></a>

- `value_decisions_reason_check` · `CHECK ((btrim(reason) <> ''::text))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-0cc13de458e7c47b"></a>

- `value_decisions_reason_not_null` · `NOT NULL reason` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-728ba31647f9f217"></a>

- `value_decisions_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-6f2927387b364443"></a>

- `value_decisions_revision_id_not_null` · `NOT NULL revision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-495faa78e6b93837"></a>

- `value_decisions_selection_kind_check` · `CHECK ((selection_kind = ANY (ARRAY['select'::text, 'compose'::text, 'unresolved'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-dc6b22c37e47f1ae"></a>

- `value_decisions_selection_kind_not_null` · `NOT NULL selection_kind` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-52ab08b60c833391"></a>

- `value_decisions_value_decision_id_not_null` · `NOT NULL value_decision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-fed412da0512f985"></a>

- `value_decisions_value_decision_id_revision_id_entity_id_key` · `UNIQUE (value_decision_id, revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-b1ad5ae8b4217209"></a>

- `value_decisions_value_decision_id_revision_id_key` · `UNIQUE (value_decision_id, revision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-3f892fe663670fad"></a>

- `value_decisions_pkey` · `CREATE UNIQUE INDEX value_decisions_pkey ON governance.value_decisions USING btree (value_decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-94b4b40c782b4862"></a>

- `value_decisions_revision` · `CREATE INDEX value_decisions_revision ON governance.value_decisions USING btree (revision_id)` · [006_hardening](../../../deploy/006_hardening.sql)

<a id="obj-38360076fa45353b"></a>

- `value_decisions_value_decision_id_revision_id_entity_id_key` · `CREATE UNIQUE INDEX value_decisions_value_decision_id_revision_id_entity_id_key ON governance.value_decisions USING btree (value_decision_id, revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cb256675fdba5fd9"></a>

- `value_decisions_value_decision_id_revision_id_key` · `CREATE UNIQUE INDEX value_decisions_value_decision_id_revision_id_key ON governance.value_decisions USING btree (value_decision_id, revision_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-1ea9d46ab34c466f"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.value_decisions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-162fd3e6b3485ba3"></a>

- `open_decision` · `CREATE TRIGGER open_decision BEFORE INSERT ON governance.value_decisions FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.check_open_revision()`](governance.md#obj-610b570e9cfc5a1f)

<a id="obj-b3dee45a0e8fab8b"></a>

### table `governance.value_evidence`

**active** · importer read `sync/db.py:251`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `value_decision_id` | `uuid` | no |  |
| `assertion_id` | `uuid` | no |  |
| `evidence_role` | `text` | no |  |

<a id="obj-873221081556a2ea"></a>

- `value_evidence_assertion_id_fkey` · `FOREIGN KEY (assertion_id) REFERENCES sources.assertions(assertion_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:sources.assertions`](sources.md#obj-5ab4d7b38b826de4)

<a id="obj-36796f091bb83377"></a>

- `value_evidence_assertion_id_not_null` · `NOT NULL assertion_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cac9890066d20ff1"></a>

- `value_evidence_evidence_role_check` · `CHECK ((evidence_role = ANY (ARRAY['supporting'::text, 'contradicting'::text, 'context'::text])))` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-33ce49d7f142b8d3"></a>

- `value_evidence_evidence_role_not_null` · `NOT NULL evidence_role` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-7409862546689749"></a>

- `value_evidence_pkey` · `PRIMARY KEY (value_decision_id, assertion_id, evidence_role)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-6eb8573ad9756fff"></a>

- `value_evidence_value_decision_id_fkey` · `FOREIGN KEY (value_decision_id) REFERENCES governance.value_decisions(value_decision_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..many children to 1 parent · [`table:governance.value_decisions`](governance.md#obj-8f9386e3aa76ede1)

<a id="obj-e8275c571c78b501"></a>

- `value_evidence_value_decision_id_not_null` · `NOT NULL value_decision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-ebf241bab1a4b0f5"></a>

- `value_evidence_pkey` · `CREATE UNIQUE INDEX value_evidence_pkey ON governance.value_evidence USING btree (value_decision_id, assertion_id, evidence_role)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-cf29d1201f67d55a"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.value_evidence FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-f00f3a840d4f63a1"></a>

- `open_evidence` · `CREATE TRIGGER open_evidence BEFORE INSERT ON governance.value_evidence FOR EACH ROW EXECUTE FUNCTION governance.check_evidence_open()` · [001_foundation](../../../deploy/001_foundation.sql)
  - [`routine:governance.check_evidence_open()`](governance.md#obj-ffa2ee038426550a)

<a id="obj-64c229afa04133cd"></a>

### table `governance.verifications`

**internal** · routine:api.service_detail(uuid,text,timestamp with time zone,interval) reads this object (inferred)

[003_governance](../../../deploy/003_governance.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `verification_id` | `uuid` | no | gen_random_uuid() |
| `entity_id` | `uuid` | no |  |
| `revision_id` | `uuid` | no |  |
| `scope_kind` | `text` | no |  |
| `field_code` | `text` | yes |  |
| `component_id` | `uuid` | yes |  |
| `actor_id` | `uuid` | no |  |
| `checked_at` | `timestamp with time zone` | no |  |
| `method` | `text` | no |  |
| `evidence_ref` | `text` | no |  |
| `outcome` | `text` | no |  |

<a id="obj-0648f6e2312d5d32"></a>

- `verifications_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-7c1e1f0cebdbd163"></a>

- `verifications_actor_id_not_null` · `NOT NULL actor_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-761553e1a59c515b"></a>

- `verifications_check` · `CHECK ((((scope_kind = 'page'::text) AND (field_code IS NULL) AND (component_id IS NULL)) OR ((scope_kind = 'field'::text) AND (field_code IS NOT NULL) AND (component_id IS NULL)) OR ((scope_kind = 'component'::text) AND (component_id IS NOT NULL) AND (field_code IS NULL))))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-736f3dc59412aec8"></a>

- `verifications_checked_at_not_null` · `NOT NULL checked_at` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-ae95cbcd01c103d5"></a>

- `verifications_component_id_entity_id_fkey` · `FOREIGN KEY (component_id, entity_id) REFERENCES data.components(component_id, owner_entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 0..1 parent · [`table:data.components`](data.md#obj-88852667414105f6)

<a id="obj-d375d33b69cdaf04"></a>

- `verifications_entity_id_not_null` · `NOT NULL entity_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-9511915ca549675c"></a>

- `verifications_evidence_ref_not_null` · `NOT NULL evidence_ref` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-7dca3de2f675f860"></a>

- `verifications_method_not_null` · `NOT NULL method` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-f94f257854598be4"></a>

- `verifications_outcome_check` · `CHECK ((outcome = ANY (ARRAY['confirmed'::text, 'uncertain'::text, 'incorrect'::text])))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-f5c68b0e0fdd42e9"></a>

- `verifications_outcome_not_null` · `NOT NULL outcome` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-288335c709490735"></a>

- `verifications_pkey` · `PRIMARY KEY (verification_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-e7d720d5fc37de04"></a>

- `verifications_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [003_governance](../../../deploy/003_governance.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-35d1406c10eae576"></a>

- `verifications_revision_id_not_null` · `NOT NULL revision_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-04a954ae280fbc2b"></a>

- `verifications_scope_kind_check` · `CHECK ((scope_kind = ANY (ARRAY['page'::text, 'field'::text, 'component'::text])))` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-48098f480bda0f25"></a>

- `verifications_scope_kind_not_null` · `NOT NULL scope_kind` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-aea6ec3794c4448a"></a>

- `verifications_verification_id_not_null` · `NOT NULL verification_id` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-676dd9bfee5e1f83"></a>

- `verifications_pkey` · `CREATE UNIQUE INDEX verifications_pkey ON governance.verifications USING btree (verification_id)` · [003_governance](../../../deploy/003_governance.sql)

<a id="obj-5b6081d88e536b56"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON governance.verifications FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [003_governance](../../../deploy/003_governance.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-ee5130adc1d86a7f"></a>

- `verification_consumers` · `CREATE TRIGGER verification_consumers AFTER INSERT ON governance.verifications FOR EACH ROW EXECUTE FUNCTION governance.invalidate_verification_consumers()` · [004_directory](../../../deploy/004_directory.sql)
  - [`routine:governance.invalidate_verification_consumers()`](governance.md#obj-b545e867a5f44b9a)

<a id="obj-e6f2809023a29258"></a>

### table `governance.working_heads`

**active** · app read `app/backend/api/community/catalogue.py:57` · importer read `sync/db.py:160`

[001_foundation](../../../deploy/001_foundation.sql) → [003_governance](../../../deploy/003_governance.sql) → [005_sync](../../../deploy/005_sync.sql) → [010_access](../../../deploy/010_access.sql)

Owner `OWNER` · egi_editorial SELECT · egi_sync SELECT

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `entity_id` | `uuid` | no |  |
| `revision_id` | `uuid` | no |  |

<a id="obj-01602d5dc9484961"></a>

- `working_heads_entity_id_fkey` · `FOREIGN KEY (entity_id) REFERENCES data.entities(entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..1 children to 1 parent · [`table:data.entities`](data.md#obj-b5b87aa5648d610e)

<a id="obj-172f4b6b8739819e"></a>

- `working_heads_entity_id_not_null` · `NOT NULL entity_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-209491fe3aca7893"></a>

- `working_heads_pkey` · `PRIMARY KEY (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-24fc15afe4352be7"></a>

- `working_heads_revision_id_entity_id_fkey` · `FOREIGN KEY (revision_id, entity_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)
  - 0..1 children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-0dd558c65cdc4984"></a>

- `working_heads_revision_id_not_null` · `NOT NULL revision_id` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-c22ae657c91bb2e3"></a>

- `working_heads_pkey` · `CREATE UNIQUE INDEX working_heads_pkey ON governance.working_heads USING btree (entity_id)` · [001_foundation](../../../deploy/001_foundation.sql)

<a id="obj-276feb7b8651ebbb"></a>

- `catalogue_read_revision` · `CREATE TRIGGER catalogue_read_revision AFTER INSERT OR DELETE OR UPDATE ON governance.working_heads FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision('data')` · [110_catalogue_reads](../../../deploy/110_catalogue_reads.sql)
  - [`routine:editorial.bump_catalogue_read_revision()`](editorial.md#obj-36d1e9fc91036529)

<a id="obj-96fe989812610056"></a>

- `guard_ready_revision` · `CREATE TRIGGER guard_ready_revision BEFORE UPDATE ON governance.working_heads FOR EACH ROW EXECUTE FUNCTION preparation.guard_ready_revision()` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - [`routine:preparation.guard_ready_revision()`](preparation.md#obj-25e6918399e5cf4e)

<a id="obj-6e37e601033717c7"></a>

### view `governance.translation_work`

**internal** · 004_directory supplies translation_worklist. External use of that reader is unresolved.

[004_directory](../../../deploy/004_directory.sql)

```sql
 SELECT request_id,
    entity_id,
    field_code,
    component_scope,
    language_code,
    required_content_id,
    previous_translation_id,
    reason,
    created_at,
        CASE
            WHEN (NOT governance.public_content(required_content_id)) THEN 'superseded'::text
            WHEN (EXISTS ( SELECT
               FROM i18n.translation_heads
              WHERE ((translation_heads.content_id = q.required_content_id) AND (translation_heads.language_code = q.language_code)))) THEN 'resolved'::text
            ELSE 'open'::text
        END AS status
   FROM i18n.translation_update_requests q;
```

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `request_id` | `uuid` | yes |  |
| `entity_id` | `uuid` | yes |  |
| `field_code` | `text` | yes |  |
| `component_scope` | `uuid` | yes |  |
| `language_code` | `text` | yes |  |
| `required_content_id` | `uuid` | yes |  |
| `previous_translation_id` | `uuid` | yes |  |
| `reason` | `text` | yes |  |
| `created_at` | `timestamp with time zone` | yes |  |
| `status` | `text` | yes |  |

Calls (catalogue) · [`routine:governance.public_content(uuid)`](governance.md#obj-86140b1c658ebe81)

Reads (catalogue) · [`table:i18n.translation_heads`](i18n.md#obj-43cc6fccfc55af33), [`table:i18n.translation_update_requests`](i18n.md#obj-8cf88d098a5f548e)
