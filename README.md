# Mock API Server

Applicazione Java HTTP per test e simulazione di scenari di errore, ideale per demo Dynatrace.

## Quickstart (Linux)

```bash
git clone <repo-url>
cd 3-layer-application
./setup.sh            # scarica JDK 21 Temurin + compila il jar
./scripts/start.sh    # avvia il server sulla porta 8888
```

## Porta personalizzata

```bash
./scripts/start.sh 9090
# oppure
make start PORT=9090
```

---

## API Endpoints

| Metodo | Path              | Risposta default |
|--------|-------------------|------------------|
| GET    | /api/resource     | 200 OK           |
| POST   | /api/resource     | 200 OK           |
| PUT    | /api/resource/1   | 200 OK           |
| DELETE | /api/resource/1   | 200 OK           |

Esempio di risposta 200:
```json
{"status":"ok","method":"GET","path":"/api/resource"}
```

Esempio di risposta 500 (quando il flag è attivo):
```json
{"status":"error","method":"GET","path":"/api/resource","message":"Simulated failure (feature flag enabled)"}
```

---

## Feature Flags

Ogni metodo HTTP ha un feature flag indipendente. Quando attivato l'endpoint restituisce 500 invece di 200. I flag si gestiscono mentre il server è in esecuzione.

```bash
# Stato di tutti i flag
curl http://localhost:8888/admin/flags
# {"GET":false,"POST":false,"PUT":false,"DELETE":false}

# Abilita 500 per GET
curl -X POST "http://localhost:8888/admin/flags/enable?method=GET"

# Verifica
curl http://localhost:8888/api/resource
# → 500

# Disabilita (torna a 200)
curl -X POST "http://localhost:8888/admin/flags/disable?method=GET"
```

Metodi supportati: `GET`, `POST`, `PUT`, `DELETE`

---

## Traffic Simulator

Invia 1 richiesta al secondo, ciclando tra i 4 metodi HTTP:

```bash
./scripts/traffic-simulator.sh          # porta 8888 (default)
./scripts/traffic-simulator.sh 9090     # porta personalizzata
make simulate
```

Output esempio:
```
Traffic simulator started — 1 req/sec to http://localhost:8888 — CTRL+C to stop
[10:23:45] GET /api/resource  →  200
[10:23:46] POST /api/resource  →  200
[10:23:47] PUT /api/resource/1  →  500
[10:23:48] DELETE /api/resource/1  →  200
```

---

## Stress CPU

Occupa la CPU con calcoli intensivi su N thread (default = numero di core):

```bash
./scripts/stress-cpu.sh           # usa tutti i core
./scripts/stress-cpu.sh 4         # usa 4 thread
make stress-cpu THREADS=4
```

CTRL+C per fermare.

---

## Stress Memoria

Occupa la RAM del sistema fino alla percentuale indicata (default 80%):

```bash
./scripts/stress-memory.sh        # 80% della RAM totale
./scripts/stress-memory.sh 90     # 90% della RAM totale
./scripts/stress-memory.sh 50     # 50% della RAM totale
make stress-mem PERCENT=90
```

Il processo legge la RAM fisica totale del SO, alloca blocchi da 64 MB fino alla soglia e rimane in attesa. CTRL+C per rilasciare.

> **Attenzione**: valori superiori a 90% possono rendere il sistema instabile.

Output esempio (sistema con 8 GB):
```
System RAM : 8192 MB
Target     : 90% = 7372 MB
Chunk size : 64 MB
Allocating... CTRL+C to release
Allocated 64 MB / 7372 MB (0%)
Allocated 128 MB / 7372 MB (1%)
...
Target reached. Holding memory — CTRL+C to release
```

---

## Makefile

```bash
make setup                  # ./setup.sh
make start                  # porta 8888
make start PORT=9090        # porta custom
make simulate               # traffic simulator
make simulate PORT=9090
make stress-cpu             # tutti i core
make stress-cpu THREADS=4
make stress-mem             # 80% RAM
make stress-mem PERCENT=90
make clean
```

---

## Architettura

```
App.java              — entry point, avvia HttpServer sulla porta specificata
FeatureFlags.java     — flag thread-safe (ConcurrentHashMap<String,AtomicBoolean>)
MockApiHandler.java   — gestisce /api/* con routing per metodo HTTP
AdminHandler.java     — gestisce /admin/flags/* per toggle flag a runtime
StressCPU.java        — entry point stress CPU (thread pool con busy math)
StressMemory.java     — entry point stress memoria (alloca fino a X% RAM fisica)
```

Il server usa `com.sun.net.httpserver.HttpServer` (built-in nel JDK), senza dipendenze esterne.

```
3-layer-application/
├── setup.sh                        scarica JDK 21 + compila
├── Makefile
├── pom.xml
├── mvnw                            Maven wrapper
├── scripts/
│   ├── start.sh
│   ├── traffic-simulator.sh
│   ├── stress-cpu.sh
│   └── stress-memory.sh
└── src/main/java/com/demo/
    ├── App.java
    ├── FeatureFlags.java
    ├── MockApiHandler.java
    ├── AdminHandler.java
    ├── StressCPU.java
    └── StressMemory.java
```
