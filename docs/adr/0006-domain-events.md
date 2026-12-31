# Keep events with their domain

Boundary from M2.3, implemented in the baseline. Each domain records its own actions and exposes
authorized history through a joint administrative projection. Explicit
moderation decisions and catalogue invalidation replace operational
dependence on a general audit log. This requires migrating both importer
reads and the directory's supplement and snapshot checks.

See [the consumer transition](../transition/decisions.md).

[All decisions](decisions.md) · [Home](../README.md)
