# Architettura del database

[English](architecture.md) · [Guida agli schemi](database/README.md) · [Contratti SQL](contracts/README.md)

PostgreSQL/PostGIS conserva i dati canonici di EGI. L’importer acquisisce e
trasforma le fonti. L’applicazione gestisce Community, Map e i processi in
background. SQL controlla accessi, revisioni e pubblicazione. Le frecce indicano
passaggi possibili. Ogni scrittura richiede un’autorizzazione specifica.

```mermaid
flowchart TD
    I["Importer"] --> E["Evidenze delle fonti"]
    E --> W["Bozze canoniche"]
    C["Preparazione privata"] -->|invio e accettazione| W
    W -->|revisione e pubblicazione| P["Versioni pubblicate"]
    P --> D["Elenco pubblico"]
    P --> M["Map con accesso riservato"]
    W --> M
    L["Community autonoma"] --> R["Rilasci locali"]
```

## Uno sportello cambia orario

1. [L’importer](database/service-lifecycle.md) registra l’apertura di martedì.
   Un redattore salva la revisione 8. Il pubblico vede ancora lunedì nella
   revisione 7 finché chi ha i permessi pubblica la revisione approvata.
   Ripristinare un contenuto precedente crea una nuova bozza.
2. [Community](database/community.md) può anche inviare una scheda privata
   da accettare esplicitamente come bozza. Chi gestisce Community autonoma può
   rilasciare un catalogo locale. Non risulta un trasferimento automatico tra i due percorsi.
3. [Map](database/map.md) può già mostrare martedì nell’anteprima di una
   preparazione radice, mentre l’elenco pubblico indica lunedì. Le letture
   riservate richiedono una sessione verificata e una vista coerente dei dati.
   Filtrando i servizi pubblicati per preparazione, si vede lunedì solo se
   quella preparazione ha contribuito a una pubblicazione dello sportello.

## Evoluzione e compatibilità

Il [progetto iniziale](archive/initial-database/README.md) prevedeva un luogo.
Oggi un servizio può avere [zero o più sedi](contracts/preparation-sites.md),
senza una sede principale. I luoghi hanno revisioni indipendenti. Uno stesso
indirizzo non unifica servizi diversi. I formati precedenti restano leggibili.

[Sqitch](development.md) gestisce la struttura separatamente dal caricamento e
dalla pubblicazione. Le [installazioni esistenti](operations/structural-recovery.md)
vanno verificate singolarmente. La [proposta di semplificazione](design/database-redesign.md)
e il futuro dominio dei trasporti attendono una decisione. La pubblicazione
M2b resta in pausa. L’[ADR 0001](adr/0001-canonical-database-and-offline-distribution.md)
prevede una futura distribuzione SQLite in sola lettura.
[L’implementazione degli esportatori e la verifica di conformità HSDS](contracts/directory.md#approved-directory-and-future-exports)
restano attività separate.
