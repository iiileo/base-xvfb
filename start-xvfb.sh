#!/usr/bin/env bash

set -euo pipefail

# Use environment variables with defaults
DISPLAY_NUM="${DISPLAY:-:99}"
GEOMETRY="${GEOMETRY:-1920x1080x24}"
SCREEN_DPI="${SCREEN_DPI:-96}"

echo "Starting Xvfb with display ${DISPLAY_NUM}, geometry ${GEOMETRY}, DPI ${SCREEN_DPI}"

# Clean up any existing lock files
rm -f /tmp/.X*lock

# Extract display number for server-num parameter
DISPLAY_NUMBER=${DISPLAY_NUM#:}

# Start Xvfb with proper error handling
exec /usr/bin/xvfb-run --server-num="${DISPLAY_NUMBER}" \
    --listen-tcp \
    --server-args="-screen 0 ${GEOMETRY} -fbdir /var/tmp -dpi ${SCREEN_DPI} \
    -listen tcp -noreset -ac +extension RANDR" \
    /usr/bin/fluxbox -display "${DISPLAY_NUM}"