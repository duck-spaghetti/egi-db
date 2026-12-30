# EGI database

**Italiano** | [English](README.md)

Il database canonico di EGI conserva informazioni sui servizi con indicazione delle
fonti, il lavoro editoriale e la pubblicazione controllata in PostgreSQL/PostGIS.
Sqitch ne gestisce la struttura. È il componente di EGI che conserva i dati in modo
persistente; l’applicazione gestisce Map e Community, mentre l’importer si occupa
di acquisizione, trasformazione e sincronizzazione delle fonti.

## Funzioni disponibili

- Evidenze immutabili delle fonti, revisioni canoniche tipizzate e decisioni editoriali esplicite.
- Revisione, pubblicazione e ripristino controllati, con protezioni per la pubblicazione dei contatti.
- Autorizzazione di moderatori e sessioni e flussi privati di preparazione con ambito delimitato.
- Job e proposte versionati del workbench, collegamenti alle fonti, cronologia delle sedi e recupero delle versioni.
- Sedi associate ai servizi, revisione geografica e contratti del catalogo degli indirizzi di riferimento.
- Proiezioni per la directory pubblica e lettori locali del catalogo e della mappa con ambito delimitato.

Queste capacità sono presenti nel codice e hanno prerequisiti distinti di
configurazione e dati. La loro presenza non autorizza migrazioni su un ambiente
conservato, pubblicazione di dati sui servizi o avvio di un rilascio in produzione.

## Architettura in breve

Parti dalla [mappa dei domini](docs/architecture.it.md) o segui l’esempio di
uno sportello nelle guide tecniche in inglese.

- [Come si pubblica un orario importato?](docs/database/service-lifecycle.md)
- [Quale dei due percorsi Community sto usando?](docs/database/community.md)
- [Quali query usa Map e quale versione mostra?](docs/database/map.md)
- [Cerca una tabella, una vista o una funzione](docs/database/inventory/objects.md)

## Per approfondire

- [M2.4 · Proposta di baseline Sqitch e contratto trasporti](docs/design/baseline-plan.md)
- [M2.3 · Progetto degli undici schemi](docs/design/schema-design.md)
- [Inventario del database e utilizzo da parte delle applicazioni](docs/database/README.md)
- [Glossario](GLOSSARY.md)
- [Catalogo dei contratti](docs/contracts/README.md)
- [Sviluppo e verifica](docs/development.md), [convenzioni per contribuire](docs/contributing.md)
- [Ripristino strutturale e sicurezza degli ambienti](docs/operations/structural-recovery.md)
- [Mappa della documentazione e storico conservato](docs/documentation-map.md)
- [Istruzioni per gli agenti](AGENTS.md)

## Limiti

Distribuzione dello schema, caricamento delle fonti, accettazione delle bozze,
conformità HSDS e pubblicazione sono fasi separate. Una futura distribuzione SQLite
conterrà dati derivati in sola lettura, senza diventare un secondo database autorevole.
I piani rivisti per tassonomia e normalizzazione delle fonti non sostituiscono i
contratti SQL attuali per il solo fatto di essere documentati. M2b resta in pausa;
la verifica della capacità su 10.000 schede resta rinviata. I controlli storici
mantengono i limiti delle revisioni sorgenti, dei dati di prova e degli ambienti originali.
