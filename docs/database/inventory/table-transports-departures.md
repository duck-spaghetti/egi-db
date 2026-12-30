# transports.departures

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

One sorted boarding list for an edition, stop, pattern and service day identifier.

**table** · internal · `003_transports`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Sealed editions survive manifest rollback. There is no automatic SQL pruning.

Return complete timetable rows through an exact feed and version. Keep loader handles private.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_key` | `uuid` | no |  | Internal edition key. The public identity is feed and version. |
| `stop_id` | `text` | no |  | Opaque GTFS stop code. Preserve case and leading zeroes. |
| `pattern` | `integer` | no |  | Positive code local to this edition. Replays may renumber patterns consistently. |
| `service_id` | `text` | no |  | Opaque calendar key resolved by the network manifest. |
| `route_id` | `text` | no |  | Immutable copy of the exact pattern route_id supplied by the feed. |
| `direction_id` | `text` | no |  | Immutable copy of the exact pattern direction_id supplied by the feed. |
| `headsign` | `text` | no |  | Immutable copy of the exact pattern headsign supplied by the feed. |
| `minutes` | `integer[]` | no |  | Distinct GTFS service-day minutes from midnight inclusive, 0 to 2879. No calendar filtering. |

## Keys and rules

- `departures_minutes_check` · `CHECK (transports.sorted_minutes(minutes))`
- `departures_pkey` · `PRIMARY KEY (version_key, stop_id, pattern, service_id)`
- `departures_service_id_check` · `CHECK ((service_id <> ''::text))`
- `departures_stop_id_check` · `CHECK ((stop_id <> ''::text))`
- `departures_version_key_pattern_fkey` · `FOREIGN KEY (version_key, pattern) REFERENCES transports.patterns(version_key, pattern)`
  - 0..many children to 1 parent · [`table:transports.patterns`](table-transports-patterns.md)
- `departures_by_pattern` · `CREATE INDEX departures_by_pattern ON transports.departures USING btree (version_key, pattern)`
- `departures_by_stop` · `CREATE INDEX departures_by_stop ON transports.departures USING btree (version_key, stop_id)`
- `departures_pkey` · `CREATE UNIQUE INDEX departures_pkey ON transports.departures USING btree (version_key, stop_id, pattern, service_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.transport_departures(text,text,text[],text[])`](routine-api-transport-departures-818cf6f693.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
- Write · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)

## Connections

- Target of reads (inferred) · [`routine:api.transport_departures(text,text,text[],text[])`](routine-api-transport-departures-818cf6f693.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:transports.same_export(uuid,uuid)`](routine-transports-same-export-f9901c6c53.md)
- Target of writes (inferred) · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
