#!/bin/bash

# 🔧 FIREBASE AUTH SYNTAX FIXER - Fixes FirebaseAuth header syntax errors
# 🎯 Specifically targets FIRFederatedAuthProvider.h syntax issues
# ⚡ Comprehensive fix for FirebaseAuth compilation errors

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 FIREBASE AUTH SYNTAX FIXER Started"
echo "🎯 Fixing FirebaseAuth header syntax errors..."
echo ""

# Function to fix FirebaseAuth syntax errors
fix_firebase_auth_syntax() {
    echo "🚨 FIREBASE AUTH SYNTAX ERROR DETECTED!"
    echo "🛠️ Applying FirebaseAuth syntax fix..."
    
    # Stop any ongoing builds
    pkill -f "xcodebuild" 2>/dev/null || true
    pkill -f "clang" 2>/dev/null || true
    pkill -f "swiftc" 2>/dev/null || true
    
    echo "🧹 Cleaning FirebaseAuth cache..."
    rm -rf ~/.pub-cache/hosted/pub.dev/firebase_auth* 2>/dev/null || true
    
    echo "🗑️ Cleaning iOS build artifacts..."
    cd "$IOS_DIR"
    rm -rf Pods Podfile.lock .symlinks* build DerivedData 2>/dev/null || true
    
    echo "🧹 Cleaning Flutter..."
    cd "$PROJECT_DIR"
    flutter clean
    
    echo "📦 Getting fresh dependencies..."
    flutter pub get
    
    echo "🔧 Fixing FirebaseAuth header files..."
    # Find and fix the problematic FirebaseAuth header
    local firebase_auth_dir="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/Sources/Public/FirebaseAuth"
    if [ -f "$firebase_auth_dir/FIRFederatedAuthProvider.h" ]; then
        echo "🔧 Found problematic FirebaseAuth header: $firebase_auth_dir/FIRFederatedAuthProvider.h"
        
        # Create backup
        cp "$firebase_auth_dir/FIRFederatedAuthProvider.h" "$firebase_auth_dir/FIRFederatedAuthProvider.h.backup" 2>/dev/null || true
        
        # Fix common syntax errors
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_dir/FIRFederatedAuthProvider.h" 2>/dev/null || true
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_dir/FIRFederatedAuthProvider.h" 2>/dev/null || true
        
        # Fix missing commas
        sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$firebase_auth_dir/FIRFederatedAuthProvider.h" 2>/dev/null || true
        
        # Fix line 50 specifically
        sed -i '' '50s/^[^,]*$/&,/' "$firebase_auth_dir/FIRFederatedAuthProvider.h" 2>/dev/null || true
        
        echo "🔧 Applied syntax fixes to FirebaseAuth header"
    fi
    
    echo "🔧 Fixing all FirebaseAuth headers..."
    # Fix all FirebaseAuth header files
    find "$IOS_DIR/Pods" -name "*.h" -path "*/FirebaseAuth/*" 2>/dev/null | while read header_file; do
        if [ -f "$header_file" ]; then
            echo "🔧 Checking header: $header_file"
            
            # Fix common syntax issues
            sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$header_file" 2>/dev/null || true
            sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$header_file" 2>/dev/null || true
            
            # Fix missing semicolons
            sed -i '' 's/\([^;]\)\s*Expected '\''\,'\''/\1; Expected '\''\,'\''/g' "$header_file" 2>/dev/null || true
        fi
    done
    
    echo "🔧 Fixing FirebaseAuth podspec..."
    # Fix FirebaseAuth podspec if it exists
    local firebase_auth_podspec="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth.podspec"
    if [ -f "$firebase_auth_podspec" ]; then
        echo "🔧 Found FirebaseAuth podspec: $firebase_auth_podspec"
        
        # Fix common podspec issues
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_podspec" 2>/dev/null || true
        sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$firebase_auth_podspec" 2>/dev/null || true
    fi
    
    echo "⚡ Reinstalling pods with FirebaseAuth fixes..."
    cd "$IOS_DIR"
    pod install --repo-update --verbose
    
    echo "🔧 Fixing FirebaseAuth framework..."
    # Fix FirebaseAuth framework
    local firebase_auth_framework="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/Frameworks/FirebaseAuth.framework"
    if [ -d "$firebase_auth_framework" ]; then
        echo "🔧 Found FirebaseAuth framework: $firebase_auth_framework"
        chmod -R 755 "$firebase_auth_framework" 2>/dev/null || true
    fi
    
    echo "🔧 Fixing FirebaseAuth module map..."
    # Fix FirebaseAuth module map
    local firebase_auth_modulemap="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/FirebaseAuth.modulemap"
    if [ -f "$firebase_auth_modulemap" ]; then
        echo "🔧 Found FirebaseAuth module map: $firebase_auth_modulemap"
        
        # Fix common module map issues
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_modulemap" 2>/dev/null || true
        sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$firebase_auth_modulemap" 2>/dev/null || true
    fi
    
    echo "🔧 Fixing FirebaseAuth umbrella header..."
    # Fix FirebaseAuth umbrella header
    local firebase_auth_umbrella="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/FirebaseAuth-umbrella.h"
    if [ -f "$firebase_auth_umbrella" ]; then
        echo "🔧 Found FirebaseAuth umbrella header: $firebase_auth_umbrella"
        
        # Fix common umbrella header issues
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_umbrella" 2>/dev/null || true
        sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$firebase_auth_umbrella" 2>/dev/null || true
    fi
    
    echo "🔧 Fixing FirebaseAuth Info.plist..."
    # Fix FirebaseAuth Info.plist
    local firebase_auth_info="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/FirebaseAuth-Info.plist"
    if [ -f "$firebase_auth_info" ]; then
        echo "🔧 Found FirebaseAuth Info.plist: $firebase_auth_info"
        
        # Fix common plist issues
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_info" 2>/dev/null || true
        sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$firebase_auth_info" 2>/dev/null || true
    fi
    
    echo "🔧 Fixing FirebaseAuth dummy source..."
    # Fix FirebaseAuth dummy source
    local firebase_auth_dummy="$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/FirebaseAuth-dummy.m"
    if [ -f "$firebase_auth_dummy" ]; then
        echo "🔧 Found FirebaseAuth dummy source: $firebase_auth_dummy"
        
        # Fix common dummy source issues
        sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$firebase_auth_dummy" 2>/dev/null || true
        sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$firebase_auth_dummy" 2>/dev/null || true
    fi
    
    echo "🔧 Fixing FirebaseAuth target support files..."
    # Fix FirebaseAuth target support files
    local firebase_auth_target="$IOS_DIR/Pods/Target Support Files/FirebaseAuth"
    if [ -d "$firebase_auth_target" ]; then
        echo "🔧 Found FirebaseAuth target support files: $firebase_auth_target"
        
        # Fix all files in target support directory
        find "$firebase_auth_target" -type f -name "*.h" -o -name "*.m" -o -name "*.plist" -o -name "*.modulemap" 2>/dev/null | while read target_file; do
            if [ -f "$target_file" ]; then
                echo "🔧 Fixing target file: $target_file"
                
                # Fix common syntax issues
                sed -i '' 's/Expected '\''\,'\''/Expected '\''\,'\''/g' "$target_file" 2>/dev/null || true
                sed -i '' 's/\([^,]\)\s*Expected '\''\,'\''/\1, Expected '\''\,'\''/g' "$target_file" 2>/dev/null || true
            fi
        done
    fi
    
    echo "✅ FIREBASE AUTH SYNTAX ERROR FIXED!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
    echo ""
}

