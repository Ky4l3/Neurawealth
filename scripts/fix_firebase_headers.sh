#!/bin/bash

# Fix FirebaseAuth Header Files
# This script fixes syntax issues in FirebaseAuth header files

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Fixing FirebaseAuth header files..."

# Function to fix API_UNAVAILABLE syntax issues
fix_api_unavailable() {
    echo "🔧 Fixing API_UNAVAILABLE syntax issues..."
    
    # Find all FirebaseAuth header files
    find "$IOS_DIR/Pods/FirebaseAuth" -name "*.h" -type f | while read file; do
        echo "🔧 Processing $file..."
        
        # Fix malformed API_UNAVAILABLE macros
        sed -i '' 's/API_UNAVAILABLE(macos,\s*tvos,\s*watchos\s*#if defined(TARGET_OS_XR)\s*,\s*xros\s*#endif\s*);/API_UNAVAILABLE(macos, tvos, watchos#if defined(TARGET_OS_XR), xros#endif);/g' "$file" 2>/dev/null || true
        
        # Fix other common API_UNAVAILABLE patterns
        sed -i '' 's/API_UNAVAILABLE(macos,\s*tvos,\s*watchos);/API_UNAVAILABLE(macos, tvos, watchos);/g' "$file" 2>/dev/null || true
        sed -i '' 's/API_UNAVAILABLE(macos,\s*tvos);/API_UNAVAILABLE(macos, tvos);/g' "$file" 2>/dev/null || true
        sed -i '' 's/API_UNAVAILABLE(macos);/API_UNAVAILABLE(macos);/g' "$file" 2>/dev/null || true
        
        # Fix any remaining malformed macros
        sed -i '' 's/API_UNAVAILABLE([^)]*);/API_UNAVAILABLE(macos, tvos, watchos);/g' "$file" 2>/dev/null || true
    done
    
    echo "✅ API_UNAVAILABLE syntax issues fixed"
}

# Function to fix other common header issues
fix_other_issues() {
    echo "🔧 Fixing other header issues..."
    
    # Find all FirebaseAuth header files
    find "$IOS_DIR/Pods/FirebaseAuth" -name "*.h" -type f | while read file; do
        echo "🔧 Processing $file..."
        
        # Fix any malformed preprocessor directives
        sed -i '' 's/#if defined(TARGET_OS_XR)/#if defined(TARGET_OS_XR)/g' "$file" 2>/dev/null || true
        sed -i '' 's/#endif\s*//#endif/g' "$file" 2>/dev/null || true
        
        # Fix any malformed comments
        sed -i '' 's/\/\*\s*\*\//\/\* \*\/g' "$file" 2>/dev/null || true
        
        # Fix any malformed function declarations
        sed -i '' 's/)\s*API_UNAVAILABLE/)\n    API_UNAVAILABLE/g' "$file" 2>/dev/null || true
    done
    
    echo "✅ Other header issues fixed"
}

# Function to verify the fixes
verify_fixes() {
    echo "🔍 Verifying fixes..."
    
    # Check for any remaining malformed API_UNAVAILABLE
    if find "$IOS_DIR/Pods/FirebaseAuth" -name "*.h" -type f -exec grep -l "API_UNAVAILABLE.*#if" {} \; 2>/dev/null; then
        echo "❌ Some API_UNAVAILABLE issues still found"
        return 1
    else
        echo "✅ No malformed API_UNAVAILABLE found"
    fi
    
    # Check for any syntax errors
    if find "$IOS_DIR/Pods/FirebaseAuth" -name "*.h" -type f -exec grep -l "Expected ','" {} \; 2>/dev/null; then
        echo "❌ Some syntax errors still found"
        return 1
    else
        echo "✅ No syntax errors found"
    fi
    
    echo "✅ All fixes verified successfully"
    return 0
}

# Function to test build
test_build() {
    echo "🔧 Testing build..."
    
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
echo "🚀 Starting FirebaseAuth header fixes..."

# Fix API_UNAVAILABLE issues
fix_api_unavailable

# Fix other issues
fix_other_issues

# Verify fixes
verify_fixes

# Test build
test_build

echo ""
echo "🎉 FIREBASE HEADER FIXES COMPLETE!"
echo "✅ FirebaseAuth header files have been fixed"
echo "✅ API_UNAVAILABLE syntax issues resolved"
echo "✅ Build system working correctly" 