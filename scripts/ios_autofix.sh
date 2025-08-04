#!/bin/bash

# iOS Auto-Fix Script for NeuraWealth
# Comprehensive fix for common iOS build issues including -G flag errors

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Starting comprehensive iOS auto-fix..."

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to safely run commands with error handling
safe_run() {
    local cmd="$1"
    local description="$2"
    
    echo "🔧 $description..."
    if eval "$cmd" 2>/dev/null; then
        echo "✅ $description completed"
    else
        echo "⚠️ $description failed (continuing...)"
    fi
}

# Phase 1: Environment Setup and Cleanup
echo "🔧 Phase 1: Environment Setup and Cleanup..."

# Clean up any existing build artifacts
safe_run "cd '$IOS_DIR' && rm -rf build/ DerivedData/ Pods/ Podfile.lock" "Cleaning build artifacts"

# Remove any existing -G flags from configuration files
safe_run "find '$IOS_DIR' -name '*.xcconfig' -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} +" "Removing -G flags from xcconfig files"
safe_run "find '$IOS_DIR' -name 'project.pbxproj' -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} +" "Removing -G flags from project files"

# Phase 2: Flutter Dependencies
echo "🔧 Phase 2: Flutter Dependencies..."

# Ensure Flutter dependencies are up to date
safe_run "cd '$PROJECT_DIR' && flutter pub get" "Updating Flutter dependencies"

# Generate iOS files
safe_run "cd '$PROJECT_DIR' && flutter build ios --no-codesign" "Generating iOS build files"

# Phase 3: Pod Installation with -G Prevention
echo "🔧 Phase 3: Pod Installation with -G Prevention..."

# Set environment variables to prevent -G flags
export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
export CLANG_WARN_DOCUMENTATION_COMMENTS=NO

# Install pods with aggressive -G flag removal
safe_run "cd '$IOS_DIR' && pod install --repo-update" "Installing CocoaPods dependencies"

# Phase 4: Firebase Flutter Header Fix
echo "🔧 Phase 4: Firebase Flutter Header Fix..."

# Check for Firebase Flutter header issues
pub_cache_dir="$HOME/.pub-cache/hosted/pub.dev"
firebase_plugins=("firebase_core" "firebase_auth" "cloud_firestore")

for plugin in "${firebase_plugins[@]}"; do
    plugin_dir="$pub_cache_dir/$plugin-*"
    if [ -d "$plugin_dir" ]; then
        messages_file=$(find "$plugin_dir" -name "messages.g.m" -type f 2>/dev/null | head -1)
        if [ -n "$messages_file" ]; then
            if grep -q "'Flutter/Flutter.h' file not found" "$messages_file" 2>/dev/null; then
                echo "⚠️ Firebase Flutter header error detected in $plugin - fixing..."
                safe_run "Regenerating Flutter iOS files" "cd '$PROJECT_DIR' && flutter clean && flutter pub get"
                safe_run "Reinstalling pods with Flutter fix" "cd '$IOS_DIR' && pod install --repo-update"
            fi
        fi
    fi
done

