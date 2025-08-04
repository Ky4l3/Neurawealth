#!/bin/bash

# Comprehensive -G Flag Verification Script
# Verifies that all -G flags have been completely eliminated

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔍 Verifying complete -G flag elimination..."

# Function to check for -G flags in a directory
check_directory() {
    local dir="$1"
    local dir_name="$2"
    
    if [ -d "$dir" ]; then
        echo "🔍 Checking $dir_name..."
        
        # Check configuration files
        if find "$dir" -name "*.xcconfig" -o -name "project.pbxproj" 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
            echo "❌ -G flags found in $dir_name configuration files"
            return 1
        else
            echo "✅ No -G flags in $dir_name configuration files"
        fi
        
        # Check source files
        if find "$dir" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
            echo "❌ -G flags found in $dir_name source files"
            return 1
        else
            echo "✅ No -G flags in $dir_name source files"
        fi
    else
        echo "⚠️ $dir_name directory not found"
    fi
    
    return 0
}

# Check all relevant directories
errors_found=0

check_directory "$IOS_DIR" "iOS" || errors_found=1
check_directory "$IOS_DIR/Pods" "Pods" || errors_found=1
check_directory "$IOS_DIR/Pods/BoringSSL-GRPC" "BoringSSL-GRPC" || errors_found=1

# Check environment variables
echo "🔍 Checking environment variables..."
if [ "$GCC_WARN_INHIBIT_ALL_WARNINGS" = "NO" ]; then
    echo "✅ GCC_WARN_INHIBIT_ALL_WARNINGS is set to NO"
else
    echo "❌ GCC_WARN_INHIBIT_ALL_WARNINGS is not set to NO"
    errors_found=1
fi

# Check for any remaining -G flags in the entire project
echo "🔍 Final comprehensive check..."
if find "$PROJECT_DIR" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" -o -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
    echo "❌ -G flags still found in project files"
    errors_found=1
else
    echo "✅ No -G flags found in any project files"
fi

if [ $errors_found -eq 0 ]; then
    echo "🎉 SUCCESS: All -G flags have been completely eliminated!"
    echo "✅ Your project is now completely free of -G flag errors."
else
    echo "⚠️ Some -G flags may still exist. Run the cleanup script again."
    exit 1
fi
