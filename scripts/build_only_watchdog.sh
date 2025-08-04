#!/bin/bash

# Build-Only Watchdog - Runs only during build processes
# Automatically detects and fixes issues during builds, then stops

set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🛡️ Build-Only Watchdog - Active during builds only"

# Function to safely run commands
safe_run() {
    echo "🔧 $1"
    if eval "$2"; then
        echo "✅ $1 completed"
    else
        echo "⚠️ $1 failed (continuing...)"
    fi
}

# Function to detect and fix Firebase Flutter header issues
fix_firebase_flutter_headers() {
    echo "🔍 Detected Firebase Flutter header issue - fixing..."
    
    # Check for the specific error in Firebase plugin files
    local pub_cache_dir="$HOME/.pub-cache/hosted/pub.dev"
    local firebase_plugins=("firebase_core" "firebase_auth" "cloud_firestore")
    
    for plugin in "${firebase_plugins[@]}"; do
        local plugin_dir="$pub_cache_dir/$plugin-*"
        if [ -d "$plugin_dir" ]; then
            local messages_file=$(find "$plugin_dir" -name "messages.g.m" -type f 2>/dev/null | head -1)
            if [ -n "$messages_file" ]; then
                if grep -q "'Flutter/Flutter.h' file not found" "$messages_file" 2>/dev/null; then
                    echo "⚠️ Firebase Flutter header error detected in $plugin - fixing..."
                    safe_run "Regenerating Flutter iOS files" "cd '$PROJECT_DIR' && flutter clean && flutter pub get"
                    safe_run "Reinstalling pods with Flutter fix" "cd '$IOS_DIR' && pod install --repo-update"
                    return 0
                fi
            fi
        fi
    done
    
    # Check for Flutter framework path issues in Pods
    local flutter_podspec="$IOS_DIR/Pods/Local Podspecs/Flutter.podspec.json"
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
    local flutter_headers_dir="$IOS_DIR/Pods/Headers/Public/Flutter"
    if [ ! -d "$flutter_headers_dir" ] || [ ! -f "$flutter_headers_dir/Flutter.h" ]; then
        echo "⚠️ Flutter headers missing in Pods - fixing..."
        safe_run "Regenerating Flutter iOS files" "cd '$PROJECT_DIR' && flutter clean && flutter pub get"
        safe_run "Reinstalling pods" "cd '$IOS_DIR' && pod install --repo-update"
    fi
    
    return 0
}

# Function to detect and fix Pods project loading issues
fix_pods_project_loading() {
    echo "🔍 Detected Pods project loading issue - fixing..."
    
    local pods_project="$IOS_DIR/Pods/Pods.xcodeproj"
    local pods_project_file="$pods_project/project.pbxproj"
    
    # Check if Pods.xcodeproj exists and is valid
    if [ ! -d "$pods_project" ] || [ ! -f "$pods_project_file" ]; then
        echo "⚠️ Pods.xcodeproj missing or corrupted - fixing..."
        safe_run "Removing corrupted Pods" "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true"
        safe_run "Reinstalling pods" "cd '$IOS_DIR' && pod install --repo-update"
        return 0
    fi
    
    # Check if project.pbxproj is corrupted (too small or empty)
    local file_size=$(stat -f%z "$pods_project_file" 2>/dev/null || echo "0")
    if [ "$file_size" -lt 1000 ]; then
        echo "⚠️ Pods project.pbxproj appears corrupted (size: ${file_size} bytes) - fixing..."
        safe_run "Removing corrupted Pods" "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true"
        safe_run "Reinstalling pods" "cd '$IOS_DIR' && pod install --repo-update"
        return 0
    fi
    
    # Check for common corruption patterns in project.pbxproj
    if grep -q "Couldn't load project" "$pods_project_file" 2>/dev/null || \
       grep -q "corrupted" "$pods_project_file" 2>/dev/null || \
       ! grep -q "rootObject" "$pods_project_file" 2>/dev/null; then
        echo "⚠️ Pods project.pbxproj appears corrupted - fixing..."
        safe_run "Removing corrupted Pods" "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true"
        safe_run "Reinstalling pods" "cd '$IOS_DIR' && pod install --repo-update"
        return 0
    fi
    
    return 0
}

