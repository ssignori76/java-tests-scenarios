#!/bin/sh
# ----------------------------------------------------------------------------
# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements. See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership. The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License. You may obtain a copy of the License at
#
#    https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied. See the License for the
# specific language governing permissions and limitations
# under the License.
# ----------------------------------------------------------------------------

set -e

# Find project base dir (directory containing .mvn/)
find_basedir() {
    WDIR=$(pwd)
    while true; do
        if [ -d "$WDIR/.mvn" ]; then
            echo "$WDIR"
            return 0
        fi
        if [ "$WDIR" = "/" ]; then
            echo "ERROR: .mvn directory not found" >&2
            return 1
        fi
        WDIR=$(dirname "$WDIR")
    done
}

BASE_DIR=$(find_basedir)
WRAPPER_JAR="$BASE_DIR/.mvn/wrapper/maven-wrapper.jar"
WRAPPER_PROPS="$BASE_DIR/.mvn/wrapper/maven-wrapper.properties"

# Read wrapperUrl from properties
WRAPPER_URL=""
if [ -r "$WRAPPER_PROPS" ]; then
    WRAPPER_URL=$(grep '^wrapperUrl' "$WRAPPER_PROPS" | cut -d= -f2-)
fi

# Download wrapper jar if missing
if [ ! -e "$WRAPPER_JAR" ]; then
    if [ -z "$WRAPPER_URL" ]; then
        echo "ERROR: maven-wrapper.jar not found and wrapperUrl not set" >&2
        exit 1
    fi
    echo "Downloading Maven wrapper jar..."
    if command -v curl > /dev/null 2>&1; then
        curl -fsSL -o "$WRAPPER_JAR" "$WRAPPER_URL"
    elif command -v wget > /dev/null 2>&1; then
        wget -q -O "$WRAPPER_JAR" "$WRAPPER_URL"
    else
        echo "ERROR: curl or wget required to download Maven wrapper" >&2
        exit 1
    fi
fi

# Locate java
if [ -n "$JAVA_HOME" ]; then
    JAVA_CMD="$JAVA_HOME/bin/java"
else
    JAVA_CMD=$(command -v java 2>/dev/null || true)
fi

if [ -z "$JAVA_CMD" ] || [ ! -x "$JAVA_CMD" ]; then
    echo "ERROR: Java not found. Set JAVA_HOME or run ./setup.sh first." >&2
    exit 1
fi

exec "$JAVA_CMD" \
    -classpath "$WRAPPER_JAR" \
    "-Dmaven.multiModuleProjectDirectory=$BASE_DIR" \
    org.apache.maven.wrapper.MavenWrapperMain "$@"
