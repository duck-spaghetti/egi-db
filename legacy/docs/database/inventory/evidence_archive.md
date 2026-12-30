# evidence_archive

[Inventory](README.md) · [object-archive](../../contracts/object-archive.md) · [archive-flows](../../contracts/archive-flows.md) · [archive-storage](../../contracts/archive-storage.md)

Indexes, constraints and triggers support their parent unless explicitly classified otherwise.
See [object index](objects.md) for all classifications.

<a id="obj-eb2cc771c379a16e"></a>

### routine `evidence_archive.acknowledge_registry(uuid)`

**active** · importer-dev call `sync/archive_registry.py:137`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(nonce uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Writes (inferred) · [`table:evidence_archive.registry_fences`](evidence_archive.md#obj-0811566c7b779adb)

<a id="obj-4083ded82c6511dd"></a>

### routine `evidence_archive.backup_flow_manifest(uuid)`

**active** · importer-dev call `sync/archive_backup.py:183`

[138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)

`(bid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.backup_manifest(uuid)`](evidence_archive.md#obj-0836e31ab18d522b)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a)

<a id="obj-0836e31ab18d522b"></a>

### routine `evidence_archive.backup_manifest(uuid)`

**internal** · routine:evidence_archive.backup_flow_manifest(uuid) calls this object (inferred)

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(bid uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Reads (inferred) · [`table:evidence_archive.backup_sets`](evidence_archive.md#obj-925149f6cae7dece), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.locations`](evidence_archive.md#obj-e7806739d0e6233f)

Writes (inferred) · [`table:evidence_archive.backup_contents`](evidence_archive.md#obj-81d6bcc67a2a13a3), [`table:evidence_archive.backup_sets`](evidence_archive.md#obj-925149f6cae7dece)

<a id="obj-536f64035aec85f8"></a>

### routine `evidence_archive.backup_protected(uuid)`

**internal** · 133_archive_backups checks backup protection in retention_plan. Operational use of the entry point is unresolved.

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(cid uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:evidence_archive.backup_contents`](evidence_archive.md#obj-81d6bcc67a2a13a3), [`table:evidence_archive.backup_sets`](evidence_archive.md#obj-925149f6cae7dece)

<a id="obj-6d2a1612aa917f6b"></a>

### routine `evidence_archive.begin_acquisition(uuid,uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:60`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(pid uuid, request_key uuid, metadata jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb)`](evidence_archive.md#obj-285b929d9f6625d8), [`routine:evidence_archive.validate_flow_metadata(jsonb)`](evidence_archive.md#obj-d90a7a3517077ec8), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

<a id="obj-2b136aaa1348a864"></a>

### routine `evidence_archive.begin_backup(timestamp with time zone)`

**active** · importer-dev call `sync/archive_backup.py:176`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(expiry timestamp with time zone) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Reads (inferred) · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee)

Writes (inferred) · [`table:evidence_archive.backup_contents`](evidence_archive.md#obj-81d6bcc67a2a13a3), [`table:evidence_archive.backup_sets`](evidence_archive.md#obj-925149f6cae7dece)

<a id="obj-83576e43765ebcf7"></a>

### routine `evidence_archive.begin_registry_change(uuid)`

**active** · importer-dev call `sync/archive_registry.py:132`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(nonce uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Writes (inferred) · [`table:evidence_archive.registry_fences`](evidence_archive.md#obj-0811566c7b779adb)

<a id="obj-041ad30939f087e4"></a>

### routine `evidence_archive.begin_write(uuid,uuid,jsonb)`

**active** · importer-dev call `sync/archive.py:102`

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(pid uuid, rkey uuid, body jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27), [`routine:preparation.digest(jsonb)`](preparation.md#obj-4d18b479b4db1327)

Mentions (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Reads (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Writes (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

<a id="obj-8180e74ec3bfbc69"></a>

### routine `evidence_archive.check_restore_gate()`

**internal** · routine:evidence_archive.begin_acquisition(uuid,uuid,jsonb) calls this object (inferred)

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`() → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:evidence_archive.restore_gate`](evidence_archive.md#obj-fbee8c0fd896c53b)

<a id="obj-676250682fbdd674"></a>

### routine `evidence_archive.complete_acquisition(uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:73`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(intent_id uuid, original_ref jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:evidence_archive.flow_content(text,jsonb)`](evidence_archive.md#obj-e2d2eac2dd390740), [`routine:evidence_archive.validate_flow_ref(jsonb)`](evidence_archive.md#obj-49085d3b949cb381), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0), [`table:evidence_archive.memberships`](evidence_archive.md#obj-8b1b1790e2d01685)

<a id="obj-dd6a3841f18a7d9a"></a>

### routine `evidence_archive.complete_extraction(uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:159`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(intent_id uuid, extraction_ref jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.flow_content(text,jsonb)`](evidence_archive.md#obj-e2d2eac2dd390740), [`routine:evidence_archive.read_acquisition(uuid,uuid,uuid)`](evidence_archive.md#obj-a98b83d2c2f22d4a), [`routine:evidence_archive.validate_flow_ref(jsonb)`](evidence_archive.md#obj-49085d3b949cb381), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-052dc80db56e27ea"></a>

### routine `evidence_archive.export_registry()`

**internal** · routine:evidence_archive.export_registry_v2() calls this object (inferred)

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Reads (inferred) · [`table:editorial.preparation_library_grants`](editorial.md#obj-155f542727e2f302), [`table:evidence_archive.registry_events`](evidence_archive.md#obj-9281892a1a99abef), [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-c7f2798770746bd7"></a>

### routine `evidence_archive.export_registry_v2()`

**active** · importer-dev call `sync/archive_registry.py:134`

[138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.export_registry()`](evidence_archive.md#obj-052dc80db56e27ea)

Reads (inferred) · [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a), [`table:preparation.edition_members`](preparation.md#obj-b39b5448d2fb4344), [`table:preparation.editions`](preparation.md#obj-346f0d74b1f5470d), [`table:preparation.grants`](preparation.md#obj-7636c33a31db8555), [`table:preparation.inputs`](preparation.md#obj-56d06c924a6f334a), [`table:preparation.workspaces`](preparation.md#obj-5d48e4cb21c56eb5)

<a id="obj-3d4117112de8cfea"></a>

### routine `evidence_archive.fail_extraction(uuid,text)`

**active** · importer-dev call `sync/archive_flows.py:153`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(intent_id uuid, code text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-f26fe68e2fef9b26"></a>

### routine `evidence_archive.finish_backup(uuid,jsonb,text)`

**active** · importer-dev call `sync/archive_backup.py:201`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(bid uuid, manifest jsonb, receipt text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Writes (inferred) · [`table:evidence_archive.backup_contents`](evidence_archive.md#obj-81d6bcc67a2a13a3), [`table:evidence_archive.backup_sets`](evidence_archive.md#obj-925149f6cae7dece)

<a id="obj-fc9e9a09c3019f3a"></a>

### routine `evidence_archive.finish_extraction(uuid,jsonb)`

**active** · importer-dev call `sync/archive.py:129`

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(iid uuid, extracted jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.read_acquisition(uuid,uuid,uuid)`](evidence_archive.md#obj-a98b83d2c2f22d4a), [`routine:evidence_archive.register_content(text,text,bigint,text,text,text,text)`](evidence_archive.md#obj-b176d0b3e0a2a2ba), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Writes (inferred) · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

<a id="obj-4b73b81350411394"></a>

### routine `evidence_archive.finish_write(uuid,jsonb,jsonb)`

**active** · importer-dev call `sync/archive.py:107`

[132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(iid uuid, original jsonb, extracted jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.finish_write_before_uses(uuid,jsonb,jsonb)`](evidence_archive.md#obj-0895ccfccf6fa271)

Reads (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Writes (inferred) · [`table:evidence_archive.uses`](evidence_archive.md#obj-4c67584ff0d0a428)

<a id="obj-0895ccfccf6fa271"></a>

### routine `evidence_archive.finish_write_before_uses(uuid,jsonb,jsonb)`

**internal** · routine:evidence_archive.finish_write(uuid,jsonb,jsonb) calls this object (inferred)

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(iid uuid, original jsonb, extracted jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.register_content(text,text,bigint,text,text,text,text)`](evidence_archive.md#obj-b176d0b3e0a2a2ba), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Reads (inferred) · [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533)

Writes (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.cm_aliases`](evidence_archive.md#obj-0cdf6c93fff433bb), [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:evidence_archive.intents`](evidence_archive.md#obj-44852f331a614533), [`table:evidence_archive.memberships`](evidence_archive.md#obj-8b1b1790e2d01685)

<a id="obj-e2d2eac2dd390740"></a>

### routine `evidence_archive.flow_content(text,jsonb)`

**internal** · routine:evidence_archive.complete_acquisition(uuid,jsonb) calls this object (inferred)

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(domain text, r jsonb) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:evidence_archive.register_content(text,text,bigint,text,text,text,text)`](evidence_archive.md#obj-b176d0b3e0a2a2ba), [`routine:evidence_archive.validate_flow_ref(jsonb)`](evidence_archive.md#obj-49085d3b949cb381)

<a id="obj-285b929d9f6625d8"></a>

### routine `evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb)`

**internal** · routine:evidence_archive.begin_acquisition(uuid,uuid,jsonb) calls this object (inferred)

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(actor uuid, authority text, scope uuid, request uuid, operation text, body jsonb) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-ca282daa2af4a500"></a>

### routine `evidence_archive.flow_status(uuid)`

**active** · importer-dev call `sync/archive_flows.py:65`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(intent_id uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-a98b83d2c2f22d4a"></a>

### routine `evidence_archive.read_acquisition(uuid,uuid,uuid)`

**active** · app call `app/backend/api/community/archive_reader.py:51` · importer-dev call `sync/archive.py:115`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`(pid uuid, aid uuid, eid uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:evidence_archive.check_restore_gate()`](evidence_archive.md#obj-8180e74ec3bfbc69), [`routine:evidence_archive.read_acquisition_before_restore(uuid,uuid,uuid)`](evidence_archive.md#obj-7f00da928b78dda0)

<a id="obj-7f00da928b78dda0"></a>

### routine `evidence_archive.read_acquisition_before_restore(uuid,uuid,uuid)`

**internal** · routine:evidence_archive.read_acquisition(uuid,uuid,uuid) calls this object (inferred)

[132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(pid uuid, aid uuid, eid uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:evidence_archive.read_acquisition_before_retention(uuid,uuid,uuid)`](evidence_archive.md#obj-8edc19a0e2ee20b1)

Reads (inferred) · [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f)

<a id="obj-8edc19a0e2ee20b1"></a>

### routine `evidence_archive.read_acquisition_before_retention(uuid,uuid,uuid)`

**internal** · routine:evidence_archive.read_acquisition_before_restore(uuid,uuid,uuid) calls this object (inferred)

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(pid uuid, aid uuid, eid uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21)

Mentions (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c), [`table:evidence_archive.locations`](evidence_archive.md#obj-e7806739d0e6233f), [`table:evidence_archive.memberships`](evidence_archive.md#obj-8b1b1790e2d01685)

<a id="obj-b176d0b3e0a2a2ba"></a>

### routine `evidence_archive.register_content(text,text,bigint,text,text,text,text)`

**internal** · routine:evidence_archive.finish_extraction(uuid,jsonb) calls this object (inferred)

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(domain text, digest text, size bigint, media text, region text, bucket text, key text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Mentions (inferred) · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee)

Reads (inferred) · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.locations`](evidence_archive.md#obj-e7806739d0e6233f)

Writes (inferred) · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.locations`](evidence_archive.md#obj-e7806739d0e6233f)

<a id="obj-f70625af6c216cf7"></a>

### routine `evidence_archive.registry_event()`

**internal** · Trigger target of trigger:editorial.preparation_library_grants.archive_grant_revocation

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.registry_fences`](evidence_archive.md#obj-0811566c7b779adb)

Writes (inferred) · [`table:evidence_archive.registry_events`](evidence_archive.md#obj-9281892a1a99abef)

<a id="obj-1026da8426a12f0d"></a>

### routine `evidence_archive.request_extraction(uuid,uuid,uuid,jsonb)`

**active** · importer-dev call `sync/archive_flows.py:116`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(pid uuid, acquisition_id uuid, request_key uuid, recipe jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb)`](evidence_archive.md#obj-285b929d9f6625d8), [`routine:evidence_archive.read_acquisition(uuid,uuid,uuid)`](evidence_archive.md#obj-a98b83d2c2f22d4a), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27), [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-69036e9dd984d7d9"></a>

### routine `evidence_archive.resolve_cm(uuid,text,text)`

**active** · app call `app/backend/api/community/archive_reader.py:42`

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(pid uuid, archive text, key text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_library_operator EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.read_acquisition(uuid,uuid,uuid)`](evidence_archive.md#obj-a98b83d2c2f22d4a)

Mentions (inferred) · [`table:evidence_archive.cm_aliases`](evidence_archive.md#obj-0cdf6c93fff433bb)

Reads (inferred) · [`table:evidence_archive.cm_aliases`](evidence_archive.md#obj-0cdf6c93fff433bb)

<a id="obj-d4f3a3e9a812bc9d"></a>

### routine `evidence_archive.retention_plan()`

**unknown** · No direct call confirmed. Verify archive operations and retention procedures with the archive owner before any change.

[133_archive_backups](../../../deploy/133_archive_backups.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.backup_protected(uuid)`](evidence_archive.md#obj-536f64035aec85f8), [`routine:evidence_archive.retention_plan_before_backups()`](evidence_archive.md#obj-87943e9dad6186ac)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee), [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c)

<a id="obj-87943e9dad6186ac"></a>

### routine `evidence_archive.retention_plan_before_backups()`

**legacy** · revert/133_archive_backups.sql restores the earlier function name.

[132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Reads (inferred) · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7), [`table:evidence_archive.uses`](evidence_archive.md#obj-4c67584ff0d0a428)

<a id="obj-46619a4dab7224bd"></a>

### routine `evidence_archive.start_extraction(uuid)`

**active** · importer-dev call `sync/archive_flows.py:128`

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(intent_id uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:editorial.library_authorize(uuid,text,boolean)`](editorial.md#obj-6e0fe0104bbddd21), [`routine:evidence_archive.read_acquisition(uuid,uuid,uuid)`](evidence_archive.md#obj-a98b83d2c2f22d4a), [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Mentions (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Reads (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

Writes (inferred) · [`table:evidence_archive.flow_intents`](evidence_archive.md#obj-68bd2c16e2c80cc0)

<a id="obj-a5b19d180e336818"></a>

### routine `evidence_archive.use_acquisition(uuid,text,text,boolean)`

**unknown** · No direct call confirmed. Verify archive operations and retention procedures with the archive owner before any change.

[132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`(aid uuid, kind text, ref text, release boolean DEFAULT false) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · egi_archive_writer EXECUTE

Calls (inferred) · [`routine:evidence_archive.writer()`](evidence_archive.md#obj-bbea59348c940f27)

Reads (inferred) · [`table:evidence_archive.suppressions`](evidence_archive.md#obj-46ac103a821bf99f)

Writes (inferred) · [`table:evidence_archive.uses`](evidence_archive.md#obj-4c67584ff0d0a428)

<a id="obj-d90a7a3517077ec8"></a>

### routine `evidence_archive.validate_flow_metadata(jsonb)`

**internal** · routine:evidence_archive.begin_acquisition(uuid,uuid,jsonb) calls this object (inferred)

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(m jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-49085d3b949cb381"></a>

### routine `evidence_archive.validate_flow_ref(jsonb)`

**internal** · routine:evidence_archive.complete_acquisition(uuid,jsonb) calls this object (inferred)

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

`(r jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:preparation.closed(jsonb,text[],text[])`](preparation.md#obj-31dc9227a3e5d65b)

<a id="obj-240c59467250dd87"></a>

### routine `evidence_archive.workspace_input_retention_event()`

**internal** · Trigger target of trigger:preparation.inputs.archive_input_retention

[138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:evidence_archive.registry_fences`](evidence_archive.md#obj-0811566c7b779adb), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a)

Writes (inferred) · [`table:evidence_archive.registry_events`](evidence_archive.md#obj-9281892a1a99abef)

<a id="obj-50dfe41bb3a74fed"></a>

### routine `evidence_archive.workspace_registry_event()`

**internal** · Trigger target of trigger:preparation.grants.archive_workspace_grants

[138_workspace_recovery](../../../deploy/138_workspace_recovery.sql)

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Reads (inferred) · [`table:evidence_archive.registry_fences`](evidence_archive.md#obj-0811566c7b779adb), [`table:preparation.archive_links`](preparation.md#obj-bc485686239c501a)

Writes (inferred) · [`table:evidence_archive.registry_events`](evidence_archive.md#obj-9281892a1a99abef)

<a id="obj-bbea59348c940f27"></a>

### routine `evidence_archive.writer()`

**internal** · routine:evidence_archive.acknowledge_registry(uuid) calls this object (inferred)

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

`() → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `OWNER` · No additional grants

Calls (inferred) · [`routine:editorial.library_actor()`](editorial.md#obj-d69db3c8d11840ee)

<a id="obj-a506cdbcfc4b0ba0"></a>

### schema `evidence_archive`

**internal** · Namespace for its listed objects

[130_object_archive](../../../deploy/130_object_archive.sql)

Owner `OWNER` · egi_archive_writer USAGE · egi_library_operator USAGE

<a id="obj-97c92e2e4334ecc0"></a>

### sequence `evidence_archive.registry_events_event_id_seq`

**internal** · Structural support for evidence_archive.registry_events

[133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

Owned by (catalogue) · [`table:evidence_archive.registry_events`](evidence_archive.md#obj-9281892a1a99abef)

<a id="obj-e791b2ff4ce074c7"></a>

### table `evidence_archive.acquisitions`

**active** · importer-dev read `sync/archive_backup.py:111`

[130_object_archive](../../../deploy/130_object_archive.sql) → [131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `acquisition_id` | `uuid` | no | gen_random_uuid() |
| `source_id` | `uuid` | yes |  |
| `resource` | `text` | no |  |
| `acquired_at` | `timestamp with time zone` | yes |  |
| `original_expected` | `boolean` | no |  |
| `content_id` | `uuid` | yes |  |
| `metadata` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-b5ae73217f5824d8"></a>

- `acquisitions_acquisition_id_not_null` · `NOT NULL acquisition_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-47fabc5073dbf389"></a>

- `acquisitions_check` · `CHECK ((original_expected OR (content_id IS NULL)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-e26fca7c327ccad1"></a>

- `acquisitions_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES evidence_archive.contents(content_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 0..1 parent · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee)

<a id="obj-1774fc17317bb2e0"></a>

- `acquisitions_created_at_not_null` · `NOT NULL created_at` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-11aa9aa3d6aff5dd"></a>

- `acquisitions_metadata_check` · `CHECK ((jsonb_typeof(metadata) = 'object'::text))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-2ae54d1e54e2a715"></a>

- `acquisitions_metadata_not_null` · `NOT NULL metadata` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-0a5a8f990a41b3dd"></a>

- `acquisitions_original_expected_not_null` · `NOT NULL original_expected` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-615e2f8b839bb47b"></a>

- `acquisitions_pkey` · `PRIMARY KEY (acquisition_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-93f1225234d9cbab"></a>

- `acquisitions_resource_check` · `CHECK (((length(resource) >= 1) AND (length(resource) <= 2000)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-603541084bf07c85"></a>

- `acquisitions_resource_not_null` · `NOT NULL resource` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-e62f0fd41dc173ea"></a>

- `acquisitions_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 0..1 parent · [`table:sources.registry`](sources.md#obj-eff53128c3da564b)

<a id="obj-885c9ce4ab50b178"></a>

- `acquisitions_pkey` · `CREATE UNIQUE INDEX acquisitions_pkey ON evidence_archive.acquisitions USING btree (acquisition_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-41650d5cb12cde53"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON evidence_archive.acquisitions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-81d6bcc67a2a13a3"></a>

### table `evidence_archive.backup_contents`

**internal** · routine:evidence_archive.begin_backup(timestamp with time zone) writes this object (inferred)

[133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `backup_id` | `uuid` | no |  |
| `content_id` | `uuid` | no |  |

<a id="obj-5f28907433779e23"></a>

- `backup_contents_backup_id_fkey` · `FOREIGN KEY (backup_id) REFERENCES evidence_archive.backup_sets(backup_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.backup_sets`](evidence_archive.md#obj-925149f6cae7dece)

<a id="obj-4319e8a4a2f4c098"></a>

- `backup_contents_backup_id_not_null` · `NOT NULL backup_id` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-d2f82622e5fa9b5b"></a>

- `backup_contents_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES evidence_archive.contents(content_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee)

<a id="obj-c5c96131de1676d5"></a>

- `backup_contents_content_id_not_null` · `NOT NULL content_id` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-f71fb4a2c388964c"></a>

- `backup_contents_pkey` · `PRIMARY KEY (backup_id, content_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-ba5cde50a78e8083"></a>

- `backup_contents_pkey` · `CREATE UNIQUE INDEX backup_contents_pkey ON evidence_archive.backup_contents USING btree (backup_id, content_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-925149f6cae7dece"></a>

### table `evidence_archive.backup_sets`

**internal** · routine:evidence_archive.begin_backup(timestamp with time zone) writes this object (inferred)

[133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `backup_id` | `uuid` | no | gen_random_uuid() |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `state` | `text` | no | 'pending'::text |
| `manifest` | `jsonb` | yes |  |
| `secondary_receipt` | `text` | yes |  |
| `expires_at` | `timestamp with time zone` | no |  |

<a id="obj-cbc241f81f89648f"></a>

- `backup_sets_backup_id_not_null` · `NOT NULL backup_id` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-9a1c746b1a9ca22b"></a>

- `backup_sets_check` · `CHECK (((state <> 'complete'::text) OR ((manifest IS NOT NULL) AND (secondary_receipt IS NOT NULL))))` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-f93d476a6f27e325"></a>

- `backup_sets_created_at_not_null` · `NOT NULL created_at` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-a72ebeff670d7a6f"></a>

- `backup_sets_expires_at_not_null` · `NOT NULL expires_at` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-a69eaa99446f9512"></a>

- `backup_sets_pkey` · `PRIMARY KEY (backup_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-032a9d631abf2838"></a>

- `backup_sets_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'complete'::text, 'failed'::text])))` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-c96573f1dd256cbf"></a>

- `backup_sets_state_not_null` · `NOT NULL state` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-70edc53ab4b46f7f"></a>

- `backup_sets_pkey` · `CREATE UNIQUE INDEX backup_sets_pkey ON evidence_archive.backup_sets USING btree (backup_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-0cdf6c93fff433bb"></a>

### table `evidence_archive.cm_aliases`

**internal** · routine:evidence_archive.resolve_cm(uuid,text,text) reads this object (inferred)

[130_object_archive](../../../deploy/130_object_archive.sql) → [131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `archive` | `text` | no |  |
| `source_key` | `text` | no |  |
| `acquisition_id` | `uuid` | no |  |
| `extraction_id` | `uuid` | no |  |

<a id="obj-dfe8677e853e5314"></a>

- `cm_aliases_acquisition_id_extraction_id_fkey` · `FOREIGN KEY (acquisition_id, extraction_id) REFERENCES evidence_archive.extractions(acquisition_id, extraction_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.extractions`](evidence_archive.md#obj-2cb55d4e86d09d7c)

<a id="obj-4d817215453a7be8"></a>

- `cm_aliases_acquisition_id_not_null` · `NOT NULL acquisition_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-439e577260519d28"></a>

- `cm_aliases_archive_not_null` · `NOT NULL archive` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-fdf141138383f51e"></a>

- `cm_aliases_extraction_id_not_null` · `NOT NULL extraction_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-5f0dc7213c3e9523"></a>

- `cm_aliases_pkey` · `PRIMARY KEY (archive, source_key)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-27f8b556ed987fb4"></a>

- `cm_aliases_source_key_not_null` · `NOT NULL source_key` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-eea86366c2bd29e2"></a>

- `cm_aliases_pkey` · `CREATE UNIQUE INDEX cm_aliases_pkey ON evidence_archive.cm_aliases USING btree (archive, source_key)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-8bc97aa27a5ff8e2"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON evidence_archive.cm_aliases FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-d18d5d93811ca5ee"></a>

### table `evidence_archive.contents`

**active** · importer-dev read `sync/archive_backup.py:99`

[130_object_archive](../../../deploy/130_object_archive.sql) → [131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `content_id` | `uuid` | no | gen_random_uuid() |
| `domain` | `text` | no |  |
| `sha256` | `text` | no |  |
| `byte_length` | `bigint` | no |  |
| `media_type` | `text` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-2b2ec62883d62dbc"></a>

- `contents_byte_length_check` · `CHECK ((byte_length >= 0))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-e81d9de287de6e5f"></a>

- `contents_byte_length_not_null` · `NOT NULL byte_length` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-f338339116d9ba11"></a>

- `contents_content_id_not_null` · `NOT NULL content_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-68fada3758ebd5c9"></a>

- `contents_created_at_not_null` · `NOT NULL created_at` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-8e05728469b0ce24"></a>

- `contents_domain_check` · `CHECK (((length(domain) >= 1) AND (length(domain) <= 200)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-24b6b9719cee1e06"></a>

- `contents_domain_not_null` · `NOT NULL domain` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-aec71ab100efcc6d"></a>

- `contents_domain_sha256_key` · `UNIQUE (domain, sha256)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-5bb1b668b75e84af"></a>

- `contents_media_type_check` · `CHECK (((length(media_type) >= 1) AND (length(media_type) <= 200)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-5da2a7c107c33125"></a>

- `contents_media_type_not_null` · `NOT NULL media_type` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-d8965cfd988287c2"></a>

- `contents_pkey` · `PRIMARY KEY (content_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-dcb0b9b8eb8f2f29"></a>

- `contents_sha256_check` · `CHECK ((sha256 ~ '^[0-9a-f]{64}$'::text))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-b8eda81580c116a3"></a>

- `contents_sha256_not_null` · `NOT NULL sha256` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-5b0d37bd286cc105"></a>

- `contents_domain_sha256_key` · `CREATE UNIQUE INDEX contents_domain_sha256_key ON evidence_archive.contents USING btree (domain, sha256)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-0753320539817659"></a>

- `contents_pkey` · `CREATE UNIQUE INDEX contents_pkey ON evidence_archive.contents USING btree (content_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-8359ee62b18873e3"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON evidence_archive.contents FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-2cb55d4e86d09d7c"></a>

### table `evidence_archive.extractions`

**internal** · routine:evidence_archive.complete_extraction(uuid,jsonb) writes this object (inferred)

[130_object_archive](../../../deploy/130_object_archive.sql) → [131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `extraction_id` | `uuid` | no | gen_random_uuid() |
| `acquisition_id` | `uuid` | no |  |
| `content_id` | `uuid` | no |  |
| `method` | `text` | no |  |
| `version` | `text` | no |  |
| `configuration` | `jsonb` | no |  |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-805a3883b8199514"></a>

- `extractions_acquisition_id_extraction_id_key` · `UNIQUE (acquisition_id, extraction_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-51804c0043e3cfce"></a>

- `extractions_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES evidence_archive.acquisitions(acquisition_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7)

<a id="obj-5a9165fe75fd4898"></a>

- `extractions_acquisition_id_not_null` · `NOT NULL acquisition_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-844e5c224fa3cd7c"></a>

- `extractions_configuration_check` · `CHECK ((jsonb_typeof(configuration) = 'object'::text))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-00c46c294f3f2183"></a>

- `extractions_configuration_not_null` · `NOT NULL configuration` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-cc387a794785361d"></a>

- `extractions_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES evidence_archive.contents(content_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee)

<a id="obj-8ec8a8f761e468ed"></a>

- `extractions_content_id_not_null` · `NOT NULL content_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-b44f6e66f1dd3e30"></a>

- `extractions_created_at_not_null` · `NOT NULL created_at` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-4c74f1158fb589b9"></a>

- `extractions_extraction_id_not_null` · `NOT NULL extraction_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-64c0a38084adc240"></a>

- `extractions_method_check` · `CHECK (((length(method) >= 1) AND (length(method) <= 200)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-3e1c32ea9ab68fcf"></a>

- `extractions_method_not_null` · `NOT NULL method` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-d41483650f186ff3"></a>

- `extractions_pkey` · `PRIMARY KEY (extraction_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-060e0c048084e14d"></a>

- `extractions_version_check` · `CHECK (((length(version) >= 1) AND (length(version) <= 200)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-8e6affef08ab844e"></a>

- `extractions_version_not_null` · `NOT NULL version` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-988ad1de988726cd"></a>

- `extractions_acquisition_id_extraction_id_key` · `CREATE UNIQUE INDEX extractions_acquisition_id_extraction_id_key ON evidence_archive.extractions USING btree (acquisition_id, extraction_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-bafe81e5dcf2d56a"></a>

- `extractions_pkey` · `CREATE UNIQUE INDEX extractions_pkey ON evidence_archive.extractions USING btree (extraction_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-6e437e78032ce14d"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON evidence_archive.extractions FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-68bd2c16e2c80cc0"></a>

### table `evidence_archive.flow_intents`

**internal** · routine:evidence_archive.backup_flow_manifest(uuid) reads this object (inferred)

[134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `intent_id` | `uuid` | no | gen_random_uuid() |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() |
| `actor_id` | `uuid` | no |  |
| `authority` | `text` | no |  |
| `scope_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `operation` | `text` | no |  |
| `body` | `jsonb` | no |  |
| `state` | `text` | no | 'pending'::text |
| `result` | `jsonb` | yes |  |
| `finalized_ref` | `jsonb` | yes |  |
| `failure_detail` | `jsonb` | yes |  |
| `failure_code` | `text` | yes |  |

<a id="obj-350777201611d50b"></a>

- `flow_intents_actor_id_authority_scope_id_operation_request__key` · `UNIQUE (actor_id, authority, scope_id, operation, request_key)` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-35cc80042746d57c"></a>

- `flow_intents_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-85691a159fcbcbe0"></a>

- `flow_intents_actor_id_not_null` · `NOT NULL actor_id` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-a4d54003e39c93ad"></a>

- `flow_intents_authority_check` · `CHECK ((authority = ANY (ARRAY['library'::text, 'workspace'::text])))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-3ec22eddd7d366b0"></a>

- `flow_intents_authority_not_null` · `NOT NULL authority` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-50a8ca37e4df1e7f"></a>

- `flow_intents_body_not_null` · `NOT NULL body` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-e374e340eb3a75c9"></a>

- `flow_intents_check` · `CHECK (((state = 'complete'::text) = (result IS NOT NULL)))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-6bde424846303d3f"></a>

- `flow_intents_check1` · `CHECK (((state = 'complete'::text) = (finalized_ref IS NOT NULL)))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-fa1a45d45c55939d"></a>

- `flow_intents_check2` · `CHECK (((state = 'failed'::text) = (failure_code IS NOT NULL)))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-c847da2e9f6401a4"></a>

- `flow_intents_created_at_not_null` · `NOT NULL created_at` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-ae4ef1e53e9be13b"></a>

- `flow_intents_failure_code_check` · `CHECK ((failure_code = ANY (ARRAY['storage'::text, 'integrity'::text, 'authorization'::text, 'parsing'::text])))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-29171b38e5e73795"></a>

- `flow_intents_intent_id_not_null` · `NOT NULL intent_id` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-90ece6422b99f6d6"></a>

- `flow_intents_operation_check` · `CHECK ((operation = ANY (ARRAY['acquire'::text, 'extract'::text])))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-fed89e4a59bd9276"></a>

- `flow_intents_operation_not_null` · `NOT NULL operation` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-fe44a17dba49fc7e"></a>

- `flow_intents_pkey` · `PRIMARY KEY (intent_id)` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-69f3ed1538e7ce26"></a>

- `flow_intents_request_key_not_null` · `NOT NULL request_key` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-e2c0118766eaeb23"></a>

- `flow_intents_scope_id_not_null` · `NOT NULL scope_id` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-8110e421fc9f5e33"></a>

- `flow_intents_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'running'::text, 'complete'::text, 'failed'::text])))` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-c19a0dea28502340"></a>

- `flow_intents_state_not_null` · `NOT NULL state` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-d9be1ece1ed7c3dc"></a>

- `flow_intents_actor_id_authority_scope_id_operation_request__key` · `CREATE UNIQUE INDEX flow_intents_actor_id_authority_scope_id_operation_request__key ON evidence_archive.flow_intents USING btree (actor_id, authority, scope_id, operation, request_key)` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-5c36a269a7758648"></a>

- `flow_intents_pkey` · `CREATE UNIQUE INDEX flow_intents_pkey ON evidence_archive.flow_intents USING btree (intent_id)` · [134_separate_archive_flows](../../../deploy/134_separate_archive_flows.sql)

<a id="obj-44852f331a614533"></a>

### table `evidence_archive.intents`

**internal** · routine:evidence_archive.begin_write(uuid,uuid,jsonb) reads this object (inferred)

[131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `intent_id` | `uuid` | no | gen_random_uuid() |
| `actor_id` | `uuid` | no |  |
| `preparation_id` | `uuid` | no |  |
| `request_key` | `uuid` | no |  |
| `fingerprint` | `text` | no |  |
| `body` | `jsonb` | no |  |
| `result` | `jsonb` | yes |  |

<a id="obj-937936ea2c6e7968"></a>

- `intents_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES governance.actors(actor_id)` · [131_archive_writes](../../../deploy/131_archive_writes.sql)
  - 0..many children to 1 parent · [`table:governance.actors`](governance.md#obj-f623274a8f3ed847)

<a id="obj-e053f66280cacca4"></a>

- `intents_actor_id_not_null` · `NOT NULL actor_id` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-15fad1c8cf0c2a7a"></a>

- `intents_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-2fa8fb46042ffc8a"></a>

- `intents_body_not_null` · `NOT NULL body` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-c0ae36059ff08da8"></a>

- `intents_fingerprint_not_null` · `NOT NULL fingerprint` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-9374b4fdbd1f42c3"></a>

- `intents_intent_id_not_null` · `NOT NULL intent_id` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-23215c6381335856"></a>

- `intents_pkey` · `PRIMARY KEY (intent_id)` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-e6fe767f9fcaafb5"></a>

- `intents_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [131_archive_writes](../../../deploy/131_archive_writes.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-6a9ccb31794e7a3f"></a>

- `intents_preparation_id_not_null` · `NOT NULL preparation_id` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-6a0097511cc31625"></a>

- `intents_request_key_not_null` · `NOT NULL request_key` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-7339c83b64a8aff9"></a>

- `intents_actor_id_request_key_key` · `CREATE UNIQUE INDEX intents_actor_id_request_key_key ON evidence_archive.intents USING btree (actor_id, request_key)` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-afe1323c13b2b2d6"></a>

- `intents_pkey` · `CREATE UNIQUE INDEX intents_pkey ON evidence_archive.intents USING btree (intent_id)` · [131_archive_writes](../../../deploy/131_archive_writes.sql)

<a id="obj-e7806739d0e6233f"></a>

### table `evidence_archive.locations`

**active** · importer-dev write `sync/archive_backup.py:107`

[130_object_archive](../../../deploy/130_object_archive.sql) → [131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `content_id` | `uuid` | no |  |
| `location_id` | `uuid` | no | gen_random_uuid() |
| `region` | `text` | no |  |
| `bucket` | `text` | no |  |
| `object_key` | `text` | no |  |
| `verified_at` | `timestamp with time zone` | no | clock_timestamp() |

<a id="obj-f9603ea8bf5db430"></a>

- `locations_bucket_check` · `CHECK (((length(bucket) >= 1) AND (length(bucket) <= 200)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-0f526635ca71d552"></a>

- `locations_bucket_not_null` · `NOT NULL bucket` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-5e71586fa361f3ea"></a>

- `locations_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES evidence_archive.contents(content_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.contents`](evidence_archive.md#obj-d18d5d93811ca5ee)

<a id="obj-d3116ababe476536"></a>

- `locations_content_id_not_null` · `NOT NULL content_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-abb1ac86cbd3cd33"></a>

- `locations_location_id_not_null` · `NOT NULL location_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-5faf3be3f74ad926"></a>

- `locations_object_key_check` · `CHECK (((length(object_key) >= 1) AND (length(object_key) <= 512)))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-4bcf5accbfd924f1"></a>

- `locations_object_key_not_null` · `NOT NULL object_key` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-f2dbe3710b8bed3e"></a>

- `locations_pkey` · `PRIMARY KEY (location_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-ca8d9aa876424485"></a>

- `locations_region_bucket_object_key_key` · `UNIQUE (region, bucket, object_key)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-cd52aff52da4ab3c"></a>

- `locations_region_check` · `CHECK ((region = ANY (ARRAY['fr-par'::text, 'nl-ams'::text, 'local-test'::text, 'recovery-local'::text])))` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-54dba6a2446c26b2"></a>

- `locations_region_not_null` · `NOT NULL region` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-1e3741462917badb"></a>

- `locations_verified_at_not_null` · `NOT NULL verified_at` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-ad9d53870a9353f6"></a>

- `locations_pkey` · `CREATE UNIQUE INDEX locations_pkey ON evidence_archive.locations USING btree (location_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-03d76999b7de150c"></a>

- `locations_region_bucket_object_key_key` · `CREATE UNIQUE INDEX locations_region_bucket_object_key_key ON evidence_archive.locations USING btree (region, bucket, object_key)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-a6b64859cacb8751"></a>

- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON evidence_archive.locations FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation()` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - [`routine:governance.reject_mutation()`](governance.md#obj-7a934acd50cee414)

<a id="obj-8b1b1790e2d01685"></a>

### table `evidence_archive.memberships`

**internal** · routine:evidence_archive.complete_acquisition(uuid,jsonb) writes this object (inferred)

[130_object_archive](../../../deploy/130_object_archive.sql) → [131_archive_writes](../../../deploy/131_archive_writes.sql) → [132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  |
| `acquisition_id` | `uuid` | no |  |

<a id="obj-b46ed45c85521ee7"></a>

- `memberships_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES evidence_archive.acquisitions(acquisition_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7)

<a id="obj-5cc260bf43469de6"></a>

- `memberships_acquisition_id_not_null` · `NOT NULL acquisition_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-248ec680171fa5f4"></a>

- `memberships_pkey` · `PRIMARY KEY (preparation_id, acquisition_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-807c87317f3ff1ec"></a>

- `memberships_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES editorial.preparation_library(preparation_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)
  - 0..many children to 1 parent · [`table:editorial.preparation_library`](editorial.md#obj-7ea6dcb3e788dc48)

<a id="obj-f213831435345d46"></a>

- `memberships_preparation_id_not_null` · `NOT NULL preparation_id` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-53b1e5dc459d4571"></a>

- `memberships_pkey` · `CREATE UNIQUE INDEX memberships_pkey ON evidence_archive.memberships USING btree (preparation_id, acquisition_id)` · [130_object_archive](../../../deploy/130_object_archive.sql)

<a id="obj-9281892a1a99abef"></a>

### table `evidence_archive.registry_events`

**internal** · routine:evidence_archive.registry_event() writes this object (inferred)

[133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always |
| `kind` | `text` | no |  |
| `payload` | `jsonb` | no |  |
| `nonce` | `uuid` | no |  |

<a id="obj-61be970a2ebde67f"></a>

- `registry_events_event_id_not_null` · `NOT NULL event_id` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-affb76cb564f377b"></a>

- `registry_events_kind_not_null` · `NOT NULL kind` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-05940d72d355fdbe"></a>

- `registry_events_nonce_fkey` · `FOREIGN KEY (nonce) REFERENCES evidence_archive.registry_fences(nonce)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.registry_fences`](evidence_archive.md#obj-0811566c7b779adb)

<a id="obj-a6a26670f743ef16"></a>

- `registry_events_nonce_not_null` · `NOT NULL nonce` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-9711377d37dc3109"></a>

- `registry_events_payload_not_null` · `NOT NULL payload` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-e2db164651732dfb"></a>

- `registry_events_pkey` · `PRIMARY KEY (event_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-e180b7451f5e6e3c"></a>

- `registry_events_pkey` · `CREATE UNIQUE INDEX registry_events_pkey ON evidence_archive.registry_events USING btree (event_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-0811566c7b779adb"></a>

### table `evidence_archive.registry_fences`

**active** · importer-dev write `sync/archive_backup.py:82`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `nonce` | `uuid` | no |  |
| `transaction_id` | `xid8` | no |  |
| `acknowledged` | `boolean` | no | false |

<a id="obj-9a7de0f17616e94f"></a>

- `registry_fences_acknowledged_not_null` · `NOT NULL acknowledged` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-309dbf93a1e86803"></a>

- `registry_fences_nonce_not_null` · `NOT NULL nonce` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-7839b1a803882882"></a>

- `registry_fences_pkey` · `PRIMARY KEY (nonce)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-f1095fab50a30ba9"></a>

- `registry_fences_transaction_id_key` · `UNIQUE (transaction_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-46619f795ffae6e4"></a>

- `registry_fences_transaction_id_not_null` · `NOT NULL transaction_id` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-e2e273c09365f37d"></a>

- `registry_fences_pkey` · `CREATE UNIQUE INDEX registry_fences_pkey ON evidence_archive.registry_fences USING btree (nonce)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-d67ee52b83c23f11"></a>

- `registry_fences_transaction_id_key` · `CREATE UNIQUE INDEX registry_fences_transaction_id_key ON evidence_archive.registry_fences USING btree (transaction_id)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-fbee8c0fd896c53b"></a>

### table `evidence_archive.restore_gate`

**active** · importer-dev write `sync/archive_backup.py:68`

[133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `singleton` | `boolean` | no | true |
| `restoring` | `boolean` | no | false |
| `opened` | `boolean` | no | false |
| `registry_digest` | `text` | yes |  |

<a id="obj-ef1453f912389681"></a>

- `restore_gate_opened_not_null` · `NOT NULL opened` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-6969104dc44fdf8c"></a>

- `restore_gate_pkey` · `PRIMARY KEY (singleton)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-4b6f93bb91315cdb"></a>

- `restore_gate_registry_digest_check` · `CHECK ((registry_digest ~ '^[0-9a-f]{64}$'::text))` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-55abfac456402ff6"></a>

- `restore_gate_restoring_not_null` · `NOT NULL restoring` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-dc46972993bb35c1"></a>

- `restore_gate_singleton_check` · `CHECK (singleton)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-377c087f9b889cec"></a>

- `restore_gate_singleton_not_null` · `NOT NULL singleton` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-57be2950dd0452bc"></a>

- `restore_gate_pkey` · `CREATE UNIQUE INDEX restore_gate_pkey ON evidence_archive.restore_gate USING btree (singleton)` · [133_archive_backups](../../../deploy/133_archive_backups.sql)

<a id="obj-46ac103a821bf99f"></a>

### table `evidence_archive.suppressions`

**active** · importer-dev write `sync/archive_backup.py:111`

[132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `acquisition_id` | `uuid` | no |  |
| `recorded_at` | `timestamp with time zone` | no | clock_timestamp() |
| `reason` | `text` | no |  |
| `secondary_receipt` | `text` | yes |  |

<a id="obj-6352d2b6640ec040"></a>

- `suppressions_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES evidence_archive.acquisitions(acquisition_id)` · [132_archive_retention](../../../deploy/132_archive_retention.sql)
  - 0..1 children to 1 parent · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7)

<a id="obj-6060dd0379b6acab"></a>

- `suppressions_acquisition_id_not_null` · `NOT NULL acquisition_id` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-6c88d2b145fd54df"></a>

- `suppressions_pkey` · `PRIMARY KEY (acquisition_id)` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-cd93d72e5e35d8cf"></a>

- `suppressions_reason_check` · `CHECK (((length(reason) >= 1) AND (length(reason) <= 512)))` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-fbf6b34c1d83ad29"></a>

- `suppressions_reason_not_null` · `NOT NULL reason` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-0ce0c4961d8befa8"></a>

- `suppressions_recorded_at_not_null` · `NOT NULL recorded_at` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-9783ec27f11fa18f"></a>

- `suppressions_secondary_receipt_check` · `CHECK (((secondary_receipt IS NULL) OR ((length(secondary_receipt) >= 1) AND (length(secondary_receipt) <= 512))))` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-94e850114c4d4a2f"></a>

- `suppressions_pkey` · `CREATE UNIQUE INDEX suppressions_pkey ON evidence_archive.suppressions USING btree (acquisition_id)` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-1e072de899fd1494"></a>

- `archive_suppression` · `CREATE TRIGGER archive_suppression AFTER INSERT ON evidence_archive.suppressions FOR EACH ROW EXECUTE FUNCTION evidence_archive.registry_event()` · [133_archive_backups](../../../deploy/133_archive_backups.sql)
  - [`routine:evidence_archive.registry_event()`](evidence_archive.md#obj-f70625af6c216cf7)

<a id="obj-4c67584ff0d0a428"></a>

### table `evidence_archive.uses`

**internal** · routine:evidence_archive.finish_write(uuid,jsonb,jsonb) writes this object (inferred)

[132_archive_retention](../../../deploy/132_archive_retention.sql) → [133_archive_backups](../../../deploy/133_archive_backups.sql)

Owner `OWNER` · No additional grants

| Column | Type | Nulls | Expression or identity |
| --- | --- | --- | --- |
| `acquisition_id` | `uuid` | no |  |
| `kind` | `text` | no |  |
| `reference` | `text` | no |  |
| `started_at` | `timestamp with time zone` | no | clock_timestamp() |
| `released_at` | `timestamp with time zone` | yes |  |

<a id="obj-260a3ad861b4d16e"></a>

- `uses_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES evidence_archive.acquisitions(acquisition_id)` · [132_archive_retention](../../../deploy/132_archive_retention.sql)
  - 0..many children to 1 parent · [`table:evidence_archive.acquisitions`](evidence_archive.md#obj-e791b2ff4ce074c7)

<a id="obj-eb33dec8a6905760"></a>

- `uses_acquisition_id_not_null` · `NOT NULL acquisition_id` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-d348f1001d8fa1c3"></a>

- `uses_check` · `CHECK ((released_at >= started_at))` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-82fb55d1e800361d"></a>

- `uses_kind_check` · `CHECK ((kind = ANY (ARRAY['decision'::text, 'citation'::text, 'conflict'::text, 'derivation'::text, 'publication'::text, 'operation'::text, 'hold'::text])))` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-35760cfe8a4602fd"></a>

- `uses_kind_not_null` · `NOT NULL kind` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-f7a5f7f48ac5af94"></a>

- `uses_pkey` · `PRIMARY KEY (acquisition_id, kind, reference)` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-1486b03779d08257"></a>

- `uses_reference_check` · `CHECK (((length(reference) >= 1) AND (length(reference) <= 512)))` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-41d5f3a4ca6ab15e"></a>

- `uses_reference_not_null` · `NOT NULL reference` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-a449ba1cff5e7451"></a>

- `uses_started_at_not_null` · `NOT NULL started_at` · [132_archive_retention](../../../deploy/132_archive_retention.sql)

<a id="obj-04fe7e5ecb9658b6"></a>

- `uses_pkey` · `CREATE UNIQUE INDEX uses_pkey ON evidence_archive.uses USING btree (acquisition_id, kind, reference)` · [132_archive_retention](../../../deploy/132_archive_retention.sql)