# Function to detect and fix -G flag issues
fix_g_flags() {
    echo "🔍 Detected -G flag issues - fixing..."
    
    # Remove -G flags from all build files and source files
    safe_run "Removing -G flags from xcconfig files" "find '$IOS_DIR' -name '*.xcconfig' -exec sed -i '' 's/-G[^ ]*//g' {} +"
    safe_run "Removing -G flags from project files" "find '$IOS_DIR' -name 'project.pbxproj' -exec sed -i '' 's/-G[^ ]*//g' {} +"
    safe_run "Removing -G flags from Pods xcconfig files" "find '$IOS_DIR/Pods' -name '*.xcconfig' -exec sed -i '' 's/-G[^ ]*//g' {} +"
    safe_run "Removing -G flags from Pods project files" "find '$IOS_DIR/Pods' -name 'project.pbxproj' -exec sed -i '' 's/-G[^ ]*//g' {} +"
    
    # Remove -G flags from BoringSSL-GRPC source files specifically
    safe_run "Removing -G flags from BoringSSL-GRPC" "find '$IOS_DIR/Pods/BoringSSL-GRPC' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/-G/-W/g' {} +"
    
    # Remove -G flags from all source files in Pods
    safe_run "Removing -G flags from all Pods" "find '$IOS_DIR/Pods' -type f \( -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \) -exec sed -i '' 's/-G/-W/g' {} +"
    
    return 0
}

# Function to detect and fix BoringSSL naming issues
fix_boringssl_naming() {
    echo "🔍 Detected BoringSSL naming issues - fixing..."
    
    # Check for WRPC references
    if find "$IOS_DIR" -name "*.pbxproj" -exec grep -l "BoringSSL-WRPC" {} + 2>/dev/null | head -1 >/dev/null; then
        echo "⚠️ BoringSSL-WRPC references detected - fixing..."
        safe_run "Fixing BoringSSL naming" "find '$IOS_DIR' -name '*.pbxproj' -exec sed -i '' 's/BoringSSL-WRPC/BoringSSL-GRPC/g' {} +"
    fi
    
    return 0
}

# Function to detect and fix missing leveldb files
fix_leveldb_files() {
    echo "🔍 Detected missing leveldb files - fixing..."
    
    local leveldb_dir="$IOS_DIR/Pods/leveldb-library/include/leveldb"
    local missing_files=0
    
    for file in filter_policy.h iterator.h options.h slice.h status.h table_builder.h table.h write_batch.h; do
        if [ ! -f "$leveldb_dir/$file" ]; then
            echo "⚠️ Missing leveldb file: $file"
            missing_files=1
        fi
    done
    
    if [ $missing_files -eq 1 ]; then
        echo "⚠️ Missing leveldb files detected - reinstalling pods..."
        safe_run "Reinstalling pods to restore leveldb files" "cd '$IOS_DIR' && rm -rf Pods Podfile.lock && pod install --repo-update"
    fi
    
    return 0
}

# Function to detect and fix FirebaseAuth syntax issues
fix_firebase_syntax() {
    echo "🔍 Detected FirebaseAuth syntax issues - fixing..."
    
    local firebase_dir="$IOS_DIR/Pods/FirebaseAuth"
    
    # Check for malformed API_UNAVAILABLE macros
    if find "$firebase_dir" -name "*.h" -exec grep -l "API_UNAVAILABLE.*#if.*#endif" {} + 2>/dev/null | head -1 >/dev/null; then
        echo "⚠️ Malformed API_UNAVAILABLE macros detected - fixing..."
        safe_run "Fixing FirebaseAuth syntax" "find '$firebase_dir' -name '*.h' -exec sed -i '' 's/API_UNAVAILABLE(macos,\\s*tvos,\\s*watchos\\s*#if defined(TARGET_OS_XR)\\s*,\\s*xros\\s*#endif\\s*);/API_UNAVAILABLE(macos, tvos, watchos#if defined(TARGET_OS_XR), xros#endif);/g' {} +"
    fi
    
    # Check for missing semicolons in method declarations
    if find "$firebase_dir" -name "*.h" -exec grep -l "completion:.*error))completion$" {} + 2>/dev/null | head -1 >/dev/null; then
        echo "⚠️ Missing semicolons in method declarations - fixing..."
        safe_run "Adding missing semicolons" "find '$firebase_dir' -name '*.h' -exec sed -i '' 's/error))completion$/error))completion;/g' {} +"
    fi
    
    return 0
}

