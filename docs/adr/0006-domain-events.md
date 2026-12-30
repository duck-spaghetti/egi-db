# Keep events with their domain

Accepted M2.3 boundary. Each domain records its own actions and exposes
authorized history through a joint administrative projection. Explicit
moderation decisions and catalogue invalidation replace operational
dependence on a general audit log. This requires migrating both importer
reads and the directory's supplement and snapshot checks.

See [the consumer transition](../design/schema-transition.md#replacing-audit-safely).
