#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
PORT=${1:-8888}

JAVA_CMD="$ROOT_DIR/.jdk/bin/java"
if [ ! -f "$JAVA_CMD" ]; then
    JAVA_CMD="java"
fi

JAR="$ROOT_DIR/target/mock-api-server.jar"
if [ ! -f "$JAR" ]; then
    echo "ERROR: $JAR not found. Run ./setup.sh first."
    exit 1
fi

exec "$JAVA_CMD" -jar "$JAR" "$PORT"
