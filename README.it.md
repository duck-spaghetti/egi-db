# Database EGI

[English](README.md) · [Apri la documentazione](docs/README.md)

EGI conserva fonti, preparazioni private, decisioni editoriali e release
pubbliche in PostgreSQL/PostGIS. Lo stesso database serve versioni precise
degli orari dei trasporti. Il progetto Sqitch `egi_catalogue` installa
12 schemi attraverso 13 change ordinati su un **database vuoto**.

L’importer prepara il materiale. I moderatori di Community decidono
cosa adottare e pubblicare nel catalogo. Map e Community pubblica
leggono la stessa selezione attiva con le protezioni correnti. Per i
trasporti la versione si sceglie con i manifest e i calendari che
gestiscono importer e app.

## Esplora

Apri `docs/` direttamente come vault di Obsidian. Per seguire il modello
basta la documentazione, senza plugin o accesso al database.

- [Segui uno sportello in due cataloghi](docs/workflows/journey.md)
- [Comprendi l’architettura](docs/architecture.it.md) e il [glossario](GLOSSARY.md)
- [Trova una tabella, una vista o una funzione](docs/database/inventory/README.md)
- [Consulta i ruoli](docs/roles.md), [i contratti SQL](docs/contracts/README.md) e [gli scenari dei consumer](docs/transition/scenarios.md)
- [Modifica un modulo SQL e prova una funzione senza ricreare il database](docs/sql-modules.md)
- [Installa e verifica](docs/development.md), [ripristina](docs/operations/structural-recovery.md) o [contribuisci](docs/contributing.md)

## Compatibilità

Il branch definisce il contratto del database per i nuovi adapter.
App e importer devono passare insieme al nuovo modello dopo la verifica
integrata. Conserva il [progetto precedente di 93 change](docs/history.md)
e il suo registro sul database esistente. La transizione non prevede
aggiornamenti sul posto o conversioni automatiche dei dati. Consulta le
[decisioni di transizione](docs/transition/decisions.md) e le
[istruzioni operative locali](AGENTS.md).
