#!/bin/bash

# iOS Watchdog Launcher Script
# Starts the comprehensive iOS watchdog in the background

set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WATCHDOG_SCRIPT="$PROJECT_DIR/scripts/ios_watchdog.sh"
LOG_FILE="$PROJECT_DIR/watchdog.log"

echo "🛡️ Starting iOS Watchdog System..."

# Check if watchdog is already running
if pgrep -f "ios_watchdog.sh" >/dev/null 2>&1; then
    echo "⚠️ Watchdog is already running"
    echo "📊 Watchdog PID: $(pgrep -f 'ios_watchdog.sh')"
    echo "📋 Log file: $LOG_FILE"
    exit 0
fi

# Start watchdog in background with logging
echo "🚀 Launching comprehensive iOS watchdog..."
nohup "$WATCHDOG_SCRIPT" > "$LOG_FILE" 2>&1 &
WATCHDOG_PID=$!

echo "✅ Watchdog started successfully!"
echo "📊 Watchdog PID: $WATCHDOG_PID"
echo "📋 Log file: $LOG_FILE"
echo ""
echo "🛡️ The watchdog will now automatically:"
echo "   - Detect and fix Flutter header issues"
echo "   - Remove -G flag errors"
echo "   - Fix BoringSSL naming issues"
echo "   - Restore missing leveldb files"
echo "   - Fix FirebaseAuth syntax errors"
echo "   - Fix gRPC template issues"
echo "   - Set proper environment variables"
echo ""
echo "💡 To stop the watchdog: kill $WATCHDOG_PID"
echo "💡 To view logs: tail -f $LOG_FILE" 