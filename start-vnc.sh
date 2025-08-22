#!/usr/bin/env bash

set -euo pipefail

# Use environment variables with defaults
DISPLAY_NUM="${DISPLAY:-:99}"
VNC_PORT="${VNC_PORT:-5900}"
MAX_RETRIES="${MAX_RETRIES:-10}"
RETRY_DELAY="${RETRY_DELAY:-1}"

echo "Waiting for Xvfb to start on display ${DISPLAY_NUM}..."

# Wait for Xvfb to be ready with better error handling
for i in $(seq 1 "${MAX_RETRIES}"); do
    if xdpyinfo -display "${DISPLAY_NUM}" > /dev/null 2>&1; then
        echo "Xvfb is ready on display ${DISPLAY_NUM}"
        break
    fi
    
    if [ "${i}" -eq "${MAX_RETRIES}" ]; then
        echo "ERROR: Xvfb failed to start after ${MAX_RETRIES} attempts" >&2
        exit 1
    fi
    
    echo "Attempt ${i}/${MAX_RETRIES}: Waiting for Xvfb..."
    sleep "${RETRY_DELAY}"
done

echo "Starting VNC server on port ${VNC_PORT} for display ${DISPLAY_NUM}"

# Start VNC server with proper signal handling
exec x11vnc -forever -shared -rfbport "${VNC_PORT}" -rfbportv6 "${VNC_PORT}" \
    -display "${DISPLAY_NUM}" -noxdamage -noxfixes -noxrandr -wait 10