# Function to detect and fix gRPC template issues
fix_grpc_template() {
    echo "🔍 Detected gRPC template issues - fixing..."
    
    local grpc_dir="$IOS_DIR/Pods/gRPC-Core"
    
    # Check for incorrect template usage
    if find "$grpc_dir" -name "*.h" -exec grep -l "template CallSeqFactory" {} + 2>/dev/null | head -1 >/dev/null; then
        echo "⚠️ Incorrect template usage detected - fixing..."
        safe_run "Fixing gRPC template syntax" "find '$grpc_dir' -name '*.h' -exec sed -i '' 's/Traits::template CallSeqFactory/Traits::CallSeqFactory/g' {} +"
    fi
    
    return 0
}

# Function to detect and fix Flutter configuration issues
fix_flutter_config() {
    echo "🔍 Detected Flutter configuration issues - fixing..."
    
    # Create missing Flutter configuration files
    local flutter_configs=("$IOS_DIR/Flutter/Debug.xcconfig" "$IOS_DIR/Flutter/Release.xcconfig" "$IOS_DIR/Flutter/Profile.xcconfig")
    for config in "${flutter_configs[@]}"; do
        if [ ! -f "$config" ]; then
            echo "⚠️ Creating missing Flutter config: $(basename "$config")"
            case "$config" in
                *Debug.xcconfig)
                    safe_run "Creating Debug.xcconfig" "echo '#include \"Generated.xcconfig\"' > '$config' && echo '#include \"Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig\"' >> '$config'"
                    ;;
                *Release.xcconfig)
                    safe_run "Creating Release.xcconfig" "echo '#include \"Generated.xcconfig\"' > '$config' && echo '#include \"Pods/Target Support Files/Pods-Runner/Pods-Runner.release.xcconfig\"' >> '$config'"
                    ;;
                *Profile.xcconfig)
                    safe_run "Creating Profile.xcconfig" "echo '#include \"Generated.xcconfig\"' > '$config' && echo '#include \"Pods/Target Support Files/Pods-Runner/Pods-Runner.profile.xcconfig\"' >> '$config'"
                    ;;
            esac
        fi
    done
    
    return 0
}

