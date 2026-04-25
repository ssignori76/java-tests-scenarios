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

# Set JVM heap to total physical RAM so it can reach the target percentage
TOTAL_RAM_MB=$(free -m 2>/dev/null | awk '/^Mem:/{print $2}')
if [ -z "$TOTAL_RAM_MB" ]; then
    echo "WARNING: could not detect system RAM via 'free', using 4096 MB as fallback"
    TOTAL_RAM_MB=4096
fi

exec "$JAVA_CMD" -Xmx${TOTAL_RAM_MB}m -cp "$JAR" com.demo.StressMemory "$PERCENT"
