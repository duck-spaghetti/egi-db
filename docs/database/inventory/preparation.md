# preparation

[Inventory](README.md) · [preparations](../../contracts/preparations.md) · [preparation-sites](../../contracts/preparation-sites.md) · [preparation-jobs](../../contracts/preparation-jobs.md) · [workbench-plans](../../contracts/workbench-plans.md) · [edition-receipts](../../contracts/edition-receipts.md) · [worksheet-edits](../../contracts/worksheet-edits.md) · [archive-flows](../../contracts/archive-flows.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-1d8f74ec54a3ede7"></a>

### routine `preparation.actor()`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[140_library_intake](../../../deploy/140_library_intake.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.intake_actor(uuid,boolean)`](editorial.md#obj-bbe51a1d57f68f9a), [`routine:preparation.actor_before_library_intake()`](preparation.md#obj-f59823477b354a7b)

Reads (inferred) · [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b)

<a id="obj-f59823477b354a7b"></a>

### routine `preparation.actor_before_library_intake()`

**internal** · routine:preparation.actor() calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [140_library_intake](../../../deploy/140_library_intake.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:access.require_editorial_login()`](access.md#obj-ec55be5a717bdc25), [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-31be95e373e4bf29"></a>

### routine `preparation.add_worksheet_row(uuid,uuid,integer,uuid)`

**active** · app call `app/backend/api/preparations/worksheet.py:155`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(eid uuid, iid uuid, rn integer, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.worksheet_result(uuid,jsonb)`](preparation.md#obj-712d2e48e4802e16)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Reads (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Writes (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-fe4547ab3184ab4f"></a>

### routine `preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid)`

**legacy** · 037_workbench_workflow preserves the earlier signature and supplies both default tasks.

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, selection uuid[], configuration text, limits jsonb, key uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (ambiguous) · [`routine:preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid)`](preparation.md#obj-fe4547ab3184ab4f), [`routine:preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid,text[])`](preparation.md#obj-1429a64e6fab78ea)

<a id="obj-1429a64e6fab78ea"></a>

### routine `preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid,text[])`

**active** · app call `app/backend/api/preparations/workbench.py:124`

[037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, selection uuid[], configuration text, limits jsonb, key uuid, analysis_tasks text[]) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.read_analysis_plan(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-5ecc22c43d83a1b6)

Calls (ambiguous) · [`routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid)`](preparation.md#obj-261e4f0c483d7670), [`routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[])`](preparation.md#obj-d274e011db4ec946)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

Writes (inferred) · [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-19a276908f76ee84"></a>

### routine `preparation.apply_group(uuid,jsonb)`

**active** · app call `app/backend/api/preparations/groups.py:252`

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, request jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.group_member(uuid,jsonb)`](preparation.md#obj-a1a7c7c996820550), [`routine:preparation.process_group_operation(uuid)`](preparation.md#obj-c87cad4ca6594c4f), [`routine:preparation.read_group_operation(uuid,uuid,integer,integer)`](preparation.md#obj-924e319c10110dc8), [`routine:preparation.validate_group_context(jsonb,jsonb)`](preparation.md#obj-276c7072c6e9b4b8)

Mentions (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289)

Writes (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d)

<a id="obj-598f196f09f44294"></a>

### routine `preparation.apply_remap(uuid,uuid,jsonb,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/worksheet.py:192`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, expected_mapping_version uuid, selected_heads jsonb, mapping jsonb, key uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.remap_worksheet(uuid,uuid,jsonb,jsonb,uuid,boolean)`](preparation.md#obj-eb32bc07b72c97b6)

<a id="obj-a4f96fa0e7cbcfee"></a>

### routine `preparation.apply_worksheet_proposal(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/worksheet_drafts.py:71`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.read_edition_fact(uuid)`](preparation.md#obj-b65a083b88a80292), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.worksheet_cell(jsonb,jsonb,jsonb,boolean,text)`](preparation.md#obj-c7f5f6aeb673e34c), [`routine:preparation.worksheet_proposal_current(uuid,preparation.worksheet_proposals)`](preparation.md#obj-91a8fd051d646173), [`routine:preparation.worksheet_result(uuid,jsonb)`](preparation.md#obj-712d2e48e4802e16), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556), [`routine:preparation.worksheet_version(preparation.worksheet_rows,jsonb,boolean,text)`](preparation.md#obj-d93569f8b81d1646)

Mentions (inferred) · [`table:preparation.worksheet_proposals`](preparation.md#obj-53a1012dbaac1a6e), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.worksheet_proposals`](preparation.md#obj-53a1012dbaac1a6e), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Writes (inferred) · [`table:preparation.worksheet_proposals`](preparation.md#obj-53a1012dbaac1a6e)

<a id="obj-b4767bbb0f16cb58"></a>

### routine `preparation.archive_input_available(uuid,uuid)`

**internal** · routine:preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea) calls this object (inferred)

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(wid uuid, iid uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:evidence_archive.restore_gate`](evidence_archive.md#obj-fbee8c0fd896c53b), [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-f785e39b36c56151"></a>

### routine `preparation.archive_policy_digest(uuid)`

**internal** · routine:preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea) calls this object (inferred)

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(wid uuid) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-b3a4dd0856de211a"></a>

### routine `preparation.archive_writer()`

**internal** · routine:preparation.begin_acquisition(uuid,bigint,uuid,jsonb) calls this object (inferred)

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

<a id="obj-23c2dace66a738e2"></a>

### routine `preparation.authorize(uuid,boolean,boolean)`

**internal** · routine:preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid,text[]) calls this object (inferred)

[140_library_intake](../../../deploy/140_library_intake.sql)

`(wid uuid, writing boolean DEFAULT false, owner_only boolean DEFAULT false) → preparation.workspaces`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.intake_actor(uuid,boolean)`](editorial.md#obj-bbe51a1d57f68f9a), [`routine:preparation.authorize_before_library_intake(uuid,boolean,boolean)`](preparation.md#obj-e79f83c2564b446d)

Mentions (inferred) · [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:editorial.library_intake_context`](editorial.md#obj-5daa0310b4dd600b), [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-e79f83c2564b446d"></a>

### routine `preparation.authorize_before_library_intake(uuid,boolean,boolean)`

**internal** · routine:preparation.authorize(uuid,boolean,boolean) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [140_library_intake](../../../deploy/140_library_intake.sql)

`(wid uuid, writing boolean DEFAULT false, owner_only boolean DEFAULT false) → preparation.workspaces`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847), [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-df717fb7016df822"></a>

### routine `preparation.authorize_edition(uuid,boolean)`

**internal** · routine:editorial.disclose_offering_citation(uuid,uuid,integer,integer,boolean,text) calls this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(eid uuid, writing boolean DEFAULT false) → preparation.editions`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-107386ce40b1dbba"></a>

### routine `preparation.auto_workbench_comparison()`

**internal** · Trigger target of trigger:preparation.jobs.zz_workbench_comparison

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.schedule_workbench_comparison(uuid,bigint)`](preparation.md#obj-98fa71e87eafcc12)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-d6fa80af8932f3e7"></a>

### routine `preparation.begin_acquisition(uuid,bigint,uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:63`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(wid uuid, expected_revision bigint, request_key uuid, metadata jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb)`](evidence_archive.md#obj-285b929d9f6625d8), [`routine:evidence_archive.validate_flow_metadata(jsonb)`](evidence_archive.md#obj-d90a7a3517077ec8), [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-9d02d5f272f314bb"></a>

### routine `preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/moderation_stages.py:80`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, rid uuid, expected_head uuid, expected_review uuid, service uuid, revision uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.check_review_version(uuid,uuid)`](preparation.md#obj-f48175c02218d026), [`routine:preparation.lock_review_row(uuid,uuid,uuid)`](preparation.md#obj-3dc68fa2bb1c3687)

Mentions (inferred) · [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

Reads (inferred) · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

Writes (inferred) · [`table:preparation.moderation_cases`](preparation.md#obj-0b348709478fdcbd), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

<a id="obj-88d32090122f1681"></a>

### routine `preparation.cancel_analysis_plan(uuid,uuid,bigint,uuid)`

**active** · app call `app/backend/api/preparations/workbench.py:114`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.read_analysis_coverage(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-311c26a98eb869ee), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-a055260d99578705"></a>

### routine `preparation.cancel_job(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/router.py:228`

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, job uuid, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-1243e0772389d8b1"></a>

### routine `preparation.cancel_trashed_jobs()`

**internal** · Trigger target of trigger:preparation.workspaces.workspace_cancel_jobs

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-89efec30c64f61fb"></a>

### routine `preparation.canonical_json(jsonb)`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) calls this object (inferred)

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb)

<a id="obj-5f7c167a5e696b9b"></a>

### routine `preparation.catalog(jsonb)`

**internal** · routine:editorial.reference_catalog(uuid,jsonb) calls this object (inferred)

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [028_preparation_reference_lookup](../../../deploy/028_preparation_reference_lookup.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(query jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.organization_name_digest(text)`](preparation.md#obj-581075d1162deefe), [`routine:preparation.organization_visible(uuid)`](preparation.md#obj-e13f033fc8ff8339)

Reads (inferred) · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b), [`table:taxonomy.release_axes`](taxonomy.md#obj-70b6e586f47a145a), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-8dce8c021d24d840"></a>

### routine `preparation.check_archive_link_input()`

**internal** · Trigger target of trigger:preparation.archive_links.archive_link_input

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-f48175c02218d026"></a>

### routine `preparation.check_review_version(uuid,uuid)`

**internal** · routine:preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid) calls this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(rid uuid, expected uuid) → preparation.offering_reviews`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

Reads (inferred) · [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

<a id="obj-cb3f690f0495b9e8"></a>

### routine `preparation.citation_unchanged(jsonb,jsonb,jsonb)`

**internal** · routine:preparation.save_items_initial(uuid,jsonb,uuid) calls this object (inferred)

[023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(previous jsonb, payload jsonb, locator jsonb) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-21248ff9a915aba9"></a>

### routine `preparation.claim_job(uuid)`

**active** · app call `app/backend/api/preparations/interpretation/queue.py:27`

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(worker uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.claim_job_before_archive(uuid)`](preparation.md#obj-4d38829a7b36cdd4), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6)

Mentions (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-4d38829a7b36cdd4"></a>

### routine `preparation.claim_job_before_archive(uuid)`

**internal** · routine:preparation.claim_job(uuid) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(worker uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.claim_job_text(uuid)`](preparation.md#obj-60e87bf56cd9e7f8), [`routine:preparation.workbench_packet_current(uuid)`](preparation.md#obj-b5ff1e1ff3ed4996)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-60e87bf56cd9e7f8"></a>

### routine `preparation.claim_job_text(uuid)`

**internal** · routine:preparation.claim_job_before_archive(uuid) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(worker uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8)

Mentions (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-8b30404bf89be20e"></a>

### routine `preparation.claim_worksheet_analysis()`

**active** · app call `app/backend/api/preparations/draft_worker.py:32`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8)

Mentions (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

Reads (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

Writes (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

<a id="obj-31dc9227a3e5d65b"></a>

### routine `preparation.closed(jsonb,text[],text[])`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb, allowed text[], required text[] DEFAULT ARRAY[]::text[]) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-c60479e14f6cf1cb"></a>

### routine `preparation.complete_acquisition(uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:74`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(intent_id uuid, original_ref jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:evidence_archive.flow_content(text,jsonb)`](evidence_archive.md#obj-e2d2eac2dd390740), [`routine:evidence_archive.validate_flow_ref(jsonb)`](evidence_archive.md#obj-49085d3b949cb381), [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

Writes (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-bd167afcc8c8c5c3"></a>

### routine `preparation.complete_extraction(uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:160`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(intent_id uuid, extraction_ref jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.flow_content(text,jsonb)`](evidence_archive.md#obj-e2d2eac2dd390740), [`routine:evidence_archive.validate_flow_ref(jsonb)`](evidence_archive.md#obj-49085d3b949cb381), [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.read_acquisition(uuid,uuid)`](preparation.md#obj-331afe7a1ff300fe)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-5ce70ad9e407ad06"></a>

### routine `preparation.component_ids(jsonb,text)`

**internal** · routine:preparation.merge_candidate_v1(jsonb,jsonb,uuid,uuid) calls this object (inferred)

[018_preparation_candidates](../../../deploy/018_preparation_candidates.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb, kind text DEFAULT NULL::text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.component_ids(jsonb,text)`](preparation.md#obj-5ce70ad9e407ad06)

<a id="obj-df5c7255a1b42d5b"></a>

### routine `preparation.continue_analysis_plan(uuid,uuid,bigint,uuid)`

**active** · app call `app/backend/api/preparations/workbench.py:106`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.enqueue_workbench_packet(uuid)`](preparation.md#obj-66fbe60f00abd69a), [`routine:preparation.freeze_workbench_packet(uuid,bigint,text,text,jsonb,jsonb,jsonb,jsonb,jsonb,jsonb)`](preparation.md#obj-5614d2a99deec693), [`routine:preparation.read_analysis_coverage(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-311c26a98eb869ee), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.schedule_workbench_comparison(uuid,bigint)`](preparation.md#obj-98fa71e87eafcc12)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86)

<a id="obj-bcb32d0e312c0eda"></a>

### routine `preparation.create_items(uuid,uuid,uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/router.py:103`

[018_preparation_candidates](../../../deploy/018_preparation_candidates.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, input uuid, job uuid, selections jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.create_manual_item(uuid,uuid,uuid,jsonb,uuid)`](preparation.md#obj-f900f78644b1a659), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.merge_candidate(jsonb,jsonb,uuid,uuid)`](preparation.md#obj-6a32b023cbaf8c17), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

Mentions (inferred) · [`table:preparation.candidate_applications`](preparation.md#obj-7d35b3426eb177fb), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.candidate_applications`](preparation.md#obj-7d35b3426eb177fb), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.candidate_applications`](preparation.md#obj-7d35b3426eb177fb), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-f900f78644b1a659"></a>

### routine `preparation.create_manual_item(uuid,uuid,uuid,jsonb,uuid)`

**internal** · routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, input uuid, job uuid, selections jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Writes (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-f28eda4571a96d6a"></a>

### routine `preparation.create_workspace(uuid,text,uuid)`

**active** · app call `app/backend/api/preparations/router.py:40`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(source uuid, title text, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.read_workspace(uuid)`](preparation.md#obj-cee7119d9c204f5b), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Reads (inferred) · [`table:preparation.requests`](preparation.md#obj-217b674f7e660963)

Writes (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-bc70e2f7db7ab53b"></a>

### routine `preparation.csv_values(text,text)`

**internal** · routine:preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb) calls this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(record text, delimiter text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-c2aa2c3efc4452a6"></a>

### routine `preparation.decide_moderation_case(uuid,uuid,uuid,uuid,text,text,text,text)`

**active** · app call `app/backend/api/preparations/moderation_stages.py:91`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, rid uuid, expected_head uuid, expected_review uuid, area text, field_name text, action text, reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.check_review_version(uuid,uuid)`](preparation.md#obj-f48175c02218d026), [`routine:preparation.lock_review_row(uuid,uuid,uuid)`](preparation.md#obj-3dc68fa2bb1c3687)

Mentions (inferred) · [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Writes (inferred) · [`table:preparation.moderation_cases`](preparation.md#obj-0b348709478fdcbd), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

<a id="obj-4d18b479b4db1327"></a>

### routine `preparation.digest(jsonb)`

**internal** · routine:editorial.accept_community_item(uuid,jsonb,uuid) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-3865895126858442"></a>

### routine `preparation.edition_receipt(preparation.editions)`

**internal** · routine:preparation.list_workspace_editions(uuid) calls this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(e preparation.editions) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

<a id="obj-84a837a5941986e6"></a>

### routine `preparation.eligible_input(uuid,uuid)`

**internal** · routine:preparation.claim_job(uuid) calls this object (inferred)

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(wid uuid, iid uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.archive_input_available(uuid,uuid)`](preparation.md#obj-b4767bbb0f16cb58), [`routine:preparation.archive_policy_digest(uuid)`](preparation.md#obj-f785e39b36c56151), [`routine:preparation.eligible_input_legacy(uuid,uuid)`](preparation.md#obj-246151d8708b88b7)

Reads (inferred) · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:preparation.archive_job_policy`](preparation.md#obj-e23b06cc9ca3ccb4), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-246151d8708b88b7"></a>

### routine `preparation.eligible_input_legacy(uuid,uuid)`

**internal** · routine:preparation.eligible_input(uuid,uuid) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(wid uuid, iid uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad)

Mentions (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

Reads (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-66fbe60f00abd69a"></a>

### routine `preparation.enqueue_workbench_packet(uuid)`

**internal** · routine:preparation.continue_analysis_plan(uuid,uuid,bigint,uuid) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(packet uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.workbench_packet_current(uuid)`](preparation.md#obj-b5ff1e1ff3ed4996)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-d3de8b74d45bfcc2"></a>

### routine `preparation.enqueue_worksheet_analysis(uuid,uuid,jsonb)`

**active** · app call `app/backend/api/preparations/worksheet_drafts.py:42`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, key uuid, targets jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.read_worksheet_analysis(uuid,uuid,jsonb)`](preparation.md#obj-2bbf2016042057d2), [`routine:preparation.read_worksheet_draft_source(uuid,uuid,uuid,text)`](preparation.md#obj-b3b76e8b0a70cde1), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556)

Mentions (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Writes (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

<a id="obj-fbdc23afa942c9e4"></a>

### routine `preparation.fail_extraction(uuid,text)`

**active** · importer-dev call `sync/archive_flows.py:154`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(intent_id uuid, code text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-9deebaea1c34fc7c"></a>

### routine `preparation.fail_extraction(uuid,text,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:150`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(intent_id uuid, code text, detail jsonb) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (ambiguous) · [`routine:preparation.fail_extraction(uuid,text)`](preparation.md#obj-fbdc23afa942c9e4), [`routine:preparation.fail_extraction(uuid,text,jsonb)`](preparation.md#obj-9deebaea1c34fc7c)

Writes (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-3b64767e7d792e71"></a>

### routine `preparation.fail_job(uuid,text,text,boolean)`

**active** · app call `app/backend/api/preparations/interpretation/queue.py:44`

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, lease text, code text, dispatched boolean) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.leased_job(uuid,text)`](preparation.md#obj-230860175e99f2e4)

Mentions (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-4041967f3cca65e8"></a>

### routine `preparation.finish_job(uuid,uuid,text,jsonb,jsonb)`

**active** · app call `app/backend/api/preparations/interpretation/queue.py:39`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, dispatch uuid, lease text, result jsonb, usage jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.finish_job_text(uuid,uuid,text,jsonb,jsonb)`](preparation.md#obj-8007523ff8ac38ba), [`routine:preparation.leased_job(uuid,text)`](preparation.md#obj-230860175e99f2e4), [`routine:preparation.reconcile_workbench_result(preparation.analysis_packets,jsonb)`](preparation.md#obj-4b7e71151114ba27)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-8007523ff8ac38ba"></a>

### routine `preparation.finish_job_text(uuid,uuid,text,jsonb,jsonb)`

**internal** · routine:preparation.finish_job(uuid,uuid,text,jsonb,jsonb) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, dispatch uuid, lease text, result jsonb, usage jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.leased_job(uuid,text)`](preparation.md#obj-230860175e99f2e4), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8), [`routine:preparation.validate_job_result(preparation.jobs,jsonb)`](preparation.md#obj-602df03c9af1eb36)

Mentions (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.budget_periods`](preparation.md#obj-4baa1d4227d59775), [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.budget_periods`](preparation.md#obj-4baa1d4227d59775), [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-cb8ff555c76bd61f"></a>

### routine `preparation.finish_worksheet_analysis_job(uuid,uuid,jsonb)`

**active** · app call `app/backend/api/preparations/draft_worker.py:38`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, token uuid, result jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8), [`routine:preparation.worksheet_valid_quote(text,jsonb)`](preparation.md#obj-08a7557da535d369)

Mentions (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

Reads (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

Writes (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

<a id="obj-c85b7f215d65c6ee"></a>

### routine `preparation.flow_status(uuid)`

**active** · importer-dev call `sync/archive_flows.py:66`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(intent_id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-5614d2a99deec693"></a>

### routine `preparation.freeze_workbench_packet(uuid,bigint,text,text,jsonb,jsonb,jsonb,jsonb,jsonb,jsonb)`

**internal** · routine:preparation.continue_analysis_plan(uuid,uuid,bigint,uuid) calls this object (inferred)

[034_workbench_context](../../../deploy/034_workbench_context.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(pid uuid, pversion bigint, task_name text, stage_name text, packet_data jsonb, required_records jsonb, reference_records jsonb, required_units jsonb, reference_units jsonb, predecessors jsonb) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

Writes (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

<a id="obj-27440390bd8130b6"></a>

### routine `preparation.freeze_workbench_packet_before_context(uuid,bigint,text,text,jsonb,jsonb,jsonb,jsonb,jsonb,jsonb)`

**legacy** · revert/034_workbench_context.sql restores the earlier function name.

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [034_workbench_context](../../../deploy/034_workbench_context.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(pid uuid, pversion bigint, task_name text, stage_name text, packet_data jsonb, required_records jsonb, reference_records jsonb, required_units jsonb, reference_units jsonb, predecessors jsonb) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

Writes (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

<a id="obj-3de5ab848a7d0618"></a>

### routine `preparation.get_group_context(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/groups.py:149`

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, territory uuid, axis uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.group_catalog_context(uuid,uuid)`](preparation.md#obj-1ee711827c96cff5)

<a id="obj-1ee711827c96cff5"></a>

### routine `preparation.group_catalog_context(uuid,uuid)`

**internal** · routine:preparation.get_group_context(uuid,uuid,uuid) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(territory uuid, axis uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.catalog(jsonb)`](preparation.md#obj-5f7c167a5e696b9b), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

Reads (inferred) · [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c)

<a id="obj-46cdb7d2d9133f73"></a>

### routine `preparation.group_mapped_payload(jsonb,jsonb,jsonb,jsonb)`

**internal** · routine:preparation.process_group_operation(uuid) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(payload jsonb, member jsonb, context jsonb, mapping jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

<a id="obj-a1a7c7c996820550"></a>

### routine `preparation.group_member(uuid,jsonb)`

**internal** · routine:preparation.apply_group(uuid,jsonb) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, member jsonb) → preparation.item_versions`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-3e8ad44cfad32871"></a>

### routine `preparation.group_receipt_guard()`

**internal** · Trigger target of trigger:preparation.group_member_receipts.guarded_group_receipt

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-46658e7c869dcd78"></a>

### routine `preparation.guard_interpretation_version()`

**internal** · Trigger target of trigger:preparation.item_versions.aa_interpretation_version

[030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [035_interpretation_verification](../../../deploy/035_interpretation_verification.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.interpretation_basis(uuid,jsonb)`](preparation.md#obj-93ca217f8f2d6d3e), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610), [`routine:preparation.validate_reference(jsonb,jsonb,jsonb)`](preparation.md#obj-e17a98616fd78442)

Mentions (inferred) · [`table:preparation.interpretation_identities`](preparation.md#obj-e3e30d6ab5a22c61), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416)

Reads (inferred) · [`table:preparation.interpretation_identities`](preparation.md#obj-e3e30d6ab5a22c61), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

Writes (inferred) · [`table:preparation.interpretation_identities`](preparation.md#obj-e3e30d6ab5a22c61)

<a id="obj-9336aec15d3e79f6"></a>

### routine `preparation.guard_matching_configuration()`

**internal** · Trigger target of trigger:preparation.ai_configurations.matching_configuration

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28)

<a id="obj-25e6918399e5cf4e"></a>

### routine `preparation.guard_ready_revision()`

**internal** · Trigger target of trigger:governance.working_heads.guard_ready_revision

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333)

<a id="obj-8247c46d65bc3180"></a>

### routine `preparation.guard_ready_row()`

**internal** · Trigger target of trigger:preparation.worksheet_rows.guard_ready_row

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-e1d99467d4332170"></a>

### routine `preparation.guard_source_fact_version()`

**internal** · Trigger target of trigger:preparation.item_versions.source_fact_version

[023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

Mentions (inferred) · [`table:preparation.fact_identities`](preparation.md#obj-4ebebe0c946773b7)

Reads (inferred) · [`table:preparation.fact_identities`](preparation.md#obj-4ebebe0c946773b7), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

Writes (inferred) · [`table:preparation.fact_identities`](preparation.md#obj-4ebebe0c946773b7)

<a id="obj-f55b99eb1944e2ef"></a>

### routine `preparation.heartbeat_job(uuid,text,uuid)`

**active** · app call `app/backend/api/preparations/interpretation/queue.py:35`

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, lease text, dispatch uuid) → boolean`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.leased_job(uuid,text)`](preparation.md#obj-230860175e99f2e4), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a)

Mentions (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-d5a6f6dbfddfffaf"></a>

### routine `preparation.immutable_row()`

**internal** · Trigger target of trigger:preparation.inputs.inputs_immutable

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-93ca217f8f2d6d3e"></a>

### routine `preparation.interpretation_basis(uuid,jsonb)`

**internal** · routine:editorial.snapshot_interpretation_support() calls this object (inferred)

[030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, basis jsonb) → preparation.item_versions`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-fe18321168f3bc45"></a>

### routine `preparation.json_at(jsonb,jsonb)`

**internal** · routine:preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb) calls this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(doc jsonb, path jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-230860175e99f2e4"></a>

### routine `preparation.leased_job(uuid,text)`

**internal** · routine:preparation.fail_job(uuid,text,text,boolean) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, lease text) → preparation.jobs`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8)

Mentions (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-a717c06dacac6273"></a>

### routine `preparation.list_group_operations(uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/groups.py:217`

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, start_at integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d), [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb)

<a id="obj-0dbbb5a4623ca4d8"></a>

### routine `preparation.list_groups(uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/groups.py:201`

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, start_at integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289)

<a id="obj-310af10c0e77e549"></a>

### routine `preparation.list_worksheet_analyses(uuid,uuid)`

**active** · app call `app/backend/api/preparations/worksheet_drafts.py:51`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, eid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

Reads (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

<a id="obj-99563fedc66d5f6b"></a>

### routine `preparation.list_workspace_editions(uuid)`

**active** · app call `app/backend/api/preparations/worksheet.py:67`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.edition_receipt(preparation.editions)`](preparation.md#obj-3865895126858442)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-1ada96f6eaeffd4a"></a>

### routine `preparation.list_workspaces(boolean)`

**active** · app call `app/backend/api/preparations/router.py:30`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(include_trash boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Reads (inferred) · [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-00a213a166c34d33"></a>

### routine `preparation.literal_candidate_payload(jsonb,uuid,uuid)`

**internal** · routine:preparation.merge_candidate_without_matches(jsonb,jsonb,uuid,uuid) calls this object (inferred)

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(candidate jsonb, input uuid, job uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.literal_candidate_payload_without_matches(jsonb,uuid,uuid)`](preparation.md#obj-302fce0153359cd0), [`routine:preparation.matching_resolutions(jsonb,jsonb,jsonb)`](preparation.md#obj-1d5d0e8e3eba6c5e), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-302fce0153359cd0"></a>

### routine `preparation.literal_candidate_payload_without_matches(jsonb,uuid,uuid)`

**internal** · routine:preparation.literal_candidate_payload(jsonb,uuid,uuid) calls this object (inferred)

[024_preparation_fact_candidates](../../../deploy/024_preparation_fact_candidates.sql) → [027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(candidate jsonb, input uuid, job uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-3dc68fa2bb1c3687"></a>

### routine `preparation.lock_review_row(uuid,uuid,uuid)`

**internal** · routine:preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid) calls this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, rid uuid, expected_head uuid) → preparation.worksheet_rows`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Reads (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-61dd3cf47741175a"></a>

### routine `preparation.lock_review_selection(uuid[],uuid[])`

**active** · app call `app/backend/api/preparations/moderation_stages.py:115`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(write_editions uuid[], read_editions uuid[]) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

Reads (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-43e72d37adbcddf9"></a>

### routine `preparation.mark_offering_ready(uuid,uuid,uuid,uuid,uuid,text,uuid)`

**active** · app call `app/backend/api/preparations/moderation_stages.py:197`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, rid uuid, expected_head uuid, expected_review uuid, revision uuid, moderator_note text, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:governance.publication_diagnostics(uuid)`](governance.md#obj-184d8f871d42ca8e), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.check_review_version(uuid,uuid)`](preparation.md#obj-f48175c02218d026), [`routine:preparation.lock_review_row(uuid,uuid,uuid)`](preparation.md#obj-3dc68fa2bb1c3687), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:editorial.ready_handoffs`](editorial.md#obj-2862605003efa17c), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:preparation.moderation_cases`](preparation.md#obj-0b348709478fdcbd), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Writes (inferred) · [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:editorial.ready_handoffs`](editorial.md#obj-2862605003efa17c)

<a id="obj-1d5d0e8e3eba6c5e"></a>

### routine `preparation.matching_resolutions(jsonb,jsonb,jsonb)`

**internal** · routine:preparation.merge_candidate(jsonb,jsonb,uuid,uuid) calls this object (inferred)

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(candidate jsonb, payload jsonb, context jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-6a32b023cbaf8c17"></a>

### routine `preparation.merge_candidate(jsonb,jsonb,uuid,uuid)`

**internal** · routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid) calls this object (inferred)

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(old jsonb, candidate jsonb, input uuid, job uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.matching_resolutions(jsonb,jsonb,jsonb)`](preparation.md#obj-1d5d0e8e3eba6c5e), [`routine:preparation.merge_candidate_without_matches(jsonb,jsonb,uuid,uuid)`](preparation.md#obj-5b3d6d77ad2e61b4)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-2ba629e0b31df25e"></a>

### routine `preparation.merge_candidate_v1(jsonb,jsonb,uuid,uuid)`

**internal** · routine:preparation.merge_candidate_without_matches(jsonb,jsonb,uuid,uuid) calls this object (inferred)

[018_preparation_candidates](../../../deploy/018_preparation_candidates.sql) → [024_preparation_fact_candidates](../../../deploy/024_preparation_fact_candidates.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(old jsonb, candidate jsonb, input uuid, job uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.component_ids(jsonb,text)`](preparation.md#obj-5ce70ad9e407ad06)

<a id="obj-5b3d6d77ad2e61b4"></a>

### routine `preparation.merge_candidate_without_matches(jsonb,jsonb,uuid,uuid)`

**internal** · routine:preparation.merge_candidate(jsonb,jsonb,uuid,uuid) calls this object (inferred)

[024_preparation_fact_candidates](../../../deploy/024_preparation_fact_candidates.sql) → [027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(old jsonb, candidate jsonb, input uuid, job uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.literal_candidate_payload(jsonb,uuid,uuid)`](preparation.md#obj-00a213a166c34d33), [`routine:preparation.merge_candidate_v1(jsonb,jsonb,uuid,uuid)`](preparation.md#obj-2ba629e0b31df25e)

<a id="obj-2f7931df9b2ba435"></a>

### routine `preparation.moderation_rows(uuid,text,integer,integer)`

**active** · app call `app/backend/api/preparations/moderation_stages.py:38`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, area text, page_offset integer, page_limit integer) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.review_rows(uuid,text,integer,integer,uuid[])`](preparation.md#obj-abab229d4736e673)

<a id="obj-71b39de519b4806c"></a>

### routine `preparation.moderation_selection(uuid[])`

**active** · app call `app/backend/api/geocoder/router.py:89`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(ids uuid[]) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.review_rows(uuid,text,integer,integer,uuid[])`](preparation.md#obj-abab229d4736e673)

<a id="obj-587eb6f8de037c4a"></a>

### routine `preparation.normalize_workbench_states(preparation.analysis_packets,jsonb)`

**internal** · routine:preparation.reconcile_workbench_result(preparation.analysis_packets,jsonb) calls this object (inferred)

[037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(a preparation.analysis_packets, result jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-581075d1162deefe"></a>

### routine `preparation.organization_name_digest(text)`

**internal** · routine:preparation.catalog(jsonb) calls this object (inferred)

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(name text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.organization_visible(uuid)`](preparation.md#obj-e13f033fc8ff8339)

Reads (inferred) · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e)

<a id="obj-e13f033fc8ff8339"></a>

### routine `preparation.organization_visible(uuid)`

**internal** · routine:preparation.catalog(jsonb) calls this object (inferred)

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(entity uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.current_actor()`](governance.md#obj-2f1c98a5cbed8226)

Reads (inferred) · [`table:governance.actor_grants`](governance.md#obj-a89bc8f4411bc8b1), [`table:governance.revision_territories`](governance.md#obj-958ade2c34a59969), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258)

<a id="obj-d102351e97bbb193"></a>

### routine `preparation.persist_workbench_units()`

**internal** · Trigger target of trigger:preparation.jobs.workbench_units

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.validate_workbench_result(preparation.analysis_packets,jsonb)`](preparation.md#obj-82d4cc51f7546295)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

Writes (inferred) · [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86)

<a id="obj-ec384d34c5ea0b8c"></a>

### routine `preparation.prepare_archived_input(uuid,uuid,bytea)`

**internal** · routine:preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea) calls this object (inferred)

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(wid uuid, input_id uuid, original bytea) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.archive_input_available(uuid,uuid)`](preparation.md#obj-b4767bbb0f16cb58), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad)

Mentions (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

Reads (inferred) · [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-261e4f0c483d7670"></a>

### routine `preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid)`

**legacy** · 037_workbench_workflow preserves the earlier signature and supplies both default tasks.

[034_workbench_context](../../../deploy/034_workbench_context.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, selected_items uuid[], configuration text, limits jsonb, key uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (ambiguous) · [`routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid)`](preparation.md#obj-261e4f0c483d7670), [`routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[])`](preparation.md#obj-d274e011db4ec946)

<a id="obj-d274e011db4ec946"></a>

### routine `preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[])`

**active** · app call `app/backend/api/preparations/workbench.py:57`

[037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, selected_items uuid[], configuration text, limits jsonb, key uuid, analysis_tasks text[]) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.freeze_workbench_packet(uuid,bigint,text,text,jsonb,jsonb,jsonb,jsonb,jsonb,jsonb)`](preparation.md#obj-5614d2a99deec693), [`routine:preparation.read_analysis_plan(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-5ecc22c43d83a1b6), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46), [`routine:preparation.workbench_interpreted_context(uuid,jsonb,jsonb,text,jsonb,jsonb)`](preparation.md#obj-912f430a9a4f491d)

Mentions (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.fact_identities`](preparation.md#obj-4ebebe0c946773b7), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Writes (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

<a id="obj-fd2d6f5add38aabd"></a>

### routine `preparation.preview_analysis_plan_before_context(uuid,uuid[],text,jsonb,uuid)`

**legacy** · revert/034_workbench_context.sql restores the earlier function name.

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [034_workbench_context](../../../deploy/034_workbench_context.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, selected_items uuid[], configuration text, limits jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.freeze_workbench_packet(uuid,bigint,text,text,jsonb,jsonb,jsonb,jsonb,jsonb,jsonb)`](preparation.md#obj-5614d2a99deec693), [`routine:preparation.read_analysis_plan(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-5ecc22c43d83a1b6), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

Mentions (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Writes (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

<a id="obj-947a694ef7774178"></a>

### routine `preparation.preview_remap(uuid,jsonb,jsonb)`

**active** · app call `app/backend/api/preparations/worksheet.py:184`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, mapping jsonb, selected_heads jsonb) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.remap_worksheet(uuid,uuid,jsonb,jsonb,uuid,boolean)`](preparation.md#obj-eb32bc07b72c97b6)

<a id="obj-c87cad4ca6594c4f"></a>

### routine `preparation.process_group_operation(uuid)`

**internal** · routine:preparation.apply_group(uuid,jsonb) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(operation uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.group_mapped_payload(jsonb,jsonb,jsonb,jsonb)`](preparation.md#obj-46cdb7d2d9133f73), [`routine:preparation.save_items(uuid,jsonb,uuid)`](preparation.md#obj-e3039d31ec54e3bd), [`routine:preparation.validate_group_context(jsonb,jsonb)`](preparation.md#obj-276c7072c6e9b4b8)

Mentions (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Reads (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Writes (inferred) · [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-a3b5c9415d123ec5"></a>

### routine `preparation.purge_job_payloads(uuid)`

**internal** · routine:preparation.purge_trash_before_editions() calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.purge_job_payloads_before_groups(uuid)`](preparation.md#obj-a3a6d9f4ca676e65), [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Reads (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d), [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289)

<a id="obj-c965dc9c18b37d5e"></a>

### routine `preparation.purge_job_payloads_before_coverage(uuid)`

**internal** · routine:preparation.purge_job_payloads_before_groups(uuid) calls this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.purge_job_payloads_before_workbench(uuid)`](preparation.md#obj-bf79ac0136dad0b0), [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

<a id="obj-a3a6d9f4ca676e65"></a>

### routine `preparation.purge_job_payloads_before_groups(uuid)`

**internal** · routine:preparation.purge_job_payloads(uuid) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.purge_job_payloads_before_coverage(uuid)`](preparation.md#obj-c965dc9c18b37d5e), [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86)

<a id="obj-bf79ac0136dad0b0"></a>

### routine `preparation.purge_job_payloads_before_workbench(uuid)`

**internal** · routine:preparation.purge_job_payloads_before_coverage(uuid) calls this object (inferred)

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-661f659ac97149aa"></a>

### routine `preparation.purge_trash()`

**active** · operations call `scripts/retention/egi-retention.service:10`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_retention EXECUTE

Calls (inferred) · [`routine:preparation.purge_trash_before_editions()`](preparation.md#obj-27e426accb7416eb)

Reads (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-27e426accb7416eb"></a>

### routine `preparation.purge_trash_before_editions()`

**internal** · routine:preparation.purge_trash() calls this object (inferred)

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.purge_job_payloads(uuid)`](preparation.md#obj-a3b5c9415d123ec5), [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0), [`table:preparation.requests`](preparation.md#obj-217b674f7e660963), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-390a043ca272723b"></a>

### routine `preparation.put_input(uuid,bigint,text,bytea,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/router.py:80`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, expected bigint, kind text, bytes bytea, attestation jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

Writes (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-331afe7a1ff300fe"></a>

### routine `preparation.read_acquisition(uuid,uuid)`

**active** · app call `app/backend/api/preparations/archive.py:84` · importer-dev call `sync/archive_flows.py:80`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(wid uuid, acquisition_id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.locations`](evidence_archive.md#obj-e7806739d0e6233f), [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-311c26a98eb869ee"></a>

### routine `preparation.read_analysis_coverage(uuid,uuid,bigint,integer,integer)`

**active** · app call `app/backend/api/preparations/workbench.py:74`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, record_offset integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-f11ba22d6a5ad844"></a>

### routine `preparation.read_analysis_events(uuid,uuid,bigint,bigint,integer)`

**active** · app call `app/backend/api/preparations/workbench.py:82`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, after_event bigint DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-5ecc22c43d83a1b6"></a>

### routine `preparation.read_analysis_plan(uuid,uuid,bigint,integer,integer)`

**active** · app call `app/backend/api/preparations/workbench.py:66`

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, packet_offset integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276), [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

<a id="obj-5a983d05411f1a11"></a>

### routine `preparation.read_analysis_record_results(uuid,uuid,bigint,uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/workbench.py:90`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, item uuid, result_offset integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86)

<a id="obj-948672a7e1b8c029"></a>

### routine `preparation.read_archived_delivery(uuid,uuid)`

**active** · app call `app/backend/api/preparations/editions.py:86`

[137_archived_editions](../../../deploy/137_archived_editions.sql)

`(wid uuid, delivery uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-b65a083b88a80292"></a>

### routine `preparation.read_edition_fact(uuid)`

**active** · app call `app/backend/api/preparations/review_schedules.py:38`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(lid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.resolve_edition_fact(uuid,uuid,integer,jsonb)`](preparation.md#obj-ea20caf70dabe99a)

Mentions (inferred) · [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f)

Reads (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

<a id="obj-0a33f5a48f28ab22"></a>

### routine `preparation.read_edition_member(uuid,uuid)`

**active** · app call `app/backend/api/preparations/worksheet.py:122`

[137_archived_editions](../../../deploy/137_archived_editions.sql)

`(eid uuid, mid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.read_edition_member_legacy(uuid,uuid)`](preparation.md#obj-ec4fa13804139599)

Reads (inferred) · [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a)

<a id="obj-ec4fa13804139599"></a>

### routine `preparation.read_edition_member_legacy(uuid,uuid)`

**internal** · routine:preparation.read_edition_member(uuid,uuid) calls this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [137_archived_editions](../../../deploy/137_archived_editions.sql)

`(eid uuid, mid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822)

Reads (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

<a id="obj-4fe00b42a30db7d4"></a>

### routine `preparation.read_edition_receipt(uuid,uuid)`

**active** · app call `app/backend/api/preparations/editions.py:89`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, delivery uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.edition_receipt(preparation.editions)`](preparation.md#obj-3865895126858442)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

Reads (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-52dbc822b3efbc73"></a>

### routine `preparation.read_group(uuid,uuid,uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/groups.py:239`

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, gid uuid, revision uuid DEFAULT NULL::uuid, start_at integer DEFAULT 0, page_size integer DEFAULT 100) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.read_group_before_supports(uuid,uuid,uuid,integer,integer)`](preparation.md#obj-856dc8bf384a8678)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-856dc8bf384a8678"></a>

### routine `preparation.read_group_before_supports(uuid,uuid,uuid,integer,integer)`

**internal** · routine:preparation.read_group(uuid,uuid,uuid,integer,integer) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, gid uuid, revision uuid DEFAULT NULL::uuid, start_at integer DEFAULT 0, page_size integer DEFAULT 100) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289)

<a id="obj-924e319c10110dc8"></a>

### routine `preparation.read_group_operation(uuid,uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/groups.py:223`

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, operation uuid, start_at integer DEFAULT 0, page_size integer DEFAULT 100) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d)

Reads (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d), [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb)

<a id="obj-57a403dd091aca9d"></a>

### routine `preparation.read_history(uuid,uuid,bigint,integer)`

**active** · app call `app/backend/api/preparations/router.py:130`

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, item uuid, after bigint DEFAULT 0, lim integer DEFAULT 100) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-be9de714db203759"></a>

### routine `preparation.read_input(uuid,uuid)`

**active** · app call `app/backend/api/preparations/router.py:49`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(id uuid, input uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Reads (inferred) · [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-35f3900dd36b583b"></a>

### routine `preparation.read_item(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/catalog.py:80`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, item uuid, version uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-bc7b065b6af482de"></a>

### routine `preparation.read_job(uuid,uuid)`

**active** · app call `app/backend/api/preparations/router.py:221`

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, job uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-988e2981050e2c4f"></a>

### routine `preparation.read_workbench_proposal_members(uuid,uuid,text,integer,integer)`

**active** · app call `app/backend/api/preparations/proposals.py:66`

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, job uuid, proposal_key text, start_at integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.workbench_members(uuid,text)`](preparation.md#obj-5f4c8bfdcbd6506f)

Reads (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-cbef37c87f1bdcf8"></a>

### routine `preparation.read_workbench_proposals(uuid,uuid,uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/proposals.py:51`

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, job uuid, item uuid DEFAULT NULL::uuid, start_at integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.workbench_projection(preparation.analysis_packets,jsonb,uuid)`](preparation.md#obj-9c1ec5f301af7262)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.interpretation_identities`](preparation.md#obj-e3e30d6ab5a22c61), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-59239b7039fbeb34"></a>

### routine `preparation.read_workbench_supports(uuid,uuid,uuid,text,integer,integer)`

**active** · app call `app/backend/api/preparations/proposals.py:79`

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, job uuid, item uuid, proposal_key text, start_at integer DEFAULT 0, page_size integer DEFAULT 50) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.workbench_projection(preparation.analysis_packets,jsonb,uuid)`](preparation.md#obj-9c1ec5f301af7262)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-f854a2a281772a47"></a>

### routine `preparation.read_worksheet(uuid,integer,integer)`

**active** · app call `app/backend/api/preparations/worksheet.py:74`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(eid uuid, offset_rows integer DEFAULT 0, limit_rows integer DEFAULT 100) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.worksheet_summary(uuid)`](preparation.md#obj-6309506f5a6bd0e8)

Mentions (inferred) · [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00)

Reads (inferred) · [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00), [`table:preparation.worksheet_proposals`](preparation.md#obj-53a1012dbaac1a6e), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-2bbf2016042057d2"></a>

### routine `preparation.read_worksheet_analysis(uuid,uuid,jsonb)`

**active** · app call `app/backend/api/preparations/worksheet_drafts.py:60`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, key uuid, targets jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.record_worksheet_proposals(uuid,uuid,jsonb)`](preparation.md#obj-d3b90e74137da1d5), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

Reads (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

Writes (inferred) · [`table:preparation.worksheet_analysis`](preparation.md#obj-f60eeefcd2db9621)

<a id="obj-b3b76e8b0a70cde1"></a>

### routine `preparation.read_worksheet_draft_source(uuid,uuid,uuid,text)`

**internal** · routine:preparation.enqueue_worksheet_analysis(uuid,uuid,jsonb) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, rid uuid, expected_head uuid, field text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.read_edition_fact(uuid)`](preparation.md#obj-b65a083b88a80292), [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556)

Mentions (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-cee7119d9c204f5b"></a>

### routine `preparation.read_workspace(uuid)`

**active** · app call `app/backend/api/preparations/editions.py:52`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.read_workspace_before_workbench(uuid)`](preparation.md#obj-49218a0f4edfb988)

Reads (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-49218a0f4edfb988"></a>

### routine `preparation.read_workspace_before_workbench(uuid)`

**internal** · routine:preparation.read_workspace(uuid) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.read_workspace_initial(uuid)`](preparation.md#obj-bb2dcda092c4d400)

Reads (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-bb2dcda092c4d400"></a>

### routine `preparation.read_workspace_initial(uuid)`

**internal** · routine:preparation.read_workspace_before_workbench(uuid) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-a31088dc38bb7049"></a>

### routine `preparation.receipt(uuid,text,jsonb,uuid,jsonb)`

**internal** · routine:preparation.add_worksheet_row(uuid,uuid,integer,uuid) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, kind text, body jsonb, rkey uuid, result jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Writes (inferred) · [`table:preparation.requests`](preparation.md#obj-217b674f7e660963)

<a id="obj-4b7e71151114ba27"></a>

### routine `preparation.reconcile_workbench_result(preparation.analysis_packets,jsonb)`

**internal** · routine:preparation.finish_job(uuid,uuid,text,jsonb,jsonb) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(a preparation.analysis_packets, result jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.normalize_workbench_states(preparation.analysis_packets,jsonb)`](preparation.md#obj-587eb6f8de037c4a), [`routine:preparation.validate_workbench_result(preparation.analysis_packets,jsonb)`](preparation.md#obj-82d4cc51f7546295), [`routine:preparation.validate_workbench_result_before_workflow(preparation.analysis_packets,jsonb)`](preparation.md#obj-63058968636048e4), [`routine:preparation.workbench_codes(jsonb)`](preparation.md#obj-7f4c00f38b0b4e8f), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

<a id="obj-875d80fa83c9bdc4"></a>

### routine `preparation.record_moderation_decision()`

**internal** · Trigger target of trigger:preparation.moderation_cases.record_case_decision

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Writes (inferred) · [`table:preparation.moderation_decisions`](preparation.md#obj-d5fe65a0e4c16cec)

<a id="obj-d3b90e74137da1d5"></a>

### routine `preparation.record_worksheet_proposals(uuid,uuid,jsonb)`

**internal** · routine:preparation.read_worksheet_analysis(uuid,uuid,jsonb) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, key uuid, proposals jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.read_edition_fact(uuid)`](preparation.md#obj-b65a083b88a80292), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.redact_text(uuid,text)`](preparation.md#obj-40aa87b3f354d3ad), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.worksheet_proposal_current(uuid,preparation.worksheet_proposals)`](preparation.md#obj-91a8fd051d646173), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556), [`routine:preparation.worksheet_valid_quote(text,jsonb)`](preparation.md#obj-08a7557da535d369)

Mentions (inferred) · [`table:preparation.worksheet_proposals`](preparation.md#obj-53a1012dbaac1a6e), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Writes (inferred) · [`table:preparation.worksheet_proposals`](preparation.md#obj-53a1012dbaac1a6e)

<a id="obj-40aa87b3f354d3ad"></a>

### routine `preparation.redact_text(uuid,text)`

**internal** · routine:editorial.claim_visitor_analysis() calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, text_value text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.protection_phone_keys(text)`](governance.md#obj-58065806b08fcb11), [`routine:governance.protection_phone_uncertain(text,text,text)`](governance.md#obj-1bc0741a98f03181), [`routine:governance.protection_phone_whitespace(text)`](governance.md#obj-4e2d3b3b90cb3ed1)

Reads (inferred) · [`table:data.contact_entries`](data.md#obj-d54662c8752ab30f), [`table:governance.contact_protection_resolutions`](governance.md#obj-ed984fe228b50cb6), [`table:governance.contact_protection_scopes`](governance.md#obj-2e1d9222ff9ed86e), [`table:governance.contact_protections`](governance.md#obj-574df964f701d9b1), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-4201c37e5c2c2141"></a>

### routine `preparation.reference_catalog(uuid,jsonb)`

**active** · app call `app/backend/api/preparations/catalog.py:26`

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, query jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.catalog(jsonb)`](preparation.md#obj-5f7c167a5e696b9b)

<a id="obj-89e4fb409980605d"></a>

### routine `preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:166`

[137_archived_editions](../../../deploy/137_archived_editions.sql)

`(wid uuid, delivery uuid, manifest jsonb, original bytea, idx jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.csv_values(text,text)`](preparation.md#obj-bc70e2f7db7ab53b), [`routine:preparation.read_acquisition(uuid,uuid)`](preparation.md#obj-331afe7a1ff300fe), [`routine:preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb)`](preparation.md#obj-9780d1f0e30bc904)

Mentions (inferred) · [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

Writes (inferred) · [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714)

<a id="obj-9780d1f0e30bc904"></a>

### routine `preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb)`

**active** · app call `app/backend/api/preparations/editions.py:76`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, delivery_id uuid, manifest jsonb, bodies bytea[], indexes jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.csv_values(text,text)`](preparation.md#obj-bc70e2f7db7ab53b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.edition_receipt(preparation.editions)`](preparation.md#obj-3865895126858442), [`routine:preparation.json_at(jsonb,jsonb)`](preparation.md#obj-fe18321168f3bc45), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.requests`](preparation.md#obj-217b674f7e660963)

Writes (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.edition_work`](preparation.md#obj-459ae8bacb85d4f8), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

<a id="obj-eb32bc07b72c97b6"></a>

### routine `preparation.remap_worksheet(uuid,uuid,jsonb,jsonb,uuid,boolean)`

**internal** · routine:preparation.apply_remap(uuid,uuid,jsonb,jsonb,uuid) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, expected uuid, heads jsonb, mapping jsonb, key uuid, preview boolean) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.resolve_edition_fact(uuid,uuid,integer,jsonb)`](preparation.md#obj-ea20caf70dabe99a), [`routine:preparation.worksheet_cell(jsonb,jsonb,jsonb,boolean,text)`](preparation.md#obj-c7f5f6aeb673e34c), [`routine:preparation.worksheet_result(uuid,jsonb)`](preparation.md#obj-712d2e48e4802e16), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556), [`routine:preparation.worksheet_summary(uuid)`](preparation.md#obj-6309506f5a6bd0e8), [`routine:preparation.worksheet_version(preparation.worksheet_rows,jsonb,boolean,text)`](preparation.md#obj-d93569f8b81d1646)

Mentions (inferred) · [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Writes (inferred) · [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00)

<a id="obj-f79bac28397e7358"></a>

### routine `preparation.reopen_offering(uuid,uuid,uuid,text,uuid)`

**active** · app call `app/backend/api/preparations/moderation_stages.py:226`

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, rid uuid, expected_handoff uuid, reason text, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:governance.lock_operation()`](governance.md#obj-1047be461f1196b1), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

Reads (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Writes (inferred) · [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:editorial.handoff_reopenings`](editorial.md#obj-a99c60818bd80fa0), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

<a id="obj-0d7586a239ae8499"></a>

### routine `preparation.replay(uuid,text,jsonb,uuid)`

**internal** · routine:preparation.add_worksheet_row(uuid,uuid,integer,uuid) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, kind text, body jsonb, rkey uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:preparation.requests`](preparation.md#obj-217b674f7e660963)

Reads (inferred) · [`table:preparation.requests`](preparation.md#obj-217b674f7e660963)

<a id="obj-2fbbfd41215afd84"></a>

### routine `preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea)`

**active** · app call `app/backend/api/preparations/router.py:212`

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(wid uuid, input_id uuid, task text, request_key uuid, original bytea) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.archive_input_available(uuid,uuid)`](preparation.md#obj-b4767bbb0f16cb58), [`routine:preparation.archive_policy_digest(uuid)`](preparation.md#obj-f785e39b36c56151), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.prepare_archived_input(uuid,uuid,bytea)`](preparation.md#obj-ec384d34c5ea0b8c), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.archive_job_policy`](preparation.md#obj-e23b06cc9ca3ccb4), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.archive_job_policy`](preparation.md#obj-e23b06cc9ca3ccb4), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-b79a1a23d0d54df3"></a>

### routine `preparation.request_extraction(uuid,uuid,bigint,uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:119`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(wid uuid, acquisition_id uuid, expected_revision bigint, request_key uuid, recipe jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb)`](evidence_archive.md#obj-285b929d9f6625d8), [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.read_acquisition(uuid,uuid)`](preparation.md#obj-331afe7a1ff300fe)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-7701acfcfec612f9"></a>

### routine `preparation.request_interpretation(uuid,uuid,text,uuid)`

**active** · app call `app/backend/api/preparations/router.py:214`

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

`(id uuid, input uuid, task text, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.archive_input_available(uuid,uuid)`](preparation.md#obj-b4767bbb0f16cb58), [`routine:preparation.archive_policy_digest(uuid)`](preparation.md#obj-f785e39b36c56151), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.archive_job_policy`](preparation.md#obj-e23b06cc9ca3ccb4), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Writes (inferred) · [`table:preparation.archive_job_policy`](preparation.md#obj-e23b06cc9ca3ccb4), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-34ecfe022281900a"></a>

### routine `preparation.requester_authorized(uuid,uuid)`

**internal** · routine:preparation.claim_worksheet_analysis() calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, actor uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847), [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-c50be5e65ece5da8"></a>

### routine `preparation.require_worker()`

**internal** · routine:editorial.claim_visitor_analysis() calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.worker_login()`](preparation.md#obj-d8f54b5eaae1fb7e)

<a id="obj-ea20caf70dabe99a"></a>

### routine `preparation.resolve_edition_fact(uuid,uuid,integer,jsonb)`

**internal** · routine:preparation.read_edition_fact(uuid) calls this object (inferred)

[137_archived_editions](../../../deploy/137_archived_editions.sql)

`(eid uuid, iid uuid, rn integer, sel jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.json_at(jsonb,jsonb)`](preparation.md#obj-fe18321168f3bc45), [`routine:preparation.resolve_edition_fact_legacy(uuid,uuid,integer,jsonb)`](preparation.md#obj-4bdbb018ecfb1e83)

Mentions (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

Reads (inferred) · [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

Writes (inferred) · [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f)

<a id="obj-4bdbb018ecfb1e83"></a>

### routine `preparation.resolve_edition_fact_legacy(uuid,uuid,integer,jsonb)`

**internal** · routine:preparation.resolve_edition_fact(uuid,uuid,integer,jsonb) calls this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [137_archived_editions](../../../deploy/137_archived_editions.sql)

`(eid uuid, iid uuid, rn integer, sel jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.csv_values(text,text)`](preparation.md#obj-bc70e2f7db7ab53b), [`routine:preparation.json_at(jsonb,jsonb)`](preparation.md#obj-fe18321168f3bc45)

Mentions (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

Reads (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

Writes (inferred) · [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f)

<a id="obj-486080530deb5640"></a>

### routine `preparation.restore_workspace(uuid,bigint,uuid)`

**active** · app call `app/backend/api/preparations/router.py:177`

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, expected bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-3a8f24041e1365d5"></a>

### routine `preparation.retention_login()`

**internal** · routine:preparation.immutable_row() calls this object (inferred)

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-87ff37b6d0eb7a7b"></a>

### routine `preparation.retry_uncertain_analysis_packet(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/workbench.py:133`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, old_packet uuid, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.enqueue_workbench_packet(uuid)`](preparation.md#obj-66fbe60f00abd69a), [`routine:preparation.read_analysis_coverage(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-311c26a98eb869ee), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.workbench_packet_current(uuid)`](preparation.md#obj-b5ff1e1ff3ed4996)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

Writes (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-abab229d4736e673"></a>

### routine `preparation.review_rows(uuid,text,integer,integer,uuid[])`

**internal** · routine:preparation.moderation_rows(uuid,text,integer,integer) calls this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(eid uuid, area text, page_offset integer, page_limit integer, ids uuid[]) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.publication_diagnostics(uuid)`](governance.md#obj-184d8f871d42ca8e), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822), [`routine:preparation.list_workspaces(boolean)`](preparation.md#obj-1ada96f6eaeffd4a), [`routine:preparation.row_cases(uuid,jsonb)`](preparation.md#obj-a2eacd34a8a48f90)

Reads (inferred) · [`table:data.service_revisions`](data.md#obj-74dd2d7ef46c93ec), [`table:editorial.current_ready`](editorial.md#obj-cfa2a41d9f08d333), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-a2eacd34a8a48f90"></a>

### routine `preparation.row_cases(uuid,jsonb)`

**internal** · routine:preparation.review_rows(uuid,text,integer,integer,uuid[]) calls this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

`(rid uuid, cells jsonb) → TABLE(stage text, field text, decision text, note text, actor_id uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:data.offering_facts`](data.md#obj-922308535bb57df3), [`table:preparation.moderation_cases`](preparation.md#obj-0b348709478fdcbd), [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-955c3a447e7e8076"></a>

### routine `preparation.save_archived_items(uuid,jsonb,uuid,jsonb)`

**active** · app call `app/backend/api/preparations/router.py:151`

[139_archived_citations](../../../deploy/139_archived_citations.sql)

`(wid uuid, changes jsonb, key uuid, originals jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.save_items(uuid,jsonb,uuid)`](preparation.md#obj-e3039d31ec54e3bd)

<a id="obj-33390dd19e5627a6"></a>

### routine `preparation.save_group(uuid,uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/groups.py:210`

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, expected uuid, revision jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.save_group_before_supports(uuid,uuid,jsonb,uuid)`](preparation.md#obj-277036f47a8028c7), [`routine:preparation.workbench_members(uuid,text)`](preparation.md#obj-5f4c8bfdcbd6506f)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-277036f47a8028c7"></a>

### routine `preparation.save_group_before_supports(uuid,uuid,jsonb,uuid)`

**internal** · routine:preparation.save_group(uuid,uuid,jsonb,uuid) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, expected uuid, revision jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.group_member(uuid,jsonb)`](preparation.md#obj-a1a7c7c996820550), [`routine:preparation.read_group(uuid,uuid,uuid,integer,integer)`](preparation.md#obj-52dbc822b3efbc73), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.validate_group_context(jsonb,jsonb)`](preparation.md#obj-276c7072c6e9b4b8)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289), [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86)

Writes (inferred) · [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb), [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289)

<a id="obj-e3039d31ec54e3bd"></a>

### routine `preparation.save_items(uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/router.py:153`

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, changes jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.save_items_initial(uuid,jsonb,uuid)`](preparation.md#obj-52beeb0959774d83)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-52beeb0959774d83"></a>

### routine `preparation.save_items_initial(uuid,jsonb,uuid)`

**internal** · routine:preparation.save_items(uuid,jsonb,uuid) calls this object (inferred)

[023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, changes jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.citation_unchanged(jsonb,jsonb,jsonb)`](preparation.md#obj-cb3f690f0495b9e8), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Writes (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-7b030dced5ce8e4d"></a>

### routine `preparation.save_items_initial_v1(uuid,jsonb,uuid)`

**legacy** · revert/023_preparation_source_facts.sql restores the earlier function name.

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, changes jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

Writes (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-9c18062528363a7b"></a>

### routine `preparation.save_worksheet_rows(uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/worksheet.py:176`

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, changes jsonb, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.read_edition_fact(uuid)`](preparation.md#obj-b65a083b88a80292), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.worksheet_cell(jsonb,jsonb,jsonb,boolean,text)`](preparation.md#obj-c7f5f6aeb673e34c), [`routine:preparation.worksheet_result(uuid,jsonb)`](preparation.md#obj-712d2e48e4802e16), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556), [`routine:preparation.worksheet_version(preparation.worksheet_rows,jsonb,boolean,text)`](preparation.md#obj-d93569f8b81d1646)

Mentions (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-98fa71e87eafcc12"></a>

### routine `preparation.schedule_workbench_comparison(uuid,bigint)`

**internal** · routine:preparation.continue_analysis_plan(uuid,uuid,bigint,uuid) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(pid uuid, pversion bigint) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.enqueue_workbench_packet(uuid)`](preparation.md#obj-66fbe60f00abd69a), [`routine:preparation.freeze_workbench_packet(uuid,bigint,text,text,jsonb,jsonb,jsonb,jsonb,jsonb,jsonb)`](preparation.md#obj-5614d2a99deec693), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

Mentions (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.workbench_unit_results`](preparation.md#obj-632448d35f565e86)

Writes (inferred) · [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-be09a4ae356adef1"></a>

### routine `preparation.seed_new_worksheet()`

**internal** · Trigger target of trigger:preparation.edition_work.seed_new_worksheet

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.seed_worksheet(uuid)`](preparation.md#obj-5e802588fd580150)

<a id="obj-5e802588fd580150"></a>

### routine `preparation.seed_worksheet(uuid)`

**internal** · routine:preparation.seed_new_worksheet() calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(eid uuid) → void`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

Writes (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-d2602023e05cb4cf"></a>

### routine `preparation.select_workbench_hypotheses(uuid,uuid,uuid,uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/proposals.py:97`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, job uuid, item uuid, expected uuid, keys jsonb, key uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.select_workbench_result(uuid,uuid,uuid,uuid,jsonb,uuid,boolean)`](preparation.md#obj-3d69fd87e82c092c)

<a id="obj-14c880d6cca4cc98"></a>

### routine `preparation.select_workbench_proposals(uuid,uuid,uuid,uuid,jsonb,uuid)`

**active** · app call `app/backend/api/preparations/proposals.py:88`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, job uuid, item uuid, expected uuid, keys jsonb, key uuid) → jsonb`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.select_workbench_result(uuid,uuid,uuid,uuid,jsonb,uuid,boolean)`](preparation.md#obj-3d69fd87e82c092c)

<a id="obj-3d69fd87e82c092c"></a>

### routine `preparation.select_workbench_result(uuid,uuid,uuid,uuid,jsonb,uuid,boolean)`

**internal** · routine:preparation.select_workbench_hypotheses(uuid,uuid,uuid,uuid,jsonb,uuid) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, job uuid, item uuid, expected uuid, keys jsonb, key uuid, hypotheses boolean) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.save_items(uuid,jsonb,uuid)`](preparation.md#obj-e3039d31ec54e3bd), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28), [`routine:preparation.validate_reference(jsonb,jsonb,jsonb)`](preparation.md#obj-e17a98616fd78442)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.interpretation_identities`](preparation.md#obj-e3e30d6ab5a22c61), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

Writes (inferred) · [`table:preparation.interpretation_identities`](preparation.md#obj-e3e30d6ab5a22c61)

<a id="obj-e4d77c775fcbda73"></a>

### routine `preparation.set_grant(uuid,uuid,text,bigint,uuid)`

**active** · app call `app/backend/api/preparations/router.py:68`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, actor uuid, permission text, expected bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:access.accounts`](access.md#obj-d808156c59fd035e), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

Writes (inferred) · [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-4e1fa5ca6f68e7fc"></a>

### routine `preparation.stamp_reference_confirmation()`

**internal** · Trigger target of trigger:preparation.item_versions.reference_confirmation

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [029_preparation_resolution_undo](../../../deploy/029_preparation_resolution_undo.sql) → [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.validate_reference(jsonb,jsonb,jsonb)`](preparation.md#obj-e17a98616fd78442)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-3a98c01aaffe7811"></a>

### routine `preparation.start_analysis_plan(uuid,uuid,bigint,uuid)`

**active** · app call `app/backend/api/preparations/workbench.py:98`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, pid uuid, pversion bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.enqueue_workbench_packet(uuid)`](preparation.md#obj-66fbe60f00abd69a), [`routine:preparation.read_analysis_plan(uuid,uuid,bigint,integer,integer)`](preparation.md#obj-5ecc22c43d83a1b6), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

Writes (inferred) · [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-6cdb12eb5de09bea"></a>

### routine `preparation.start_dispatch(uuid,text)`

**active** · app call `app/backend/api/preparations/interpretation/queue.py:31`

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, lease text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_preparation_worker EXECUTE

Calls (inferred) · [`routine:preparation.leased_job(uuid,text)`](preparation.md#obj-230860175e99f2e4), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8), [`routine:preparation.start_dispatch_text(uuid,text)`](preparation.md#obj-8435054043ee75bd), [`routine:preparation.workbench_packet_current(uuid)`](preparation.md#obj-b5ff1e1ff3ed4996)

Mentions (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-8435054043ee75bd"></a>

### routine `preparation.start_dispatch_text(uuid,text)`

**internal** · routine:preparation.start_dispatch(uuid,text) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, lease text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.leased_job(uuid,text)`](preparation.md#obj-230860175e99f2e4), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a), [`routine:preparation.require_worker()`](preparation.md#obj-c50be5e65ece5da8), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28)

Mentions (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.budget_periods`](preparation.md#obj-4baa1d4227d59775), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.budget_periods`](preparation.md#obj-4baa1d4227d59775), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.budget_periods`](preparation.md#obj-4baa1d4227d59775), [`table:preparation.budget_reservations`](preparation.md#obj-f449611b76bfce7f), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-7d1c7a0ba368ffa2"></a>

### routine `preparation.start_extraction(uuid)`

**active** · importer-dev call `sync/archive_flows.py:129`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql)

`(intent_id uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.archive_writer()`](preparation.md#obj-b3a4dd0856de211a), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.read_acquisition(uuid,uuid)`](preparation.md#obj-331afe7a1ff300fe)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-f031b2b7f74a888b"></a>

### routine `preparation.submit_item(uuid,uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/router.py:255`

[019_community_submissions](../../../deploy/019_community_submissions.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, item uuid, expected uuid, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:editorial.community_diagnostics(jsonb,jsonb)`](editorial.md#obj-e17cf2f8660f8680), [`routine:editorial.community_identity(uuid)`](editorial.md#obj-deb2cea95ded65dc), [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610), [`routine:preparation.validate_references(jsonb)`](preparation.md#obj-2e55d38c06db02dc)

Mentions (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

Writes (inferred) · [`table:editorial.community_snapshots`](editorial.md#obj-79df180cffc866aa), [`table:editorial.contributions`](editorial.md#obj-98c6e91fb5d87dcb), [`table:editorial.events`](editorial.md#obj-b6aef9673de94d73)

<a id="obj-d9508fcd905c78cd"></a>

### routine `preparation.trash_workspace(uuid,bigint,uuid)`

**active** · app call `app/backend/api/preparations/router.py:169`

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, expected bigint, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Writes (inferred) · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-1bb60ed17e2301e7"></a>

### routine `preparation.undo_group(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/groups.py:230`

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, original_id uuid, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.process_group_operation(uuid)`](preparation.md#obj-c87cad4ca6594c4f), [`routine:preparation.read_group_operation(uuid,uuid,integer,integer)`](preparation.md#obj-924e319c10110dc8)

Mentions (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d)

Writes (inferred) · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d), [`table:preparation.group_member_receipts`](preparation.md#obj-15be723a5392cf1d)

<a id="obj-4294b3e4a81c022f"></a>

### routine `preparation.undo_operation(uuid,uuid,uuid)`

**active** · app call `app/backend/api/preparations/router.py:161`

[015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(id uuid, operation uuid, key uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_editorial EXECUTE

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7), [`routine:preparation.authorize(uuid,boolean,boolean)`](preparation.md#obj-23c2dace66a738e2), [`routine:preparation.receipt(uuid,text,jsonb,uuid,jsonb)`](preparation.md#obj-a31088dc38bb7049), [`routine:preparation.replay(uuid,text,jsonb,uuid)`](preparation.md#obj-0d7586a239ae8499)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

Writes (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-f5c045996e66752f"></a>

### routine `preparation.validate_body(jsonb,text)`

**active** · app call `app/backend/api/community/inbox.py:89`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb, kind text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_component(jsonb,text)`](preparation.md#obj-396e98b3d96d9dee)

<a id="obj-396e98b3d96d9dee"></a>

### routine `preparation.validate_component(jsonb,text)`

**internal** · routine:preparation.validate_body(jsonb,text) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb, kind text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_component(jsonb,text)`](preparation.md#obj-396e98b3d96d9dee)

<a id="obj-98805a0429266e0a"></a>

### routine `preparation.validate_diagnostics(jsonb)`

**internal** · routine:preparation.validate_job_result_v1(preparation.jobs,jsonb) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-276c7072c6e9b4b8"></a>

### routine `preparation.validate_group_context(jsonb,jsonb)`

**internal** · routine:preparation.apply_group(uuid,jsonb) calls this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(context jsonb, mapping jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.group_catalog_context(uuid,uuid)`](preparation.md#obj-1ee711827c96cff5), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28), [`routine:preparation.validate_reference(jsonb,jsonb,jsonb)`](preparation.md#obj-e17a98616fd78442), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde)

<a id="obj-602df03c9af1eb36"></a>

### routine `preparation.validate_job_result(preparation.jobs,jsonb)`

**internal** · routine:preparation.finish_job_text(uuid,uuid,text,jsonb,jsonb) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(j preparation.jobs, result jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.validate_job_result_text(preparation.jobs,jsonb)`](preparation.md#obj-cd4817bfcf271694), [`routine:preparation.validate_workbench_result(preparation.analysis_packets,jsonb)`](preparation.md#obj-82d4cc51f7546295), [`routine:preparation.workbench_packet_current(uuid)`](preparation.md#obj-b5ff1e1ff3ed4996)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-cd4817bfcf271694"></a>

### routine `preparation.validate_job_result_text(preparation.jobs,jsonb)`

**internal** · routine:preparation.validate_job_result(preparation.jobs,jsonb) calls this object (inferred)

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(j preparation.jobs, result jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.literal_candidate_payload(jsonb,uuid,uuid)`](preparation.md#obj-00a213a166c34d33), [`routine:preparation.validate_job_result_without_matches(preparation.jobs,jsonb)`](preparation.md#obj-d5441a86fdd73391), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde)

<a id="obj-29849cd4b3c1aa0c"></a>

### routine `preparation.validate_job_result_v1(preparation.jobs,jsonb)`

**internal** · routine:preparation.validate_job_result_without_matches(preparation.jobs,jsonb) calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [024_preparation_fact_candidates](../../../deploy/024_preparation_fact_candidates.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(j preparation.jobs, result jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_diagnostics(jsonb)`](preparation.md#obj-98805a0429266e0a), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

<a id="obj-d5441a86fdd73391"></a>

### routine `preparation.validate_job_result_without_matches(preparation.jobs,jsonb)`

**internal** · routine:preparation.validate_job_result_text(preparation.jobs,jsonb) calls this object (inferred)

[024_preparation_fact_candidates](../../../deploy/024_preparation_fact_candidates.sql) → [027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(j preparation.jobs, result jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.literal_candidate_payload(jsonb,uuid,uuid)`](preparation.md#obj-00a213a166c34d33), [`routine:preparation.validate_job_result_v1(preparation.jobs,jsonb)`](preparation.md#obj-29849cd4b3c1aa0c), [`routine:preparation.validate_payload(uuid,jsonb)`](preparation.md#obj-f158575c63696610)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde)

<a id="obj-951d8a8dffb43c28"></a>

### routine `preparation.validate_matching_context(jsonb)`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) calls this object (inferred)

[027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(context jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

Reads (inferred) · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:i18n.content_units`](i18n.md#obj-9efee81b1f8ca5b9), [`table:i18n.revision_content_links`](i18n.md#obj-36df0193105af99e), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c), [`table:taxonomy.broader_links`](taxonomy.md#obj-9409191db406371b), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-f158575c63696610"></a>

### routine `preparation.validate_payload(uuid,jsonb)`

**internal** · routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid) calls this object (inferred)

[030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [035_interpretation_verification](../../../deploy/035_interpretation_verification.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, payload jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.interpretation_basis(uuid,jsonb)`](preparation.md#obj-93ca217f8f2d6d3e), [`routine:preparation.validate_payload_v2(uuid,jsonb)`](preparation.md#obj-a4f16ab63f98f5cf)

Mentions (inferred) · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416)

Reads (inferred) · [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:taxonomy.axes`](taxonomy.md#obj-14d5dcc492c71e1c)

<a id="obj-35a1499fabed30af"></a>

### routine `preparation.validate_payload_v1(uuid,jsonb)`

**internal** · routine:preparation.validate_payload_v2(uuid,jsonb) calls this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql) → [139_archived_citations](../../../deploy/139_archived_citations.sql)

`(wid uuid, payload jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_body(jsonb,text)`](preparation.md#obj-f5c045996e66752f), [`routine:preparation.verified_input_bytes(preparation.inputs)`](preparation.md#obj-90a7707c4772d260)

Mentions (inferred) · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

Reads (inferred) · [`table:data.locations`](data.md#obj-177aac8ba1b74225), [`table:data.services`](data.md#obj-39942f33aa814dd6), [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-a4f16ab63f98f5cf"></a>

### routine `preparation.validate_payload_v2(uuid,jsonb)`

**internal** · routine:preparation.validate_payload(uuid,jsonb) calls this object (inferred)

[023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, payload jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.validate_payload_v1(uuid,jsonb)`](preparation.md#obj-35a1499fabed30af), [`routine:preparation.validate_source_facts(uuid,jsonb)`](preparation.md#obj-e4e37786e9a240f6)

<a id="obj-e17a98616fd78442"></a>

### routine `preparation.validate_reference(jsonb,jsonb,jsonb)`

**internal** · routine:preparation.guard_interpretation_version() calls this object (inferred)

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(fact jsonb, context jsonb, target jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:governance.require_capability(text,uuid[])`](governance.md#obj-db61c7938613d248), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.organization_name_digest(text)`](preparation.md#obj-581075d1162deefe), [`routine:preparation.organization_visible(uuid)`](preparation.md#obj-e13f033fc8ff8339)

Reads (inferred) · [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c), [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:governance.published_heads`](governance.md#obj-510e415272569d4d), [`table:governance.working_heads`](governance.md#obj-e6f2809023a29258), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.releases`](taxonomy.md#obj-969ef7e597b87da9), [`table:taxonomy.term_revisions`](taxonomy.md#obj-68ed48a4706e031b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-2e55d38c06db02dc"></a>

### routine `preparation.validate_references(jsonb)`

**internal** · routine:preparation.submit_item(uuid,uuid,uuid,uuid) calls this object (inferred)

[019_community_submissions](../../../deploy/019_community_submissions.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(payload jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:data.components`](data.md#obj-88852667414105f6), [`table:data.entities`](data.md#obj-b5b87aa5648d610e), [`table:data.locations`](data.md#obj-177aac8ba1b74225), [`table:data.organizations`](data.md#obj-dd45b14b89d1d13c), [`table:geo.geocoding_results`](geo.md#obj-bae0e100edead7cb), [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:governance.calendar_event_versions`](governance.md#obj-deeca3ce760b4fff), [`table:governance.exception_calendars`](governance.md#obj-844287a05c4cc125), [`table:taxonomy.terms`](taxonomy.md#obj-8e10e4c2af50a193), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

Reads (inferred) · [`table:data.components`](data.md#obj-88852667414105f6), [`table:geo.territories`](geo.md#obj-c8a6078affd5e5db), [`table:taxonomy.release_terms`](taxonomy.md#obj-8ecdc5c3d2e2660b), [`table:taxonomy.territory_adoptions`](taxonomy.md#obj-0c24c53016af1ff0)

<a id="obj-e4e37786e9a240f6"></a>

### routine `preparation.validate_source_facts(uuid,jsonb)`

**internal** · routine:preparation.validate_payload_v2(uuid,jsonb) calls this object (inferred)

[025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, payload jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_reference(jsonb,jsonb,jsonb)`](preparation.md#obj-e17a98616fd78442), [`routine:preparation.validate_source_facts_literal(uuid,jsonb)`](preparation.md#obj-da3790717a6fd11a)

<a id="obj-da3790717a6fd11a"></a>

### routine `preparation.validate_source_facts_literal(uuid,jsonb)`

**internal** · routine:preparation.validate_source_facts(uuid,jsonb) calls this object (inferred)

[023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql) → [025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, payload jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.validate_payload_v1(uuid,jsonb)`](preparation.md#obj-35a1499fabed30af)

<a id="obj-82d4cc51f7546295"></a>

### routine `preparation.validate_workbench_result(preparation.analysis_packets,jsonb)`

**internal** · routine:preparation.persist_workbench_units() calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(a preparation.analysis_packets, result jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.normalize_workbench_states(preparation.analysis_packets,jsonb)`](preparation.md#obj-587eb6f8de037c4a), [`routine:preparation.validate_workbench_result_before_workflow(preparation.analysis_packets,jsonb)`](preparation.md#obj-63058968636048e4)

<a id="obj-63058968636048e4"></a>

### routine `preparation.validate_workbench_result_before_workflow(preparation.analysis_packets,jsonb)`

**internal** · routine:preparation.reconcile_workbench_result(preparation.analysis_packets,jsonb) calls this object (inferred)

[037_workbench_workflow](../../../deploy/037_workbench_workflow.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(a preparation.analysis_packets, result jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.workbench_codes(jsonb)`](preparation.md#obj-7f4c00f38b0b4e8f), [`routine:preparation.workbench_digest(jsonb)`](preparation.md#obj-e0b13037aaeb3a46)

<a id="obj-90a7707c4772d260"></a>

### routine `preparation.verified_input_bytes(preparation.inputs)`

**internal** · routine:preparation.validate_payload_v1(uuid,jsonb) calls this object (inferred)

[139_archived_citations](../../../deploy/139_archived_citations.sql)

`(inp preparation.inputs) → bytea`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-7f4c00f38b0b4e8f"></a>

### routine `preparation.workbench_codes(jsonb)`

**internal** · routine:preparation.reconcile_workbench_result(preparation.analysis_packets,jsonb) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(codes jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-e0b13037aaeb3a46"></a>

### routine `preparation.workbench_digest(jsonb)`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) calls this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(value jsonb) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.canonical_json(jsonb)`](preparation.md#obj-89efec30c64f61fb)

<a id="obj-d25ceea03d59a34c"></a>

### routine `preparation.workbench_immutable()`

**internal** · Trigger target of trigger:preparation.analysis_packets.immutable_analysis_packet

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-912f430a9a4f491d"></a>

### routine `preparation.workbench_interpreted_context(uuid,jsonb,jsonb,text,jsonb,jsonb)`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) calls this object (inferred)

[034_workbench_context](../../../deploy/034_workbench_context.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, selection jsonb, eligible jsonb, scope_key text, catalog jsonb, data jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.community_leaves(jsonb,text[])`](editorial.md#obj-337d5a906d5bb566), [`routine:preparation.interpretation_basis(uuid,jsonb)`](preparation.md#obj-93ca217f8f2d6d3e)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-5f4c8bfdcbd6506f"></a>

### routine `preparation.workbench_members(uuid,text)`

**internal** · routine:preparation.read_workbench_proposal_members(uuid,uuid,text,integer,integer) calls this object (inferred)

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(job uuid, proposal_key text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

Reads (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.fact_identities`](preparation.md#obj-4ebebe0c946773b7), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d), [`table:preparation.packet_jobs`](preparation.md#obj-08fd54a2757867bb)

<a id="obj-b5ff1e1ff3ed4996"></a>

### routine `preparation.workbench_packet_current(uuid)`

**internal** · routine:preparation.retry_uncertain_analysis_packet(uuid,uuid,uuid) calls this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(packet uuid) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.eligible_input(uuid,uuid)`](preparation.md#obj-84a837a5941986e6), [`routine:preparation.requester_authorized(uuid,uuid)`](preparation.md#obj-34ecfe022281900a), [`routine:preparation.validate_matching_context(jsonb)`](preparation.md#obj-951d8a8dffb43c28)

Mentions (inferred) · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

Reads (inferred) · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde), [`table:preparation.ai_settings`](preparation.md#obj-56852d4a91d41b00), [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5), [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416), [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-9c1ec5f301af7262"></a>

### routine `preparation.workbench_projection(preparation.analysis_packets,jsonb,uuid)`

**internal** · routine:preparation.read_workbench_proposals(uuid,uuid,uuid,integer,integer) calls this object (inferred)

[036_workbench_supports](../../../deploy/036_workbench_supports.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(a preparation.analysis_packets, proposals jsonb, item uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-b7469f77f709fb39"></a>

### routine `preparation.workbench_retain_plan_input()`

**internal** · Trigger target of trigger:preparation.inputs.workbench_retain_plan_input

[031_workbench_plans](../../../deploy/031_workbench_plans.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.retention_login()`](preparation.md#obj-3a8f24041e1365d5)

Reads (inferred) · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-d8f54b5eaae1fb7e"></a>

### routine `preparation.worker_login()`

**internal** · routine:preparation.require_worker() calls this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`() → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-c7f5f6aeb673e34c"></a>

### routine `preparation.worksheet_cell(jsonb,jsonb,jsonb,boolean,text)`

**internal** · routine:preparation.apply_worksheet_proposal(uuid,uuid,uuid) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(old_cell jsonb, new_value jsonb, fact jsonb, manual_edit boolean, reason text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

<a id="obj-91a8fd051d646173"></a>

### routine `preparation.worksheet_proposal_current(uuid,preparation.worksheet_proposals)`

**internal** · routine:preparation.apply_worksheet_proposal(uuid,uuid,uuid) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, p preparation.worksheet_proposals) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327), [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556)

Mentions (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-712d2e48e4802e16"></a>

### routine `preparation.worksheet_result(uuid,jsonb)`

**internal** · routine:preparation.add_worksheet_row(uuid,uuid,integer,uuid) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, receipt jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.worksheet_row(uuid,uuid)`](preparation.md#obj-415c4b3b17569556), [`routine:preparation.worksheet_summary(uuid)`](preparation.md#obj-6309506f5a6bd0e8)

<a id="obj-415c4b3b17569556"></a>

### routine `preparation.worksheet_row(uuid,uuid)`

**internal** · routine:preparation.apply_worksheet_proposal(uuid,uuid,uuid) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(wid uuid, rid uuid) → preparation.worksheet_rows`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.authorize_edition(uuid,boolean)`](preparation.md#obj-df717fb7016df822)

Mentions (inferred) · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

Reads (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-6309506f5a6bd0e8"></a>

### routine `preparation.worksheet_summary(uuid)`

**internal** · routine:preparation.read_worksheet(uuid,integer,integer) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(vid uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285), [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-08a7557da535d369"></a>

### routine `preparation.worksheet_valid_quote(text,jsonb)`

**internal** · routine:preparation.finish_worksheet_analysis_job(uuid,uuid,jsonb) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(passage text, candidate jsonb) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

<a id="obj-d93569f8b81d1646"></a>

### routine `preparation.worksheet_version(preparation.worksheet_rows,jsonb,boolean,text)`

**internal** · routine:preparation.apply_worksheet_proposal(uuid,uuid,uuid) calls this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

`(r preparation.worksheet_rows, new_cells jsonb, new_selected boolean, new_state text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.actor()`](preparation.md#obj-1d8f74ec54a3ede7)

Mentions (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Reads (inferred) · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

Writes (inferred) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f), [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-9e1aa951eac77735"></a>

### schema `preparation`

**internal** · Namespace for its listed objects

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · egi_editorial USAGE · egi_preparation_worker USAGE · egi_retention USAGE

<a id="obj-4550520632587573"></a>

### sequence `preparation.mapping_versions_sequence_seq`

**internal** · Structural support for preparation.mapping_versions

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00)

<a id="obj-10b794a6ccdd47c7"></a>

### sequence `preparation.moderation_decisions_id_seq`

**internal** · Structural support for preparation.moderation_decisions

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:preparation.moderation_decisions`](preparation.md#obj-d5fe65a0e4c16cec)

<a id="obj-343f287d69bb77b4"></a>

### sequence `preparation.plan_events_event_id_seq`

**internal** · Structural support for preparation.plan_events

[031_workbench_plans](../../../deploy/031_workbench_plans.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:preparation.plan_events`](preparation.md#obj-d83c2c5a56582276)

<a id="obj-aa8d34bacc66c9bf"></a>

### sequence `preparation.worksheet_rows_display_order_seq`

**internal** · Structural support for preparation.worksheet_rows

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-9e01dcb8125efcde"></a>

### table `preparation.ai_configurations`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) reads this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `version` | `text` | no |  |
| `provider_config` | `jsonb` | no |  |
| `max_input_tokens` | `bigint` | no |  |
| `max_output_tokens` | `bigint` | no |  |
| `input_rate_microusd_per_million` | `bigint` | no |  |
| `cached_rate_microusd_per_million` | `bigint` | no |  |
| `output_rate_microusd_per_million` | `bigint` | no |  |
| `verified_at` | `timestamp with time zone` | no |  |
| `price_reference` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-82c080ae8e5918b5"></a>

- `ai_configurations_cached_rate_microusd_per_million_check` · `CHECK ((cached_rate_microusd_per_million >= 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-0f2ebf145b6a21a4"></a>

- `ai_configurations_cached_rate_microusd_per_million_not_null` · `NOT NULL cached_rate_microusd_per_million` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-2b67e3dc77a79e90"></a>

- `ai_configurations_check` · `CHECK ((cached_rate_microusd_per_million <= input_rate_microusd_per_million))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-0368625b4977f996"></a>

- `ai_configurations_created_at_not_null` · `NOT NULL created_at` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-f2a8d56021ad8e09"></a>

- `ai_configurations_input_rate_microusd_per_million_check` · `CHECK ((input_rate_microusd_per_million >= 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-7127f5558aeb7d8c"></a>

- `ai_configurations_input_rate_microusd_per_million_not_null` · `NOT NULL input_rate_microusd_per_million` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-862d32b75d4704be"></a>

- `ai_configurations_max_input_tokens_check` · `CHECK ((max_input_tokens > 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-de32d7a14e2e9ffb"></a>

- `ai_configurations_max_input_tokens_not_null` · `NOT NULL max_input_tokens` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-666feb653e70ce95"></a>

- `ai_configurations_max_output_tokens_check` · `CHECK ((max_output_tokens > 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-af44ebb0ea6b86db"></a>

- `ai_configurations_max_output_tokens_not_null` · `NOT NULL max_output_tokens` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-77d2600d6b529d15"></a>

- `ai_configurations_output_rate_microusd_per_million_check` · `CHECK ((output_rate_microusd_per_million >= 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-8b4f2b4abb0e5793"></a>

- `ai_configurations_output_rate_microusd_per_million_not_null` · `NOT NULL output_rate_microusd_per_million` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-35602a945ae02973"></a>

- `ai_configurations_pkey` · `PRIMARY KEY (version)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-986ec774eb4b3205"></a>

- `ai_configurations_price_reference_check` · `CHECK ((btrim(price_reference) <> ''::text))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-f1c30453328ffa20"></a>

- `ai_configurations_price_reference_not_null` · `NOT NULL price_reference` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-c63b2a495564e2f6"></a>

- `ai_configurations_provider_config_check` · `CHECK ((jsonb_typeof(provider_config) = 'object'::text))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-d2252dc5406ccce1"></a>

- `ai_configurations_provider_config_not_null` · `NOT NULL provider_config` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-670854c2345dfbd0"></a>

- `ai_configurations_verified_at_not_null` · `NOT NULL verified_at` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-952a45f51383680d"></a>

- `ai_configurations_version_check` · `CHECK (((length(version) >= 1) AND (length(version) <= 100)))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-6a49480309a63cd3"></a>

- `ai_configurations_version_not_null` · `NOT NULL version` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-a00e29bc24376937"></a>

- `ai_configurations_pkey` · `CREATE UNIQUE INDEX ai_configurations_pkey ON preparation.ai_configurations USING btree (version)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-48f7e9b810781fbd"></a>

- `configurations_immutable` · `CREATE TRIGGER configurations_immutable BEFORE DELETE OR UPDATE ON preparation.ai_configurations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-dfdc93ef05328228"></a>

- `matching_configuration` · `CREATE TRIGGER matching_configuration BEFORE INSERT ON preparation.ai_configurations FOR EACH ROW EXECUTE FUNCTION preparation.guard_matching_configuration()` · [027_preparation_category_matches](../../../deploy/027_preparation_category_matches.sql)
  - [`routine:preparation.guard_matching_configuration()`](preparation.md#obj-9336aec15d3e79f6)

<a id="obj-56852d4a91d41b00"></a>

### table `preparation.ai_settings`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) reads this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `config_version` | `text` | no |  |
| `enabled` | `boolean` | no | false |

<a id="obj-213db877944240fb"></a>

- `ai_settings_config_version_fkey` · `FOREIGN KEY (config_version) REFERENCES preparation.ai_configurations(version)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..many children to 1 parent · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde)

<a id="obj-71a6998f5b8a07bd"></a>

- `ai_settings_config_version_not_null` · `NOT NULL config_version` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-12e642fec9d66c6b"></a>

- `ai_settings_enabled_not_null` · `NOT NULL enabled` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-44fc83ed3c14d24c"></a>

- `ai_settings_pkey` · `PRIMARY KEY (singleton)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-5dc56877296d0a7f"></a>

- `ai_settings_singleton_check` · `CHECK (singleton)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-1b2c27a0834e5de0"></a>

- `ai_settings_singleton_not_null` · `NOT NULL singleton` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-d7f5d086e8c57e1c"></a>

- `ai_settings_pkey` · `CREATE UNIQUE INDEX ai_settings_pkey ON preparation.ai_settings USING btree (singleton)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-31238a325aa29fa5"></a>

### table `preparation.analysis_packets`

**internal** · routine:preparation.continue_analysis_plan(uuid,uuid,bigint,uuid) reads this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `packet_id` | `uuid` | no |  |
| `plan_id` | `uuid` | no |  |
| `plan_version` | `bigint` | no |  |
| `task` | `text` | no |  |
| `stage` | `text` | no |  |
| `manifest` | `jsonb` | no |  |
| `data` | `jsonb` | no |  |
| `request_body` | `jsonb` | no |  |

<a id="obj-b0aea73df57ec3a2"></a>

- `analysis_packets_data_not_null` · `NOT NULL data` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-038a62d06de0a59d"></a>

- `analysis_packets_manifest_not_null` · `NOT NULL manifest` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-c2363e5482c12e5e"></a>

- `analysis_packets_packet_id_not_null` · `NOT NULL packet_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-e2ea240c982011ef"></a>

- `analysis_packets_pkey` · `PRIMARY KEY (packet_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-90082fc5f95c8479"></a>

- `analysis_packets_plan_id_not_null` · `NOT NULL plan_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-008aeb863bddc9ce"></a>

- `analysis_packets_plan_id_plan_version_fkey` · `FOREIGN KEY (plan_id, plan_version) REFERENCES preparation.analysis_plans(plan_id, version)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

<a id="obj-e700062a2ba21ce2"></a>

- `analysis_packets_plan_version_not_null` · `NOT NULL plan_version` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-dec89eaa2d3bd57e"></a>

- `analysis_packets_request_body_not_null` · `NOT NULL request_body` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-307e9e60bcbf7718"></a>

- `analysis_packets_stage_not_null` · `NOT NULL stage` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-a54cfb65ca5774da"></a>

- `analysis_packets_task_check` · `CHECK ((task = ANY (ARRAY['classify_cards'::text, 'group_labels'::text])))` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-770379415fabda69"></a>

- `analysis_packets_task_not_null` · `NOT NULL task` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-3c196d2e17ae0ab2"></a>

- `analysis_packets_pkey` · `CREATE UNIQUE INDEX analysis_packets_pkey ON preparation.analysis_packets USING btree (packet_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-e6faa8719ec8cc68"></a>

- `immutable_analysis_packet` · `CREATE TRIGGER immutable_analysis_packet BEFORE DELETE OR UPDATE ON preparation.analysis_packets FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-9919b4fd66b67a8b"></a>

### table `preparation.analysis_plans`

**internal** · routine:preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid,text[]) reads this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `plan_id` | `uuid` | no |  |
| `version` | `bigint` | no |  |
| `workspace_id` | `uuid` | no |  |
| `input_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `configuration_version` | `text` | no |  |
| `snapshot_key` | `text` | no |  |
| `context_id` | `uuid` | no |  |
| `context_digest` | `text` | no |  |
| `selection_digest` | `text` | no |  |
| `selection` | `jsonb` | no |  |
| `eligible_snapshot` | `jsonb` | no |  |
| `comparison_seed` | `jsonb` | no |  |
| `planned_request_count` | `integer` | no |  |
| `ceiling_micro_usd` | `bigint` | no |  |
| `stage_policy` | `jsonb` | no |  |
| `followup_limits` | `jsonb` | no |  |
| `request_key` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-1337b9232f782440"></a>

- `analysis_plans_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-dd16efa61298a6a1"></a>

- `analysis_plans_actor_id_not_null` · `NOT NULL actor_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-693b6509dc4ccb08"></a>

- `analysis_plans_ceiling_micro_usd_not_null` · `NOT NULL ceiling_micro_usd` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-a0576e07111c634d"></a>

- `analysis_plans_comparison_seed_not_null` · `NOT NULL comparison_seed` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-6fd8146fcf54464d"></a>

- `analysis_plans_configuration_version_fkey` · `FOREIGN KEY (configuration_version) REFERENCES preparation.ai_configurations(version)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde)

<a id="obj-0deb2636c064c2ef"></a>

- `analysis_plans_configuration_version_not_null` · `NOT NULL configuration_version` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-aa1bec7d99763156"></a>

- `analysis_plans_context_digest_not_null` · `NOT NULL context_digest` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-3de290502f5321b3"></a>

- `analysis_plans_context_id_context_digest_fkey` · `FOREIGN KEY (context_id, context_digest) REFERENCES preparation.shared_contexts(context_id, digest)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.shared_contexts`](preparation.md#obj-7992753f75039cbe)

<a id="obj-73721443f16fdf92"></a>

- `analysis_plans_context_id_not_null` · `NOT NULL context_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-a73233552c0a1f28"></a>

- `analysis_plans_created_at_not_null` · `NOT NULL created_at` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-78127e8b5d929473"></a>

- `analysis_plans_eligible_snapshot_not_null` · `NOT NULL eligible_snapshot` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-1ea9580a41e12d8c"></a>

- `analysis_plans_followup_limits_not_null` · `NOT NULL followup_limits` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-9d610ae4f2c16baa"></a>

- `analysis_plans_input_id_fkey` · `FOREIGN KEY (input_id) REFERENCES preparation.inputs(id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-28ac900a607f9142"></a>

- `analysis_plans_input_id_not_null` · `NOT NULL input_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-e25f48c8c7cf183e"></a>

- `analysis_plans_pkey` · `PRIMARY KEY (plan_id, version)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-2f630fe95326bd39"></a>

- `analysis_plans_plan_id_not_null` · `NOT NULL plan_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-bb52fc632663ff1e"></a>

- `analysis_plans_planned_request_count_not_null` · `NOT NULL planned_request_count` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-360270ca0a6067a8"></a>

- `analysis_plans_request_key_not_null` · `NOT NULL request_key` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-fbd7e0be5a41733b"></a>

- `analysis_plans_selection_digest_not_null` · `NOT NULL selection_digest` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-f0148ab6b444e726"></a>

- `analysis_plans_selection_not_null` · `NOT NULL selection` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-8e532f1d88be4ea1"></a>

- `analysis_plans_snapshot_key_not_null` · `NOT NULL snapshot_key` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-357dbfe9ed12ffc4"></a>

- `analysis_plans_stage_policy_not_null` · `NOT NULL stage_policy` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-5582c6d52d9e9d09"></a>

- `analysis_plans_version_check` · `CHECK ((version > 0))` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-87d401bf0fbee23e"></a>

- `analysis_plans_version_not_null` · `NOT NULL version` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-16535a7738f39e86"></a>

- `analysis_plans_workspace_id_actor_id_request_key_key` · `UNIQUE (workspace_id, actor_id, request_key)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-86df66b89cd0087f"></a>

- `analysis_plans_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-832fda97101453c4"></a>

- `analysis_plans_workspace_id_not_null` · `NOT NULL workspace_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-5487e474cedb3c9c"></a>

- `analysis_plans_pkey` · `CREATE UNIQUE INDEX analysis_plans_pkey ON preparation.analysis_plans USING btree (plan_id, version)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-d21853c374a56329"></a>

- `analysis_plans_workspace_id_actor_id_request_key_key` · `CREATE UNIQUE INDEX analysis_plans_workspace_id_actor_id_request_key_key ON preparation.analysis_plans USING btree (workspace_id, actor_id, request_key)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-b2ccf417c1e33cf8"></a>

- `immutable_analysis_plan` · `CREATE TRIGGER immutable_analysis_plan BEFORE DELETE OR UPDATE ON preparation.analysis_plans FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-e23b06cc9ca3ccb4"></a>

### table `preparation.archive_job_policy`

**internal** · routine:preparation.request_archived_interpretation(uuid,uuid,text,uuid,bytea) reads this object (inferred)

[136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `job_id` | `uuid` | no |  |
| `policy_digest` | `text` | no |  |

<a id="obj-688ad3b62bb16105"></a>

- `archive_job_policy_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES preparation.jobs(id)` · [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)
  - 0..1 children to 1 parent · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-6d4e7b2bc6bf6564"></a>

- `archive_job_policy_job_id_not_null` · `NOT NULL job_id` · [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

<a id="obj-61e3eb07cdb1f587"></a>

- `archive_job_policy_pkey` · `PRIMARY KEY (job_id)` · [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

<a id="obj-458f088446f929f7"></a>

- `archive_job_policy_policy_digest_check` · `CHECK ((policy_digest ~ '^[a-f0-9]{64}$'::text))` · [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

<a id="obj-85e5286a64e43aea"></a>

- `archive_job_policy_policy_digest_not_null` · `NOT NULL policy_digest` · [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

<a id="obj-be71375ed3f63923"></a>

- `archive_job_policy_pkey` · `CREATE UNIQUE INDEX archive_job_policy_pkey ON preparation.archive_job_policy USING btree (job_id)` · [136_archived_job_eligibility](../../../deploy/136_archived_job_eligibility.sql)

<a id="obj-bc485686239c501a"></a>

### table `preparation.archive_links`

**active** · importer-dev read `sync/archive_backup.py:83`

[135_workspace_archive](../../../deploy/135_workspace_archive.sql) → [137_archived_editions](../../../deploy/137_archived_editions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `acquisition_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `input_id` | `uuid` | yes |  |
| `delivery_id` | `uuid` | yes |  |
| `member_key` | `text` | yes |  |
| `expected_revision` | `bigint` | no |  |
| `edition_member_id` | `uuid` | yes |  |

<a id="obj-255ddd6d297ae88c"></a>

- `archive_links_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES evidence_archive.acquisitions(acquisition_id)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)
  - 0..1 children to 1 parent · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7)

<a id="obj-385b3dc28363777f"></a>

- `archive_links_acquisition_id_not_null` · `NOT NULL acquisition_id` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-1e9947404e499d23"></a>

- `archive_links_check` · `CHECK ((((input_id IS NOT NULL) AND (delivery_id IS NULL) AND (member_key IS NULL)) OR ((input_id IS NULL) AND (delivery_id IS NOT NULL) AND (member_key IS NOT NULL))))` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-2ebe5a9080e35574"></a>

- `archive_links_edition_member_id_fkey` · `FOREIGN KEY (edition_member_id) REFERENCES preparation.edition_members(id)` · [137_archived_editions](../../../deploy/137_archived_editions.sql)
  - 0..1 children to 0..1 parent · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344)

<a id="obj-faf22edd8fe87a63"></a>

- `archive_links_edition_member_id_key` · `UNIQUE (edition_member_id)` · [137_archived_editions](../../../deploy/137_archived_editions.sql)

<a id="obj-94492030d8a41601"></a>

- `archive_links_expected_revision_check` · `CHECK ((expected_revision > 0))` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-735776c2d4760a74"></a>

- `archive_links_expected_revision_not_null` · `NOT NULL expected_revision` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-67f1155577e90722"></a>

- `archive_links_input_id_key` · `UNIQUE (input_id)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-558a917235ac8fa8"></a>

- `archive_links_pkey` · `PRIMARY KEY (acquisition_id)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-308e598711d9912a"></a>

- `archive_links_workspace_id_delivery_id_member_key_key` · `UNIQUE (workspace_id, delivery_id, member_key)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-bf7d983f33b102e6"></a>

- `archive_links_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-4b6408e155c88f98"></a>

- `archive_links_workspace_id_not_null` · `NOT NULL workspace_id` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-2d74cf580f09ce2b"></a>

- `archive_links_edition_member_id_key` · `CREATE UNIQUE INDEX archive_links_edition_member_id_key ON preparation.archive_links USING btree (edition_member_id)` · [137_archived_editions](../../../deploy/137_archived_editions.sql)

<a id="obj-303c211bf6f45a55"></a>

- `archive_links_input_id_key` · `CREATE UNIQUE INDEX archive_links_input_id_key ON preparation.archive_links USING btree (input_id)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-692d471b071b128c"></a>

- `archive_links_pkey` · `CREATE UNIQUE INDEX archive_links_pkey ON preparation.archive_links USING btree (acquisition_id)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-1ca99ab1d4008370"></a>

- `archive_links_workspace_id_delivery_id_member_key_key` · `CREATE UNIQUE INDEX archive_links_workspace_id_delivery_id_member_key_key ON preparation.archive_links USING btree (workspace_id, delivery_id, member_key)` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)

<a id="obj-c6dcc8525060dd98"></a>

- `archive_link_input` · `CREATE TRIGGER archive_link_input BEFORE INSERT OR UPDATE ON preparation.archive_links FOR EACH ROW EXECUTE FUNCTION preparation.check_archive_link_input()` · [135_workspace_archive](../../../deploy/135_workspace_archive.sql)
  - [`routine:preparation.check_archive_link_input()`](preparation.md#obj-8dce8c021d24d840)

<a id="obj-4baa1d4227d59775"></a>

### table `preparation.budget_periods`

**internal** · routine:preparation.finish_job_text(uuid,uuid,text,jsonb,jsonb) reads this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `period_start` | `date` | no |  |
| `currency` | `text` | no | 'USD'::text |
| `limit_microusd` | `bigint` | no | 10000000 |
| `committed_microusd` | `bigint` | no | 0 |
| `reserved_microusd` | `bigint` | no | 0 |

<a id="obj-6ddafaae2d492d5a"></a>

- `budget_periods_check` · `CHECK (((committed_microusd + reserved_microusd) <= limit_microusd))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-9a40fb872f814ceb"></a>

- `budget_periods_committed_microusd_check` · `CHECK ((committed_microusd >= 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-8c5c93ee66898061"></a>

- `budget_periods_committed_microusd_not_null` · `NOT NULL committed_microusd` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-57b6002d5b9505fa"></a>

- `budget_periods_currency_check` · `CHECK ((currency = 'USD'::text))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-04706a2841f14a48"></a>

- `budget_periods_currency_not_null` · `NOT NULL currency` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-fd40005103c59be6"></a>

- `budget_periods_limit_microusd_check` · `CHECK ((limit_microusd = 10000000))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-e54243e5a404de37"></a>

- `budget_periods_limit_microusd_not_null` · `NOT NULL limit_microusd` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-309e517ee07e57b7"></a>

- `budget_periods_period_start_check` · `CHECK ((EXTRACT(day FROM period_start) = (1)::numeric))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-b1fc6ebd360dc8a0"></a>

- `budget_periods_period_start_not_null` · `NOT NULL period_start` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-2e0e89656fd1b5e5"></a>

- `budget_periods_pkey` · `PRIMARY KEY (period_start)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-e9ba675653236ab4"></a>

- `budget_periods_reserved_microusd_check` · `CHECK ((reserved_microusd >= 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-9bb04da9fc7133e2"></a>

- `budget_periods_reserved_microusd_not_null` · `NOT NULL reserved_microusd` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-c25ec59d05328c0e"></a>

- `budget_periods_pkey` · `CREATE UNIQUE INDEX budget_periods_pkey ON preparation.budget_periods USING btree (period_start)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-f449611b76bfce7f"></a>

### table `preparation.budget_reservations`

**internal** · routine:preparation.fail_job(uuid,text,text,boolean) writes this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `job_id` | `uuid` | no |  |
| `period_start` | `date` | no |  |
| `ceiling_microusd` | `bigint` | no |  |
| `settled_microusd` | `bigint` | yes |  |
| `state` | `text` | no |  |

<a id="obj-9834c0ba419454c6"></a>

- `budget_reservations_ceiling_microusd_check` · `CHECK ((ceiling_microusd >= 0))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-913f6b9fc22ce2d9"></a>

- `budget_reservations_ceiling_microusd_not_null` · `NOT NULL ceiling_microusd` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-a74bad9956c5316d"></a>

- `budget_reservations_check` · `CHECK (((settled_microusd >= 0) AND (settled_microusd <= ceiling_microusd)))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-cd2219d8f9a704c5"></a>

- `budget_reservations_check1` · `CHECK (((state = 'settled'::text) = (settled_microusd IS NOT NULL)))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-f0ff5614505c3847"></a>

- `budget_reservations_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES preparation.jobs(id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..1 children to 1 parent · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-1870063fc551b07b"></a>

- `budget_reservations_job_id_not_null` · `NOT NULL job_id` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-f2137bb0cab8731c"></a>

- `budget_reservations_period_start_fkey` · `FOREIGN KEY (period_start) REFERENCES preparation.budget_periods(period_start)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..many children to 1 parent · [`table:preparation.budget_periods`](preparation.md#obj-4baa1d4227d59775)

<a id="obj-36f0c9d9e009358b"></a>

- `budget_reservations_period_start_not_null` · `NOT NULL period_start` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-8d3e64a95066b6ba"></a>

- `budget_reservations_pkey` · `PRIMARY KEY (job_id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-3fb63ec0eb364dcf"></a>

- `budget_reservations_state_check` · `CHECK ((state = ANY (ARRAY['reserved'::text, 'settled'::text, 'uncertain'::text])))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-fc014f9b8d474446"></a>

- `budget_reservations_state_not_null` · `NOT NULL state` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-3f791e72505c90a3"></a>

- `budget_reservations_pkey` · `CREATE UNIQUE INDEX budget_reservations_pkey ON preparation.budget_reservations USING btree (job_id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-7d35b3426eb177fb"></a>

### table `preparation.candidate_applications`

**internal** · routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid) reads this object (inferred)

[018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `workspace_id` | `uuid` | no |  |
| `job_id` | `uuid` | no |  |
| `candidate_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `applied_version_id` | `uuid` | no |  |
| `was_new` | `boolean` | no |  |
| `conflicts` | `jsonb` | no |  |

<a id="obj-fdea24b784d8296d"></a>

- `candidate_applications_applied_version_id_not_null` · `NOT NULL applied_version_id` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-2ac6a9eb3333d553"></a>

- `candidate_applications_candidate_id_not_null` · `NOT NULL candidate_id` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-59a41d228ac527c6"></a>

- `candidate_applications_conflicts_not_null` · `NOT NULL conflicts` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-6915e40f52a9a16a"></a>

- `candidate_applications_item_id_not_null` · `NOT NULL item_id` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-7f6f4751a22fb399"></a>

- `candidate_applications_job_id_not_null` · `NOT NULL job_id` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-f0434f8d6884a258"></a>

- `candidate_applications_job_id_workspace_id_fkey` · `FOREIGN KEY (job_id, workspace_id) REFERENCES preparation.jobs(id, workspace_id)` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)
  - 0..many children to 1 parent · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-ce4f67b5b0c7289d"></a>

- `candidate_applications_pkey` · `PRIMARY KEY (workspace_id, job_id, candidate_id)` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-2a7c3825ddb0bdc6"></a>

- `candidate_applications_was_new_not_null` · `NOT NULL was_new` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-db5f346cef8b0cf8"></a>

- `candidate_applications_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-ad6df5cfc16fb36f"></a>

- `candidate_applications_workspace_id_not_null` · `NOT NULL workspace_id` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-a0794b11025d3553"></a>

- `candidate_applications_pkey` · `CREATE UNIQUE INDEX candidate_applications_pkey ON preparation.candidate_applications USING btree (workspace_id, job_id, candidate_id)` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-b39b5448d2fb4344"></a>

### table `preparation.edition_members`

**active** · importer-dev read `sync/archive_backup.py:145`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `edition_id` | `uuid` | no |  |
| `ordinal` | `integer` | no |  |
| `member_key` | `text` | no |  |
| `format` | `text` | no |  |
| `encoding` | `text` | no |  |
| `digest` | `text` | no |  |
| `original` | `bytea` | yes |  |

<a id="obj-38f07dd9f7f493d4"></a>

- `edition_members_digest_not_null` · `NOT NULL digest` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-30b8f1db09bc5ce5"></a>

- `edition_members_edition_id_fkey` · `FOREIGN KEY (edition_id) REFERENCES preparation.editions(id) ON DELETE CASCADE` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-b53d92fab942fefa"></a>

- `edition_members_edition_id_member_key_key` · `UNIQUE (edition_id, member_key)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-a6841c48db78c2a0"></a>

- `edition_members_edition_id_not_null` · `NOT NULL edition_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-f5522e7481ed4b90"></a>

- `edition_members_edition_id_ordinal_key` · `UNIQUE (edition_id, ordinal)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-da91eceb0eb04c36"></a>

- `edition_members_encoding_check` · `CHECK ((encoding = ANY (ARRAY['UTF8'::text, 'LATIN1'::text])))` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-faa8e52975992b56"></a>

- `edition_members_encoding_not_null` · `NOT NULL encoding` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-638127e05cec13d1"></a>

- `edition_members_format_check` · `CHECK ((format = ANY (ARRAY['csv'::text, 'json'::text])))` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-8b395d5cf5005fd5"></a>

- `edition_members_format_not_null` · `NOT NULL format` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-b9f6156dd0a41f13"></a>

- `edition_members_id_not_null` · `NOT NULL id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-f3b6519a650b6eb3"></a>

- `edition_members_member_key_not_null` · `NOT NULL member_key` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-69468896c945082a"></a>

- `edition_members_ordinal_not_null` · `NOT NULL ordinal` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-7190f3bcf2c4fa9a"></a>

- `edition_members_pkey` · `PRIMARY KEY (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-de4bbc5a476536fc"></a>

- `edition_members_edition_id_member_key_key` · `CREATE UNIQUE INDEX edition_members_edition_id_member_key_key ON preparation.edition_members USING btree (edition_id, member_key)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-0e4d576bbef96a97"></a>

- `edition_members_edition_id_ordinal_key` · `CREATE UNIQUE INDEX edition_members_edition_id_ordinal_key ON preparation.edition_members USING btree (edition_id, ordinal)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-d49abc1522559172"></a>

- `edition_members_pkey` · `CREATE UNIQUE INDEX edition_members_pkey ON preparation.edition_members USING btree (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-3edeb0bbdfb64714"></a>

### table `preparation.edition_records`

**internal** · routine:preparation.register_archived_edition(uuid,uuid,jsonb,bytea,jsonb) reads this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql) → [137_archived_editions](../../../deploy/137_archived_editions.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `index_id` | `uuid` | no |  |
| `record_no` | `integer` | no |  |
| `start_byte` | `integer` | no |  |
| `end_byte` | `integer` | no |  |
| `path` | `jsonb` | yes |  |
| `parsed_value` | `jsonb` | yes |  |

<a id="obj-2afa78f8c313b924"></a>

- `edition_records_check` · `CHECK ((end_byte >= start_byte))` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-6d162f35f716f347"></a>

- `edition_records_end_byte_not_null` · `NOT NULL end_byte` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-39e9fa8ca2fcff23"></a>

- `edition_records_index_id_fkey` · `FOREIGN KEY (index_id) REFERENCES preparation.record_indexes(id) ON DELETE CASCADE` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:preparation.record_indexes`](preparation.md#obj-89a471a40d371285)

<a id="obj-4dfce7992266a50e"></a>

- `edition_records_index_id_not_null` · `NOT NULL index_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-62ba0aab7b508e54"></a>

- `edition_records_index_id_path_key` · `UNIQUE (index_id, path)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-3e4e23ec86862a51"></a>

- `edition_records_pkey` · `PRIMARY KEY (index_id, record_no)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-981f9f1884ce9431"></a>

- `edition_records_record_no_not_null` · `NOT NULL record_no` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-716be8c85c85b8c7"></a>

- `edition_records_start_byte_check` · `CHECK ((start_byte >= 0))` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-664fff444bd49efa"></a>

- `edition_records_start_byte_not_null` · `NOT NULL start_byte` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-1c60ad9d8a35f7a3"></a>

- `edition_records_index_id_path_key` · `CREATE UNIQUE INDEX edition_records_index_id_path_key ON preparation.edition_records USING btree (index_id, path)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-7f28cbbb94456f1e"></a>

- `edition_records_pkey` · `CREATE UNIQUE INDEX edition_records_pkey ON preparation.edition_records USING btree (index_id, record_no)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-459ae8bacb85d4f8"></a>

### table `preparation.edition_work`

**internal** · routine:preparation.register_edition(uuid,uuid,jsonb,bytea[],jsonb) writes this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `edition_id` | `uuid` | no |  |
| `state` | `text` | no | 'pending'::text |

<a id="obj-449855c91d22a45f"></a>

- `edition_work_edition_id_fkey` · `FOREIGN KEY (edition_id) REFERENCES preparation.editions(id) ON DELETE CASCADE` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..1 children to 1 parent · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-47543eb9059168e1"></a>

- `edition_work_edition_id_not_null` · `NOT NULL edition_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-9f385c68a382d142"></a>

- `edition_work_pkey` · `PRIMARY KEY (edition_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-96be3cce65038fe2"></a>

- `edition_work_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'done'::text])))` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-b2bdf746cbd6528c"></a>

- `edition_work_state_not_null` · `NOT NULL state` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-54e7b97d76d7bae2"></a>

- `edition_work_pkey` · `CREATE UNIQUE INDEX edition_work_pkey ON preparation.edition_work USING btree (edition_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-95e1302e15a2d78e"></a>

- `seed_new_worksheet` · `CREATE TRIGGER seed_new_worksheet AFTER INSERT ON preparation.edition_work FOR EACH ROW EXECUTE FUNCTION preparation.seed_new_worksheet()` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - [`routine:preparation.seed_new_worksheet()`](preparation.md#obj-be09a4ae356adef1)

<a id="obj-346f0d74b1f5470d"></a>

### table `preparation.editions`

**active** · importer-dev write `sync/archive_backup.py:149`

[038_edition_receipts](../../../deploy/038_edition_receipts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `workspace_id` | `uuid` | no |  |
| `source_id` | `uuid` | no |  |
| `producer` | `uuid` | no |  |
| `delivery_id` | `uuid` | no |  |
| `receipt_id` | `uuid` | no | gen_random_uuid() |
| `fingerprint` | `text` | no |  |
| `received_at` | `timestamp with time zone` | no | clock_timestamp() |
| `acquired_at` | `timestamp with time zone` | yes |  |
| `expires_at` | `timestamp with time zone` | yes |  |
| `manifest` | `jsonb` | no |  |

<a id="obj-3445cd8457da0080"></a>

- `editions_delivery_id_not_null` · `NOT NULL delivery_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-ac879a46a4f3df07"></a>

- `editions_fingerprint_not_null` · `NOT NULL fingerprint` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-1113aaf810944f6a"></a>

- `editions_id_not_null` · `NOT NULL id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-16d6db297982277c"></a>

- `editions_manifest_not_null` · `NOT NULL manifest` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-8d68e6608d30d6d6"></a>

- `editions_pkey` · `PRIMARY KEY (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-2f58e9b1f7bcc899"></a>

- `editions_producer_fkey` · `FOREIGN KEY (producer) REFERENCES governance.actors(actor_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-0f62e02db8608fc4"></a>

- `editions_producer_not_null` · `NOT NULL producer` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-2716bb1388e14c15"></a>

- `editions_receipt_id_key` · `UNIQUE (receipt_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-39e70b07e1fb723a"></a>

- `editions_receipt_id_not_null` · `NOT NULL receipt_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-880996c2e533998a"></a>

- `editions_received_at_not_null` · `NOT NULL received_at` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-5b97a24a2c724741"></a>

- `editions_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-aed7cdd528d2634b"></a>

- `editions_source_id_not_null` · `NOT NULL source_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-7f74ea3c0d7a6e79"></a>

- `editions_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-4ee6d54530e9e1f7"></a>

- `editions_workspace_id_not_null` · `NOT NULL workspace_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-0f416b0fc0c64a51"></a>

- `editions_workspace_id_producer_delivery_id_key` · `UNIQUE (workspace_id, producer, delivery_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-92b0e744b473d651"></a>

- `editions_pkey` · `CREATE UNIQUE INDEX editions_pkey ON preparation.editions USING btree (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-d648c1adc8c4c847"></a>

- `editions_receipt_id_key` · `CREATE UNIQUE INDEX editions_receipt_id_key ON preparation.editions USING btree (receipt_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-11c8fd012913f6ca"></a>

- `editions_workspace_id_producer_delivery_id_key` · `CREATE UNIQUE INDEX editions_workspace_id_producer_delivery_id_key ON preparation.editions USING btree (workspace_id, producer, delivery_id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-4ebebe0c946773b7"></a>

### table `preparation.fact_identities`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) reads this object (inferred)

[023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `fact_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `input_id` | `uuid` | no |  |
| `subject` | `text` | no |  |
| `kind` | `text` | no |  |
| `source_value` | `text` | no |  |

<a id="obj-b85a7a520248fbe7"></a>

- `fact_identities_fact_id_not_null` · `NOT NULL fact_id` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-b189483f87c1a9b2"></a>

- `fact_identities_input_id_fkey` · `FOREIGN KEY (input_id) REFERENCES preparation.inputs(id)` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)
  - 0..many children to 1 parent · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-855753442e1c131b"></a>

- `fact_identities_input_id_not_null` · `NOT NULL input_id` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-ac2e28fb672d7df8"></a>

- `fact_identities_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(id) ON DELETE CASCADE` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)
  - 0..many children to 1 parent · [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-3c2b1974ca467611"></a>

- `fact_identities_item_id_not_null` · `NOT NULL item_id` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-1a23b3807866bb2f"></a>

- `fact_identities_kind_check` · `CHECK ((kind = ANY (ARRAY['organization_name'::text, 'category_label'::text])))` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-32e95241b01ce3e9"></a>

- `fact_identities_kind_not_null` · `NOT NULL kind` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-5efe674d80130203"></a>

- `fact_identities_pkey` · `PRIMARY KEY (fact_id)` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-05eed6c39f243bed"></a>

- `fact_identities_source_value_not_null` · `NOT NULL source_value` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-89e400be048e74d1"></a>

- `fact_identities_subject_check` · `CHECK ((subject = ANY (ARRAY['service'::text, 'location'::text])))` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-1266acff53d610f1"></a>

- `fact_identities_subject_not_null` · `NOT NULL subject` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-802e7e1feb9c128b"></a>

- `fact_identities_item` · `CREATE INDEX fact_identities_item ON preparation.fact_identities USING btree (item_id)` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-5d1b1cd281af0fdf"></a>

- `fact_identities_pkey` · `CREATE UNIQUE INDEX fact_identities_pkey ON preparation.fact_identities USING btree (fact_id)` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)

<a id="obj-58125d39e7bd7f2f"></a>

### table `preparation.fact_locators`

**internal** · routine:preparation.read_edition_fact(uuid) reads this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `index_id` | `uuid` | no |  |
| `record_no` | `integer` | no |  |
| `selector` | `jsonb` | no |  |

<a id="obj-1b08109499ab14da"></a>

- `fact_locators_id_not_null` · `NOT NULL id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-756f5af94e78f279"></a>

- `fact_locators_index_id_not_null` · `NOT NULL index_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-f521eb3399394cc1"></a>

- `fact_locators_index_id_record_no_fkey` · `FOREIGN KEY (index_id, record_no) REFERENCES preparation.edition_records(index_id, record_no) ON DELETE CASCADE` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714)

<a id="obj-786228d8089dc6da"></a>

- `fact_locators_index_id_record_no_selector_key` · `UNIQUE (index_id, record_no, selector)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-e8c0c432ddbe369c"></a>

- `fact_locators_pkey` · `PRIMARY KEY (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-4dc793c2fd565d4e"></a>

- `fact_locators_record_no_not_null` · `NOT NULL record_no` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-189e71b86ae199a0"></a>

- `fact_locators_selector_not_null` · `NOT NULL selector` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-67f1f68f6f09ae1e"></a>

- `fact_locators_index_id_record_no_selector_key` · `CREATE UNIQUE INDEX fact_locators_index_id_record_no_selector_key ON preparation.fact_locators USING btree (index_id, record_no, selector)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-421450b5fb5243cd"></a>

- `fact_locators_pkey` · `CREATE UNIQUE INDEX fact_locators_pkey ON preparation.fact_locators USING btree (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-7636c33a31db8555"></a>

### table `preparation.grants`

**active** · importer-dev write `sync/archive_backup.py:132`

[014_preparations](../../../deploy/014_preparations.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `workspace_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `permission` | `text` | no |  |
| `granted_by` | `uuid` | no |  |
| `granted_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-7f721b2d99a8e096"></a>

- `grants_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-d9336e7e2f29d116"></a>

- `grants_actor_id_not_null` · `NOT NULL actor_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-bf4693d22d4cd399"></a>

- `grants_granted_at_not_null` · `NOT NULL granted_at` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-6a4a0a2d72a4abcf"></a>

- `grants_granted_by_fkey` · `FOREIGN KEY (granted_by) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-25f75ddcb650346a"></a>

- `grants_granted_by_not_null` · `NOT NULL granted_by` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-29034f2404c54063"></a>

- `grants_permission_check` · `CHECK ((permission = ANY (ARRAY['read'::text, 'edit'::text])))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-6c2c98854f5fcce6"></a>

- `grants_permission_not_null` · `NOT NULL permission` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-bccb657f29f0f659"></a>

- `grants_pkey` · `PRIMARY KEY (workspace_id, actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-321365d454f1ecd4"></a>

- `grants_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-dc59179f514d4927"></a>

- `grants_workspace_id_not_null` · `NOT NULL workspace_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-026cb58618ae5d84"></a>

- `grants_actor` · `CREATE INDEX grants_actor ON preparation.grants USING btree (actor_id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-1eff7216428b00cc"></a>

- `grants_pkey` · `CREATE UNIQUE INDEX grants_pkey ON preparation.grants USING btree (workspace_id, actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-51747e939b234a59"></a>

- `archive_workspace_grants` · `CREATE TRIGGER archive_workspace_grants AFTER INSERT OR DELETE OR UPDATE ON preparation.grants FOR EACH ROW EXECUTE FUNCTION evidence_archive.workspace_registry_event()` · [138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)
  - [`routine:evidence_archive.workspace_registry_event()`](evidence_archive.md#obj-50dfe41bb3a74fed)

<a id="obj-bce600646b67d04d"></a>

### table `preparation.group_applications`

**internal** · routine:preparation.apply_group(uuid,jsonb) reads this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `operation_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `group_version` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `original_operation` | `uuid` | yes |  |
| `request_key` | `uuid` | no |  |
| `request_digest` | `text` | no |  |
| `frozen_context` | `jsonb` | no |  |
| `frozen_mapping` | `jsonb` | no |  |
| `selection` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `request_body` | `jsonb` | yes |  |

<a id="obj-4cb491f9801efec7"></a>

- `group_applications_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-d679bf2ba1766842"></a>

- `group_applications_actor_id_not_null` · `NOT NULL actor_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-bf9c5ea8c78fe5e8"></a>

- `group_applications_created_at_not_null` · `NOT NULL created_at` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-9a02368f7043ee5c"></a>

- `group_applications_frozen_context_not_null` · `NOT NULL frozen_context` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-7b9b9141202b3cde"></a>

- `group_applications_frozen_mapping_not_null` · `NOT NULL frozen_mapping` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-b5e0d47010ad1636"></a>

- `group_applications_group_version_fkey` · `FOREIGN KEY (group_version) REFERENCES preparation.group_revisions(version)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb)

<a id="obj-249937e830fe2dbc"></a>

- `group_applications_group_version_not_null` · `NOT NULL group_version` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-28194b6cf8bb37fc"></a>

- `group_applications_kind_check` · `CHECK ((kind = ANY (ARRAY['apply'::text, 'undo'::text])))` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-1ce2629cd04445b1"></a>

- `group_applications_kind_not_null` · `NOT NULL kind` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-6288a03cf182b0e3"></a>

- `group_applications_operation_id_not_null` · `NOT NULL operation_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-11cdc75b5cce26a6"></a>

- `group_applications_original_operation_fkey` · `FOREIGN KEY (original_operation) REFERENCES preparation.group_applications(operation_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 0..1 parent · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d)

<a id="obj-6dc186312030ad5b"></a>

- `group_applications_pkey` · `PRIMARY KEY (operation_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-a7d563a465cadd62"></a>

- `group_applications_request_digest_not_null` · `NOT NULL request_digest` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-da13db1bc30b401f"></a>

- `group_applications_request_key_not_null` · `NOT NULL request_key` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-c63646ab24fae543"></a>

- `group_applications_selection_not_null` · `NOT NULL selection` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-29849d14fa0a77c9"></a>

- `group_applications_workspace_id_actor_id_request_key_key` · `UNIQUE (workspace_id, actor_id, request_key)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-99c9727fc2e7abd9"></a>

- `group_applications_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-80c67b9cdc8cf236"></a>

- `group_applications_workspace_id_not_null` · `NOT NULL workspace_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-9282fecdecae711e"></a>

- `group_applications_pkey` · `CREATE UNIQUE INDEX group_applications_pkey ON preparation.group_applications USING btree (operation_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-a8879f77a851c828"></a>

- `group_applications_workspace_id_actor_id_request_key_key` · `CREATE UNIQUE INDEX group_applications_workspace_id_actor_id_request_key_key ON preparation.group_applications USING btree (workspace_id, actor_id, request_key)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-f7f0aaa8481b4a5c"></a>

- `immutable_group_application` · `CREATE TRIGGER immutable_group_application BEFORE DELETE OR UPDATE ON preparation.group_applications FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-15be723a5392cf1d"></a>

### table `preparation.group_member_receipts`

**internal** · routine:preparation.apply_group(uuid,jsonb) writes this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `operation_id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `members` | `jsonb` | no |  |
| `expected_version` | `uuid` | no |  |
| `status` | `text` | no | 'pending'::text |
| `reason` | `text` | yes |  |
| `before_version` | `uuid` | yes |  |
| `after_version` | `uuid` | yes |  |
| `item_operation` | `uuid` | yes |  |

<a id="obj-3770baebeb76d2a6"></a>

- `group_member_receipts_check` · `CHECK (((status = 'pending'::text) = ((reason IS NULL) AND (before_version IS NULL) AND (after_version IS NULL))))` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-ce61d26751ccc8ba"></a>

- `group_member_receipts_expected_version_not_null` · `NOT NULL expected_version` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-f7d051d6ef8caa1e"></a>

- `group_member_receipts_item_id_not_null` · `NOT NULL item_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-18b51089fc59bc31"></a>

- `group_member_receipts_members_not_null` · `NOT NULL members` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-cc95b4d1557a0b3f"></a>

- `group_member_receipts_operation_id_fkey` · `FOREIGN KEY (operation_id) REFERENCES preparation.group_applications(operation_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.group_applications`](preparation.md#obj-bce600646b67d04d)

<a id="obj-0526e46a3620e60e"></a>

- `group_member_receipts_operation_id_not_null` · `NOT NULL operation_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-435d9371bd3c3358"></a>

- `group_member_receipts_pkey` · `PRIMARY KEY (operation_id, item_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-79f9137df5a98deb"></a>

- `group_member_receipts_reason_check` · `CHECK ((reason = ANY (ARRAY['already_selected'::text, 'manual_or_cleared'::text, 'invalid_context'::text, 'stale_item'::text, 'ineligible_item'::text, 'unsupported_member'::text, 'invalid_card'::text])))` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-2956f2b430b2b697"></a>

- `group_member_receipts_status_check` · `CHECK ((status = ANY (ARRAY['pending'::text, 'applied'::text, 'skipped'::text, 'conflict'::text])))` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-707f056ac29d6321"></a>

- `group_member_receipts_status_not_null` · `NOT NULL status` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-20e694d5d1e158fd"></a>

- `group_member_receipts_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-7ea51439d35b62fb"></a>

- `group_member_receipts_workspace_id_not_null` · `NOT NULL workspace_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-a39d3bdcb66fd914"></a>

- `group_member_receipts_pkey` · `CREATE UNIQUE INDEX group_member_receipts_pkey ON preparation.group_member_receipts USING btree (operation_id, item_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-4f0ff057da154323"></a>

- `guarded_group_receipt` · `CREATE TRIGGER guarded_group_receipt BEFORE UPDATE ON preparation.group_member_receipts FOR EACH ROW EXECUTE FUNCTION preparation.group_receipt_guard()` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - [`routine:preparation.group_receipt_guard()`](preparation.md#obj-3e8ad44cfad32871)

<a id="obj-49846aa9543816ff"></a>

- `immutable_group_receipt_delete` · `CREATE TRIGGER immutable_group_receipt_delete BEFORE DELETE ON preparation.group_member_receipts FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-5bf52409e47b2ffb"></a>

### table `preparation.group_revisions`

**internal** · routine:preparation.apply_group(uuid,jsonb) reads this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `version` | `uuid` | no |  |
| `group_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `body` | `jsonb` | no |  |
| `actor_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-789c916dd368566e"></a>

- `group_revisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-f61c90ad190431cb"></a>

- `group_revisions_actor_id_not_null` · `NOT NULL actor_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-1fa018abb359c082"></a>

- `group_revisions_body_not_null` · `NOT NULL body` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-563d658b70ea9bf5"></a>

- `group_revisions_created_at_not_null` · `NOT NULL created_at` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-7c58771205b34554"></a>

- `group_revisions_group_id_fkey` · `FOREIGN KEY (group_id) REFERENCES preparation.private_groups(group_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.private_groups`](preparation.md#obj-495833561cd61289)

<a id="obj-9df60f204f1c38e9"></a>

- `group_revisions_group_id_not_null` · `NOT NULL group_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-22708c66feaf3782"></a>

- `group_revisions_pkey` · `PRIMARY KEY (version)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-509fc8d4f7df4f33"></a>

- `group_revisions_version_group_id_key` · `UNIQUE (version, group_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-77b8060f6e93f8c9"></a>

- `group_revisions_version_not_null` · `NOT NULL version` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-b9424ff7e1ccc3a5"></a>

- `group_revisions_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-5c8bfbc90e6c0564"></a>

- `group_revisions_workspace_id_not_null` · `NOT NULL workspace_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-05c2468b719c448e"></a>

- `group_revisions_pkey` · `CREATE UNIQUE INDEX group_revisions_pkey ON preparation.group_revisions USING btree (version)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-8a878e1034517b80"></a>

- `group_revisions_version_group_id_key` · `CREATE UNIQUE INDEX group_revisions_version_group_id_key ON preparation.group_revisions USING btree (version, group_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-d17184f1ff99d921"></a>

- `immutable_group_revision` · `CREATE TRIGGER immutable_group_revision BEFORE DELETE OR UPDATE ON preparation.group_revisions FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-56d06c924a6f334a"></a>

### table `preparation.inputs`

**internal** · routine:editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb) reads this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `workspace_id` | `uuid` | no |  |
| `input_number` | `bigint` | no |  |
| `kind` | `text` | no |  |
| `original_bytes` | `bytea` | yes |  |
| `sha256` | `text` | no |  |
| `encoding` | `text` | no | 'UTF-8'::text |
| `public_attestation` | `jsonb` | no |  |
| `attested_by` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-bb6e8bc652e96d57"></a>

- `inputs_attested_by_fkey` · `FOREIGN KEY (attested_by) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-3c1ded8eaae195df"></a>

- `inputs_attested_by_not_null` · `NOT NULL attested_by` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-fd20d87431d759f8"></a>

- `inputs_created_at_not_null` · `NOT NULL created_at` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-abf1d2a4c580e428"></a>

- `inputs_encoding_check` · `CHECK ((encoding = 'UTF-8'::text))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-225fd074c1acd9ad"></a>

- `inputs_encoding_not_null` · `NOT NULL encoding` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-9851cd09f8b45970"></a>

- `inputs_id_not_null` · `NOT NULL id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-9fa1d2220a1f5e0d"></a>

- `inputs_id_workspace_id_key` · `UNIQUE (id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-e0bc0b20e223dfcf"></a>

- `inputs_input_number_check` · `CHECK ((input_number > 0))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-83b4d5c401e64272"></a>

- `inputs_input_number_not_null` · `NOT NULL input_number` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-1c86cde55f3545e0"></a>

- `inputs_kind_check` · `CHECK ((kind = ANY (ARRAY['text'::text, 'csv'::text])))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-54986be3bbb659c0"></a>

- `inputs_kind_not_null` · `NOT NULL kind` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-b81c898c9f9e7d25"></a>

- `inputs_pkey` · `PRIMARY KEY (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-cffe76d1ee252dc0"></a>

- `inputs_public_attestation_check` · `CHECK ((jsonb_typeof(public_attestation) = 'boolean'::text))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-0de1ef79272c1c6d"></a>

- `inputs_public_attestation_not_null` · `NOT NULL public_attestation` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-efef0aa18ca87a3c"></a>

- `inputs_sha256_check` · `CHECK ((sha256 ~ '^[0-9a-f]{64}$'::text))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-71c262acd2096a68"></a>

- `inputs_sha256_not_null` · `NOT NULL sha256` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-da9655330f0a90e0"></a>

- `inputs_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-d20a6c2e2b1b1830"></a>

- `inputs_workspace_id_input_number_key` · `UNIQUE (workspace_id, input_number)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-ad818b6340be324e"></a>

- `inputs_workspace_id_not_null` · `NOT NULL workspace_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3d2f953121b6c596"></a>

- `inputs_id_workspace_id_key` · `CREATE UNIQUE INDEX inputs_id_workspace_id_key ON preparation.inputs USING btree (id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-da25d49cbfa557c6"></a>

- `inputs_pkey` · `CREATE UNIQUE INDEX inputs_pkey ON preparation.inputs USING btree (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3b37b59b5d9edb30"></a>

- `inputs_workspace_id_input_number_key` · `CREATE UNIQUE INDEX inputs_workspace_id_input_number_key ON preparation.inputs USING btree (workspace_id, input_number)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-dbe0cf552e0da1db"></a>

- `archive_input_retention` · `CREATE TRIGGER archive_input_retention BEFORE DELETE ON preparation.inputs FOR EACH ROW EXECUTE FUNCTION evidence_archive.workspace_input_retention_event()` · [138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)
  - [`routine:evidence_archive.workspace_input_retention_event()`](evidence_archive.md#obj-240c59467250dd87)

<a id="obj-129a2324ec37868e"></a>

- `inputs_immutable` · `CREATE TRIGGER inputs_immutable BEFORE DELETE OR UPDATE ON preparation.inputs FOR EACH ROW EXECUTE FUNCTION preparation.immutable_row()` · [014_preparations](../../../deploy/014_preparations.sql)
  - [`routine:preparation.immutable_row()`](preparation.md#obj-d5a6f6dbfddfffaf)

<a id="obj-c2d0500e85254412"></a>

- `workbench_retain_plan_input` · `CREATE TRIGGER workbench_retain_plan_input BEFORE DELETE ON preparation.inputs FOR EACH ROW EXECUTE FUNCTION preparation.workbench_retain_plan_input()` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - [`routine:preparation.workbench_retain_plan_input()`](preparation.md#obj-b7469f77f709fb39)

<a id="obj-e3e30d6ab5a22c61"></a>

### table `preparation.interpretation_identities`

**internal** · routine:preparation.read_workbench_proposals(uuid,uuid,uuid,integer,integer) reads this object (inferred)

[030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql) → [036_workbench_supports](../../../deploy/036_workbench_supports.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no |  |
| `item_id` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `job_id` | `uuid` | yes |  |
| `local_key` | `text` | yes |  |

<a id="obj-67deca9267f0a63a"></a>

- `interpretation_identities_id_not_null` · `NOT NULL id` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)

<a id="obj-84b385f6246f5286"></a>

- `interpretation_identities_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(id) ON DELETE CASCADE` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)
  - 0..many children to 1 parent · [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-0385285c077869fb"></a>

- `interpretation_identities_item_id_not_null` · `NOT NULL item_id` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)

<a id="obj-c22029009a0b1cf5"></a>

- `interpretation_identities_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES preparation.jobs(id)` · [036_workbench_supports](../../../deploy/036_workbench_supports.sql)
  - 0..many children to 0..1 parent · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-d1d161fc3a097c39"></a>

- `interpretation_identities_kind_check` · `CHECK ((kind = ANY (ARRAY['classification'::text, 'hypothesis'::text])))` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)

<a id="obj-8b3ab0cb6ed75c66"></a>

- `interpretation_identities_kind_not_null` · `NOT NULL kind` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)

<a id="obj-25b754206adad26a"></a>

- `interpretation_identities_local_key_check` · `CHECK (((local_key IS NULL) OR ((length(local_key) >= 1) AND (length(local_key) <= 100))))` · [036_workbench_supports](../../../deploy/036_workbench_supports.sql)

<a id="obj-eec927d00e208842"></a>

- `interpretation_identities_pkey` · `PRIMARY KEY (id)` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)

<a id="obj-4298816804db38d8"></a>

- `interpretation_materialization_binding` · `CHECK (((job_id IS NULL) = (local_key IS NULL)))` · [036_workbench_supports](../../../deploy/036_workbench_supports.sql)

<a id="obj-a42a4298139e3abd"></a>

- `interpretation_materialization_identity` · `UNIQUE (job_id, item_id, kind, local_key)` · [036_workbench_supports](../../../deploy/036_workbench_supports.sql)

<a id="obj-1229244019587ff8"></a>

- `interpretation_identities_pkey` · `CREATE UNIQUE INDEX interpretation_identities_pkey ON preparation.interpretation_identities USING btree (id)` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)

<a id="obj-a6c6e2324baf4888"></a>

- `interpretation_materialization_identity` · `CREATE UNIQUE INDEX interpretation_materialization_identity ON preparation.interpretation_identities USING btree (job_id, item_id, kind, local_key)` · [036_workbench_supports](../../../deploy/036_workbench_supports.sql)

<a id="obj-c2c4722e73ef5416"></a>

### table `preparation.item_versions`

**internal** · routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid) reads this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `item_id` | `uuid` | no |  |
| `version_number` | `bigint` | no |  |
| `parent_id` | `uuid` | yes |  |
| `input_id` | `uuid` | no |  |
| `payload` | `jsonb` | no |  |
| `evidence` | `jsonb` | no |  |
| `field_origins` | `jsonb` | no |  |
| `outcome` | `text` | no |  |
| `actor_id` | `uuid` | no |  |
| `operation_id` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-bf168d962f33fb99"></a>

- `item_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ff886c4cc5458e52"></a>

- `item_versions_actor_id_not_null` · `NOT NULL actor_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-fbc2faf2a21d9078"></a>

- `item_versions_created_at_not_null` · `NOT NULL created_at` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-724e5fb48b48392e"></a>

- `item_versions_evidence_not_null` · `NOT NULL evidence` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-5a82fd2a99f3944c"></a>

- `item_versions_field_origins_not_null` · `NOT NULL field_origins` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-24a88351e5ebe916"></a>

- `item_versions_id_item_id_key` · `UNIQUE (id, item_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-e0c5139849b6078d"></a>

- `item_versions_id_not_null` · `NOT NULL id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-d3b357f671598065"></a>

- `item_versions_input_id_fkey` · `FOREIGN KEY (input_id) REFERENCES preparation.inputs(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-827b6f40cacffec1"></a>

- `item_versions_input_id_not_null` · `NOT NULL input_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-16e920393e46f4ec"></a>

- `item_versions_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.items`](preparation.md#obj-16511e84b59c75d9)

<a id="obj-10e584c5ac895545"></a>

- `item_versions_item_id_not_null` · `NOT NULL item_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-11a20f1857f6f75b"></a>

- `item_versions_item_id_version_number_key` · `UNIQUE (item_id, version_number)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3da02acad9ebc686"></a>

- `item_versions_operation_id_fkey` · `FOREIGN KEY (operation_id) REFERENCES preparation.operations(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-580cf11d5508d724"></a>

- `item_versions_operation_id_not_null` · `NOT NULL operation_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-c29b428d0e94f025"></a>

- `item_versions_outcome_check` · `CHECK ((outcome = ANY (ARRAY['review'::text, 'confirmed'::text, 'trash'::text])))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-aa998d0646f274e1"></a>

- `item_versions_outcome_not_null` · `NOT NULL outcome` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-df05c73513e85c37"></a>

- `item_versions_parent_id_item_id_fkey` · `FOREIGN KEY (parent_id, item_id) REFERENCES preparation.item_versions(id, item_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416)

<a id="obj-4a8dd83fcea712ac"></a>

- `item_versions_payload_not_null` · `NOT NULL payload` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-063e8220a673bdca"></a>

- `item_versions_pkey` · `PRIMARY KEY (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-fb9bbd15b2694f98"></a>

- `item_versions_version_number_check` · `CHECK ((version_number > 0))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-8d54683114b44081"></a>

- `item_versions_version_number_not_null` · `NOT NULL version_number` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-6d9c89ad41c31b1e"></a>

- `item_versions_id_item_id_key` · `CREATE UNIQUE INDEX item_versions_id_item_id_key ON preparation.item_versions USING btree (id, item_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-9ba856584c938800"></a>

- `item_versions_item_id_version_number_key` · `CREATE UNIQUE INDEX item_versions_item_id_version_number_key ON preparation.item_versions USING btree (item_id, version_number)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-165b0bd315be610f"></a>

- `item_versions_pkey` · `CREATE UNIQUE INDEX item_versions_pkey ON preparation.item_versions USING btree (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-d666022331a3bbfc"></a>

- `aa_interpretation_version` · `CREATE TRIGGER aa_interpretation_version BEFORE INSERT ON preparation.item_versions FOR EACH ROW EXECUTE FUNCTION preparation.guard_interpretation_version()` · [030_preparation_interpretations](../../../deploy/030_preparation_interpretations.sql)
  - [`routine:preparation.guard_interpretation_version()`](preparation.md#obj-46658e7c869dcd78)

<a id="obj-e6f4296d1995d57c"></a>

- `reference_confirmation` · `CREATE TRIGGER reference_confirmation BEFORE INSERT ON preparation.item_versions FOR EACH ROW EXECUTE FUNCTION preparation.stamp_reference_confirmation()` · [025_preparation_reference_catalog](../../../deploy/025_preparation_reference_catalog.sql)
  - [`routine:preparation.stamp_reference_confirmation()`](preparation.md#obj-4e1fa5ca6f68e7fc)

<a id="obj-d72f5138664be2b8"></a>

- `source_fact_version` · `CREATE TRIGGER source_fact_version BEFORE INSERT ON preparation.item_versions FOR EACH ROW EXECUTE FUNCTION preparation.guard_source_fact_version()` · [023_preparation_source_facts](../../../deploy/023_preparation_source_facts.sql)
  - [`routine:preparation.guard_source_fact_version()`](preparation.md#obj-e1d99467d4332170)

<a id="obj-8678e0937fc1a7fa"></a>

- `versions_immutable` · `CREATE TRIGGER versions_immutable BEFORE DELETE OR UPDATE ON preparation.item_versions FOR EACH ROW EXECUTE FUNCTION preparation.immutable_row()` · [014_preparations](../../../deploy/014_preparations.sql)
  - [`routine:preparation.immutable_row()`](preparation.md#obj-d5a6f6dbfddfffaf)

<a id="obj-16511e84b59c75d9"></a>

### table `preparation.items`

**internal** · routine:editorial.library_intake(uuid,text,jsonb,uuid,bytea,jsonb,jsonb) reads this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `workspace_id` | `uuid` | no |  |
| `origin_input_id` | `uuid` | no |  |
| `origin_locator` | `jsonb` | no |  |
| `current_version_id` | `uuid` | yes |  |
| `trashed_at` | `timestamp with time zone` | yes |  |

<a id="obj-c110fb98ec6dfee2"></a>

- `item_current_version` · `FOREIGN KEY (current_version_id, id) REFERENCES preparation.item_versions(id, item_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..1 children to 0..1 parent · [`table:preparation.item_versions`](preparation.md#obj-c2c4722e73ef5416)

<a id="obj-a3cb734fc9229d1d"></a>

- `items_id_not_null` · `NOT NULL id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3b455df0b012b724"></a>

- `items_id_workspace_id_key` · `UNIQUE (id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-19fa52c6b5c26cc5"></a>

- `items_origin_input_id_not_null` · `NOT NULL origin_input_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-db934bdfb8211ad8"></a>

- `items_origin_input_id_workspace_id_fkey` · `FOREIGN KEY (origin_input_id, workspace_id) REFERENCES preparation.inputs(id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-8ae789658871819d"></a>

- `items_origin_locator_not_null` · `NOT NULL origin_locator` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-98fe38632224afdf"></a>

- `items_pkey` · `PRIMARY KEY (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-6ffd4b86fa326d3f"></a>

- `items_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-dc93f19ecd02a9a2"></a>

- `items_workspace_id_not_null` · `NOT NULL workspace_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3e4d7a5dfe06bbe8"></a>

- `items_workspace_id_origin_locator_key` · `UNIQUE (workspace_id, origin_locator)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-6ab0ae127059f781"></a>

- `items_id_workspace_id_key` · `CREATE UNIQUE INDEX items_id_workspace_id_key ON preparation.items USING btree (id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-9d79ef13e6581ab8"></a>

- `items_pkey` · `CREATE UNIQUE INDEX items_pkey ON preparation.items USING btree (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-b010e346c8c604bc"></a>

- `items_workspace_id_origin_locator_key` · `CREATE UNIQUE INDEX items_workspace_id_origin_locator_key ON preparation.items USING btree (workspace_id, origin_locator)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-0c7cb73906243e3d"></a>

### table `preparation.jobs`

**internal** · routine:preparation.cancel_analysis_plan(uuid,uuid,bigint,uuid) writes this object (inferred)

[017_preparation_jobs](../../../deploy/017_preparation_jobs.sql) → [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `workspace_id` | `uuid` | no |  |
| `input_id` | `uuid` | yes |  |
| `requester_actor_id` | `uuid` | no |  |
| `task` | `text` | no |  |
| `config_version` | `text` | no |  |
| `request_key` | `uuid` | no |  |
| `state` | `text` | no | 'queued'::text |
| `lease_hash` | `text` | yes |  |
| `lease_expires_at` | `timestamp with time zone` | yes |  |
| `lease_login` | `name` | yes |  |
| `worker_id` | `uuid` | yes |  |
| `dispatch_id` | `uuid` | yes |  |
| `eligible_payload` | `jsonb` | yes |  |
| `locator_map` | `jsonb` | yes |  |
| `eligibility_policy_version` | `text` | no | 'public-contacts-v1'::text |
| `output` | `jsonb` | yes |  |
| `candidate_ids` | `jsonb` | no | '{}'::jsonb |
| `diagnostics` | `jsonb` | no | '[]'::jsonb |
| `usage` | `jsonb` | yes |  |
| `completion_digest` | `text` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `dispatched_at` | `timestamp with time zone` | yes |  |
| `finished_at` | `timestamp with time zone` | yes |  |
| `cancelled_at` | `timestamp with time zone` | yes |  |

<a id="obj-5aa2215db7e54822"></a>

- `jobs_candidate_ids_not_null` · `NOT NULL candidate_ids` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-2bdddaaaef3934c0"></a>

- `jobs_config_version_fkey` · `FOREIGN KEY (config_version) REFERENCES preparation.ai_configurations(version)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..many children to 1 parent · [`table:preparation.ai_configurations`](preparation.md#obj-9e01dcb8125efcde)

<a id="obj-e4962d0414101475"></a>

- `jobs_config_version_not_null` · `NOT NULL config_version` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-c0fc020561ee11cc"></a>

- `jobs_created_at_not_null` · `NOT NULL created_at` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-e7bd2b8833723f3a"></a>

- `jobs_diagnostics_not_null` · `NOT NULL diagnostics` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-6ef446276251dd25"></a>

- `jobs_dispatch_id_key` · `UNIQUE (dispatch_id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-107c9b6ac2ca2202"></a>

- `jobs_eligibility_policy_version_not_null` · `NOT NULL eligibility_policy_version` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-b5fe64fce0d02feb"></a>

- `jobs_id_not_null` · `NOT NULL id` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-6fb71c96c478a4cf"></a>

- `jobs_input_id_workspace_id_fkey` · `FOREIGN KEY (input_id, workspace_id) REFERENCES preparation.inputs(id, workspace_id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..many children to 0..1 parent · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-e4bbc3a7fc30b5e3"></a>

- `jobs_pkey` · `PRIMARY KEY (id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-e81413b78e111d86"></a>

- `jobs_request_key_not_null` · `NOT NULL request_key` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-47f92a9ea0a0ff6a"></a>

- `jobs_requester_actor_id_fkey` · `FOREIGN KEY (requester_actor_id) REFERENCES governance.actors(actor_id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-f6d37d089e0c139e"></a>

- `jobs_requester_actor_id_not_null` · `NOT NULL requester_actor_id` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-8331544275f411b2"></a>

- `jobs_state_check` · `CHECK ((state = ANY (ARRAY['queued'::text, 'leased'::text, 'running'::text, 'succeeded'::text, 'failed'::text, 'uncertain'::text, 'cancelled'::text])))` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-8ea4ce7e6e9fb216"></a>

- `jobs_state_not_null` · `NOT NULL state` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-1a0abe14ffdfe7af"></a>

- `jobs_task_check` · `CHECK ((task = ANY (ARRAY['extract_text'::text, 'map_csv'::text, 'classify_cards'::text, 'group_labels'::text])))` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-edc12c5ad116cd28"></a>

- `jobs_task_not_null` · `NOT NULL task` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-325f353d5ea6e037"></a>

- `jobs_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-5fe491ba981406ed"></a>

- `jobs_workspace_id_not_null` · `NOT NULL workspace_id` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-a790a08a37e5d6a9"></a>

- `jobs_workspace_id_requester_actor_id_request_key_key` · `UNIQUE (workspace_id, requester_actor_id, request_key)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-872e3614c982d35f"></a>

- `jobs_workspace_identity` · `UNIQUE (id, workspace_id)` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-49eae707eded0e58"></a>

- `jobs_dispatch_id_key` · `CREATE UNIQUE INDEX jobs_dispatch_id_key ON preparation.jobs USING btree (dispatch_id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-14b5b71d32bfec73"></a>

- `jobs_pkey` · `CREATE UNIQUE INDEX jobs_pkey ON preparation.jobs USING btree (id)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-8ed2e78a64387dfc"></a>

- `jobs_queue` · `CREATE INDEX jobs_queue ON preparation.jobs USING btree (created_at, id) WHERE (state = 'queued'::text)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-248b7f403d06af39"></a>

- `jobs_workspace` · `CREATE INDEX jobs_workspace ON preparation.jobs USING btree (workspace_id, created_at)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-825083455a43298b"></a>

- `jobs_workspace_id_requester_actor_id_request_key_key` · `CREATE UNIQUE INDEX jobs_workspace_id_requester_actor_id_request_key_key ON preparation.jobs USING btree (workspace_id, requester_actor_id, request_key)` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

<a id="obj-cb9e7bf7b11cc86c"></a>

- `jobs_workspace_identity` · `CREATE UNIQUE INDEX jobs_workspace_identity ON preparation.jobs USING btree (id, workspace_id)` · [018_preparation_candidates](../../../deploy/018_preparation_candidates.sql)

<a id="obj-3b4d01b79d50a380"></a>

- `workbench_units` · `CREATE TRIGGER workbench_units AFTER UPDATE OF output ON preparation.jobs FOR EACH ROW EXECUTE FUNCTION preparation.persist_workbench_units()` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)
  - [`routine:preparation.persist_workbench_units()`](preparation.md#obj-d102351e97bbb193)

<a id="obj-c29e3b97df54c622"></a>

- `zz_workbench_comparison` · `CREATE TRIGGER zz_workbench_comparison AFTER UPDATE OF output ON preparation.jobs FOR EACH ROW EXECUTE FUNCTION preparation.auto_workbench_comparison()` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)
  - [`routine:preparation.auto_workbench_comparison()`](preparation.md#obj-107386ce40b1dbba)

<a id="obj-28258c42ab657e00"></a>

### table `preparation.mapping_versions`

**internal** · routine:preparation.read_worksheet(uuid,integer,integer) reads this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `edition_id` | `uuid` | no |  |
| `parent` | `uuid` | yes |  |
| `mapping` | `jsonb` | no |  |
| `actor` | `uuid` | no |  |
| `sequence` | `bigint` | no | identity always |

<a id="obj-11efd97e15cedee7"></a>

- `mapping_versions_actor_fkey` · `FOREIGN KEY (actor) REFERENCES governance.actors(actor_id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-ce73b7391acdfa19"></a>

- `mapping_versions_actor_not_null` · `NOT NULL actor` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-4e48ff1c5327de8f"></a>

- `mapping_versions_edition_id_fkey` · `FOREIGN KEY (edition_id) REFERENCES preparation.editions(id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-7ff52c2e6a65734a"></a>

- `mapping_versions_edition_id_id_key` · `UNIQUE (edition_id, id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-cfe99620995a00c0"></a>

- `mapping_versions_edition_id_not_null` · `NOT NULL edition_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-54cda4fe8f406ce2"></a>

- `mapping_versions_edition_id_parent_fkey` · `FOREIGN KEY (edition_id, parent) REFERENCES preparation.mapping_versions(edition_id, id) DEFERRABLE INITIALLY DEFERRED` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 0..1 parent · [`table:preparation.mapping_versions`](preparation.md#obj-28258c42ab657e00)

<a id="obj-df83ab7c0d5209c8"></a>

- `mapping_versions_id_not_null` · `NOT NULL id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-6f703df25c7ad7fd"></a>

- `mapping_versions_mapping_not_null` · `NOT NULL mapping` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-f4b22494ae0c9fe0"></a>

- `mapping_versions_pkey` · `PRIMARY KEY (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-dc455f412a65d855"></a>

- `mapping_versions_sequence_not_null` · `NOT NULL sequence` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-67f6607c04a63f0d"></a>

- `mapping_versions_edition_id_id_key` · `CREATE UNIQUE INDEX mapping_versions_edition_id_id_key ON preparation.mapping_versions USING btree (edition_id, id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-496ebfd868be877a"></a>

- `mapping_versions_pkey` · `CREATE UNIQUE INDEX mapping_versions_pkey ON preparation.mapping_versions USING btree (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-8d96410547fe56a9"></a>

- `worksheet_mapping_latest` · `CREATE INDEX worksheet_mapping_latest ON preparation.mapping_versions USING btree (edition_id, sequence DESC)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-0b348709478fdcbd"></a>

### table `preparation.moderation_cases`

**internal** · routine:preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid) writes this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `row_id` | `uuid` | no |  |
| `stage` | `text` | no |  |
| `field` | `text` | no |  |
| `decision` | `text` | no |  |
| `note` | `text` | yes |  |
| `actor_id` | `uuid` | no |  |

<a id="obj-83fffddd17e003c8"></a>

- `moderation_cases_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-003b9eb317901e3f"></a>

- `moderation_cases_actor_id_not_null` · `NOT NULL actor_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-6c0120e3cf478efd"></a>

- `moderation_cases_decision_check` · `CHECK ((decision = ANY (ARRAY['open'::text, 'defer'::text, 'resolved'::text, 'keep_distinct'::text, 'accept_gap'::text, 'corroborate'::text, 'abandon'::text, 'replace_human'::text])))` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-8f10c94afee38846"></a>

- `moderation_cases_decision_not_null` · `NOT NULL decision` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-8378f0fc456b7951"></a>

- `moderation_cases_field_check` · `CHECK (((length(btrim(field)) >= 1) AND (length(btrim(field)) <= 100)))` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-84daf9c9b15396a7"></a>

- `moderation_cases_field_not_null` · `NOT NULL field` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-80ad494f85dd4846"></a>

- `moderation_cases_note_check` · `CHECK ((length(note) <= 1000))` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-67daf56803a85d69"></a>

- `moderation_cases_pkey` · `PRIMARY KEY (row_id, stage, field)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-e1ac71153097446b"></a>

- `moderation_cases_row_id_fkey` · `FOREIGN KEY (row_id) REFERENCES preparation.offering_reviews(row_id) ON DELETE CASCADE` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:preparation.offering_reviews`](preparation.md#obj-e6b98b14540d0e11)

<a id="obj-f57f48c060bd3539"></a>

- `moderation_cases_row_id_not_null` · `NOT NULL row_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-91ef1b684bca8272"></a>

- `moderation_cases_stage_check` · `CHECK ((stage = ANY (ARRAY['identity'::text, 'geography'::text, 'classification'::text, 'evidence'::text, 'hours'::text, 'conflict'::text, 'missing'::text])))` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-cf4a28360a356b18"></a>

- `moderation_cases_stage_not_null` · `NOT NULL stage` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-af5dade75f7c1671"></a>

- `moderation_cases_pkey` · `CREATE UNIQUE INDEX moderation_cases_pkey ON preparation.moderation_cases USING btree (row_id, stage, field)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-60e9d1f453e49b82"></a>

- `record_case_decision` · `CREATE TRIGGER record_case_decision AFTER INSERT OR UPDATE ON preparation.moderation_cases FOR EACH ROW EXECUTE FUNCTION preparation.record_moderation_decision()` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - [`routine:preparation.record_moderation_decision()`](preparation.md#obj-875d80fa83c9bdc4)

<a id="obj-d5fe65a0e4c16cec"></a>

### table `preparation.moderation_decisions`

**internal** · routine:preparation.record_moderation_decision() writes this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `bigint` | no | identity always |
| `row_id` | `uuid` | no |  |
| `row_head` | `uuid` | no |  |
| `review_version` | `uuid` | no |  |
| `stage` | `text` | no |  |
| `field` | `text` | no |  |
| `decision` | `text` | no |  |
| `note` | `text` | yes |  |
| `actor_id` | `uuid` | no |  |
| `decided_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-9f64508bc8997fa4"></a>

- `moderation_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-f61d15ba7734ff54"></a>

- `moderation_decisions_actor_id_not_null` · `NOT NULL actor_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-56e4450008361c22"></a>

- `moderation_decisions_decided_at_not_null` · `NOT NULL decided_at` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-c226abbd5f7fac89"></a>

- `moderation_decisions_decision_not_null` · `NOT NULL decision` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-6eeb1b2a91b8e04d"></a>

- `moderation_decisions_field_not_null` · `NOT NULL field` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-3d57eb47e7b3aa8e"></a>

- `moderation_decisions_id_not_null` · `NOT NULL id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-036604a97aca4f14"></a>

- `moderation_decisions_pkey` · `PRIMARY KEY (id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-6886afe9f483f3cc"></a>

- `moderation_decisions_review_version_not_null` · `NOT NULL review_version` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-0a34f052f6297463"></a>

- `moderation_decisions_row_head_not_null` · `NOT NULL row_head` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-f40fab32e2faa5e8"></a>

- `moderation_decisions_row_id_fkey` · `FOREIGN KEY (row_id) REFERENCES preparation.worksheet_rows(id) ON DELETE CASCADE` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-574d92c2094d00a8"></a>

- `moderation_decisions_row_id_not_null` · `NOT NULL row_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-db51996b5cc119fb"></a>

- `moderation_decisions_stage_not_null` · `NOT NULL stage` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-d93e56f19694cc8f"></a>

- `moderation_decisions_pkey` · `CREATE UNIQUE INDEX moderation_decisions_pkey ON preparation.moderation_decisions USING btree (id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-e6b98b14540d0e11"></a>

### table `preparation.offering_reviews`

**internal** · routine:preparation.bind_offering_review(uuid,uuid,uuid,uuid,uuid,uuid) writes this object (inferred)

[043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `row_id` | `uuid` | no |  |
| `service_id` | `uuid` | no |  |
| `revision_id` | `uuid` | no |  |
| `row_head` | `uuid` | no |  |
| `version` | `uuid` | no | gen_random_uuid() |

<a id="obj-68b86708e5391d68"></a>

- `offering_reviews_pkey` · `PRIMARY KEY (row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-538f54805af25db5"></a>

- `offering_reviews_revision_id_not_null` · `NOT NULL revision_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-b4dd257963c72379"></a>

- `offering_reviews_revision_id_service_id_fkey` · `FOREIGN KEY (revision_id, service_id) REFERENCES governance.entity_revisions(revision_id, entity_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:governance.entity_revisions`](governance.md#obj-5b3cf460596e7de4)

<a id="obj-e6b87f525e60d0db"></a>

- `offering_reviews_row_head_not_null` · `NOT NULL row_head` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-84316210179ce8b3"></a>

- `offering_reviews_row_id_fkey` · `FOREIGN KEY (row_id) REFERENCES preparation.worksheet_rows(id) ON DELETE CASCADE` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..1 children to 1 parent · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-983bda10cceafc76"></a>

- `offering_reviews_row_id_not_null` · `NOT NULL row_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-70f9aedd240019a2"></a>

- `offering_reviews_row_id_row_head_fkey` · `FOREIGN KEY (row_id, row_head) REFERENCES preparation.worksheet_versions(row_id, id) ON DELETE CASCADE` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..1 children to 1 parent · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-96b5115d983ebfda"></a>

- `offering_reviews_service_id_fkey` · `FOREIGN KEY (service_id) REFERENCES data.services(entity_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - 0..many children to 1 parent · [`table:data.services`](data.md#obj-39942f33aa814dd6)

<a id="obj-2887937d954d6f76"></a>

- `offering_reviews_service_id_not_null` · `NOT NULL service_id` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-34f7c8ae5b2cdb13"></a>

- `offering_reviews_version_not_null` · `NOT NULL version` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-75958dbb3a603ed5"></a>

- `offering_reviews_pkey` · `CREATE UNIQUE INDEX offering_reviews_pkey ON preparation.offering_reviews USING btree (row_id)` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)

<a id="obj-ecb2b7f5c66655c0"></a>

### table `preparation.operations`

**internal** · routine:preparation.create_items(uuid,uuid,uuid,jsonb,uuid) writes this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `workspace_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `parent_operation_id` | `uuid` | yes |  |
| `changed_item_versions` | `jsonb` | no | '[]'::jsonb |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-2a42df9af7c97240"></a>

- `operations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-4cceda00909066c1"></a>

- `operations_actor_id_not_null` · `NOT NULL actor_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-ab3874f1333086c7"></a>

- `operations_changed_item_versions_not_null` · `NOT NULL changed_item_versions` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-f2de31334204c63b"></a>

- `operations_created_at_not_null` · `NOT NULL created_at` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3e982a1fca311869"></a>

- `operations_id_not_null` · `NOT NULL id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-df10a81cd9393561"></a>

- `operations_id_workspace_id_key` · `UNIQUE (id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-fb9ddb2c07a63141"></a>

- `operations_kind_check` · `CHECK ((kind = ANY (ARRAY['create'::text, 'edit'::text, 'undo'::text])))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-2fd154d8b9c7bdc9"></a>

- `operations_kind_not_null` · `NOT NULL kind` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-ce1d2ac23f45574a"></a>

- `operations_parent_operation_id_workspace_id_fkey` · `FOREIGN KEY (parent_operation_id, workspace_id) REFERENCES preparation.operations(id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 0..1 parent · [`table:preparation.operations`](preparation.md#obj-ecb2b7f5c66655c0)

<a id="obj-22ab1aeb0a545025"></a>

- `operations_pkey` · `PRIMARY KEY (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-ccd1fb588b4c8883"></a>

- `operations_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-dcfc05501b1e84f0"></a>

- `operations_workspace_id_not_null` · `NOT NULL workspace_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-46463fc84df93e52"></a>

- `operations_id_workspace_id_key` · `CREATE UNIQUE INDEX operations_id_workspace_id_key ON preparation.operations USING btree (id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-f9a3fe9e1bf9b64f"></a>

- `operations_pkey` · `CREATE UNIQUE INDEX operations_pkey ON preparation.operations USING btree (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-08fd54a2757867bb"></a>

### table `preparation.packet_jobs`

**internal** · routine:preparation.cancel_analysis_plan(uuid,uuid,bigint,uuid) reads this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `packet_id` | `uuid` | no |  |
| `job_id` | `uuid` | no |  |

<a id="obj-0c8939e4c2dfc075"></a>

- `packet_jobs_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES preparation.jobs(id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..1 children to 1 parent · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-72def990b807237d"></a>

- `packet_jobs_job_id_key` · `UNIQUE (job_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-6bd60a96bf2ed3e0"></a>

- `packet_jobs_job_id_not_null` · `NOT NULL job_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-5771f1b525f3ef49"></a>

- `packet_jobs_packet_id_fkey` · `FOREIGN KEY (packet_id) REFERENCES preparation.analysis_packets(packet_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..1 children to 1 parent · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

<a id="obj-2da6f244bd7d038d"></a>

- `packet_jobs_packet_id_not_null` · `NOT NULL packet_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-48022269f5d95893"></a>

- `packet_jobs_pkey` · `PRIMARY KEY (packet_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-cc4afd2d08b04ca9"></a>

- `packet_jobs_job_id_key` · `CREATE UNIQUE INDEX packet_jobs_job_id_key ON preparation.packet_jobs USING btree (job_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-431e3a01f40681a5"></a>

- `packet_jobs_pkey` · `CREATE UNIQUE INDEX packet_jobs_pkey ON preparation.packet_jobs USING btree (packet_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-6cd416f3f6ba75ed"></a>

- `immutable_packet_job` · `CREATE TRIGGER immutable_packet_job BEFORE DELETE OR UPDATE ON preparation.packet_jobs FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-d83c2c5a56582276"></a>

### table `preparation.plan_events`

**internal** · routine:preparation.amend_analysis_plan(uuid,uuid,bigint,uuid[],text,jsonb,uuid,text[]) reads this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always |
| `plan_id` | `uuid` | no |  |
| `plan_version` | `bigint` | no |  |
| `kind` | `text` | no |  |
| `body` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-aa346121b020f5ab"></a>

- `plan_events_body_not_null` · `NOT NULL body` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-4ca56e82e527c669"></a>

- `plan_events_created_at_not_null` · `NOT NULL created_at` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-8429c379c36ff1ae"></a>

- `plan_events_event_id_not_null` · `NOT NULL event_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-abcf54f93189951a"></a>

- `plan_events_kind_check` · `CHECK ((kind = ANY (ARRAY['previewed'::text, 'started'::text, 'packet_queued'::text, 'blocked'::text, 'completed'::text])))` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-1582975c7f95dac1"></a>

- `plan_events_kind_not_null` · `NOT NULL kind` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-498e5abd557e1998"></a>

- `plan_events_pkey` · `PRIMARY KEY (event_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-53f6544603056d93"></a>

- `plan_events_plan_id_not_null` · `NOT NULL plan_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-d4d24872a117d563"></a>

- `plan_events_plan_id_plan_version_fkey` · `FOREIGN KEY (plan_id, plan_version) REFERENCES preparation.analysis_plans(plan_id, version)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.analysis_plans`](preparation.md#obj-9919b4fd66b67a8b)

<a id="obj-448dbc004ddcae07"></a>

- `plan_events_plan_version_not_null` · `NOT NULL plan_version` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-5f81687d7e3173de"></a>

- `plan_events_pkey` · `CREATE UNIQUE INDEX plan_events_pkey ON preparation.plan_events USING btree (event_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-0850625956762039"></a>

- `immutable_plan_event` · `CREATE TRIGGER immutable_plan_event BEFORE DELETE OR UPDATE ON preparation.plan_events FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-495833561cd61289"></a>

### table `preparation.private_groups`

**internal** · routine:preparation.apply_group(uuid,jsonb) reads this object (inferred)

[033_private_groups](../../../deploy/033_private_groups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `group_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `current_version` | `uuid` | yes |  |

<a id="obj-2213e031769eb625"></a>

- `private_groups_current_version_group_id_fkey` · `FOREIGN KEY (current_version, group_id) REFERENCES preparation.group_revisions(version, group_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..1 children to 0..1 parent · [`table:preparation.group_revisions`](preparation.md#obj-5bf52409e47b2ffb)

<a id="obj-8f0a6eb5826fc978"></a>

- `private_groups_group_id_not_null` · `NOT NULL group_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-bee6bf11512ca3fe"></a>

- `private_groups_pkey` · `PRIMARY KEY (group_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-8aff127ddc5047b8"></a>

- `private_groups_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [033_private_groups](../../../deploy/033_private_groups.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-ee200f1e64d5fc9e"></a>

- `private_groups_workspace_id_not_null` · `NOT NULL workspace_id` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-361584598608a4a7"></a>

- `private_groups_pkey` · `CREATE UNIQUE INDEX private_groups_pkey ON preparation.private_groups USING btree (group_id)` · [033_private_groups](../../../deploy/033_private_groups.sql)

<a id="obj-89a471a40d371285"></a>

### table `preparation.record_indexes`

**internal** · routine:preparation.read_edition_fact(uuid) reads this object (inferred)

[038_edition_receipts](../../../deploy/038_edition_receipts.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `member_id` | `uuid` | no |  |
| `parser_version` | `text` | no |  |
| `settings` | `jsonb` | no |  |

<a id="obj-85d486694022c4af"></a>

- `record_indexes_id_not_null` · `NOT NULL id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-f0a4d7682cad3d3b"></a>

- `record_indexes_member_id_fkey` · `FOREIGN KEY (member_id) REFERENCES preparation.edition_members(id) ON DELETE CASCADE` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)
  - 0..many children to 1 parent · [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344)

<a id="obj-51a769594091e1db"></a>

- `record_indexes_member_id_not_null` · `NOT NULL member_id` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-a10d7a6d05c75862"></a>

- `record_indexes_member_id_parser_version_settings_key` · `UNIQUE (member_id, parser_version, settings)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-fc51d6f8b51fd582"></a>

- `record_indexes_parser_version_not_null` · `NOT NULL parser_version` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-2bd3f887fdb97a64"></a>

- `record_indexes_pkey` · `PRIMARY KEY (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-bd82fc9be5c7da6a"></a>

- `record_indexes_settings_not_null` · `NOT NULL settings` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-10a8e473ca98e6ed"></a>

- `record_indexes_member_id_parser_version_settings_key` · `CREATE UNIQUE INDEX record_indexes_member_id_parser_version_settings_key ON preparation.record_indexes USING btree (member_id, parser_version, settings)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-5c2b2dee79916be4"></a>

- `record_indexes_pkey` · `CREATE UNIQUE INDEX record_indexes_pkey ON preparation.record_indexes USING btree (id)` · [038_edition_receipts](../../../deploy/038_edition_receipts.sql)

<a id="obj-217b674f7e660963"></a>

### table `preparation.requests`

**internal** · routine:preparation.create_workspace(uuid,text,uuid) reads this object (inferred)

[014_preparations](../../../deploy/014_preparations.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `workspace_id` | `uuid` | no |  |
| `actor_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `operation_kind` | `text` | no |  |
| `request_digest` | `text` | no |  |
| `result_ids` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-f2e58aef03c12b93"></a>

- `requests_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-cf42c0b3f5833a77"></a>

- `requests_actor_id_not_null` · `NOT NULL actor_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-bbe1674652e698c8"></a>

- `requests_created_at_not_null` · `NOT NULL created_at` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-d9d3d9753746f8ad"></a>

- `requests_operation_kind_not_null` · `NOT NULL operation_kind` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-30720f247475728e"></a>

- `requests_pkey` · `PRIMARY KEY (workspace_id, actor_id, request_key)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-caa9af69b98b7025"></a>

- `requests_request_digest_not_null` · `NOT NULL request_digest` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3f745a9899dce61b"></a>

- `requests_request_key_not_null` · `NOT NULL request_key` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3da1ce16e05bbb4d"></a>

- `requests_result_ids_not_null` · `NOT NULL result_ids` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-4c7b438465a232bc"></a>

- `requests_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-844ed0a9b05b646d"></a>

- `requests_workspace_id_not_null` · `NOT NULL workspace_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-3ebf701588e97adb"></a>

- `requests_pkey` · `CREATE UNIQUE INDEX requests_pkey ON preparation.requests USING btree (workspace_id, actor_id, request_key)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-7992753f75039cbe"></a>

### table `preparation.shared_contexts`

**internal** · routine:preparation.preview_analysis_plan(uuid,uuid[],text,jsonb,uuid,text[]) writes this object (inferred)

[031_workbench_plans](../../../deploy/031_workbench_plans.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `context_id` | `uuid` | no |  |
| `workspace_id` | `uuid` | no |  |
| `version` | `bigint` | no |  |
| `digest` | `text` | no |  |
| `body` | `jsonb` | no |  |
| `catalog_context` | `jsonb` | no |  |

<a id="obj-3e461c7a9a375ba7"></a>

- `shared_contexts_body_not_null` · `NOT NULL body` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-73d96f45985d7892"></a>

- `shared_contexts_catalog_context_not_null` · `NOT NULL catalog_context` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-08f34863395b3adc"></a>

- `shared_contexts_context_id_digest_key` · `UNIQUE (context_id, digest)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-181c103304a65229"></a>

- `shared_contexts_context_id_not_null` · `NOT NULL context_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-b11a9b7dfa31f8e9"></a>

- `shared_contexts_digest_not_null` · `NOT NULL digest` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-154514264c3c4ef5"></a>

- `shared_contexts_pkey` · `PRIMARY KEY (context_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-cd881315785a887b"></a>

- `shared_contexts_version_check` · `CHECK ((version > 0))` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-43253218a20835e8"></a>

- `shared_contexts_version_not_null` · `NOT NULL version` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-6409ef91a33cdbc1"></a>

- `shared_contexts_workspace_id_fkey` · `FOREIGN KEY (workspace_id) REFERENCES preparation.workspaces(id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - 0..many children to 1 parent · [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-6f4b8a71a74a1e87"></a>

- `shared_contexts_workspace_id_not_null` · `NOT NULL workspace_id` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-88b8ee8be895734e"></a>

- `shared_contexts_context_id_digest_key` · `CREATE UNIQUE INDEX shared_contexts_context_id_digest_key ON preparation.shared_contexts USING btree (context_id, digest)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-2794ac6c1aac8627"></a>

- `shared_contexts_pkey` · `CREATE UNIQUE INDEX shared_contexts_pkey ON preparation.shared_contexts USING btree (context_id)` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)

<a id="obj-fb5e421b2b0d9cc8"></a>

- `immutable_shared_context` · `CREATE TRIGGER immutable_shared_context BEFORE DELETE OR UPDATE ON preparation.shared_contexts FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [031_workbench_plans](../../../deploy/031_workbench_plans.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-632448d35f565e86"></a>

### table `preparation.workbench_unit_results`

**internal** · routine:preparation.continue_analysis_plan(uuid,uuid,bigint,uuid) reads this object (inferred)

[032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `packet_id` | `uuid` | no |  |
| `unit_key` | `text` | no |  |
| `job_id` | `uuid` | no |  |
| `record_key` | `text` | yes |  |
| `state` | `text` | no |  |
| `processed_basis_keys` | `jsonb` | no |  |
| `unprocessed_basis_keys` | `jsonb` | no |  |
| `result` | `jsonb` | no |  |

<a id="obj-41c0b7d9d15bdeec"></a>

- `workbench_unit_results_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES preparation.jobs(id)` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)
  - 0..many children to 1 parent · [`table:preparation.jobs`](preparation.md#obj-0c7cb73906243e3d)

<a id="obj-d9af745d3d1932aa"></a>

- `workbench_unit_results_job_id_not_null` · `NOT NULL job_id` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-26df8f3b98ae804c"></a>

- `workbench_unit_results_packet_id_fkey` · `FOREIGN KEY (packet_id) REFERENCES preparation.analysis_packets(packet_id)` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)
  - 0..many children to 1 parent · [`table:preparation.analysis_packets`](preparation.md#obj-31238a325aa29fa5)

<a id="obj-7ed93f8c4247d12d"></a>

- `workbench_unit_results_packet_id_not_null` · `NOT NULL packet_id` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-6bc54d8afc3102ea"></a>

- `workbench_unit_results_pkey` · `PRIMARY KEY (packet_id, unit_key)` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-d6c624686013bc6e"></a>

- `workbench_unit_results_processed_basis_keys_not_null` · `NOT NULL processed_basis_keys` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-ad2ebdba03ea44c9"></a>

- `workbench_unit_results_result_not_null` · `NOT NULL result` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-21423592558af334"></a>

- `workbench_unit_results_state_not_null` · `NOT NULL state` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-ac5ca906359ca7ae"></a>

- `workbench_unit_results_unit_key_not_null` · `NOT NULL unit_key` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-e6dd7eef96800351"></a>

- `workbench_unit_results_unprocessed_basis_keys_not_null` · `NOT NULL unprocessed_basis_keys` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-020dfeb7fbb63e0c"></a>

- `workbench_unit_results_pkey` · `CREATE UNIQUE INDEX workbench_unit_results_pkey ON preparation.workbench_unit_results USING btree (packet_id, unit_key)` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)

<a id="obj-0769455d5d114c33"></a>

- `immutable_unit_result` · `CREATE TRIGGER immutable_unit_result BEFORE DELETE OR UPDATE ON preparation.workbench_unit_results FOR EACH ROW EXECUTE FUNCTION preparation.workbench_immutable()` · [032_workbench_coverage](../../../deploy/032_workbench_coverage.sql)
  - [`routine:preparation.workbench_immutable()`](preparation.md#obj-d25ceea03d59a34c)

<a id="obj-f60eeefcd2db9621"></a>

### table `preparation.worksheet_analysis`

**internal** · routine:preparation.claim_worksheet_analysis() reads this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `edition_id` | `uuid` | no |  |
| `requester` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `targets` | `jsonb` | no |  |
| `bindings` | `jsonb` | no |  |
| `state` | `text` | no |  |
| `result` | `jsonb` | yes |  |
| `response` | `jsonb` | yes |  |
| `lease` | `uuid` | yes |  |
| `lease_until` | `timestamp with time zone` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-4037e72e49625459"></a>

- `worksheet_analysis_bindings_not_null` · `NOT NULL bindings` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-413b8c9b71a03f62"></a>

- `worksheet_analysis_created_at_not_null` · `NOT NULL created_at` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-7f77329140558508"></a>

- `worksheet_analysis_edition_id_fkey` · `FOREIGN KEY (edition_id) REFERENCES preparation.editions(id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-129cbc40d1dc336b"></a>

- `worksheet_analysis_edition_id_not_null` · `NOT NULL edition_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-30261858b1b7e016"></a>

- `worksheet_analysis_id_not_null` · `NOT NULL id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-32ad158ae8ec5fc4"></a>

- `worksheet_analysis_pkey` · `PRIMARY KEY (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-49d5afb517cc8162"></a>

- `worksheet_analysis_request_key_not_null` · `NOT NULL request_key` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-dfe5ac30078436a7"></a>

- `worksheet_analysis_requester_fkey` · `FOREIGN KEY (requester) REFERENCES governance.actors(actor_id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-223d17f7094f5609"></a>

- `worksheet_analysis_requester_not_null` · `NOT NULL requester` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-2e60e2941c422563"></a>

- `worksheet_analysis_state_check` · `CHECK ((state = ANY (ARRAY['queued'::text, 'running'::text, 'completed'::text, 'failed'::text])))` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-163b320227a7ce2a"></a>

- `worksheet_analysis_state_not_null` · `NOT NULL state` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-365e9bd9e1832a3e"></a>

- `worksheet_analysis_targets_not_null` · `NOT NULL targets` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-5abd28a89ce98e68"></a>

- `worksheet_analysis_pkey` · `CREATE UNIQUE INDEX worksheet_analysis_pkey ON preparation.worksheet_analysis USING btree (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-daf056e152f7b521"></a>

- `worksheet_analysis_queue` · `CREATE INDEX worksheet_analysis_queue ON preparation.worksheet_analysis USING btree (created_at) WHERE (state = ANY (ARRAY['queued'::text, 'running'::text]))` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-53a1012dbaac1a6e"></a>

### table `preparation.worksheet_proposals`

**internal** · routine:preparation.apply_worksheet_proposal(uuid,uuid,uuid) reads this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `row_id` | `uuid` | no |  |
| `expected_head` | `uuid` | no |  |
| `field` | `text` | no |  |
| `value` | `jsonb` | no |  |
| `locator_id` | `uuid` | no |  |
| `context_heads` | `jsonb` | no |  |
| `citation` | `jsonb` | yes |  |
| `status` | `text` | no |  |

<a id="obj-5e5b570584b42e94"></a>

- `worksheet_proposals_context_heads_not_null` · `NOT NULL context_heads` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-95eb968e3e551755"></a>

- `worksheet_proposals_expected_head_not_null` · `NOT NULL expected_head` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-ff25e4a6df3b05f0"></a>

- `worksheet_proposals_field_not_null` · `NOT NULL field` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-fdc0b728ec2c1e49"></a>

- `worksheet_proposals_id_not_null` · `NOT NULL id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-ff88222a65ba37f3"></a>

- `worksheet_proposals_locator_id_fkey` · `FOREIGN KEY (locator_id) REFERENCES preparation.fact_locators(id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.fact_locators`](preparation.md#obj-58125d39e7bd7f2f)

<a id="obj-75c67acf10da93fa"></a>

- `worksheet_proposals_locator_id_not_null` · `NOT NULL locator_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-361a2e06eee65d13"></a>

- `worksheet_proposals_pkey` · `PRIMARY KEY (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-8d5892e1b0eb4429"></a>

- `worksheet_proposals_row_id_expected_head_fkey` · `FOREIGN KEY (row_id, expected_head) REFERENCES preparation.worksheet_versions(row_id, id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-07bf2f357092f7d0"></a>

- `worksheet_proposals_row_id_fkey` · `FOREIGN KEY (row_id) REFERENCES preparation.worksheet_rows(id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-2d93996783d0a290"></a>

- `worksheet_proposals_row_id_not_null` · `NOT NULL row_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-59f129c87cfa30c9"></a>

- `worksheet_proposals_status_check` · `CHECK ((status = ANY (ARRAY['pending'::text, 'stale'::text, 'applied'::text, 'conflict'::text])))` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-2ec6450727732954"></a>

- `worksheet_proposals_status_not_null` · `NOT NULL status` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-b1e385d4dd392099"></a>

- `worksheet_proposals_value_not_null` · `NOT NULL value` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-885e1478729f7196"></a>

- `worksheet_proposals_by_row` · `CREATE INDEX worksheet_proposals_by_row ON preparation.worksheet_proposals USING btree (row_id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-1788a0ff1411c540"></a>

- `worksheet_proposals_pkey` · `CREATE UNIQUE INDEX worksheet_proposals_pkey ON preparation.worksheet_proposals USING btree (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-ea89181ed778b04f"></a>

### table `preparation.worksheet_rows`

**internal** · routine:preparation.add_worksheet_row(uuid,uuid,integer,uuid) reads this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `edition_id` | `uuid` | no |  |
| `index_id` | `uuid` | no |  |
| `record_no` | `integer` | no |  |
| `display_order` | `bigint` | no | identity always |
| `head` | `uuid` | no |  |

<a id="obj-a7376497b627e5a6"></a>

- `worksheet_rows_display_order_not_null` · `NOT NULL display_order` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-224bab2f4266c36c"></a>

- `worksheet_rows_edition_id_fkey` · `FOREIGN KEY (edition_id) REFERENCES preparation.editions(id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d)

<a id="obj-74a5a7bc8f0c81d1"></a>

- `worksheet_rows_edition_id_not_null` · `NOT NULL edition_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-586c20757b784403"></a>

- `worksheet_rows_head_not_null` · `NOT NULL head` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-a70352a0f0f499fb"></a>

- `worksheet_rows_id_head_fkey` · `FOREIGN KEY (id, head) REFERENCES preparation.worksheet_versions(row_id, id) DEFERRABLE INITIALLY DEFERRED` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..1 children to 1 parent · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-7a1e80eca124403c"></a>

- `worksheet_rows_id_not_null` · `NOT NULL id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-04e271c05d87f186"></a>

- `worksheet_rows_index_id_not_null` · `NOT NULL index_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-4cd48abd7e3738d1"></a>

- `worksheet_rows_index_id_record_no_fkey` · `FOREIGN KEY (index_id, record_no) REFERENCES preparation.edition_records(index_id, record_no) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.edition_records`](preparation.md#obj-3edeb0bbdfb64714)

<a id="obj-515686fb4c80ad0d"></a>

- `worksheet_rows_pkey` · `PRIMARY KEY (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-0a7d1bfe1e27e227"></a>

- `worksheet_rows_record_no_not_null` · `NOT NULL record_no` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-b22c1955a6682167"></a>

- `worksheet_page` · `CREATE INDEX worksheet_page ON preparation.worksheet_rows USING btree (edition_id, display_order)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-d9e7abc6eaca8202"></a>

- `worksheet_rows_pkey` · `CREATE UNIQUE INDEX worksheet_rows_pkey ON preparation.worksheet_rows USING btree (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-407be66cd7626b1a"></a>

- `guard_ready_row` · `CREATE TRIGGER guard_ready_row BEFORE UPDATE OF head ON preparation.worksheet_rows FOR EACH ROW EXECUTE FUNCTION preparation.guard_ready_row()` · [043_ready_handoffs](../../../deploy/043_ready_handoffs.sql)
  - [`routine:preparation.guard_ready_row()`](preparation.md#obj-8247c46d65bc3180)

<a id="obj-f61f5fffda006390"></a>

### table `preparation.worksheet_versions`

**internal** · routine:preparation.add_worksheet_row(uuid,uuid,integer,uuid) writes this object (inferred)

[040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no |  |
| `row_id` | `uuid` | no |  |
| `parent` | `uuid` | yes |  |
| `cells` | `jsonb` | no |  |
| `selected` | `boolean` | no |  |
| `state` | `text` | no |  |
| `actor` | `uuid` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-4373d046f124e545"></a>

- `worksheet_versions_actor_fkey` · `FOREIGN KEY (actor) REFERENCES governance.actors(actor_id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-e1ea479bb49e141d"></a>

- `worksheet_versions_actor_not_null` · `NOT NULL actor` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-de623a33ced70d21"></a>

- `worksheet_versions_cells_not_null` · `NOT NULL cells` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-a4ed23d92af7e93b"></a>

- `worksheet_versions_created_at_not_null` · `NOT NULL created_at` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-6d488fd96a685b41"></a>

- `worksheet_versions_id_not_null` · `NOT NULL id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-5c7e62d660dcf2b2"></a>

- `worksheet_versions_pkey` · `PRIMARY KEY (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-8172a3d3f27af798"></a>

- `worksheet_versions_row_id_fkey` · `FOREIGN KEY (row_id) REFERENCES preparation.worksheet_rows(id) ON DELETE CASCADE` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 1 parent · [`table:preparation.worksheet_rows`](preparation.md#obj-ea89181ed778b04f)

<a id="obj-efe8e2f14e22e983"></a>

- `worksheet_versions_row_id_id_key` · `UNIQUE (row_id, id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-40dbaea35c8fab57"></a>

- `worksheet_versions_row_id_not_null` · `NOT NULL row_id` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-d750f76039272487"></a>

- `worksheet_versions_row_id_parent_fkey` · `FOREIGN KEY (row_id, parent) REFERENCES preparation.worksheet_versions(row_id, id) DEFERRABLE INITIALLY DEFERRED` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)
  - 0..many children to 0..1 parent · [`table:preparation.worksheet_versions`](preparation.md#obj-f61f5fffda006390)

<a id="obj-8164795284f33654"></a>

- `worksheet_versions_selected_not_null` · `NOT NULL selected` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-b159c0001bf139cd"></a>

- `worksheet_versions_state_check` · `CHECK ((state = ANY (ARRAY['review'::text, 'abandoned'::text])))` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-f1c1ac5d94e4b4f2"></a>

- `worksheet_versions_state_not_null` · `NOT NULL state` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-56e9e87bf6de4425"></a>

- `worksheet_versions_pkey` · `CREATE UNIQUE INDEX worksheet_versions_pkey ON preparation.worksheet_versions USING btree (id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-610c1ad84f771e9d"></a>

- `worksheet_versions_row_id_id_key` · `CREATE UNIQUE INDEX worksheet_versions_row_id_id_key ON preparation.worksheet_versions USING btree (row_id, id)` · [040_worksheet_edits](../../../deploy/040_worksheet_edits.sql)

<a id="obj-5d48e4cb21c56eb5"></a>

### table `preparation.workspaces`

**active** · importer-dev read `sync/archive_backup.py:118` · importer-dev write `sync/archive_backup.py:136`

[014_preparations](../../../deploy/014_preparations.sql) → [015_preparation_history](../../../deploy/015_preparation_history.sql) → [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `id` | `uuid` | no | gen_random_uuid() |
| `owner_actor_id` | `uuid` | no |  |
| `source_id` | `uuid` | no |  |
| `metadata_revision` | `bigint` | no | 1 |
| `current_input_id` | `uuid` | yes |  |
| `title` | `text` | no |  |
| `state` | `text` | no | 'active'::text |
| `trashed_at` | `timestamp with time zone` | yes |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-1679cb8cd82db432"></a>

- `workspace_current_input` · `FOREIGN KEY (current_input_id, id) REFERENCES preparation.inputs(id, workspace_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..1 children to 0..1 parent · [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a)

<a id="obj-1d1667e1c4586127"></a>

- `workspaces_created_at_not_null` · `NOT NULL created_at` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-302db21cd989b696"></a>

- `workspaces_id_not_null` · `NOT NULL id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-cfd8237c2211e12c"></a>

- `workspaces_metadata_revision_check` · `CHECK ((metadata_revision > 0))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-daee74043279ae4b"></a>

- `workspaces_metadata_revision_not_null` · `NOT NULL metadata_revision` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-5628f0eede9ad241"></a>

- `workspaces_owner_actor_id_fkey` · `FOREIGN KEY (owner_actor_id) REFERENCES governance.actors(actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-48b779c864b50577"></a>

- `workspaces_owner_actor_id_not_null` · `NOT NULL owner_actor_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-6b3974e6813a5568"></a>

- `workspaces_pkey` · `PRIMARY KEY (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-567e55e8f62511dc"></a>

- `workspaces_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [014_preparations](../../../deploy/014_preparations.sql)
  - 0..many children to 1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-17eccf1e02153b2a"></a>

- `workspaces_source_id_not_null` · `NOT NULL source_id` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-19411cfa38ea660a"></a>

- `workspaces_state_check` · `CHECK ((state = ANY (ARRAY['active'::text, 'trash'::text, 'purged'::text])))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-0801945725d66a70"></a>

- `workspaces_state_not_null` · `NOT NULL state` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-0418b63e7df5e7fb"></a>

- `workspaces_title_check` · `CHECK (((length(btrim(title)) >= 1) AND (length(btrim(title)) <= 200)))` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-da920c04735e3ebd"></a>

- `workspaces_title_not_null` · `NOT NULL title` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-f9ed0dc6d046aea3"></a>

- `workspaces_trash_clock` · `CHECK (((state = ANY (ARRAY['trash'::text, 'purged'::text])) = (trashed_at IS NOT NULL)))` · [015_preparation_history](../../../deploy/015_preparation_history.sql)

<a id="obj-e301781d9ed4b0be"></a>

- `workspaces_owner` · `CREATE INDEX workspaces_owner ON preparation.workspaces USING btree (owner_actor_id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-e7a037fee9216afc"></a>

- `workspaces_pkey` · `CREATE UNIQUE INDEX workspaces_pkey ON preparation.workspaces USING btree (id)` · [014_preparations](../../../deploy/014_preparations.sql)

<a id="obj-adf77593e2bd6d4f"></a>

- `archive_workspace_state` · `CREATE TRIGGER archive_workspace_state AFTER UPDATE ON preparation.workspaces FOR EACH ROW WHEN (((old.state IS DISTINCT FROM new.state) OR (old.owner_actor_id IS DISTINCT FROM new.owner_actor_id))) EXECUTE FUNCTION evidence_archive.workspace_registry_event()` · [138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)
  - [`routine:evidence_archive.workspace_registry_event()`](evidence_archive.md#obj-50dfe41bb3a74fed)

<a id="obj-6caee7f5ef49cfd5"></a>

- `workspace_cancel_jobs` · `CREATE TRIGGER workspace_cancel_jobs AFTER UPDATE OF state ON preparation.workspaces FOR EACH ROW EXECUTE FUNCTION preparation.cancel_trashed_jobs()` · [017_preparation_jobs](../../../deploy/017_preparation_jobs.sql)
  - [`routine:preparation.cancel_trashed_jobs()`](preparation.md#obj-1243e0772389d8b1)
