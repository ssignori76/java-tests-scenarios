#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

JDK_DIR=".jdk"
JDK_VERSION="21.0.5+11"
JDK_FILENAME="OpenJDK21U-jdk_x64_linux_hotspot_21.0.5_11.tar.gz"
JDK_URL="https://github.com/adoptium/temurin21-binaries/releases/download/jdk-${JDK_VERSION}/${JDK_FILENAME}"

echo "=== Mock API Server — Setup ==="

if [ ! -d "$JDK_DIR/bin" ]; then
    echo "Downloading Temurin JDK 21 for Linux x64..."
    if command -v curl > /dev/null 2>&1; then
        curl -L --progress-bar -o /tmp/jdk21.tar.gz "$JDK_URL"
    elif command -v wget > /dev/null 2>&1; then
        wget -q --show-progress -O /tmp/jdk21.tar.gz "$JDK_URL"
    else
        echo "ERROR: curl or wget not found" >&2
        exit 1
    fi
    mkdir -p "$JDK_DIR"
    tar -xzf /tmp/jdk21.tar.gz -C "$JDK_DIR" --strip-components=1
    rm /tmp/jdk21.tar.gz
    echo "JDK installed in $JDK_DIR"
else
    echo "JDK already present in $JDK_DIR"
fi

export JAVA_HOME="$SCRIPT_DIR/$JDK_DIR"
export PATH="$JAVA_HOME/bin:$PATH"

echo "Java: $(java -version 2>&1 | head -1)"
echo "Building application..."
./mvnw package -q -DskipTests

echo ""
echo "=== Setup complete ==="
echo ""
echo "Commands:"
echo "  ./scripts/start.sh [PORT]          start server (default: 8888)"
echo "  ./scripts/traffic-simulator.sh [PORT]  1 req/sec traffic"
echo "  ./scripts/stress-cpu.sh [THREADS]      CPU stress"
echo "  ./scripts/stress-memory.sh [PERCENT]   memory stress (default: 80%)"
echo ""
echo "Or use: make start | make simulate | make stress-cpu | make stress-mem"