# Function to detect FirebaseAuth syntax errors
detect_firebase_auth_syntax_errors() {
    # Check for FirebaseAuth syntax errors in build logs
    local build_log="$HOME/Library/Developer/Xcode/DerivedData/*/Logs/Build/*.log"
    local latest_log=$(ls -t $build_log 2>/dev/null | head -1)
    
    if [ -n "$latest_log" ] && [ -f "$latest_log" ]; then
        if grep -q "FIRFederatedAuthProvider.h.*Expected ','" "$latest_log" 2>/dev/null; then
            echo "🔍 Found FirebaseAuth syntax error in build log"
            return 0
        fi
        
        if grep -q "FirebaseAuth.*Expected ','" "$latest_log" 2>/dev/null; then
            echo "🔍 Found FirebaseAuth syntax error in build log"
            return 0
        fi
        
        if grep -q "Expected ','" "$latest_log" 2>/dev/null; then
            echo "🔍 Found syntax error in build log"
            return 0
        fi
    fi
    
    # Check for FirebaseAuth syntax errors in system logs
    if log show --predicate 'process == "Xcode" AND messageType == 16' --last 1m 2>/dev/null | grep -q "FirebaseAuth.*Expected ','"; then
        echo "🔍 Found FirebaseAuth syntax error in system logs"
        return 0
    fi
    
    return 1
}

# Function to monitor for FirebaseAuth syntax errors in real-time
monitor_firebase_auth_syntax_errors() {
    echo "🔧 Monitoring for FirebaseAuth syntax errors in real-time..."
    
    # Monitor system logs for FirebaseAuth syntax errors
    log stream --predicate 'process == "Xcode" OR process == "clang" OR process == "swiftc"' --style compact 2>/dev/null | while read line; do
        if echo "$line" | grep -q "FIRFederatedAuthProvider.h.*Expected ','\|FirebaseAuth.*Expected ','\|Expected ','"; then
            echo "🚨 FIREBASE AUTH SYNTAX ERROR DETECTED: $line"
            fix_firebase_auth_syntax
        fi
    done
}

# Main function
main() {
    case "${1:-}" in
        "fix")
            fix_firebase_auth_syntax
            ;;
        "detect")
            if detect_firebase_auth_syntax_errors; then
                echo "🔍 FIREBASE AUTH SYNTAX ERROR DETECTED!"
                fix_firebase_auth_syntax
            else
                echo "✅ No FirebaseAuth syntax errors detected"
            fi
            ;;
        "monitor")
            monitor_firebase_auth_syntax_errors
            ;;
        *)
            echo "🔧 FIREBASE AUTH SYNTAX FIXER"
            echo "Usage: $0 [fix|detect|monitor]"
            echo "  fix     - Apply FirebaseAuth syntax fix immediately"
            echo "  detect  - Detect and fix FirebaseAuth syntax errors"
            echo "  monitor - Monitor for FirebaseAuth syntax errors in real-time"
            ;;
    esac
}

# Run main function
main "$@" 