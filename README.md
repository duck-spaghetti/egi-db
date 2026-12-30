# EGI database

[Italiano](README.it.md) · [Open the documentation](docs/README.md)

EGI keeps source evidence, private preparation, catalogue decisions and
public releases in PostgreSQL/PostGIS. The same database serves exact
scheduled transport editions. Sqitch project `egi_catalogue` installs
12 schemas through 15 ordered changes on an **empty target**.

An importer can prepare source material. Community reviewers choose
what a catalogue adopts and publishes. Map and public Community read
the same active selection with current restrictions applied. Timetable
selection stays with the importer and app manifests and calendars.

## Explore

Open `docs/` directly as an Obsidian vault. No plugins or database access
are needed to follow the model.

- [Follow one help desk through two catalogues](docs/workflows/journey.md)
- [Understand the architecture](docs/architecture.md) and [vocabulary](GLOSSARY.md)
- [Find a table, view or function](docs/database/inventory/README.md)
- [Read roles](docs/roles.md), [SQL contracts](docs/contracts/README.md) and [consumer scenarios](docs/transition/scenarios.md)
- [Edit a SQL module and try a function without rebuilding the database](docs/sql-modules.md)
- [Build and test](docs/development.md), [recover](docs/operations/structural-recovery.md) or [contribute](docs/contributing.md)

## Compatibility

This branch defines the provider contract for new adapters. The app and
importer must switch together after integrated acceptance. Keep the
[previous 93-change project](docs/history.md) and its registry on their
existing database. No in-place upgrade or automatic data conversion is
provided. See [the transition](docs/transition/decisions.md) and
[local operating rules](AGENTS.md).
