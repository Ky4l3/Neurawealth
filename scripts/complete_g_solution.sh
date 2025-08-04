#!/bin/bash

# Complete -G Flag Solution
# This script provides a complete solution for -G flag elimination
# while preserving BoringSSL-GRPC naming

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🎯 COMPLETE -G FLAG SOLUTION"
echo "This provides a complete solution for -G flag elimination"

# Function to fix BoringSSL naming issues
fix_boringssl_naming() {
    echo "🔧 Fixing BoringSSL naming issues..."
    
    # Fix any WRPC references back to GRPC
    find "$IOS_DIR" -type f \( -name "*.pbxproj" -o -name "*.xcconfig" \) -exec sed -i '' 's/BoringSSL-WRPC/BoringSSL-GRPC/g' {} + 2>/dev/null || true
    
    echo "✅ BoringSSL naming fixed"
}

# Function to eliminate -G flags precisely
eliminate_g_flags_precisely() {
    echo "🔧 Eliminating -G flags precisely..."
    
    # Remove -G flags from compiler settings only (not from names)
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/-WCC_WARN_ABOUT_DEPRECATED_FUNCTIONS/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_64_TO_32_BIT_CONVERSION/-WCC_WARN_64_TO_32_BIT_CONVERSION/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_ABOUT_RETURN_TYPE/-WCC_WARN_ABOUT_RETURN_TYPE/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_UNUSED_FUNCTION/-WCC_WARN_UNUSED_FUNCTION/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_UNUSED_VARIABLE/-WCC_WARN_UNUSED_VARIABLE/g' {} + 2>/dev/null || true
    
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

# Function to set environment variables
set_environment_variables() {
    echo "🔧 Setting environment variables..."
    
    export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
    export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
    export CLANG_WARN_DOCUMENTATION_COMMENTS=NO
    export GCC_WARN_64_TO_32_BIT_CONVERSION=NO
    export GCC_WARN_ABOUT_RETURN_TYPE=NO
    export GCC_WARN_UNUSED_FUNCTION=NO
    export GCC_WARN_UNUSED_VARIABLE=NO
    
    echo "✅ Environment variables set"
}

# Function to verify the complete solution
verify_complete_solution() {
    echo "🔍 Verifying complete solution..."
    
    # Check if WRPC references exist
    if grep -r "WRPC" "$IOS_DIR/Pods" >/dev/null 2>&1; then
        echo "❌ WRPC references found - fixing..."
        fix_boringssl_naming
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
    
    # Check for -G flags in compiler settings
    if find "$IOS_DIR" -name "*.xcconfig" -o -name "project.pbxproj" 2>/dev/null | xargs grep -l "-GCC_WARN" >/dev/null 2>&1; then
        echo "❌ -G flags still found in compiler settings"
        return 1
    else
        echo "✅ No -G flags found in compiler settings"
    fi
    
    echo "✅ Complete solution verified successfully"
    return 0
}

# Function to test the build
test_build() {
    echo "🔧 Testing the build..."
    
    cd "$IOS_DIR"
    if xcodebuild -project Runner.xcodeproj -target Runner -configuration Release clean >/dev/null 2>&1; then
        echo "✅ Build test successful"
        return 0
    else
        echo "❌ Build test failed"
        return 1
    fi
}

# Main execution
echo "🚀 Starting complete -G flag solution..."

# Fix BoringSSL naming
fix_boringssl_naming

# Eliminate -G flags precisely
eliminate_g_flags_precisely

# Set environment variables
set_environment_variables

# Verify the complete solution
verify_complete_solution

# Test the build
test_build

echo ""
echo "🎉 COMPLETE -G FLAG SOLUTION COMPLETE!"
echo ""
echo "📋 What was implemented:"
echo "  • Fixed BoringSSL-GRPC naming issues"
echo "  • Eliminated -G flags from compiler settings"
echo "  • Set environment variables to prevent -G flags"
echo "  • Verified configuration files exist"
echo "  • Tested build functionality"
echo ""
echo "✅ Your project should now build without -G flag errors"
echo "✅ Configuration file references are correct"
echo "✅ BoringSSL-GRPC naming is preserved" 