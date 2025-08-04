#!/bin/bash

# Comprehensive -G Flag Monitor
# Monitors all files and prevents -G flags from being introduced

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔍 Starting comprehensive -G flag monitoring..."

# Function to remove -G flags from a file
remove_g_flags_from_file() {
    local file="$1"
    if [ -f "$file" ]; then
        # Remove -G flags with comprehensive patterns
        sed -i '' 's/-G/-W/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_64_TO_32_BIT_CONVERSION/-WCC_WARN_64_TO_32_BIT_CONVERSION/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_ABOUT_RETURN_TYPE/-WCC_WARN_ABOUT_RETURN_TYPE/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_UNUSED_FUNCTION/-WCC_WARN_UNUSED_FUNCTION/g' "$file" 2>/dev/null || true
        sed -i '' 's/-GCC_WARN_UNUSED_VARIABLE/-WCC_WARN_UNUSED_VARIABLE/g' "$file" 2>/dev/null || true
    fi
}

# Function to check and fix a directory
check_and_fix_directory() {
    local dir="$1"
    if [ -d "$dir" ]; then
        # Check for -G flags in all relevant files
        find "$dir" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" -o -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" -o -name "*.m" -o -name "*.mm" \) 2>/dev/null | while read file; do
            if grep -q "-G" "$file" 2>/dev/null; then
                echo "⚠️ -G flags detected in $file — auto-fixing..."
                remove_g_flags_from_file "$file"
            fi
        done
    fi
}

# Main monitoring loop
while true; do
    # Check iOS directory
    check_and_fix_directory "$IOS_DIR"
    
    # Check Pods directory specifically
    check_and_fix_directory "$IOS_DIR/Pods"
    
    # Check BoringSSL-GRPC specifically
    check_and_fix_directory "$IOS_DIR/Pods/BoringSSL-GRPC"
    
    # Check for any new files that might contain -G flags
    find "$IOS_DIR" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" -o -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" -o -name "*.m" -o -name "*.mm" \) -newer "$0" 2>/dev/null | while read file; do
        if grep -q "-G" "$file" 2>/dev/null; then
            echo "⚠️ New file with -G flags detected: $file — auto-fixing..."
            remove_g_flags_from_file "$file"
        fi
    done
    
    sleep 10  # Check every 10 seconds
done
