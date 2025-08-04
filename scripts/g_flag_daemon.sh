#!/bin/bash

# Permanent -G Flag Monitoring Daemon
# Runs continuously to prevent -G flags from being introduced

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🛡️ Starting permanent -G flag monitoring daemon..."

# Function to remove -G flags from a file
remove_g_flags() {
    local file="$1"
    if [ -f "$file" ]; then
        sed -i '' 's/-G/-W/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_64_TO_32_BIT_CONVERSION/-WCC_WARN_64_TO_32_BIT_CONVERSION/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_ABOUT_RETURN_TYPE/-WCC_WARN_ABOUT_RETURN_TYPE/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_UNUSED_FUNCTION/-WCC_WARN_UNUSED_FUNCTION/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_UNUSED_VARIABLE/-WCC_WARN_UNUSED_VARIABLE/g' "$file" 2>/dev/null || true
    fi
}

# Main monitoring loop
while true; do
    # Check for -G flags in all relevant files
    find "$IOS_DIR" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" -o -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" -o -name "*.m" -o -name "*.mm" \) 2>/dev/null | while read file; do
        if grep -q "-G" "$file" 2>/dev/null; then
            echo "⚠️ -G flags detected in $file — auto-fixing..."
            remove_g_flags "$file"
        fi
    done
    
    sleep 5  # Check every 5 seconds
done
