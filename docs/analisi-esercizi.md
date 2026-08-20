# Analisi del progetto, esercizio per esercizio

Questa nota distingue due piani: la **consegna universitaria originale** e la **versione eseguibile del repository**. La seconda non finge che il primo SQL sia corretto: conserva il dominio Cibora, corregge il modello e rende verificabili le regole principali.

## 1. Progettazione concettuale

### 1.1 Requisiti iniziali

Il sistema descrive un servizio di food delivery con utenti, borsellino, pagamenti, premium e sconti; ristoranti, categorie, menu e Top Partner; ordini, rider, mezzi, chat, assistenza, recensioni e classifiche mensili.

La parte più interessante non è il semplice catalogo: ci sono regole temporali e operative. Un ordine può essere annullato solo prima dell’assegnazione; il rider viene scelto in base alla distanza; sopra i 10 km sono interpellati solo rider con bici elettrica; la recensione è ammessa dopo la consegna.

### 1.2 Glossario

La relazione elenca entità, attributi, identificatori e associazioni. È utile come inventario, ma presenta alcune scelte fragili: `NomeU` viene usato come identificatore anche se l’email è più stabile e già dichiarata univoca; indirizzi e stati del rider finiscono in identificatori composti; alcune entità classificatorie sono modellate come gerarchie pur rappresentando semplici valori.

Nel repository l’email identifica l’utente, gli identificatori tecnici sono usati solo dove stabilizzano davvero i riferimenti e gli stati sono vincolati con `CHECK`.

### 1.3 Requisiti rivisti

L’elaborato raggruppa i requisiti per area funzionale. La copertura è ampia, ma alcune frasi descrivono operazioni applicative come se fossero dati. Nella versione SQL abbiamo rappresentato ciò che il database può controllare direttamente; la scelta geografica del rider, per esempio, richiederebbe coordinate e una funzione di distanza e resta quindi una regola applicativa dichiarata.

### 1.4 Schema E-R e business rule

Lo schema originale modella quasi tutto il dominio, ma è molto denso e alcune cardinalità diventano difficili da seguire. Le regole testuali chiariscono i punti essenziali. Nel database pulito sono diventati vincoli concreti:

- telefono di dieci cifre e email univoca;
- saldo, prezzi, sconti e mance non negativi;
- scadenza premium successiva all’attivazione;
- autonomia obbligatoria per il monopattino;
- ordine assegnato non annullabile;
- recensione consentita solo su ordine consegnato.

## 2. Progettazione logica

### 2.1 Tavola dei volumi

La relazione stima volumi molto elevati (per esempio 50 milioni di utenti e 1,5 miliardi di ordini). Serve a ragionare sulla crescita, ma alcune cardinalità delle relazioni superano di ordini di grandezza quelle delle entità senza una motivazione esplicita. In un sistema reale queste stime guiderebbero indici, partizionamento e strategia di archiviazione; SQLite qui è scelto per riproducibilità didattica, non come motore di produzione a quella scala.

### 2.2 Tavola delle operazioni

Sono elencate registrazione, ricarica, ordini, messaggi, recensioni e aggiornamenti batch. Nella tabella originale quasi tutte le operazioni utente sono marcate `I`, anche quando sono letture; inoltre alcune voci sono duplicate. Il repository copre il nucleo con seed, sei query, operazioni di modifica e test automatici.

### 2.3 Ristrutturazione

L’analisi individua `totaleOrdine` dentro “Prestazioni rider” come ridondanza e conclude correttamente di eliminarla, anche se il testo parla contemporaneamente di risparmio di scritture e maggior numero di accessi. La versione pulita non duplica il totale nella consegna: `rider_performance` deriva numero e durata delle consegne.

Le generalizzazioni di recensione, ristorante, categoria, assistenza, classifica e pagamento vengono appiattite nella relazione. Nel repository sono appiattite solo quando la semantica resta chiara; recensioni ristorante e rider restano tabelle separate per avere chiavi esterne precise.

### 2.4 Schema ristrutturato

La seconda tavola E-R è più semplice, ma conserva collegamenti che nel DDL non sono poi tradotti in modo coerente. Il repository allinea ogni relazione a una chiave primaria o univoca realmente esistente.

### 2.5 Schema relazionale

Il passaggio al relazionale contiene i problemi che causano il fallimento del file originale:

- `Utente` ha chiave primaria `NomeU`, mentre quasi tutti i dati referenziano l’email;
- `Ordine` ha chiave solo su `Numero`, ma altre tabelle referenziano `(Numero, Utente)`;
- `Ristorante` ha chiave su `emailRisto`, ma altre tabelle referenziano `(NomeRis, indirizzoRis)`;
- `Rider` ha chiave `IdR`, ma viene referenziato come `Email` oppure con `(IdR, posizioneR, statoR)`;
- alcune tabelle sono create prima delle tabelle da cui dipendono.

## 3. Implementazione

### 3.1 DDL

Il DDL originale crea 26 tabelle, ma con i vincoli disattivati SQLite accetta riferimenti inconsistenti e nasconde il problema. Con `PRAGMA foreign_keys = ON` il popolamento si ferma con `foreign key mismatch - "Rider" referencing "Utente"`.

`sql/01_schema.sql` ricrea il dominio in ordine di dipendenza, usa nomi coerenti, azioni `ON DELETE` esplicite, viste per i dati derivati e trigger per le regole temporali.

### 3.2 DML

I dati originali alternano nomi ed email, referenziano utenti, piatti, ristoranti e rider mai inseriti e descrivono scooter/auto non coerenti con il requisito di biciclette e monopattini. `sql/02_seed.sql` usa un piccolo dataset narrativo ma referenzialmente valido.

### 3.3 Cancellazioni, modifiche e query

Nel file originale la cancellazione dell’utente cerca l’email in `emailU`, ma non sono definite azioni in cascata; inoltre la lista viene cancellata prima della tabella ponte, ordine incompatibile con un vincolo attivo. La query sulla media cerca `valutazione` in `RecensioniRistorante`, colonna presente invece in `Recensione`.

`sql/04_operations.sql` dimostra una modifica, una cancellazione logica e una cascata controllata. `sql/03_queries.sql` contiene le sei interrogazioni finali corrette. La suite verifica sia i risultati sia i rifiuti attesi dei vincoli.

## Confine consapevole

Il repository implementa bene il cuore relazionale, ma non pretende di risolvere ciò che manca nei dati originali: geolocalizzazione e distanza, selezione automatica del rider, verifica settimanale dei criteri Top Partner e aggiornamento pianificato delle classifiche richiedono logica applicativa o processi batch.
