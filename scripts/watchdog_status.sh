#!/bin/bash

# iOS Watchdog Status Script
# Shows the current status of the watchdog system

set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_FILE="$PROJECT_DIR/watchdog.log"

echo "🛡️ iOS Watchdog Status Check"
echo "=============================="

# Check if watchdog is running
WATCHDOG_PIDS=$(pgrep -f "ios_watchdog.sh" 2>/dev/null || true)

if [ -n "$WATCHDOG_PIDS" ]; then
    echo "✅ Watchdog Status: RUNNING"
    echo "📊 Active PIDs: $WATCHDOG_PIDS"
    echo "📋 Log file: $LOG_FILE"
    echo ""
    
    # Show recent activity
    if [ -f "$LOG_FILE" ]; then
        echo "📈 Recent Activity:"
        echo "-------------------"
        tail -10 "$LOG_FILE" | while read line; do
            if [[ "$line" == *"✅"* ]] || [[ "$line" == *"⚠️"* ]] || [[ "$line" == *"❌"* ]]; then
                echo "$line"
            fi
        done
    fi
    
    echo ""
    echo "💡 Commands:"
    echo "   Stop watchdog: bash scripts/stop_watchdog.sh"
    echo "   View live logs: tail -f $LOG_FILE"
    echo "   Restart watchdog: bash scripts/stop_watchdog.sh && bash scripts/start_watchdog.sh"
    
else
    echo "❌ Watchdog Status: NOT RUNNING"
    echo ""
    echo "💡 To start the watchdog: bash scripts/start_watchdog.sh"
fi

echo ""
echo "🔍 Current System Health:"
echo "=========================="

# Quick health check
cd "$PROJECT_DIR"

# Check -G flags
if find ios -name "*.xcconfig" -exec grep -l "-G" {} + 2>/dev/null | head -1 >/dev/null; then
    echo "❌ -G flags detected"
else
    echo "✅ No -G flags found"
fi

# Check BoringSSL naming
if find ios -name "*.pbxproj" -exec grep -l "BoringSSL-WRPC" {} + 2>/dev/null | head -1 >/dev/null; then
    echo "❌ BoringSSL-WRPC references found"
else
    echo "✅ BoringSSL naming correct"
fi

# Check leveldb files
leveldb_dir="ios/Pods/leveldb-library/include/leveldb"
missing_files=0
for file in filter_policy.h iterator.h options.h slice.h status.h table_builder.h table.h write_batch.h; do
    if [ ! -f "$leveldb_dir/$file" ]; then
        missing_files=1
    fi
done

if [ $missing_files -eq 1 ]; then
    echo "❌ Missing leveldb files"
else
    echo "✅ All leveldb files present"
fi

# Check Flutter framework
if find ios -name "Flutter.framework" >/dev/null 2>&1; then
    echo "✅ Flutter framework found"
else
    echo "❌ Flutter framework missing"
fi

echo ""
echo "🛡️ Watchdog System Status Complete" 