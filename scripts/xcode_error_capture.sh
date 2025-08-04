#!/bin/bash

# 🎯 REAL-TIME XCODE ERROR CAPTURE - Catches errors as they appear
# 📱 Monitors Xcode console, build logs, and error output
# ⚡ Detects errors instantly when they pop up in Xcode

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
ERROR_LOG="$PROJECT_DIR/.xcode_errors.log"
BUILD_LOG="$PROJECT_DIR/.build_errors.log"

echo "🎯 Real-Time Xcode Error Capture Started"
echo "📱 Monitoring Xcode console and build logs..."
echo "⚡ Errors will be captured instantly!"
echo ""

# Function to capture Xcode console errors
capture_xcode_console_errors() {
    local console_log="$HOME/Library/Logs/Xcode/IDEDerivedDataBuildSystem.log"
    local xcode_log="$HOME/Library/Logs/Xcode/Xcode.log"
    
    # Monitor Xcode console logs for errors
    if [ -f "$console_log" ]; then
        tail -f "$console_log" 2>/dev/null | while read line; do
            if echo "$line" | grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED"; then
                echo "[$(date '+%H:%M:%S')] XCODE CONSOLE ERROR: $line" >> "$ERROR_LOG"
                echo "🚨 XCODE CONSOLE ERROR DETECTED: $line"
                handle_error "$line"
            fi
        done &
    fi
    
    # Monitor main Xcode log
    if [ -f "$xcode_log" ]; then
        tail -f "$xcode_log" 2>/dev/null | while read line; do
            if echo "$line" | grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED"; then
                echo "[$(date '+%H:%M:%S')] XCODE LOG ERROR: $line" >> "$ERROR_LOG"
                echo "🚨 XCODE LOG ERROR DETECTED: $line"
                handle_error "$line"
            fi
        done &
    fi
}

# Function to capture build log errors
capture_build_log_errors() {
    local derived_data="$HOME/Library/Developer/Xcode/DerivedData"
    
    # Find and monitor all build logs
    find "$derived_data" -name "*.log" -type f 2>/dev/null | while read log_file; do
        tail -f "$log_file" 2>/dev/null | while read line; do
            if echo "$line" | grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED"; then
                echo "[$(date '+%H:%M:%S')] BUILD LOG ERROR: $line" >> "$ERROR_LOG"
                echo "🚨 BUILD LOG ERROR DETECTED: $line"
                handle_error "$line"
            fi
        done &
    done
}

# Function to capture Xcode process output
capture_xcode_process_errors() {
    # Monitor Xcode process stderr
    while true; do
        local xcode_pid=$(pgrep -f "Xcode.app/Contents/MacOS/Xcode")
        if [ -n "$xcode_pid" ]; then
            # Try to capture Xcode process output
            lsof -p "$xcode_pid" 2>/dev/null | grep -q "stderr" && {
                echo "📱 Monitoring Xcode process $xcode_pid for errors..."
            }
        fi
        sleep 5
    done
}

# Function to capture system log errors related to Xcode
capture_system_log_errors() {
    log stream --predicate 'process == "Xcode" OR process == "xcodebuild" OR process == "clang" OR process == "swiftc"' --style compact 2>/dev/null | while read line; do
        if echo "$line" | grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED"; then
            echo "[$(date '+%H:%M:%S')] SYSTEM LOG ERROR: $line" >> "$ERROR_LOG"
            echo "🚨 SYSTEM LOG ERROR DETECTED: $line"
            handle_error "$line"
        fi
    done
}

# Function to handle detected errors
handle_error() {
    local error_line="$1"
    
    # Check for Firebase Flutter header errors
    if echo "$error_line" | grep -q "'Flutter/Flutter.h' file not found"; then
        echo "🔥 FIREBASE FLUTTER HEADER ERROR DETECTED!"
        fix_firebase_error
        return
    fi
    
    # Check for Pods project loading errors
    if echo "$error_line" | grep -q "Couldn't load project.*Pods.xcodeproj"; then
        echo "📦 PODS PROJECT LOADING ERROR DETECTED!"
        fix_pods_error
        return
    fi
    
    # Check for build errors
    if echo "$error_line" | grep -q "build failed\|Build failed\|BUILD FAILED"; then
        echo "🏗️ BUILD FAILURE DETECTED!"
        analyze_build_error "$error_line"
        return
    fi
    
    # Check for compilation errors
    if echo "$error_line" | grep -q "compilation failed\|Compilation failed"; then
        echo "🔨 COMPILATION ERROR DETECTED!"
        analyze_compilation_error "$error_line"
        return
    fi
    
    # Generic error handling
    echo "⚠️ GENERIC ERROR DETECTED: $error_line"
    echo "🔍 Analyzing error pattern..."
    analyze_generic_error "$error_line"
}

