# Gestore Aule Studio

<img width="1317" height="736" alt="immagine" src="https://github.com/user-attachments/assets/22126524-2333-491d-93c0-3c343aaa0abe" />


Applicazione web per la gestione e la prenotazione delle aule studio universitarie dedicata agli studenti, con autenticazione, consultazione delle aule, creazione e annullamento delle prenotazioni e tutela della privacy sulle email degli altri utenti.

## Panoramica
Gestore Aule Studio è una web application pensata per semplificare la vita quotidiana degli studenti universitari nella ricerca e prenotazione di un posto o di uno spazio in aula studio. Dopo aver effettuato l'accesso con il proprio account, lo studente può consultare rapidamente le aule disponibili e verificare quali fasce orarie risultano già occupate. Quando vuole riservare uno spazio per studiare, compila il form scegliendo aula, data e fascia oraria, mentre il sistema controlla che non ci siano sovrapposizioni. Per rendere l'applicazione semplice da distribuire e isolata rispetto all'ambiente di esecuzione, il progetto è containerizzato tramite Docker a partire da un'immagine leggera basata su Node.js (node:22-alpine) e pubblicata su Docker Hub. Il database relazionale MySQL è ospitato esternamente su Filess.io, così da separare la persistenza dei dati dall'istanza applicativa e consentire l'esecuzione del servizio in cloud su Render tramite configurazione tramite variabili d'ambiente.

