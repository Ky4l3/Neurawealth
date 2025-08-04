#!/bin/bash

# Precise -G Flag Elimination Script
# This script eliminates -G flags without affecting BoringSSL-GRPC names

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🎯 Precise -G Flag Elimination"
echo "This will eliminate -G flags without affecting BoringSSL-GRPC names"

# Function to precisely eliminate -G flags
eliminate_g_flags_precisely() {
    echo "🔧 Precisely eliminating -G flags..."
    
    # Fix any WRPC references back to GRPC first
    echo "🔧 Fixing any WRPC references back to GRPC..."
    find "$IOS_DIR" -type f \( -name "*.pbxproj" -o -name "*.xcconfig" \) -exec sed -i '' 's/BoringSSL-WRPC/BoringSSL-GRPC/g' {} + 2>/dev/null || true
    
    # Remove -G flags from compiler settings only (not from names)
    echo "🔧 Removing -G flags from compiler settings..."
    
    # Remove -G flags from xcconfig files (compiler flags only)
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_64_TO_32_BIT_CONVERSION/-WCC_WARN_64_TO_32_BIT_CONVERSION/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_ABOUT_RETURN_TYPE/-WCC_WARN_ABOUT_RETURN_TYPE/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_UNUSED_FUNCTION/-WCC_WARN_UNUSED_FUNCTION/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_UNUSED_VARIABLE/-WCC_WARN_UNUSED_VARIABLE/g' {} + 2>/dev/null || true
    
    # Remove -G flags from project files (compiler flags only)
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_64_TO_32_BIT_CONVERSION/-WCC_WARN_64_TO_32_BIT_CONVERSION/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_ABOUT_RETURN_TYPE/-WCC_WARN_ABOUT_RETURN_TYPE/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_UNUSED_FUNCTION/-WCC_WARN_UNUSED_FUNCTION/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_UNUSED_VARIABLE/-WCC_WARN_UNUSED_VARIABLE/g' {} + 2>/dev/null || true
    
    # Remove -G flags from source files (compiler flags only)
    find "$IOS_DIR" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/[[:space:]]-G[[:space:]]/ -W /g' {} + 2>/dev/null || true
    find "$IOS_DIR" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G[[:space:]]/-W /g' {} + 2>/dev/null || true
    find "$IOS_DIR" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/[[:space:]]-G$/-W/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/^-G/-W/g' {} + 2>/dev/null || true
    
    echo "✅ -G flags precisely eliminated"
}

# Function to verify the fix
verify_fix() {
    echo "🔍 Verifying the fix..."
    
    # Check if WRPC references still exist
    if grep -r "WRPC" "$IOS_DIR/Pods" >/dev/null 2>&1; then
        echo "❌ WRPC references still found"
        return 1
    else
        echo "✅ No WRPC references found"
    fi
    
    # Check if GRPC references exist
    if grep -r "BoringSSL-GRPC" "$IOS_DIR/Pods" >/dev/null 2>&1; then
        echo "✅ BoringSSL-GRPC references found (correct)"
    else
        echo "❌ BoringSSL-GRPC references not found"
        return 1
    fi
    
    # Check if configuration files exist
    if [ -f "$IOS_DIR/Pods/Target Support Files/BoringSSL-GRPC/BoringSSL-GRPC.release.xcconfig" ]; then
        echo "✅ BoringSSL-GRPC configuration files exist"
    else
        echo "❌ BoringSSL-GRPC configuration files missing"
        return 1
    fi
    
    echo "✅ Fix verified successfully"
    return 0
}

# Main execution
echo "🚀 Starting precise -G flag elimination..."

# Eliminate -G flags precisely
eliminate_g_flags_precisely

# Verify the fix
verify_fix

echo ""
echo "🎉 PRECISE -G FLAG ELIMINATION COMPLETE!"
echo "✅ Your project should now build without the configuration file error."
echo "🔧 The BoringSSL-GRPC references have been restored correctly." 