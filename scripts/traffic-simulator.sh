#!/bin/bash
PORT=${1:-8888}
BASE_URL="http://localhost:$PORT"

METHODS=("GET /api/resource" "POST /api/resource" "PUT /api/resource/1" "DELETE /api/resource/1")
INDEX=0

echo "Traffic simulator started — 1 req/sec to $BASE_URL — CTRL+C to stop"

while true; do
    ENTRY="${METHODS[$INDEX]}"
    METHOD="${ENTRY%% *}"
    PATH="${ENTRY##* }"

    TIMESTAMP=$(date '+%H:%M:%S')
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" -X "$METHOD" "$BASE_URL$PATH" 2>/dev/null || echo "ERR")
    echo "[$TIMESTAMP] $METHOD $PATH  →  $STATUS"

    INDEX=$(( (INDEX + 1) % ${#METHODS[@]} ))
    sleep 1
done