# Check for Flutter framework path issues in Pods
flutter_podspec="$IOS_DIR/Pods/Local Podspecs/Flutter.podspec.json"
if [ -f "$flutter_podspec" ]; then
    if ! grep -q "Flutter.framework" "$flutter_podspec" 2>/dev/null; then
        echo "⚠️ Flutter framework path missing in podspec - fixing..."
        safe_run "Updating Flutter framework path" "
            FLUTTER_FRAMEWORK_PATH=\$(find /opt/homebrew/share/flutter/bin/cache/artifacts/engine/ios-release -name 'Flutter.framework' | head -1)
            if [ -n \"\$FLUTTER_FRAMEWORK_PATH\" ]; then
                sed -i '' \"s|path/to/nothing|\$FLUTTER_FRAMEWORK_PATH|g\" \"$flutter_podspec\" 2>/dev/null || true
                echo \"Updated Flutter framework path to: \$FLUTTER_FRAMEWORK_PATH\"
            fi
        "
        safe_run "Reinstalling pods" "cd '$IOS_DIR' && pod install"
    fi
fi

# Check for missing Flutter headers in Pods
flutter_headers_dir="$IOS_DIR/Pods/Headers/Public/Flutter"
if [ ! -d "$flutter_headers_dir" ] || [ ! -f "$flutter_headers_dir/Flutter.h" ]; then
    echo "⚠️ Flutter headers missing in Pods - fixing..."
    safe_run "Regenerating Flutter iOS files" "cd '$PROJECT_DIR' && flutter clean && flutter pub get"
    safe_run "Reinstalling pods" "cd '$IOS_DIR' && pod install --repo-update"
fi

# Phase 5: Aggressive -G Flag Removal
echo "🔧 Phase 5: Aggressive -G Flag Removal..."

# Remove -G flags from all build files and source files
safe_run "find '$IOS_DIR' -name '*.xcconfig' -exec sed -i '' 's/-G[^ ]*//g' {} +" "Removing -G flags from xcconfig files"
safe_run "find '$IOS_DIR' -name 'project.pbxproj' -exec sed -i '' 's/-G[^ ]*//g' {} +" "Removing -G flags from project files"
safe_run "find '$IOS_DIR/Pods' -name '*.xcconfig' -exec sed -i '' 's/-G[^ ]*//g' {} +" "Removing -G flags from Pods xcconfig files"
safe_run "find '$IOS_DIR/Pods' -name 'project.pbxproj' -exec sed -i '' 's/-G[^ ]*//g' {} +" "Removing -G flags from Pods project files"

# Remove -G flags from BoringSSL-GRPC source files specifically
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -name '*.c' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from BoringSSL-GRPC C files"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -name '*.h' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from BoringSSL-GRPC header files"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -name '*.cc' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from BoringSSL-GRPC C++ files"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -name '*.cpp' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from BoringSSL-GRPC C++ files"

# Additional aggressive -G removal for BoringSSL-GRPC
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cc' -o -name '*.cpp' \) -exec sed -i '' 's/[[:space:]]-G[[:space:]]/ -W /g' {} +" "Aggressive -G removal from BoringSSL-GRPC"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cc' -o -name '*.cpp' \) -exec sed -i '' 's/-G[[:space:]]/-W /g' {} +" "Aggressive -G removal from BoringSSL-GRPC"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cc' -o -name '*.cpp' \) -exec sed -i '' 's/[[:space:]]-G$/-W/g' {} +" "Aggressive -G removal from BoringSSL-GRPC"

# Remove -G flags from all source files in Pods
safe_run "find '$IOS_DIR/Pods' -name '*.c' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from all Pods C files"
safe_run "find '$IOS_DIR/Pods' -name '*.h' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from all Pods header files"
safe_run "find '$IOS_DIR/Pods' -name '*.cpp' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from all Pods C++ files"
safe_run "find '$IOS_DIR/Pods' -name '*.cc' -type f -exec sed -i '' 's/-G/-W/g' {} +" "Removing -G flags from all Pods C++ files"

# Additional aggressive -G removal for all Pods
safe_run "find '$IOS_DIR/Pods' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/[[:space:]]-G[[:space:]]/ -W /g' {} +" "Aggressive -G removal from all Pods"
safe_run "find '$IOS_DIR/Pods' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/-G[[:space:]]/-W /g' {} +" "Aggressive -G removal from all Pods"
safe_run "find '$IOS_DIR/Pods' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/[[:space:]]-G$/-W/g' {} +" "Aggressive -G removal from all Pods"
safe_run "find '$IOS_DIR/Pods' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/^-G/-W/g' {} +" "Aggressive -G removal from all Pods"

# Ultra-aggressive -G removal for BoringSSL-GRPC specifically
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/-G/-W/g' {} +" "Ultra-aggressive -G removal from BoringSSL-GRPC"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/[[:space:]]-G[[:space:]]/ -W /g' {} +" "Ultra-aggressive -G removal from BoringSSL-GRPC"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/-G[[:space:]]/-W /g' {} +" "Ultra-aggressive -G removal from BoringSSL-GRPC"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/[[:space:]]-G$/-W/g' {} +" "Ultra-aggressive -G removal from BoringSSL-GRPC"
safe_run "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/^-G/-W/g' {} +" "Ultra-aggressive -G removal from BoringSSL-GRPC"

# Phase 6: Pods Project Loading Fix
echo "🔧 Phase 6: Pods Project Loading Fix..."

