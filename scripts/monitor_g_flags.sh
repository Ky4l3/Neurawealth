#!/bin/bash

# Monitor script to continuously check for -G flags
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔍 Starting -G flag monitoring..."

while true; do
    # Check for -G flags in iOS files
    if find "$IOS_DIR" -name "*.xcconfig" -o -name "project.pbxproj" 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
        echo "⚠️ -G flags detected in iOS config files — auto-fixing..."
        find "$IOS_DIR" -name "*.xcconfig" -o -name "project.pbxproj" -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    fi
    
    # Check for -G flags in Pods
    if [ -d "$IOS_DIR/Pods" ]; then
        if find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
            echo "⚠️ -G flags detected in Pods — auto-fixing..."
            find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
        fi
    fi
    
    # Check for -G flags in BoringSSL-GRPC specifically
    if [ -d "$IOS_DIR/Pods/BoringSSL-GRPC" ]; then
        if find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
            echo "⚠️ -G flags detected in BoringSSL-GRPC — auto-fixing..."
            find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
        fi
    fi
    
    sleep 30  # Check every 30 seconds
done
