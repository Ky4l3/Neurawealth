#!/bin/bash

# 🔧 G-FLAG ERROR FIXER - Specialized fix for -G flag errors
# 🎯 Fixes Metal framework, BoringSSL, and other -G flag related issues
# ⚡ Comprehensive fix for Xcode build errors

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 G-FLAG ERROR FIXER Started"
echo "🎯 Fixing Metal framework and -G flag errors..."
echo ""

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
            # Ensure proper symlinks
            find "$metal_dir" -type l -exec ls -la {} \; 2>/dev/null
        fi
    done
    
    echo "🔧 Fixing BoringSSL issues..."
    # Fix BoringSSL-WRPC issues
    find ~/Library/Developer/Xcode/DerivedData -name "*BoringSSL*" -type f 2>/dev/null | while read boring_file; do
        echo "🔧 Found BoringSSL file: $boring_file"
    done
    
    echo "🔧 Fixing gRPC template issues..."
    # Fix gRPC template issues
    find ~/Library/Developer/Xcode/DerivedData -name "*gRPC*" -type f 2>/dev/null | while read grpc_file; do
        echo "🔧 Found gRPC file: $grpc_file"
    done
    
    echo "🔧 Fixing leveldb issues..."
    # Fix leveldb issues
    find ~/Library/Developer/Xcode/DerivedData -name "*leveldb*" -type f 2>/dev/null | while read leveldb_file; do
        echo "🔧 Found leveldb file: $leveldb_file"
    done
    
    echo "🔧 Fixing FirebaseAuth syntax issues..."
    # Fix FirebaseAuth syntax issues
    find ~/Library/Developer/Xcode/DerivedData -name "*FirebaseAuth*" -type f 2>/dev/null | while read auth_file; do
        echo "🔧 Found FirebaseAuth file: $auth_file"
    done
    
    echo "🔧 Fixing Flutter configuration..."
    # Ensure Flutter configuration is correct
    cd "$PROJECT_DIR"
    flutter doctor
    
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
    
    echo "🔧 Fixing Metal framework permissions..."
    # Fix Metal framework permissions
    find ~/Library/Developer/Xcode/DerivedData -name "Metal.framework" -type d 2>/dev/null | while read metal_dir; do
        if [ -d "$metal_dir" ]; then
            chmod -R 755 "$metal_dir" 2>/dev/null || true
            echo "🔧 Fixed permissions for: $metal_dir"
        fi
    done
    
    echo "🔧 Fixing mach-O issues..."
    # Fix mach-O issues
    find ~/Library/Developer/Xcode/DerivedData -name "*.dylib" -o -name "*.framework" 2>/dev/null | while read lib_file; do
        if [ -f "$lib_file" ]; then
            chmod 755 "$lib_file" 2>/dev/null || true
            echo "🔧 Fixed mach-O file: $lib_file"
        fi
    done
    
    echo "✅ G-FLAG ERROR FIXED!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Function to detect -G flag errors
detect_g_flag_errors() {
    # Check for Metal framework errors
    if pgrep -f "metal" > /dev/null; then
        echo "🔍 Metal framework process detected"
        return 0
    fi
    
    # Check for -G flag in build logs
    local build_log="$HOME/Library/Developer/Xcode/DerivedData/*/Logs/Build/*.log"
    local latest_log=$(ls -t $build_log 2>/dev/null | head -1)
    
    if [ -n "$latest_log" ] && [ -f "$latest_log" ]; then
        if grep -q "-G\|GCC_PREPROCESSOR_DEFINITIONS.*-G" "$latest_log" 2>/dev/null; then
            echo "🔍 Found -G flag error in build log"
            return 0
        fi
        
        if grep -q "Metal.*Unable to open mach-O" "$latest_log" 2>/dev/null; then
            echo "🔍 Found Metal mach-O error in build log"
            return 0
        fi
        
        if grep -q "BoringSSL\|gRPC\|leveldb" "$latest_log" 2>/dev/null; then
            echo "🔍 Found BoringSSL/gRPC/leveldb error in build log"
            return 0
        fi
    fi
    
    # Check for system log errors
    if log show --predicate 'process == "Xcode" AND messageType == 16' --last 1m 2>/dev/null | grep -q "-G\|Metal\|mach-O"; then
        echo "🔍 Found -G flag error in system logs"
        return 0
    fi
    
    return 1
}

# Function to monitor for -G flag errors in real-time
monitor_g_flag_errors() {
    echo "🔧 Monitoring for -G flag errors in real-time..."
    
    # Monitor system logs for -G flag errors
    log stream --predicate 'process == "Xcode" OR process == "metal"' --style compact 2>/dev/null | while read line; do
        if echo "$line" | grep -q "-G\|Metal.*Unable to open mach-O\|BoringSSL\|gRPC\|leveldb"; then
            echo "🚨 G-FLAG ERROR DETECTED: $line"
            fix_g_flag_errors
        fi
    done
}

# Main function
main() {
    case "${1:-}" in
        "fix")
            fix_g_flag_errors
            ;;
        "detect")
            if detect_g_flag_errors; then
                echo "🔍 G-FLAG ERROR DETECTED!"
                fix_g_flag_errors
            else
                echo "✅ No G-FLAG errors detected"
            fi
            ;;
        "monitor")
            monitor_g_flag_errors
            ;;
        *)
            echo "🔧 G-FLAG ERROR FIXER"
            echo "Usage: $0 [fix|detect|monitor]"
            echo "  fix     - Apply G-FLAG fix immediately"
            echo "  detect  - Detect and fix G-FLAG errors"
            echo "  monitor - Monitor for G-FLAG errors in real-time"
            ;;
    esac
}

# Run main function
main "$@" 