# Function to analyze build output and detect issues
analyze_build_output() {
    local build_output="$1"
    local issues_found=0
    
    echo "🔍 Analyzing build output for issues..."
    
    # Check for Firebase Flutter header issues
    if echo "$build_output" | grep -q "'Flutter/Flutter.h' file not found"; then
        echo "🚨 DETECTED: Firebase Flutter header issue"
        fix_firebase_flutter_headers
        issues_found=1
    fi
    
    # Check for Pods project loading issues
    if echo "$build_output" | grep -q "Couldn't load project.*Pods.xcodeproj"; then
        echo "🚨 DETECTED: Pods project loading issue"
        fix_pods_project_loading
        issues_found=1
    fi
    
    # Check for -G flag issues
    if echo "$build_output" | grep -q "-G.*error\|-G.*warning"; then
        echo "🚨 DETECTED: -G flag issues"
        fix_g_flags
        issues_found=1
    fi
    
    # Check for BoringSSL naming issues
    if echo "$build_output" | grep -q "BoringSSL-WRPC"; then
        echo "🚨 DETECTED: BoringSSL naming issues"
        fix_boringssl_naming
        issues_found=1
    fi
    
    # Check for missing leveldb files
    if echo "$build_output" | grep -q "leveldb.*not found\|leveldb.*missing"; then
        echo "🚨 DETECTED: Missing leveldb files"
        fix_leveldb_files
        issues_found=1
    fi
    
    # Check for FirebaseAuth syntax issues
    if echo "$build_output" | grep -q "FirebaseAuth.*syntax\|API_UNAVAILABLE.*error"; then
        echo "🚨 DETECTED: FirebaseAuth syntax issues"
        fix_firebase_syntax
        issues_found=1
    fi
    
    # Check for gRPC template issues
    if echo "$build_output" | grep -q "gRPC.*template\|CallSeqFactory.*error"; then
        echo "🚨 DETECTED: gRPC template issues"
        fix_grpc_template
        issues_found=1
    fi
    
    # Check for Flutter configuration issues
    if echo "$build_output" | grep -q "Flutter.*xcconfig.*not found\|Pods-Runner.*xcconfig.*not found"; then
        echo "🚨 DETECTED: Flutter configuration issues"
        fix_flutter_config
        issues_found=1
    fi
    
    if [ $issues_found -eq 1 ]; then
        echo "✅ Issues detected and fixed. Ready for next build attempt..."
        return 1  # Signal that issues were found and fixed
    else
        echo "✅ No known issues detected in build output"
        return 0
    fi
}

# Function to detect build process
detect_build_process() {
    # Check for Flutter build processes
    if pgrep -f "flutter.*build\|flutter.*run" > /dev/null; then
        return 0
    fi
    
    # Check for Xcode build processes
    if pgrep -f "xcodebuild\|clang\|swiftc" > /dev/null; then
        return 0
    fi
    
    # Check for CocoaPods processes
    if pgrep -f "pod.*install\|pod.*update" > /dev/null; then
        return 0
    fi
    
    return 1
}

# Function to wait for build completion and analyze
wait_for_build_completion() {
    echo "⏳ Waiting for build process to complete..."
    
    # Wait for any build process to finish
    while detect_build_process; do
        sleep 1
    done
    
    echo "✅ Build process completed"
    
    # Check for build logs and analyze
    local build_log="$HOME/Library/Developer/Xcode/DerivedData/*/Logs/Build/*.log"
    local latest_log=$(ls -t $build_log 2>/dev/null | head -1)
    
    if [ -n "$latest_log" ] && [ -f "$latest_log" ]; then
        echo "🔍 Analyzing latest build log: $latest_log"
        local build_output=$(cat "$latest_log")
        analyze_build_output "$build_output"
    else
        echo "⚠️ No build log found for analysis"
    fi
}

# Function to start build-only monitoring
start_build_monitoring() {
    echo "🛡️ Build-Only Watchdog is ready!"
    echo "📊 Will monitor for:"
    echo "   - Firebase Flutter header issues"
    echo "   - Pods project loading issues"
    echo "   - -G flag errors"
    echo "   - BoringSSL naming issues"
    echo "   - Missing leveldb files"
    echo "   - FirebaseAuth syntax errors"
    echo "   - gRPC template issues"
    echo "   - Flutter configuration issues"
    echo ""
    echo "💡 The watchdog will only run during build processes"
    echo "💡 It will automatically stop when builds are complete"
    echo ""
    
    # Monitor for build processes
    while true; do
        if detect_build_process; then
            echo "🔍 Build process detected - starting monitoring..."
            wait_for_build_completion
            echo "✅ Build monitoring completed - watchdog stopping"
            break
        fi
        sleep 5
    done
}

# Main function
main() {
    if [ $# -eq 0 ]; then
        echo "🛡️ Starting build-only monitoring..."
        start_build_monitoring
    else
        echo "Usage: $0"
        echo ""
        echo "The build-only watchdog will:"
        echo "  - Monitor for build processes"
        echo "  - Detect and fix issues during builds"
        echo "  - Stop automatically when builds complete"
        exit 1
    fi
}

# Run the main function
main "$@" 