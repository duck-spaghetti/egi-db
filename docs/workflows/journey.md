# One help desk in North and South

[Home](../README.md) · [Architecture](../architecture.md) · [Glossary](../glossary.md) · [Navigation exercises](navigation.md)

Two catalogues select the same help desk. At 10 a.m. on Monday the
desk is open. When a new guide says Tuesday, which visitor sees a change?
Follow the identities below. A1 and A2 are successive versions of the
same item. R is a listing local to North.

```mermaid
flowchart TD
    A1[Guide A1 Monday] --> N[North]
    A1 --> S[South]
    B1[Guide B1 Monday] --> N
    N --> R[Reconciled listing R]
    A2[Guide A2 Tuesday] --> Q[Review in North]
    R --> Q
    Q --> T[New North release]
    S --> M[Original South release]
```

Each arrow represents a selection or a review input. The public answer
comes from one active release, even while the next selection is in review.

## 1. Receive a document

A source supplies a guide with the name Help Desk, a telephone contact
and Monday hours from 09:00 to 12:00 in `Europe/Rome`. The importer
commits an [intent](../contracts/sources.md), stores and rechecks the
bytes and commits the acquisition receipt. A failure at this point can
be retried by request key. There is still no public service.

## 2. Create and select a preparation

A staff member can create [preparation A](../domains/preparation.md)
while it is empty. The importer links the exact acquisition, runs a
versioned recipe and records the evidence. It stages the source batch
and confirms the returned token. A1 becomes a
[typed revision](../domains/cards.md). The preparation freezes a selection
containing A1. The source item and its version have different IDs.

North adopts A1. South independently adopts A1 under explicit, scoped
automation. Each approves and activates its own release. At this point
both show Monday. Sharing the preparation transfers no public decisions.

## 3. Reconcile a second description

North adds preparation B. The [comparison](../contracts/catalogue.md)
finds another description of this desk. A moderator confirms that A1
and B1 refer to one service and creates **R**. The name comes from A1,
the hours from B1 and the entrance directions are an authored correction.
Both original descriptions remain available to authorized staff.

North publishes R. A previous identifier can resolve through a catalogue
alias. South still has its original simple listing. Neither catalogue can
resolve the other's private identifiers.

## 4. Handle a changed source

A2 now says Tuesday. A [report](../contracts/moderation.md) opens in
North because R has independent field choices. The released Monday
schedule remains visible. The moderator checks both exact passages,
records a conflict with B1, chooses Tuesday and installs the reviewed
selection. A new [activation](../contracts/publication.md) changes the
public answer. Saving the preparation alone could not do that.

C now describes the same desk. It becomes a third supporting item for R.
After inspection, detaching B retains R with its remaining evidence.
D has a similar name but is in another building. The reviewer records
a distinct decision against A and C. The next North release contains R
and D. Each unchanged decision can be reused for its exact inputs.

## 5. Restore the earlier edition

The editor protects the telephone number in North and chooses the older
edition containing R on Monday. Restoration freezes a **new** candidate,
requires a review and switches the public selector. Current restrictions
still apply. [Map and public Community](../contracts/readers.md) now
return one open desk on Monday without the protected number. South's
release identifier, sequence, hours and permitted contact are unchanged.

| Moment | North | South |
| --- | --- | --- |
| A1 published | One simple listing, Monday | One simple listing, Monday |
| A1 and B1 reconciled | R, Monday | Unchanged |
| A2 received | R, Monday, with a pending review | Unchanged |
| New hours activated | R, Tuesday | Unchanged |
| C accepted, B detached and D distinguished | R and D after approval | Unchanged |
| Earlier content republished | R, Monday, contact hidden | Original Monday release |

The provider runs this path as `12-journey.sql`. See [C3, C4 and M1](../transition/scenarios.md)
for the related evidence, [the role matrix](../roles.md) for access and
[the domain map](../architecture.md) to start again.
