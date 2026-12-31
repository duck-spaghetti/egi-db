# Keep transport versions independent from publication

Accepted for `003_transports`. The importer already retains a versioned
network, calendar and two file pointers per feed. Repeating the selection
inside PostgreSQL would create two selectors that could diverge at midnight
or after a failed promotion. Store the exact pair, validated minute groups
and all exported trip mappings. Commit before changing either pointer.

Copy route, direction and destination from the edition's immutable
pattern during ingestion. This uses additional storage. It lets a
single-stop lookup use the departure index directly without hashing
all directions. Callers must supply the pair on every lookup and preserve
the same scope for realtime joins and caches.

[Timetable contract](../contracts/transports.md) · [Decisions](decisions.md)