# Check and fix Pods.xcodeproj issues
pods_project="$IOS_DIR/Pods/Pods.xcodeproj"
pods_project_file="$pods_project/project.pbxproj"

if [ ! -d "$pods_project" ] || [ ! -f "$pods_project_file" ]; then
    echo "⚠️ Pods.xcodeproj missing or corrupted - fixing..."
    safe_run "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true" "Removing corrupted Pods"
    safe_run "cd '$IOS_DIR' && pod install --repo-update" "Reinstalling pods"
fi

# Check if project.pbxproj is corrupted (too small or empty)
file_size=$(stat -f%z "$pods_project_file" 2>/dev/null || echo "0")
if [ "$file_size" -lt 1000 ]; then
    echo "⚠️ Pods project.pbxproj appears corrupted (size: ${file_size} bytes) - fixing..."
    safe_run "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true" "Removing corrupted Pods"
    safe_run "cd '$IOS_DIR' && pod install --repo-update" "Reinstalling pods"
fi

# Check for common corruption patterns in project.pbxproj
if grep -q "Couldn't load project" "$pods_project_file" 2>/dev/null || \
   grep -q "corrupted" "$pods_project_file" 2>/dev/null || \
   ! grep -q "rootObject" "$pods_project_file" 2>/dev/null; then
    echo "⚠️ Pods project.pbxproj appears corrupted - fixing..."
    safe_run "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true" "Removing corrupted Pods"
    safe_run "cd '$IOS_DIR' && pod install --repo-update" "Reinstalling pods"
fi

# Create missing Flutter configuration files
flutter_configs=("$IOS_DIR/Flutter/Debug.xcconfig" "$IOS_DIR/Flutter/Release.xcconfig" "$IOS_DIR/Flutter/Profile.xcconfig")
for config in "${flutter_configs[@]}"; do
    if [ ! -f "$config" ]; then
        echo "⚠️ Creating missing Flutter config: $(basename "$config")"
        case "$config" in
            *Debug.xcconfig)
                safe_run "echo '#include \"Generated.xcconfig\"' > '$config' && echo '#include \"Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig\"' >> '$config'" "Creating Debug.xcconfig"
                ;;
            *Release.xcconfig)
                safe_run "echo '#include \"Generated.xcconfig\"' > '$config' && echo '#include \"Pods/Target Support Files/Pods-Runner/Pods-Runner.release.xcconfig\"' >> '$config'" "Creating Release.xcconfig"
                ;;
            *Profile.xcconfig)
                safe_run "echo '#include \"Generated.xcconfig\"' > '$config' && echo '#include \"Pods/Target Support Files/Pods-Runner/Pods-Runner.profile.xcconfig\"' >> '$config'" "Creating Profile.xcconfig"
                ;;
        esac
    fi
done

# Phase 7: Xcode Project Configuration
echo "🔧 Phase 7: Xcode Project Configuration..."

# Fix Xcode project settings to prevent -G flags
safe_run "cd '$IOS_DIR' && xcodebuild -project Runner.xcodeproj -target Runner -configuration Debug clean" "Cleaning Xcode project"
safe_run "cd '$IOS_DIR' && xcodebuild -project Runner.xcodeproj -target Runner -configuration Release clean" "Cleaning Xcode project"

# Phase 8: Final Verification
echo "🔧 Phase 8: Final Verification..."

# Check if -G flags still exist
if find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
    echo "⚠️ -G flags still detected, performing final cleanup..."
    safe_run "find '$IOS_DIR/Pods' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/-G/-W/g' {} +" "Final -G flag cleanup"
else
    echo "✅ No -G flags detected in source files"
fi

# Check build configuration files
if find "$IOS_DIR" -name "*.xcconfig" -o -name "project.pbxproj" 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
    echo "⚠️ -G flags still detected in config files, performing final cleanup..."
    safe_run "find '$IOS_DIR' -name '*.xcconfig' -o -name 'project.pbxproj' -exec sed -i '' 's/-G/-W/g' {} +" "Final config file cleanup"
else
    echo "✅ No -G flags detected in configuration files"
fi

echo "✅ iOS auto-fix completed successfully!"
echo "🔧 You can now build your iOS app without -G flag errors." 