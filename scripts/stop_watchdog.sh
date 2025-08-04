#!/bin/bash

# iOS Watchdog Stop Script
# Stops the comprehensive iOS watchdog

set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_FILE="$PROJECT_DIR/watchdog.log"

echo "🛑 Stopping iOS Watchdog System..."

# Find watchdog processes
WATCHDOG_PIDS=$(pgrep -f "ios_watchdog.sh" 2>/dev/null || true)

if [ -z "$WATCHDOG_PIDS" ]; then
    echo "ℹ️ No watchdog processes found"
    exit 0
fi

echo "📊 Found watchdog PIDs: $WATCHDOG_PIDS"

# Stop each watchdog process
for pid in $WATCHDOG_PIDS; do
    echo "🛑 Stopping watchdog PID: $pid"
    kill "$pid" 2>/dev/null || true
done

# Wait a moment for processes to stop
sleep 2

# Check if any processes are still running
REMAINING_PIDS=$(pgrep -f "ios_watchdog.sh" 2>/dev/null || true)

if [ -n "$REMAINING_PIDS" ]; then
    echo "⚠️ Some watchdog processes are still running, force killing..."
    for pid in $REMAINING_PIDS; do
        echo "💀 Force killing PID: $pid"
        kill -9 "$pid" 2>/dev/null || true
    done
else
    echo "✅ All watchdog processes stopped successfully"
fi

# Show log file location
if [ -f "$LOG_FILE" ]; then
    echo "📋 Log file available at: $LOG_FILE"
fi

echo "🛑 Watchdog system stopped" 