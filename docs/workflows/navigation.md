# Five ways to find an answer

[Home](../README.md) · [Guided example](journey.md) · [Role matrix](../roles.md)

Use the links below as a reading exercise in Obsidian. All required
answers are in the vault. Each reference page has a route back to its
domain and the home note.

## A schedule changed

Follow [North and South](journey.md), [preparation](../domains/preparation.md),
[adoption](../contracts/catalogue.md) and [publication](../contracts/publication.md).
A new source value opens a review for an autonomous listing. A reader sees
the earlier schedule until the new selection is reviewed and activated.
For a transit timetable follow [transports](../domains/transports.md) to
[exact editions](../contracts/transports.md). Its selector lives in the
manifest and service calendar.

## Two sources describe one service

Open [catalogue](../domains/catalogue.md) and
[resolution decisions](../database/inventory/table-catalogue-resolution-decisions.md).
Resolve the compared members inside one catalogue. Keep original input
identities. Support on R can change while its editorial ID stays stable.
[Field decisions](../database/inventory/table-cards-value-decisions.md)
distinguish an authored correction from an attributed source value.

## Who can read a protected field?

Start with [roles](../roles.md), then [contact protection](../contracts/publication.md)
and [projections](../contracts/readers.md). A protected phone is withheld
from public, historical, restored and private trial projections. A grant
to moderate does not lift that decision. An authorized private author can
still work on the underlying source. Reading evidence requires its own
grants. A submitter's contact is a different field. It needs moderation
and evidence rights and expires after 90 days. Check the
[private report record](../database/inventory/table-catalogue-submissions.md).

## Restore a release

From [recovery](../operations/structural-recovery.md) follow
[publication](../contracts/publication.md) to [activations](../database/inventory/table-catalogue-activations.md).
Freeze the earlier selection as a new candidate, review, then activate
against the expected current head. Enforce today's restrictions. A database
restore has a separate recovery gate and does not publish an edition.

## The selected feed is missing

Follow [transports](../domains/transports.md) to
[the contract](../contracts/transports.md) and
[versions](../database/inventory/table-transports-versions.md). Zero metadata
rows or SQLSTATE `P0002` on a data lookup means the requested edition is
absent or unfinished. A known edition may have zero matching departures.
Restore the capture for that pair or roll back both file pointers under
the importer's lock. Preserve the other feed and the previous editions.
