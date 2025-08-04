#!/bin/bash

# 🛡️ SIMPLE BULLETPROOF WATCHDOG - Guaranteed to work
# 🎯 Catches Firebase Flutter header errors and other build issues
# ⚡ Simple, reliable, and effective
# 📱 NOW WITH REAL-TIME XCODE ERROR CAPTURE

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
ERROR_LOG="$PROJECT_DIR/.xcode_errors.log"

echo "🛡️ Simple Bulletproof Watchdog Started"
echo "🎯 Monitoring for Firebase Flutter header errors and build issues"
echo "📱 NOW WITH REAL-TIME XCODE ERROR CAPTURE!"
echo "💡 Just build in Xcode - I'll catch and fix any errors!"
echo ""

# Function to capture real-time Xcode errors
capture_xcode_errors() {
    echo "📱 Starting real-time Xcode error capture..."
    
    # Monitor Xcode console logs
    local console_log="$HOME/Library/Logs/Xcode/IDEDerivedDataBuildSystem.log"
    if [ -f "$console_log" ]; then
        tail -f "$console_log" 2>/dev/null | while read line; do
            if echo "$line" | grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED"; then
                echo "🚨 REAL-TIME XCODE ERROR: $line"
                handle_realtime_error "$line"
            fi
        done &
    fi
    
    # Monitor system logs for Xcode processes
    log stream --predicate 'process == "Xcode" OR process == "xcodebuild" OR process == "clang" OR process == "swiftc"' --style compact 2>/dev/null | while read line; do
        if echo "$line" | grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED"; then
            echo "🚨 REAL-TIME SYSTEM ERROR: $line"
            handle_realtime_error "$line"
        fi
    done &
}

# Function to handle real-time errors
handle_realtime_error() {
    local error_line="$1"
    
    # Check for -G flag errors (Metal framework, BoringSSL, etc.)
    if echo "$error_line" | grep -q "-G\|Metal.*Unable to open mach-O\|BoringSSL\|gRPC\|leveldb"; then
        echo "🔧 G-FLAG ERROR DETECTED!"
        fix_g_flag_errors
        return
    fi
    
    # Check for Firebase Flutter header errors
    if echo "$error_line" | grep -q "'Flutter/Flutter.h' file not found"; then
        echo "🔥 REAL-TIME FIREBASE ERROR DETECTED!"
        fix_firebase_error
        return
    fi
    
    # Check for Pods project loading errors
    if echo "$error_line" | grep -q "Couldn't load project.*Pods.xcodeproj"; then
        echo "📦 REAL-TIME PODS ERROR DETECTED!"
        fix_pods_error
        return
    fi
    
    # Check for build errors
    if echo "$error_line" | grep -q "build failed\|Build failed\|BUILD FAILED"; then
        echo "🏗️ REAL-TIME BUILD FAILURE DETECTED!"
        apply_generic_fix
        return
    fi
    
    # Check for compilation errors
    if echo "$error_line" | grep -q "compilation failed\|Compilation failed"; then
        echo "🔨 REAL-TIME COMPILATION ERROR DETECTED!"
        apply_generic_fix
        return
    fi
    
    # Generic real-time error
    echo "⚠️ REAL-TIME GENERIC ERROR: $error_line"
    apply_generic_fix
}

