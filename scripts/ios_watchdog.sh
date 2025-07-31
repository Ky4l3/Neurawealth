#!/bin/bash
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WATCH_PATH="$PROJECT_DIR/ios"

echo "🔍 NeuraWealth Fort Knox Watchdog active..."
while true; do
  # Check for -G flags in Pods
  if grep -R "[[:space:]]-G" "$WATCH_PATH/Pods" >/dev/null 2>&1; then
    echo "⚠️ -G flag detected in Pods — auto-fixing..."
    "$PROJECT_DIR/scripts/ios_autofix.sh"
  fi

  # Check for missing Flutter/Flutter.h
  if ! grep -R "Flutter/Flutter.h" "$WATCH_PATH" >/dev/null 2>&1; then
    echo "⚠️ Flutter.h missing — restoring..."
    "$PROJECT_DIR/scripts/ios_autofix.sh"
  fi

  sleep 5
done