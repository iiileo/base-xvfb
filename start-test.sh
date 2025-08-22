#!/usr/bin/env bash

set -euo pipefail

# Use environment variables with defaults
DISPLAY_NUM="${DISPLAY:-:99}"

echo "Starting test environment..."

# Signal handler for graceful shutdown
cleanup() {
    echo "Received shutdown signal, cleaning up..."
    # Kill child processes
    kill $(jobs -p) 2>/dev/null || true
    # Clean up lock files
    rm -f /tmp/.X*lock
    echo "Cleanup completed"
    exit 0
}

# Set up signal handlers
trap cleanup SIGTERM SIGINT SIGQUIT

# Start Xvfb in background with proper error handling
echo "Starting Xvfb..."
/usr/bin/start-xvfb.sh &
XVFB_PID=$!

# Wait for Xvfb to be ready
echo "Waiting for Xvfb to be ready..."
for i in $(seq 1 30); do
    if xdpyinfo -display "${DISPLAY_NUM}" > /dev/null 2>&1; then
        echo "Xvfb is ready"
        break
    fi
    if [ "${i}" -eq 30 ]; then
        echo "ERROR: Xvfb failed to start" >&2
        exit 1
    fi
    sleep 1
done

# Start VNC server in background
echo "Starting VNC server..."
/usr/bin/start-vnc.sh &
VNC_PID=$!

# Wait a bit for VNC to start
sleep 2

# Run the test application
echo "Starting test application..."
export DISPLAY="${DISPLAY_NUM}"

# Run xmessage as a test
xmessage -buttons "Done:0,Cancel:1" "This is a test message" &
TEST_PID=$!

echo "Test environment is ready!"
echo "- Xvfb running on display ${DISPLAY_NUM}"
echo "- VNC server available on port 5900"
echo "- Test application (xmessage) started"

# Wait for the test application or signals
wait "${TEST_PID}" 2>/dev/null || true

echo "Test application finished"