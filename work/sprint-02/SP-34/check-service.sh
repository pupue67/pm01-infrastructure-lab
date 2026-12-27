#!/usr/bin/env bash

url="${1:-http://127.0.0.1:8080/api/health}"
if ! status=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 5 "$url"); then
    echo "HTTP response not received" >&2
    exit 2
fi

if [ "$status" = 200 ]; then
    echo "Service OK (HTTP $status)"
    exit 0
fi

echo "Service error (HTTP $status)" >&2
exit 1
