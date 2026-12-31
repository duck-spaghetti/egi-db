# Archive storage contracts

The existing [object archive](object-archive.md) defines immutable content,
retention and regional backup. The additive [flow contract](archive-flows.md)
defines acquisition, extraction, workspace authorization and recovery in
changes 134–139. Legacy interfaces remain available.

Consumers must resolve scope and authorization before opening storage. Commit
intent before I/O, verify bytes, then finalize under current authority. Retry
uses the retained acquisition. Only explicit extraction references select a
derivative. Registry v2 carries workspace policy through recovery.
