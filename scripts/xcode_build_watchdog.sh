#!/bin/bash

# Xcode Build Watchdog - Real-time Xcode build monitoring and auto-fix system
# Monitors Xcode builds and automatically fixes issues when they occur

set -e
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🛡️ Starting Xcode Build Watchdog..."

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
    
    # First, check if the error actually exists in the current build
    local pub_cache_dir="$HOME/.pub-cache/hosted/pub.dev"
    local firebase_plugins=("firebase_core" "firebase_auth" "cloud_firestore" "firebase_storage" "firebase_messaging")
    
    echo "🔍 Checking for Firebase Flutter header errors..."
    
    for plugin in "${firebase_plugins[@]}"; do
        local plugin_dir="$pub_cache_dir/$plugin-*"
        if [ -d "$plugin_dir" ]; then
            local messages_file=$(find "$plugin_dir" -name "messages.g.m" -type f 2>/dev/null | head -1)
            if [ -n "$messages_file" ]; then
                if grep -q "'Flutter/Flutter.h' file not found" "$messages_file" 2>/dev/null; then
                    echo "⚠️ Firebase Flutter header error detected in $plugin - fixing..."
                    
                    # More aggressive fix - clean everything and regenerate
                    safe_run "Cleaning Flutter cache" "cd '$PROJECT_DIR' && flutter clean"
                    safe_run "Cleaning pub cache for Firebase plugins" "rm -rf '$pub_cache_dir/firebase_*' 2>/dev/null || true"
                    safe_run "Getting Flutter dependencies" "cd '$PROJECT_DIR' && flutter pub get"
                    safe_run "Cleaning iOS build" "cd '$IOS_DIR' && rm -rf Pods Podfile.lock .symlinks* build DerivedData 2>/dev/null || true"
                    safe_run "Reinstalling pods with Flutter fix" "cd '$IOS_DIR' && pod install --repo-update"
                    
                    # Verify the fix
                    sleep 2
                    if grep -q "'Flutter/Flutter.h' file not found" "$messages_file" 2>/dev/null; then
                        echo "⚠️ Fix didn't work, trying alternative approach..."
                        safe_run "Regenerating Flutter iOS files" "cd '$PROJECT_DIR' && flutter build ios --no-codesign --debug"
                        safe_run "Reinstalling pods again" "cd '$IOS_DIR' && pod install --repo-update"
                    fi
                    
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
    
    # Additional check for Flutter framework in Pods
    local flutter_framework="$IOS_DIR/Pods/Flutter/Flutter.framework"
    if [ ! -d "$flutter_framework" ]; then
        echo "⚠️ Flutter framework missing in Pods - fixing..."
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

