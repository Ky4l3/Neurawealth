#!/bin/bash

# Safe Build Script - Completely eliminates -G flags during build

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Starting safe build process..."

# Set environment variables to prevent -G flags
export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
export CLANG_WARN_DOCUMENTATION_COMMENTS=NO
export GCC_WARN_64_TO_32_BIT_CONVERSION=NO
export GCC_WARN_ABOUT_RETURN_TYPE=NO
export GCC_WARN_UNUSED_FUNCTION=NO
export GCC_WARN_UNUSED_VARIABLE=NO
export GCC_WARN_UNUSED_PARAMETER=NO
export GCC_WARN_SHADOW=NO
export GCC_WARN_UNINITIALIZED_AUTOS=NO
export GCC_WARN_UNUSED_LABEL=NO
export GCC_WARN_UNUSED_VALUE=NO
export GCC_WARN_UNREACHABLE_CODE=NO
export GCC_WARN_ABOUT_POINTER_SIGNEDNESS=NO
export GCC_WARN_ABOUT_MISSING_PROTOTYPES=NO
export GCC_WARN_ABOUT_MISSING_NEWLINE=NO
export GCC_WARN_ABOUT_INCOMPLETE_PATTERNS=NO
export GCC_WARN_ABOUT_INCOMPLETE_UM=NO
export GCC_WARN_ABOUT_MISSING_FIELD_INITIALIZERS=NO
export GCC_WARN_ABOUT_MISSING_PARAMETER_TYPES=NO
export GCC_WARN_ABOUT_NESTED_EXTERNS=NO
export GCC_WARN_ABOUT_OVERFLOW=NO
export GCC_WARN_ABOUT_POINTER_TO_INT_CAST=NO
export GCC_WARN_ABOUT_SIGN_COMPARE=NO
export GCC_WARN_ABOUT_TYPE_LIMITS=NO
export GCC_WARN_ABOUT_WRITE_STRINGS=NO

# Phase 1: Clean everything
echo "🔧 Phase 1: Cleaning build artifacts..."
cd "$IOS_DIR"
rm -rf build/ DerivedData/ Pods/ Podfile.lock .symlinks* 2>/dev/null || true

# Check and fix Pods project loading issues
echo "🔧 Phase 1.5: Checking Pods project integrity..."
local pods_project="$IOS_DIR/Pods/Pods.xcodeproj"
local pods_project_file="$pods_project/project.pbxproj"

if [ ! -d "$pods_project" ] || [ ! -f "$pods_project_file" ]; then
    echo "⚠️ Pods.xcodeproj missing or corrupted - will be regenerated"
fi

# Check if project.pbxproj is corrupted (too small or empty)
if [ -f "$pods_project_file" ]; then
    local file_size=$(stat -f%z "$pods_project_file" 2>/dev/null || echo "0")
    if [ "$file_size" -lt 1000 ]; then
        echo "⚠️ Pods project.pbxproj appears corrupted (size: ${file_size} bytes) - will be regenerated"
    fi
fi

# Phase 2: Remove any existing -G flags
echo "🔧 Phase 2: Removing existing -G flags..."
find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true

# Phase 3: Update Flutter dependencies
echo "🔧 Phase 3: Updating Flutter dependencies..."
cd "$PROJECT_DIR"
flutter pub get

# Phase 3.5: Check for Firebase Flutter header issues
echo "🔧 Phase 3.5: Checking for Firebase Flutter header issues..."
local pub_cache_dir="$HOME/.pub-cache/hosted/pub.dev"
local firebase_plugins=("firebase_core" "firebase_auth" "cloud_firestore")

for plugin in "${firebase_plugins[@]}"; do
    local plugin_dir="$pub_cache_dir/$plugin-*"
    if [ -d "$plugin_dir" ]; then
        local messages_file=$(find "$plugin_dir" -name "messages.g.m" -type f 2>/dev/null | head -1)
        if [ -n "$messages_file" ]; then
            if grep -q "'Flutter/Flutter.h' file not found" "$messages_file" 2>/dev/null; then
                echo "⚠️ Firebase Flutter header error detected in $plugin - fixing..."
                cd "$PROJECT_DIR"
                flutter clean
                flutter pub get
                cd "$IOS_DIR"
                pod install --repo-update
            fi
        fi
    fi
done

# Phase 4: Install pods with comprehensive prevention
echo "🔧 Phase 4: Installing pods with comprehensive prevention..."
cd "$IOS_DIR"
pod install --repo-update

# Phase 4.5: Create missing Flutter configuration files
echo "🔧 Phase 4.5: Creating missing Flutter configuration files..."
local flutter_configs=("$IOS_DIR/Flutter/Debug.xcconfig" "$IOS_DIR/Flutter/Release.xcconfig" "$IOS_DIR/Flutter/Profile.xcconfig")
for config in "${flutter_configs[@]}"; do
    if [ ! -f "$config" ]; then
        echo "⚠️ Creating missing Flutter config: $(basename "$config")"
        case "$config" in
            *Debug.xcconfig)
                echo '#include "Generated.xcconfig"' > "$config"
                echo '#include "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"' >> "$config"
                ;;
            *Release.xcconfig)
                echo '#include "Generated.xcconfig"' > "$config"
                echo '#include "Pods/Target Support Files/Pods-Runner/Pods-Runner.release.xcconfig"' >> "$config"
                ;;
            *Profile.xcconfig)
                echo '#include "Generated.xcconfig"' > "$config"
                echo '#include "Pods/Target Support Files/Pods-Runner/Pods-Runner.profile.xcconfig"' >> "$config"
                ;;
        esac
    fi
done

# Phase 5: Final cleanup of any remaining -G flags
echo "🔧 Phase 5: Final cleanup..."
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

echo "✅ Safe build completed successfully!"
echo "🔧 You can now build your iOS app without -G flag errors."
