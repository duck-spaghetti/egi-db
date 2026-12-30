# Come EGI gestisce un catalogo

[Inizio](README.md) · [English](architecture.md) · [Glossario](glossary.md) · [Mappa della repo](repository.md)

Un servizio sociale può avere due sedi, un recapito telefonico e orari
diversi in ciascuna sede. Una seconda fonte può descrivere lo stesso
servizio. EGI conserva gli originali, le differenze e la decisione
editoriale su cosa mostrare ai visitatori. Ogni catalogo decide per sé.

Una [segnalazione](contracts/visitors.md) entra nella coda privata
del catalogo. Il visitatore può seguirne lo stato con un codice.
Gli allegati restano in quarantena in sources finché un moderatore
non li ammette uno alla volta.

```mermaid
flowchart LR
    S[sources] --> P[preparation]
    P --> AI[ai]
    AI --> P
    P --> C[cards]
    C --> L[catalogue]
    G[geo] --> L
    T[taxonomy] --> L
    I[i18n] --> L
    L --> H[hsds]
    L --> Q[api]
    H --> Q
    A[access] --> Q
    R[transports] --> Q
```

Le frecce indicano come le informazioni arrivano a chi le usa.
Le applicazioni entrano attraverso [api](domains/api.md).
[Access](domains/access.md) verifica identità e permessi durante la
richiesta. Per le dipendenze di installazione segui la
[sequenza dei change](repository.md).

## Dall’acquisizione alla pubblicazione

1. **Conservare le fonti.** L’importer registra l’intenzione di scrivere,
   verifica i byte esterni e salva una ricevuta in [sources](domains/sources.md).
   Due acquisizioni dello stesso file rimangono distinguibili.
2. **Preparare il materiale.** Una [preparazione](domains/preparation.md)
   può essere vuota. Ogni elaborazione fissa ricetta, input e affermazioni.
   Una [proposta AI](domains/ai.md) richiede autorizzazione, budget e
   selezione umana. È possibile scrivere anche una scheda da zero.
3. **Descrivere il servizio.** [Cards](domains/cards.md) gestisce revisioni
   di enti, sedi, indirizzi e servizi. Nel legame fra servizio e sede si
   possono precisare informazioni locali. Un elenco vuoto esplicito
   annulla quello ereditato. Un servizio telefonico può essere senza sede.
4. **Scegliere e confrontare.** Ogni [catalogo](domains/catalogue.md)
   adotta un insieme preciso di elementi di una preparazione congelata.
   La verifica dei duplicati si svolge in quel catalogo. Una fusione
   confermata crea un’identità autonoma. Un successivo cambiamento della
   fonte apre una segnalazione. Per ogni campo un moderatore può mantenere
   il valore, scegliere un’altra fonte o scrivere una correzione.
5. **Pubblicare.** Si congelano le dipendenze, si revisiona e si attiva
   una [release](contracts/publication.md). Map e Community pubblica
   usano la stessa selezione. Anteprima, storico e prove private hanno
   permessi distinti. Le protezioni attuali valgono anche dopo un ripristino.

[Geo](domains/geo.md) conserva territori, indirizzari e posizioni approvate.
[Taxonomy](domains/taxonomy.md) gestisce classificazioni e corrispondenze
con i codici delle fonti. [I18n](domains/i18n.md) lega le traduzioni a
testi precisi. Le versioni di questi dati evolvono indipendentemente.
[HSDS](domains/hsds.md) proietta le entità selezionate con riferimenti
coerenti ed esclusioni esplicite. Il serializzatore e la certificazione
rimangono un’attività successiva.

## Tre significati di versione

| Oggetto | Identità | Cosa cambia il risultato visibile? |
| --- | --- | --- |
| Preparazione | Preparazione e versione congelata, con revisioni degli elementi | Una nuova adozione modifica il lavoro editoriale. La pubblicazione è separata. |
| Catalogo | UUID di catalogo e release | L’attivazione seleziona il contenuto. Ritiri e protezioni possono limitarlo immediatamente. |
| Trasporto | Feed e versione esatta dell’importer | L’app seleziona la versione usando manifest e calendario. SQL richiede la coppia esplicita. |

Le [partenze programmate](domains/transports.md) sono nello stesso
database PostgreSQL e hanno un ciclo indipendente. Gli orari dei servizi
sociali e il calendario dei trasporti hanno significati distinti.
Una partenza alle 25:10 appartiene ancora al giorno di servizio precedente.

## Evoluzione e compatibilità

I [moduli SQL](sql-modules.md) raggruppano le definizioni per responsabilità.
Sqitch determina l’ordine dei change e ogni change racchiude i propri moduli
in una transazione.

Il progetto Sqitch attivo è `egi_catalogue`. Si installa su un database
vuoto. L’[installazione precedente](history.md) conserva il suo registro
e i relativi consumer. Il flusso Community unificato sostituisce il vecchio
workbench e le unioni di preparazioni. L’importer prepara i dati e può
eseguire operazioni delegate esplicitamente. La pubblicazione richiede
una decisione autorizzata. Un’eventuale distribuzione offline rimane
una copia derivata in sola lettura.

Segui [Nord e Sud](workflows/journey.md) per leggere il percorso completo,
poi consulta la [matrice dei consumer](transition/scenarios.md) e
la [matrice dei ruoli](roles.md).