# Function to analyze Xcode build output and detect issues
analyze_xcode_build_output() {
    local build_output="$1"
    local issues_found=0
    
    echo "🔍 Analyzing Xcode build output for issues..."
    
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

# Function to monitor Xcode build process
monitor_xcode_build() {
    local workspace="$1"
    local scheme="$2"
    local configuration="$3"
    local max_retries=3
    local retry_count=0
    
    echo "🛡️ Monitoring Xcode build process..."
    echo "📋 Workspace: $workspace"
    echo "📋 Scheme: $scheme"
    echo "📋 Configuration: $configuration"
    
    while [ $retry_count -lt $max_retries ]; do
        echo ""
        echo "🔄 Build attempt $((retry_count + 1)) of $max_retries"
        
        # Execute Xcode build and capture output
        local build_output
        if build_output=$(xcodebuild -workspace "$workspace" -scheme "$scheme" -configuration "$configuration" build 2>&1); then
            echo "✅ Xcode build completed successfully!"
            return 0
        else
            echo "❌ Xcode build failed. Analyzing output for issues..."
            echo "$build_output"
            
            # Analyze the build output for known issues
            if analyze_xcode_build_output "$build_output"; then
                echo "🔄 Issues were fixed. Retrying build..."
                retry_count=$((retry_count + 1))
                sleep 2
            else
                echo "❌ Unknown build error or issues couldn't be fixed"
                return 1
            fi
        fi
    done
    
    echo "❌ Maximum retries reached. Build failed."
    return 1
}

# Function to detect Xcode build in progress
detect_xcode_build() {
    echo "🔍 Detecting Xcode build process..."
    
    # Check if Xcode is running
    if ! pgrep -x "Xcode" > /dev/null; then
        echo "❌ Xcode is not running"
        return 1
    fi
    
    # Check for various Xcode build processes
    local build_processes=("xcodebuild" "clang" "swiftc" "ld" "codesign" "actool" "ibtool" "copy" "compile")
    local found_build=0
    
    for process in "${build_processes[@]}"; do
        if pgrep -f "$process" > /dev/null; then
            echo "✅ Xcode build process detected: $process"
            found_build=1
        fi
    done
    
    # Also check for Xcode's derived data activity
    local derived_data="$HOME/Library/Developer/Xcode/DerivedData"
    if [ -d "$derived_data" ]; then
        # Check if any files were recently modified (indicating active build)
        local recent_files=$(find "$derived_data" -type f -mmin -2 2>/dev/null | wc -l)
        if [ "$recent_files" -gt 10 ]; then
            echo "✅ Xcode build activity detected in DerivedData"
            found_build=1
        fi
    fi
    
    if [ $found_build -eq 1 ]; then
        return 0
    else
        echo "❌ No active Xcode build process detected"
        return 1
    fi
}

# Function to wait for Xcode build completion and analyze results
wait_for_xcode_build() {
    echo "⏳ Waiting for Xcode build to complete..."
    
    # Wait for build process to finish
    while pgrep -f "xcodebuild\|clang\|swiftc" > /dev/null; do
        sleep 1
    done
    
    echo "✅ Xcode build completed"
    
    # Check build log for issues
    local build_log="$HOME/Library/Developer/Xcode/DerivedData/*/Logs/Build/*.log"
    local latest_log=$(ls -t $build_log 2>/dev/null | head -1)
    
    if [ -n "$latest_log" ] && [ -f "$latest_log" ]; then
        echo "🔍 Analyzing latest build log: $latest_log"
        local build_output=$(cat "$latest_log")
        analyze_xcode_build_output "$build_output"
    else
        echo "⚠️ No build log found for analysis"
    fi
}

# Function to start Xcode build monitoring
start_xcode_monitoring() {
    echo "🛡️ Xcode Build Watchdog is ready!"
    echo "📊 Monitoring for:"
    echo "   - Firebase Flutter header issues"
    echo "   - Pods project loading issues"
    echo "   - -G flag errors"
    echo "   - BoringSSL naming issues"
    echo "   - Missing leveldb files"
    echo "   - FirebaseAuth syntax errors"
    echo "   - gRPC template issues"
    echo "   - Flutter configuration issues"
    echo ""
    echo "💡 The watchdog will automatically detect and fix issues when Xcode builds fail"
    echo "💡 Just build normally in Xcode - the watchdog will handle the rest!"
    echo ""
    
    # Check if workspace and scheme are provided
    if [ $# -ge 2 ]; then
        local workspace="$1"
        local scheme="$2"
        local configuration="${3:-Debug}"
        
        echo "🎯 Monitoring specific build:"
        echo "   Workspace: $workspace"
        echo "   Scheme: $scheme"
        echo "   Configuration: $configuration"
        echo ""
        
        monitor_xcode_build "$workspace" "$scheme" "$configuration"
    else
        echo "🔄 Starting general Xcode build monitoring..."
        echo "💡 The watchdog will monitor any Xcode build process"
        echo ""
        
        # Monitor for Xcode builds in general
        while true; do
            if detect_xcode_build; then
                wait_for_xcode_build
            fi
            sleep 5
        done
    fi
}

# Main function
main() {
    if [ $# -eq 0 ]; then
        echo "🛡️ Starting general Xcode build monitoring..."
        start_xcode_monitoring
    elif [ $# -eq 2 ] || [ $# -eq 3 ]; then
        echo "🛡️ Starting specific Xcode build monitoring..."
        start_xcode_monitoring "$@"
    else
        echo "Usage: $0 [workspace] [scheme] [configuration]"
        echo ""
        echo "Examples:"
        echo "  $0                                    # Monitor any Xcode build"
        echo "  $0 Runner.xcworkspace Runner Debug   # Monitor specific build"
        echo "  $0 Runner.xcworkspace Runner Release # Monitor specific build"
        exit 1
    fi
}

# Run the main function
main "$@" 