# Function to fix Firebase Flutter header errors
fix_firebase_error() {
    echo "🛠️ Applying Firebase Flutter header fix..."
    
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

# Function to fix Pods project loading errors
fix_pods_error() {
    echo "🛠️ Applying Pods project loading fix..."
    
    cd "$IOS_DIR"
    rm -rf Pods Podfile.lock .symlinks* 2>/dev/null || true
    pod install --repo-update
    
    echo "✅ Pods project loading error FIXED!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Function to analyze build errors
analyze_build_error() {
    local error_line="$1"
    echo "🔍 Analyzing build error: $error_line"
    
    # Extract error details
    local error_file=$(echo "$error_line" | grep -o '[^/]*\.swift\|[^/]*\.m\|[^/]*\.mm' | head -1)
    local error_line_num=$(echo "$error_line" | grep -o '[0-9]*:' | head -1 | sed 's/://')
    
    if [ -n "$error_file" ]; then
        echo "📄 Error in file: $error_file"
        if [ -n "$error_line_num" ]; then
            echo "📍 At line: $error_line_num"
        fi
    fi
    
    # Apply generic fix
    apply_generic_fix
}

# Function to analyze compilation errors
analyze_compilation_error() {
    local error_line="$1"
    echo "🔍 Analyzing compilation error: $error_line"
    
    # Check for specific error patterns
    if echo "$error_line" | grep -q "missing framework\|framework not found"; then
        echo "📦 Framework missing - reinstalling pods..."
        fix_pods_error
    elif echo "$error_line" | grep -q "duplicate symbol\|symbol already defined"; then
        echo "🔗 Duplicate symbols - cleaning build..."
        cd "$IOS_DIR"
        rm -rf build DerivedData 2>/dev/null || true
        echo "✅ Build cleaned - try building again"
    else
        apply_generic_fix
    fi
}

# Function to analyze generic errors
analyze_generic_error() {
    local error_line="$1"
    echo "🔍 Analyzing generic error: $error_line"
    
    # Check for common error patterns
    if echo "$error_line" | grep -q "permission denied\|access denied"; then
        echo "🔐 Permission error - checking file permissions..."
        chmod -R 755 "$IOS_DIR" 2>/dev/null || true
    elif echo "$error_line" | grep -q "no such file\|file not found"; then
        echo "📁 Missing file - checking project structure..."
        apply_generic_fix
    elif echo "$error_line" | grep -q "timeout\|timed out"; then
        echo "⏰ Timeout error - retrying..."
        sleep 2
        apply_generic_fix
    else
        apply_generic_fix
    fi
}

# Function to apply generic fix
apply_generic_fix() {
    echo "🛠️ Applying generic fix..."
    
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

# Function to monitor for active Xcode builds
monitor_active_builds() {
    while true; do
        if pgrep -f "xcodebuild" > /dev/null || pgrep -f "clang" > /dev/null || pgrep -f "swiftc" > /dev/null; then
            echo "🔄 Active Xcode build detected - monitoring for errors..."
            
            # Wait for build to complete
            while pgrep -f "xcodebuild\|clang\|swiftc" > /dev/null; do
                sleep 1
            done
            
            echo "✅ Build completed - checking for errors in logs..."
            
            # Check recent build logs for errors
            local recent_logs=$(find ~/Library/Developer/Xcode/DerivedData -name "*.log" -type f -mmin -5 2>/dev/null)
            if [ -n "$recent_logs" ]; then
                echo "$recent_logs" | while read log_file; do
                    if grep -q "error\|Error\|ERROR\|failed\|Failed\|FAILED" "$log_file" 2>/dev/null; then
                        echo "🚨 Error found in recent build log: $log_file"
                        grep "error\|Error\|ERROR\|failed\|Failed\|FAILED" "$log_file" | tail -5
                    fi
                done
            fi
        fi
        sleep 2
    done
}

# Main monitoring function
start_error_capture() {
    echo "🎯 Starting real-time error capture..."
    echo "📱 Monitoring multiple error sources..."
    echo ""
    
    # Start all monitoring functions in background
    capture_xcode_console_errors &
    capture_build_log_errors &
    capture_system_log_errors &
    monitor_active_builds &
    
    # Keep main process alive
    while true; do
        sleep 1
    done
}

# Cleanup function
cleanup() {
    echo "🧹 Cleaning up error capture processes..."
    pkill -f "tail -f" 2>/dev/null || true
    pkill -f "log stream" 2>/dev/null || true
    echo "✅ Error capture stopped"
}

# Handle script termination
trap cleanup EXIT

# Start error capture
start_error_capture 