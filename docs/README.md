# EGI · PostgreSQL and PostGIS

## Percorso italiano

Apri questa cartella come vault. Per capire chi possiede i dati parti
dall’[architettura](architecture.it.md) e dal [glossario](glossary.md).
Per seguire un caso pratico apri [il percorso guidato](workflows/journey.md).
Per trovare un permesso apri i [ruoli](roles.md). Per orientarti nel
repository consulta la [mappa delle cartelle e dei change](repository.md).
Per modificare una funzione consulta la [guida ai moduli SQL](sql-modules.md).
Le definizioni tecniche sono in inglese. I collegamenti nella tabella
portano dal dominio al contratto e poi alle singole colonne e funzioni.

## English navigation

Start with the [architecture](architecture.md) and [glossary](glossary.md).
Follow the [worked example](workflows/journey.md) from an observation to
a public release. The domain notes explain ownership and invariants.
Find the [role matrix](roles.md) and [repository map](repository.md)
for access, installation order and ownership. The SQL and database
indexes describe the installed contract on this branch.
Use the [module guide](sql-modules.md) to test and deliver a function edit.

| Percorso · Topic | Modello · Explanation | Riferimento · Reference |
| --- | --- | --- |
| Accessi · Identity and grants | [access](domains/access.md) | [Sessions](contracts/access.md) |
| Confine SQL · SQL boundary | [api](domains/api.md) | [Operations](contracts/README.md) |
| Orari · Timetables | [transports](domains/transports.md) | [Exact editions](contracts/transports.md) |
| Documenti · Originals | [sources](domains/sources.md) | [Receipts and retention](contracts/sources.md) |
| Indirizzi · Addresses | [geo](domains/geo.md) | [Reference builds](contracts/references.md) |
| Vocabolari · Vocabularies | [taxonomy](domains/taxonomy.md) | [Releases](contracts/references.md) |
| Lingue · Wording | [i18n](domains/i18n.md) | [Translations](contracts/references.md) |
| Schede · Service descriptions | [cards](domains/cards.md) | [Payload and hours](contracts/cards.md) |
| Preparazioni · Private work | [preparation](domains/preparation.md) | [Versioned sync](contracts/preparation.md) |
| Interpretazione · AI jobs | [ai](domains/ai.md) | [Leases and budget](contracts/ai.md) |
| Cataloghi · Selections | [catalogue](domains/catalogue.md) | [Reconciliation](contracts/catalogue.md) |
| Scambio · Exchange | [hsds](domains/hsds.md) | [Read-only projections](contracts/readers.md) |

## Guide operative · How to

- [Build and test](development.md) · [Recovery](operations/structural-recovery.md)
- [Read the dictionary](database/README.md) · [Find an object](database/inventory/README.md)
- [Repository conventions](contributing.md) · [Transition from the old installation](transition/decisions.md)
- [Five reading exercises](workflows/navigation.md) · [Consumer scenarios](transition/scenarios.md)
- [Design decisions](adr/decisions.md) · [Storage changes](transition/storage.md)
- [Maintaining the vault](documentation-map.md) · [Earlier installations](history.md)
- [Recover a trial catalogue](transition/trial-catalogues.md) · [Verification and scale](verification.md)

The examples use fictitious data. No reader needs an external repository,
an SQL shell or a plugin to follow these notes.
