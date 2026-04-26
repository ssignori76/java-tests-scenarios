# Mock API Server

A lightweight Java HTTP server for testing and error-scenario simulation. Designed for Dynatrace demos: expose mock REST endpoints, toggle per-method failures at runtime, and stress the system CPU or memory on demand.

## Prerequisites

- Linux x86_64 (the bundled JDK download targets this platform)
- `curl` or `wget` (to download the JDK on first run)
- `git`

---

## Quickstart

```bash
git clone <repo-url>
cd 3-layer-application
./setup.sh            # downloads Temurin JDK 21 into .jdk/ and builds the jar
./scripts/start.sh    # starts the server on port 8888
```

### Custom port

```bash
./scripts/start.sh 9090
# or
make start PORT=9090
```

### Building with system Java (non-Linux or Java already installed)

If you are on macOS or already have Java 21 installed, skip `setup.sh` and build directly:

```bash
./mvnw package -DskipTests
./scripts/start.sh
```

---

## API Endpoints

The server exposes four mock endpoints, one per HTTP method:

| Method | Path            | Default response |
|--------|-----------------|------------------|
| GET    | /api/resource   | 200 OK           |
| POST   | /api/resource   | 200 OK           |
| PUT    | /api/resource/1 | 200 OK           |
| DELETE | /api/resource/1 | 200 OK           |

**200 response body:**
```json
{"status":"ok","method":"GET","path":"/api/resource"}
```

**500 response body** (when the feature flag for that method is enabled):
```json
{"status":"error","method":"GET","path":"/api/resource","message":"Simulated failure (feature flag enabled)"}
```

---

## Feature Flags

Each HTTP method has an independent feature flag. When a flag is enabled, every request using that method returns 500 instead of 200. Flags are toggled at runtime via the admin API — no restart needed. **Flags reset to `false` when the server restarts** (they are in-memory only).

### Admin endpoints

```
GET  /admin/flags                    returns the current state of all flags
POST /admin/flags/enable?method=GET  enables 500 for GET
POST /admin/flags/disable?method=GET restores 200 for GET
```

Supported values for `method`: `GET`, `POST`, `PUT`, `DELETE`

> **Security note:** the `/admin/flags` endpoint is unauthenticated and co-hosted on the same port as the API. Do not expose this port on a public network during demos.

### Examples

```bash
# Check all flags
curl http://localhost:8888/admin/flags
# {"GET":false,"POST":false,"PUT":false,"DELETE":false}

# Enable 500 for GET
curl -X POST "http://localhost:8888/admin/flags/enable?method=GET"

# Verify
curl http://localhost:8888/api/resource
# HTTP 500 — {"status":"error",...}

# Restore 200 for GET
curl -X POST "http://localhost:8888/admin/flags/disable?method=GET"

# Enable 500 for all methods at once
for m in GET POST PUT DELETE; do
  curl -s -X POST "http://localhost:8888/admin/flags/enable?method=$m"
done
```

---

## Traffic Simulator

Sends 1 request per second, cycling through GET → POST → PUT → DELETE → GET → …

```bash
./scripts/traffic-simulator.sh          # targets port 8888 (default)
./scripts/traffic-simulator.sh 9090     # custom port
make simulate PORT=9090
```

Sample output:
```
Traffic simulator started — 1 req/sec to http://localhost:8888 — CTRL+C to stop
[10:23:45] GET /api/resource  →  200
[10:23:46] POST /api/resource →  200
[10:23:47] PUT /api/resource/1  →  500
[10:23:48] DELETE /api/resource/1  →  200
```

---

## CPU Stress

Runs N threads in a tight math loop (sqrt + sin/cos), saturating the CPU.

```bash
./scripts/stress-cpu.sh           # uses all available cores (default)
./scripts/stress-cpu.sh 4         # uses 4 threads
make stress-cpu THREADS=4
```

Press CTRL+C to stop.

---

## Memory Stress

Allocates physical RAM up to the specified percentage of total system memory, then holds it until interrupted.

```bash
./scripts/stress-memory.sh        # default: 80% of total RAM
./scripts/stress-memory.sh 90     # 90% of total RAM
./scripts/stress-memory.sh 50     # 50% of total RAM
make stress-mem PERCENT=90
```

The shell script reads total physical RAM from `/proc/meminfo`, then sets `-Xmx` to 110% of that value to give the JVM enough headroom for its own internals (stacks, metaspace, code cache). Inside the JVM, `OperatingSystemMXBean` reads the same total RAM to compute the target allocation. Memory is allocated in 64 MB chunks with every page touched to force real physical allocation (no lazy mapping).

> **Warning:** values above 90% may destabilize the system. The tool caps automatically at 95%.

Sample output (16 GB system, target 10%):
```
System RAM : 16384 MB
Target     : 10% = 1638 MB
Chunk size : 64 MB
Allocating... CTRL+C to release
Allocated 64 MB / 1638 MB (3%)
Allocated 128 MB / 1638 MB (7%)
...
Target reached. Holding memory — CTRL+C to release
```

---

## Makefile reference

```bash
make setup                  # run ./setup.sh
make start                  # start server on port 8888
make start PORT=9090        # start server on custom port
make simulate               # traffic simulator (port 8888)
make simulate PORT=9090     # traffic simulator (custom port)
make stress-cpu             # CPU stress using all cores
make stress-cpu THREADS=4   # CPU stress with 4 threads
make stress-mem             # memory stress at 80%
make stress-mem PERCENT=90  # memory stress at 90%
make clean                  # remove build artifacts
```

---

## Architecture

```
App.java              — entry point; starts HttpServer on the specified port
FeatureFlags.java     — thread-safe flag store (ConcurrentHashMap<String,AtomicBoolean>)
MockApiHandler.java   — handles /api/*; routes by HTTP method; checks feature flags
AdminHandler.java     — handles /admin/flags/*; toggles flags at runtime
StressCPU.java        — standalone entry point; N threads doing busy-loop math
StressMemory.java     — standalone entry point; allocates up to X% of physical RAM
```

Uses `com.sun.net.httpserver.HttpServer` (built into the JDK) — **no external dependencies**.

### Repository layout

```
3-layer-application/
├── setup.sh                   downloads Temurin JDK 21 for Linux x64 + builds jar
├── Makefile
├── pom.xml                    Maven build (Java 21, no external deps)
├── mvnw                       Maven wrapper
├── .mvn/wrapper/
│   └── maven-wrapper.properties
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

The `.jdk/` directory (downloaded by `setup.sh`) and the `target/` build output are git-ignored.