**Demo online:**[https://gestore-aule-studio-latest.onrender.com](https://gestore-aule-studio-latest.onrender.com) *(su piano gratuito il primo avvio dopo inattività può richiedere qualche secondo)*.

## Funzionalità principali
- Effettuare il login e gestire la propria sessione.
- Consultare l'elenco delle aule studio disponibili.
- Prenotare un'aula per una data e una fascia oraria (con controllo lato server contro le sovrapposizioni).
- Visualizzare le prenotazioni registrate (mostrando la propria email e il tasto **Annulla** solo sulle proprie prenotazioni, mentre nasconde l'email degli altri studenti).
- Annullare una propria prenotazione con verifica lato server.

## Stack tecnologico
- **Frontend:** HTML5, CSS3, JavaScript (SPA in `public/`)
- **Backend:** Node.js, Express (`server.js`)
- **Database:** MySQL (`mysql2`)
- **Containerizzazione e Deploy:** Docker (`node:22-alpine`), Docker Hub, Render e database MySQL remoto su Filess.io.

## Architettura
L'applicazione adotta un'architettura **client-server a tre livelli** (Frontend, Backend REST API e Database relazionale) per garantire semplicità di manutenzione, chiara separazione delle responsabilità e scalabilità:

### Frontend
- **Single Page Application (SPA)** in HTML5, CSS3 e Vanilla JavaScript (servita staticamente dalla cartella `public/`):
- **Gestione autenticazione e sessione:** form di login con salvataggio dello stato dell'utente autenticato in `sessionStorage` e funzione di logout.
- **Interfaccia dinamica:** aggiornamento reattivo del DOM tramite richieste asincrone (`fetch`) verso le API del backend, senza ricaricamento della pagina.

### Backend
- **Server REST API** sviluppato in **Node.js** con framework **Express** (`server.js`):
- **Middleware integrati:** gestione automatica del parsing JSON (`express.json()`) ed erogazione dei file statici del frontend (`express.static('public')`).
- **Servizio Autenticazione (`POST /api/login`):** verifica delle credenziali utente sul database tramite query parametriche.
- **Servizio Aule (`GET /api/aule`):** recupero dell'elenco completo delle aule studio disponibili.
- **Servizio Prenotazioni (`GET`, `POST`, `DELETE /api/prenotazioni`):** lettura delle prenotazioni con `JOIN` sulle aule, controllo preventivo contro le sovrapposizioni (stato `409 Conflict`) e verifica lato server dell'identità del proprietario prima dell'eliminazione (stato `403 Forbidden`).

### Containerizzazione
L'applicazione viene impacchettata in un container Docker a partire da un'immagine leggera `node:22-alpine`, includendo il codice del server Express, i file statici del frontend in `public/` e le dipendenze necessarie tramite `package.json` e `package-lock.json`, mentre file e cartelle non necessari all'esecuzione o al contesto di build vengono esclusi tramite `.dockerignore`. L'immagine viene quindi pubblicata su Docker Hub (`alessiosartini/gestore-aule-studio:latest`), così da poter essere scaricata ed eseguita in modo riproducibile senza dover dipendere dall'installazione manuale del runtime o delle librerie sull'ambiente di destinazione. All'interno del `Dockerfile` viene impostata la directory di lavoro `/app`, vengono copiati i file `package.json` e `package-lock.json` per installare in modo deterministico le dipendenze necessarie tramite `npm ci` (sfruttando la cache dei layer di Docker). L'immagine espone la porta `3000` (adattandosi comunque dinamicamente alla variabile `PORT` assegnata dall'ambiente cloud, come la porta `10000` su Render) e avvia l'applicazione tramite il comando `npm start` (`node server.js`).

Una volta compilata, l'immagine viene pubblicata su Docker Hub (`alessiosartini/gestore-aule-studio:latest`), rendendo l'applicazione portabile e riproducibile su qualsiasi ambiente senza dover installare manualmente Node.js o le librerie di progetto. In fase di esecuzione, il container rimane completamente *stateless* per quanto riguarda i dati applicativi: riceve le credenziali e l'indirizzo del database MySQL esterno ospitato su Filess.io (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) tramite variabili d'ambiente, delegando la persistenza al database remoto e consentendo il deploy immediato come Web Service in cloud su Render.

### Design e interfaccia (`public/style.css`)
- **Layout responsive:** impaginazione centrata con adattamento tramite media query (`max-width: 640px`) per la consultazione da desktop e smartphone.
- **Struttura a card e liste:** sezioni distinte per accesso, aule studio, form di prenotazione ed elenco delle prenotazioni registrate.
- **Stati visivi:** stili dedicati a pulsanti principali e di annullamento (`.btn-annulla`), focus sui campi e messaggi di stato o errore.

### Database
- Database relazionale MySQL gestito tramite il driver mysql2, ospitato esternamente su Filess.io per mantenere separata la persistenza dei dati dall'istanza applicativa in cloud e configurato tramite variabili d'ambiente (DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD).
- Inizializzazione e popolamento tramite database.sql: script SQL per creare le tabelle e inserire i dati iniziali di prova.
- **Tabella `utenti`:** anagrafica e credenziali degli studenti abilitati all'accesso.
- **Tabella `aule`:** catalogo delle aule studio con capienza e ubicazione.
- **Tabella `prenotazioni`:** registro delle prenotazioni collegate alle aule tramite chiave esterna (`FOREIGN KEY` su `aula_id` con `ON DELETE CASCADE`) e query parametriche (`?`) per prevenire SQL injection.


### Diagramma
<img width="1344" height="756" alt="immagine" src="https://github.com/user-attachments/assets/d37c5770-f6df-475f-9f55-2af99e3677cc" />

 
## Sviluppi futuri
- **Registrazione utenti dedicata (`POST /api/register`):** aggiunta di un flusso separato di registrazione per creare nuovi account nel database controllando l'univocità dell'email, mantenendo distinto il login (`POST /api/login`).
- **Sessioni e autenticazione lato server:** introduzione di una sessione sul backend (ad esempio tramite cookie/sessioni server o token) al posto del solo salvataggio dello stato utente sul browser (`sessionStorage`), per rendere ancora più sicure le verifiche sui permessi di eliminazione (`DELETE /api/prenotazioni/:id`).
- **Gestione avanzata dei ruoli (`studente`, `docente`, `admin`):** estensione dei permessi per consentire a ruoli dedicati o amministratori una gestione più ampia delle prenotazioni o delle aule.
- **Gestione del catalogo aule e filtri:** possibilità di aggiungere/modificare aule direttamente dall'interfaccia o filtrare le disponibilità per aula, data o fascia oraria.
- **Configurazione tramite variabili d'ambiente (`.env`):** spostamento dei parametri di connessione al database MySQL e della porta del server in variabili d'ambiente per evitare credenziali cablate nel codice.

## Struttura del repository
- `server.js` — Server Express, connessione al database MySQL ed endpoint REST API (`/api/login`, `/api/aule`, `/api/prenotazioni`)
- `public/` — Interfaccia web (`index.html`, `style.css`, `app.js`)
- `database.sql` — Script SQL per la creazione del database e delle tabelle
- `Dockerfile` / `.dockerignore` — Configurazione per la containerizzazione dell'applicazione con Node.js
- `package.json` / `package-lock.json` — Dipendenze e configurazione del progetto Node.js
- `.gitignore` — File e cartelle esclusi dal versionamento (es. `node_modules/`)
- `.env.example` — Modello di riferimento per le variabili d'ambiente richieste dall'applicazione
- `README.md` — Documentazione del progetto, architettura e istruzioni di avvio

## Installazione e avvio

### 1. Avvio in locale da zero (Node.js + MySQL)
 1. Clona il repository e spostati nella cartella del progetto:
    ```bash
    git clone [https://github.com/alessiosartini/progetto_appweb.git](https://github.com/alessiosartini/progetto_appweb.git)
    cd progetto_appweb
 
 2. Installa le dipendenze del progetto:
    npm install
 3. Crea un file .env a partire da .env.example e imposta i parametri del tuo database MySQL (e opzionalmente PORT, default 3000):
    cp .env.example .env
 4. Crea il database MySQL ed esegui lo script database.sql per generare le tabelle e inserire i dati iniziali.
 5. Avvia il server Express:
    node server.js
 6. Apri il browser su http://localhost:3000.
 
### 2. Build, push Docker (Google Cloud Shell -> Docker Hub) e deploy su Render (Filess.io)
1. Build dell'immagine in Google Cloud Shell: apri Google Cloud Shell, entra nella cartella del progetto (cd progetto_appweb e git pull, oppure clona il  repository) e costruisci l'immagine a partire dal Dockerfile (node:22-alpine):
   docker build -t gestore-aule-studio:latest .
2. Tag e push su Docker Hub: autenticati su Docker Hub, assegna il tag all'immagine e caricala sul registry:
   docker login -u alessiosartini
   docker tag gestore-aule-studio:latest alessiosartini/gestore-aule-studio:latest
   docker push alessiosartini/gestore-aule-studio:latest
3. Database MySQL esterno su Filess.io: crea/usa il database MySQL remoto e importa lo schema e i dati iniziali tramite database.sql.
4. Deploy su Render: crea un nuovo Web Service su Render selezionando l'immagine esistente docker.io/alessiosartini/gestore-aule-studio:latest, imposta le variabili d'ambiente del database (DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD) e avvia il deploy.

## Verifica e credenziali di prova
Per eseguire un controllo rapido di sintassi del backend e verificare la presenza dei file principali del progetto prima della build o dell'avvio:
npm run check

Per effettuare il login e testare l'applicazione (in locale dopo aver importato database.sql oppure sulla demo online) è possibile utilizzare uno degli account di test presenti nei dati iniziali:

Email: marcoverdi@uni.it
Password: password123, 

oppure: 

Email: giovannirossi@uni.it
Password: password345

(Credenziali fornite esclusivamente a scopo di test e dimostrazione; assicurati che coincidano con i record caricati dal tuo database.sql.)

*(Prima di fare `git add README.md`, `git commit` e `git push`, controlla `database.sql` per verificare che l'account di test riporti esattamente quell'email e password.)*


