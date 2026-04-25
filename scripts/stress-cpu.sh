#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
THREADS=${1:-0}

JAVA_CMD="$ROOT_DIR/.jdk/bin/java"
if [ ! -f "$JAVA_CMD" ]; then
    JAVA_CMD="java"
fi

JAR="$ROOT_DIR/target/mock-api-server.jar"
if [ ! -f "$JAR" ]; then
    echo "ERROR: $JAR not found. Run ./setup.sh first."
    exit 1
fi

if [ "$THREADS" -eq 0 ] 2>/dev/null; then
    exec "$JAVA_CMD" -cp "$JAR" com.demo.StressCPU
else
    exec "$JAVA_CMD" -cp "$JAR" com.demo.StressCPU "$THREADS"
fi
