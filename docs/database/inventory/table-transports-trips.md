# transports.trips

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

One exported GTFS trip including trips with no departures, for realtime direction lookup.

**table** · internal · `003_transports`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Sealed editions survive manifest rollback. There is no automatic SQL pruning.

Return complete timetable rows through an exact feed and version. Keep loader handles private.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_key` | `uuid` | no |  | Internal edition key. The public identity is feed and version. |
| `trip_id` | `text` | no |  | Opaque journey key used by realtime predictions. |
| `pattern` | `integer` | no |  | Positive code local to this edition. Replays may renumber patterns consistently. |
| `route_id` | `text` | no |  | Immutable copy of the exact pattern route_id supplied by the feed. |
| `direction_id` | `text` | no |  | Immutable copy of the exact pattern direction_id supplied by the feed. |
| `headsign` | `text` | no |  | Immutable copy of the exact pattern headsign supplied by the feed. |

## Keys and rules

- `trips_pkey` · `PRIMARY KEY (version_key, trip_id)`
- `trips_trip_id_check` · `CHECK ((trip_id <> ''::text))`
- `trips_version_key_pattern_fkey` · `FOREIGN KEY (version_key, pattern) REFERENCES transports.patterns(version_key, pattern)`
  - 0..many children to 1 parent · [`table:transports.patterns`](table-transports-patterns.md)
- `trips_by_pattern` · `CREATE INDEX trips_by_pattern ON transports.trips USING btree (version_key, pattern)`
- `trips_pkey` · `CREATE UNIQUE INDEX trips_pkey ON transports.trips USING btree (version_key, trip_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:api.transport_trip_patterns(text,text,text[])`](routine-api-transport-trip-patterns-eaca4d6c19.md)
- Write · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)

## Connections

- Target of reads (inferred) · [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md), [`routine:api.transport_trip_patterns(text,text,text[])`](routine-api-transport-trip-patterns-eaca4d6c19.md), [`routine:transports.same_export(uuid,uuid)`](routine-transports-same-export-f9901c6c53.md)
- Target of writes (inferred) · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
