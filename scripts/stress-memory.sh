#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
PERCENT=${1:-80}

JAVA_CMD="$ROOT_DIR/.jdk/bin/java"
if [ ! -f "$JAVA_CMD" ]; then
    JAVA_CMD="java"
fi

JAR="$ROOT_DIR/target/mock-api-server.jar"
if [ ! -f "$JAR" ]; then
    echo "ERROR: $JAR not found. Run ./setup.sh first."
    exit 1
fi

# /proc/meminfo is more reliable than 'free' (available on all Linux kernels)
TOTAL_RAM_MB=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo 2>/dev/null)
if [ -z "$TOTAL_RAM_MB" ]; then
    TOTAL_RAM_MB=$(free -m 2>/dev/null | awk '/^Mem:/{print $2}')
fi
if [ -z "$TOTAL_RAM_MB" ]; then
    echo "WARNING: could not detect system RAM, using 4096 MB as fallback"
    TOTAL_RAM_MB=4096
fi

# Add 10% overhead so the JVM heap cap is above the target allocation
# (JVM needs ~200-500 MB for its own internals: stacks, metaspace, code cache)
XMX_MB=$(( TOTAL_RAM_MB * 11 / 10 ))

exec "$JAVA_CMD" -Xmx${XMX_MB}m -cp "$JAR" com.demo.StressMemory "$PERCENT"
