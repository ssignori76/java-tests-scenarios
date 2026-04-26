#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

JDK_DIR=".jdk"
JDK_VERSION="21.0.5+11"
JDK_FILENAME="OpenJDK21U-jdk_x64_linux_hotspot_21.0.5_11.tar.gz"
JDK_URL="https://github.com/adoptium/temurin21-binaries/releases/download/jdk-${JDK_VERSION}/${JDK_FILENAME}"

echo "=== Mock API Server — Setup ==="

OS=$(uname -s)
ARCH=$(uname -m)

if [ "$OS" = "Linux" ] && [ "$ARCH" = "x86_64" ]; then
    if [ ! -d "$JDK_DIR/bin" ]; then
        echo "Downloading Temurin JDK 21 for Linux x64..."

        TMP_JDK=$(mktemp /tmp/jdk21.XXXXXX.tar.gz)
        trap "rm -f '$TMP_JDK'" EXIT

        if command -v curl > /dev/null 2>&1; then
            curl -L --progress-bar -o "$TMP_JDK" "$JDK_URL"
        elif command -v wget > /dev/null 2>&1; then
            wget -q --show-progress -O "$TMP_JDK" "$JDK_URL"
        else
            echo "ERROR: curl or wget not found" >&2
            exit 1
        fi

        mkdir -p "$JDK_DIR"
        tar -xzf "$TMP_JDK" -C "$JDK_DIR" --strip-components=1
        echo "JDK installed in $JDK_DIR"
    else
        echo "JDK already present in $JDK_DIR"
    fi

    export JAVA_HOME="$SCRIPT_DIR/$JDK_DIR"
    export PATH="$JAVA_HOME/bin:$PATH"
else
    echo "NOTE: JDK download targets Linux x86_64 (detected: $OS $ARCH)."
    echo "      Skipping JDK download — using system Java."
    if ! command -v java > /dev/null 2>&1; then
        echo "ERROR: java not found in PATH. Install Java 21 and retry." >&2
        exit 1
    fi
fi

echo "Java: $(java -version 2>&1 | head -1)"
echo "Building application..."
./mvnw package -q -DskipTests

echo ""
echo "=== Setup complete ==="
echo ""
echo "Commands:"
echo "  ./scripts/start.sh [PORT]                start server (default: 8888)"
echo "  ./scripts/traffic-simulator.sh [PORT]    1 req/sec traffic"
echo "  ./scripts/stress-cpu.sh [THREADS]        CPU stress"
echo "  ./scripts/stress-memory.sh [PERCENT]     memory stress (default: 80%)"
echo ""
echo "Or use: make start | make simulate | make stress-cpu | make stress-mem"
