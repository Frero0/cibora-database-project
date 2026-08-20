# Cibora Database Project

[![Database tests](https://github.com/Frero0/cibora-database-project/actions/workflows/tests.yml/badge.svg)](https://github.com/Frero0/cibora-database-project/actions/workflows/tests.yml)

Progetto universitario per il corso di **Basi di Dati**: progettazione e implementazione di Cibora, una piattaforma di food delivery. Ho ripulito il lavoro con l’idea di trattarlo come un piccolo sistema vero: schema leggibile, dati coerenti, vincoli attivi e test che provano anche i casi che **devono fallire**.

> Il materiale originale descrive Cibora, una piattaforma di food delivery. Questo repository conserva il dominio e le scelte didattiche utili, ma corregge il DDL/DML non eseguibile e usa SQLite per offrire una demo locale senza configurazione.

## Cosa contiene

```text
.
├── sql/
│   ├── 01_schema.sql       # tabelle, viste, trigger e vincoli
│   ├── 02_seed.sql         # dataset dimostrativo coerente
│   ├── 03_queries.sql      # le 6 interrogazioni finali
│   └── 04_operations.sql   # update, cancellazione logica e cascade
├── tests/
│   └── test_database.py    # test con la sola libreria standard
├── docs/
│   ├── analisi-esercizi.md # lettura critica fase per fase
│   └── presentation/
│       └── cibora-project-presentation.pdf # esposizione completa
├── .github/workflows/
│   └── tests.yml           # test automatici su GitHub Actions
├── Makefile
└── README.md
```

Nessun database generato è versionato: `cibora.db` nasce localmente e resta ignorato da Git.

## Presentazione del progetto

La [presentazione completa](docs/presentation/cibora-project-presentation.pdf) ripercorre il lavoro svolto per il corso: requisiti, glossario, schema E-R, business rule, tavole dei volumi e delle operazioni, analisi delle ridondanze, ristrutturazione, schema relazionale e implementazione SQL.

Il PDF conserva l’elaborato accademico originale; gli script presenti nel repository sono invece la versione corretta ed eseguibile, verificata dai test automatici.

## Avvio rapido

Servono `sqlite3`, `python3` e `make`.

```bash
make demo
make test
```

Comandi separati:

```bash
make build   # crea cibora.db e carica i dati
make demo    # ricrea il DB, esegue query e operazioni
make test    # esegue 12 test isolati in memoria
make clean   # elimina solo il database locale generato
```

## Modello in breve

```mermaid
erDiagram
    USERS ||--|| WALLETS : possiede
    USERS ||--o{ PAYMENT_METHODS : usa
    USERS ||--o{ ORDERS : effettua
    RESTAURANTS ||--o{ ORDERS : riceve
    RESTAURANTS ||--o{ DISHES : propone
    RESTAURANTS ||--o{ DISH_LISTS : organizza
    DISH_LISTS }o--o{ DISHES : contiene
    ORDERS ||--|{ ORDER_ITEMS : include
    ORDERS ||--o| DELIVERIES : assegna
    RIDERS ||--o{ DELIVERIES : consegna
    VEHICLES ||--o{ RIDERS : viene_usato_da
    ORDERS ||--o| RESTAURANT_REVIEWS : genera
    DELIVERIES ||--o| RIDER_REVIEWS : genera
```

Le scelte centrali sono intenzionali:

- l’email identifica l’utente, evitando l’ambiguità tra nome ed email del progetto originale;
- il totale dell’ordine non viene duplicato nelle prestazioni del rider;
- le valutazioni medie e le prestazioni sono viste derivate;
- le chiavi esterne sono attive in ogni script;
- trigger e `CHECK` trasformano le business rule verificabili in vincoli reali.

## Le sei query

`sql/03_queries.sql` risponde alle richieste finali del progetto:

1. ordini di un utente con totale;
2. ristorante con media recensioni più alta;
3. numero di ordini per giudizio positivo, neutro o negativo;
4. numero di piatti in ogni lista;
5. rider con più consegne e tempo medio;
6. tipo di mezzo più usato.

Esempi di risultato sul seed:

```text
ristorante migliore: Pizza al Taglio | 5.0 | 1 recensione
rider più attivo:    R-001           | 2 consegne | 28.5 minuti
mezzo più usato:     electric_bicycle| 2 rider
```

## Vincoli dimostrati

La suite non controlla soltanto che il “percorso felice” funzioni. Verifica anche che il database rifiuti:

- telefoni non composti da dieci cifre;
- saldi negativi;
- monopattini senza autonomia;
- cancellazioni successive all’assegnazione a un rider;
- recensioni scritte prima della consegna.

Controlla inoltre integrità referenziale, cancellazioni in cascata e risultati delle viste.

## Analisi dell’elaborato originale

La relazione segue la traccia completa: requisiti, glossario, E-R, regole aziendali, volumi, operazioni, ridondanze, ristrutturazione, schema relazionale e implementazione. Il punto debole è il passaggio tra modello e SQL.

Eseguendo il file originale con le chiavi esterne abilitate, il caricamento si interrompe così:

```text
Parse error near line 267: foreign key mismatch - "Rider" referencing "Utente"
```

Con i vincoli disattivati arriva alle query, ma fallisce nel calcolo della media:

```text
no such column: valutazione
```

La spiegazione completa, esercizio per esercizio, è in [docs/analisi-esercizi.md](docs/analisi-esercizi.md).

## Scelte e limiti

SQLite rende il progetto immediatamente riproducibile. Per una versione di produzione con i volumi ipotizzati nella relazione sceglierei PostgreSQL, aggiungerei migrazioni, coordinate geografiche con PostGIS, indici misurati su query reali e job periodici per Top Partner e classifiche.

Le password del seed sono segnaposto e non credenziali reali. In un’applicazione andrebbero prodotte da un algoritmo di hashing dedicato e mai inserite in SQL in chiaro.

---

Progettato da Federico Santorsola e rivisto con cura per essere eseguito, letto e discusso.