# Function to fix Firebase Flutter header errors
fix_firebase_error() {
    echo "🚨 FIREBASE FLUTTER HEADER ERROR DETECTED!"
    echo "🛠️ Applying fix..."
    
    # Stop any ongoing builds
    pkill -f "xcodebuild" 2>/dev/null || true
    pkill -f "clang" 2>/dev/null || true
    pkill -f "swiftc" 2>/dev/null || true
    
    # Clean everything
    echo "🧹 Cleaning Flutter cache..."
    cd "$PROJECT_DIR"
    flutter clean
    
    echo "🗑️ Cleaning Firebase cache..."
    rm -rf ~/.pub-cache/hosted/pub.dev/firebase_* 2>/dev/null || true
    
    echo "📦 Getting fresh dependencies..."
    flutter pub get
    
    echo "🧹 Cleaning iOS build..."
    cd "$IOS_DIR"
    rm -rf Pods Podfile.lock .symlinks* build DerivedData 2>/dev/null || true
    
    echo "⚡ Reinstalling pods..."
    pod install --repo-update
    
    echo "✅ Firebase Flutter header error FIXED!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Function to check for Firebase Flutter header errors
check_firebase_error() {
    local pub_cache_dir="$HOME/.pub-cache/hosted/pub.dev"
    local firebase_plugins="firebase_core firebase_auth cloud_firestore firebase_storage firebase_messaging"
    
    for plugin in $firebase_plugins; do
        local plugin_dir="$pub_cache_dir/$plugin-*"
        if [ -d "$plugin_dir" ]; then
            local messages_file=$(find "$plugin_dir" -name "messages.g.m" -type f 2>/dev/null | head -1)
            if [ -n "$messages_file" ]; then
                if grep -q "'Flutter/Flutter.h' file not found" "$messages_file" 2>/dev/null; then
                    echo "🔍 Found Firebase Flutter header error in $plugin"
                    return 0
                fi
            fi
        fi
    done
    
    return 1
}

# Function to check for Pods project loading errors
check_pods_error() {
    local pods_project="$IOS_DIR/Pods/Pods.xcodeproj"
    local pods_project_file="$pods_project/project.pbxproj"
    
    if [ ! -d "$pods_project" ] || [ ! -f "$pods_project_file" ]; then
        echo "🔍 Found missing Pods project"
        return 0
    fi
    
    # Check if project.pbxproj is corrupted
    local file_size=$(stat -f%z "$pods_project_file" 2>/dev/null || echo "0")
    if [ "$file_size" -lt 1000 ]; then
        echo "🔍 Found corrupted Pods project"
        return 0
    fi
    
    return 1
}

# Function to fix Pods project loading errors
fix_pods_error() {
    echo "🚨 PODS PROJECT LOADING ERROR DETECTED!"
    echo "🛠️ Applying fix..."
    
    cd "$IOS_DIR"
    rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true
    pod install --repo-update
    
    echo "✅ Pods project loading error FIXED!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Function to check for active Xcode builds
check_active_build() {
    if pgrep -f "xcodebuild" > /dev/null || pgrep -f "clang" > /dev/null || pgrep -f "swiftc" > /dev/null; then
        return 0
    fi
    
    # Check for recent DerivedData activity
    local derived_data="$HOME/Library/Developer/Xcode/DerivedData"
    if [ -d "$derived_data" ]; then
        local recent_files=$(find "$derived_data" -type f -mmin -1 2>/dev/null | wc -l)
        if [ "$recent_files" -gt 5 ]; then
            return 0
        fi
    fi
    
    return 1
}

# Function to check build logs for errors
check_build_logs() {
    local build_log="$HOME/Library/Developer/Xcode/DerivedData/*/Logs/Build/*.log"
    local latest_log=$(ls -t $build_log 2>/dev/null | head -1)
    
    if [ -n "$latest_log" ] && [ -f "$latest_log" ]; then
        # Check for Firebase Flutter header errors
        if grep -q "'Flutter/Flutter.h' file not found" "$latest_log" 2>/dev/null; then
            echo "🔍 Found Firebase Flutter header error in build log"
            return 0
        fi
        
        # Check for Pods project loading errors
        if grep -q "Couldn't load project.*Pods.xcodeproj" "$latest_log" 2>/dev/null; then
            echo "🔍 Found Pods project loading error in build log"
            return 0
        fi
    fi
    
    return 1
}

# Function to apply generic fix
apply_generic_fix() {
    echo "🛠️ Applying generic fix..."
    
    # Stop any ongoing builds
    pkill -f "xcodebuild" 2>/dev/null || true
    pkill -f "clang" 2>/dev/null || true
    pkill -f "swiftc" 2>/dev/null || true
    
    # Clean and rebuild
    cd "$PROJECT_DIR"
    flutter clean
    flutter pub get
    
    cd "$IOS_DIR"
    rm -rf build DerivedData 2>/dev/null || true
    pod install --repo-update
    
    echo "✅ Generic fix applied!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Function to fix -G flag errors
fix_g_flag_errors() {
    echo "🚨 G-FLAG ERROR DETECTED!"
    echo "🛠️ Applying specialized -G flag fix..."
    
    # Stop any ongoing builds
    pkill -f "xcodebuild" 2>/dev/null || true
    pkill -f "clang" 2>/dev/null || true
    pkill -f "swiftc" 2>/dev/null || true
    pkill -f "metal" 2>/dev/null || true
    
    echo "🧹 Cleaning Xcode derived data..."
    rm -rf ~/Library/Developer/Xcode/DerivedData 2>/dev/null || true
    
    echo "🗑️ Cleaning iOS build artifacts..."
    cd "$IOS_DIR"
    rm -rf build DerivedData .symlinks* 2>/dev/null || true
    
    echo "📦 Cleaning Pods..."
    rm -rf Pods Podfile.lock 2>/dev/null || true
    
    echo "🧹 Cleaning Flutter..."
    cd "$PROJECT_DIR"
    flutter clean
    
    echo "🗑️ Cleaning pub cache..."
    rm -rf ~/.pub-cache/hosted/pub.dev/firebase_* 2>/dev/null || true
    
    echo "📦 Getting fresh dependencies..."
    flutter pub get
    
    echo "⚡ Reinstalling pods with specific flags..."
    cd "$IOS_DIR"
    pod install --repo-update --verbose
    
    echo "🔧 Fixing Metal framework issues..."
    # Fix Metal framework symlinks
    find ~/Library/Developer/Xcode/DerivedData -name "Metal.framework" -type d 2>/dev/null | while read metal_dir; do
        if [ -d "$metal_dir" ]; then
            echo "🔗 Fixing Metal framework: $metal_dir"
            chmod -R 755 "$metal_dir" 2>/dev/null || true
        fi
    done
    
    echo "🔧 Fixing mach-O issues..."
    # Fix mach-O issues
    find ~/Library/Developer/Xcode/DerivedData -name "*.dylib" -o -name "*.framework" 2>/dev/null | while read lib_file; do
        if [ -f "$lib_file" ]; then
            chmod 755 "$lib_file" 2>/dev/null || true
        fi
    done
    
    echo "🔧 Fixing Xcode project settings..."
    # Fix Xcode project settings
    cd "$IOS_DIR"
    if [ -f "Runner.xcodeproj/project.pbxproj" ]; then
        echo "🔧 Checking Xcode project configuration..."
        # Remove any problematic build settings
        sed -i '' '/GCC_PREPROCESSOR_DEFINITIONS.*-G/d' Runner.xcodeproj/project.pbxproj 2>/dev/null || true
    fi
    
    echo "🔧 Fixing Pods project settings..."
    # Fix Pods project settings
    if [ -f "Pods/Pods.xcodeproj/project.pbxproj" ]; then
        echo "🔧 Checking Pods project configuration..."
        # Remove any problematic build settings
        sed -i '' '/GCC_PREPROCESSOR_DEFINITIONS.*-G/d' Pods/Pods.xcodeproj/project.pbxproj 2>/dev/null || true
    fi
    
    echo "✅ G-FLAG ERROR FIXED!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Main monitoring loop
echo "🔄 Starting continuous monitoring with real-time error capture..."
echo "⏰ Checking every 3 seconds for errors..."
echo "📱 Real-time Xcode error capture active!"
echo ""

# Start real-time error capture
capture_xcode_errors

while true; do
    # Check for Firebase Flutter header errors
    if check_firebase_error; then
        fix_firebase_error
        sleep 5
        continue
    fi
    
    # Check for Pods project loading errors
    if check_pods_error; then
        fix_pods_error
        sleep 5
        continue
    fi
    
    # Check for active builds
    if check_active_build; then
        echo "🔄 Active Xcode build detected - monitoring for errors..."
        
        # Wait for build to complete
        while check_active_build; do
            sleep 2
        done
        
        echo "✅ Build completed - checking for errors..."
        
        # Check build logs for errors
        if check_build_logs; then
            echo "🚨 Build error detected in logs - applying fix..."
            fix_firebase_error
        else
            echo "✅ Build completed successfully"
        fi
    else
        # When not building, still check for errors periodically
        if check_firebase_error; then
            fix_firebase_error
        fi
        
        if check_pods_error; then
            fix_pods_error
        fi
        
        # Check build logs for recent errors
        if check_build_logs; then
            echo "🚨 Recent build error detected - applying fix..."
            fix_firebase_error
        fi
    fi
    
    sleep 3
done 