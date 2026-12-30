# transports.versions

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

One captured feed edition. Totals declared at begin become verified counts on successful finish.

**table** · internal · `003_transports`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Never commit a staging row. Keep sealed editions available for manifest rollback and recovery.

Return complete timetable rows through an exact feed and version. Keep loader handles private.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_key` | `uuid` | no | gen_random_uuid() | Internal edition key. The public identity is feed and version. |
| `feed` | `text` | no |  | Canonical importer root identifier. |
| `version` | `text` | no |  | Importer ID consisting of the capture digest, a hyphen and the format revision. |
| `sha256` | `text` | no |  | Digest of the original Rome ZIP or compressed NeTEx capture, before conversion. |
| `manifest_format` | `text` | no |  | Exact interchange contract identifier. |
| `patterns` | `bigint` | no |  | Declared count of distinct direction and destination combinations by route. |
| `trips` | `bigint` | no |  | Number of exported trips, including trips without boardings. |
| `departure_rows` | `bigint` | no |  | Number of distinct stop, pattern and calendar groups. |
| `minute_count` | `bigint` | no |  | Total integer minutes across all departure arrays, counting elements. |
| `loaded_by` | `uuid` | no |  | Registered actor that supplied the data. |
| `origin_xid` | `xid8` | no | pg_current_xact_id() | Full transaction that owns this load handle. |
| `origin_pid` | `integer` | no | pg_backend_pid() | Backend process that began this load. |
| `started_at` | `timestamp with time zone` | no | clock_timestamp() | Instant processing began. |
| `completed_at` | `timestamp with time zone` | yes |  | Null while staging. A deferred guard prevents an unfinished commit. |

## Keys and rules

- `finish_required` · `TRIGGER DEFERRABLE INITIALLY DEFERRED`
- `versions_check` · `CHECK ((version = (sha256 &#124;&#124; '-6'::text)))`
- `versions_departure_rows_check` · `CHECK ((departure_rows >= 0))`
- `versions_feed_check` · `CHECK ((feed = ANY (ARRAY['roma_mobilita'::text, 'trenitalia'::text])))`
- `versions_loaded_by_fkey` · `FOREIGN KEY (loaded_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `versions_manifest_format_check` · `CHECK ((manifest_format = 'egi-transport/6'::text))`
- `versions_minute_count_check` · `CHECK ((minute_count >= 0))`
- `versions_patterns_check` · `CHECK ((patterns >= 0))`
- `versions_pkey` · `PRIMARY KEY (version_key)`
- `versions_sha256_check` · `CHECK ((sha256 ~ '^[0-9a-f]{64}$'::text))`
- `versions_trips_check` · `CHECK ((trips >= 0))`
- `version_identity` · `CREATE UNIQUE INDEX version_identity ON transports.versions USING btree (feed, version) WHERE (completed_at IS NOT NULL)`
- `versions_pkey` · `CREATE UNIQUE INDEX versions_pkey ON transports.versions USING btree (version_key)`
- `finish_required` · `CREATE CONSTRAINT TRIGGER finish_required AFTER INSERT ON transports.versions DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION transports.require_finish()`
  - [`routine:transports.require_finish()`](routine-transports-require-finish-5b7abe9f0a.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_departures(text,text,text[],text[])`](routine-api-transport-departures-818cf6f693.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:api.transport_trip_patterns(text,text,text[])`](routine-api-transport-trip-patterns-eaca4d6c19.md), [`routine:api.transport_version(text,text)`](routine-api-transport-version-44851407cd.md)
- Write · [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)

## Connections

- Target of mentions (inferred) · [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
- Target of reads (inferred) · [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:api.transport_version(text,text)`](routine-api-transport-version-44851407cd.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md), [`routine:transports.require_finish()`](routine-transports-require-finish-5b7abe9f0a.md)
- Target of references (catalogue) · [`constraint:transports.patterns.patterns_version_key_fkey`](table-transports-patterns.md)
- Target of writes (inferred) · [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
