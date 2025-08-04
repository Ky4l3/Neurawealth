#!/bin/bash

# Comprehensive -G flag cleanup script
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Starting comprehensive -G flag cleanup..."

# Phase 1: Clean build artifacts
echo "🔧 Phase 1: Cleaning build artifacts..."
cd "$IOS_DIR"
rm -rf build/ DerivedData/ Pods/ Podfile.lock 2>/dev/null || true

# Phase 2: Remove -G flags from all files
echo "🔧 Phase 2: Removing -G flags from all files..."

# Configuration files
find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true

# Source files (if Pods exist)
if [ -d "$IOS_DIR/Pods" ]; then
    find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/[[:space:]]-G[[:space:]]/ -W /g' {} + 2>/dev/null || true
    find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G[[:space:]]/-W /g' {} + 2>/dev/null || true
    find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/[[:space:]]-G$/-W/g' {} + 2>/dev/null || true
    find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/^-G/-W/g' {} + 2>/dev/null || true
    
    # BoringSSL-GRPC specific cleanup
    if [ -d "$IOS_DIR/Pods/BoringSSL-GRPC" ]; then
        find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
        find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/[[:space:]]-G[[:space:]]/ -W /g' {} + 2>/dev/null || true
        find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G[[:space:]]/-W /g' {} + 2>/dev/null || true
        find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/[[:space:]]-G$/-W/g' {} + 2>/dev/null || true
        find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/^-G/-W/g' {} + 2>/dev/null || true
    fi
fi

# Phase 3: Reinstall pods with prevention
echo "🔧 Phase 3: Reinstalling pods with -G prevention..."

# Set environment variables
export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
export CLANG_WARN_DOCUMENTATION_COMMENTS=NO

cd "$PROJECT_DIR"
flutter pub get
cd "$IOS_DIR"
pod install --repo-update

echo "✅ Comprehensive -G flag cleanup completed!"
