# When may a suggestion be sent or used?

[Home](../README.md) · [SQL contract](../contracts/ai.md) · [Dictionary](../database/inventory/inventory-ai.md)

A [job](../database/inventory/table-ai-jobs.md) is a request to interpret
one verified passage of an authorized preparation. The operator owns model
limits. The worker owns an expiring lease. An editor decides which suggested
values to keep.

```mermaid
erDiagram
    CONFIGURATION ||--o{ JOB : bounds
    ASSERTION ||--o{ JOB : supplies
    JOB ||--|{ REQUEST : deduplicates
    JOB ||--o| BUDGET_RESERVATION : reserves
    BUDGET_PERIOD ||--o{ BUDGET_RESERVATION : caps
    BUDGET_RESERVATION ||--o| CHARGE : settles
    JOB ||--o{ PROPOSAL : suggests
```

The original must be attested public, allowed for AI and admitted.
The requester needs current [source](sources.md) and [preparation](preparation.md)
permissions. The database redacts phone-like spans, emails and known
private contacts before claim. No network request or provider credential
belongs here.

For example, the worker may receive a lease while access is valid.
If an administrator revokes the grant before dispatch, it cannot reserve
or send. A cancellation after dispatch can still incur an actual charge.
Only a selected result creates held work. Never publish from a worker.

Unknown charges continue to occupy the original UTC month. The ledger
survives retirement of the private excerpt. See the [worker protocol](../contracts/ai.md).
