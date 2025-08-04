#!/bin/bash

# 🔧 FIREBASE NETWORK & DEPENDENCY FIXER
# 🚀 Comprehensive solution for BoringSSL-GRPC and Firebase issues
# 🔒 Handles network connectivity, cache corruption, and dependency conflicts

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
LOG_FILE="$PROJECT_DIR/.firebase_fix.log"

# Initialize logging
log_message() {
    local level="$1"
    local message="$2"
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

# Network connectivity test
test_network_connectivity() {
    log_message "INFO" "Testing network connectivity..."
    
    local test_urls=(
        "https://github.com"
        "https://cocoapods.org"
        "https://pub.dev"
        "https://firebase.google.com"
    )
    
    for url in "${test_urls[@]}"; do
        if curl -s --connect-timeout 10 --max-time 30 "$url" > /dev/null; then
            log_message "SUCCESS" "Network connectivity to $url: OK"
        else
            log_message "ERROR" "Network connectivity to $url: FAILED"
            return 1
        fi
    done
    
    return 0
}

# Fix Git configuration for large repositories
fix_git_config() {
    log_message "INFO" "Fixing Git configuration for large repositories..."
    
    # Increase Git buffer size for large files
    git config --global http.postBuffer 524288000
    git config --global http.maxRequestBuffer 100M
    git config --global core.compression 9
    git config --global http.lowSpeedLimit 0
    git config --global http.lowSpeedTime 999999
    
    # Configure Git for better network handling
    git config --global http.version HTTP/1.1
    git config --global http.extraHeader "AUTHORIZATION: basic *"
    
    log_message "SUCCESS" "Git configuration updated for large repositories"
}

# Clear CocoaPods cache
clear_cocoapods_cache() {
    log_message "INFO" "Clearing CocoaPods cache..."
    
    # Remove CocoaPods cache
    rm -rf ~/.cocoapods/repos 2>/dev/null || true
    rm -rf ~/.cocoapods/specs 2>/dev/null || true
    rm -rf ~/Library/Caches/CocoaPods 2>/dev/null || true
    
    # Clear CocoaPods derived data
    rm -rf ~/Library/Developer/Xcode/DerivedData 2>/dev/null || true
    
    log_message "SUCCESS" "CocoaPods cache cleared"
}

# Fix BoringSSL-GRPC specific issues
fix_boringssl_grpc() {
    log_message "INFO" "Fixing BoringSSL-GRPC specific issues..."
    
    cd "$IOS_DIR"
    
    # Remove existing BoringSSL-GRPC if present
    if [ -d "Pods/BoringSSL-GRPC" ]; then
        log_message "INFO" "Removing existing BoringSSL-GRPC..."
        rm -rf Pods/BoringSSL-GRPC
    fi
    
    # Update Podfile to use specific BoringSSL-GRPC version
    if ! grep -q "BoringSSL-GRPC" Podfile; then
        log_message "INFO" "Adding BoringSSL-GRPC configuration to Podfile..."
        cat >> Podfile << 'EOF'

# BoringSSL-GRPC specific configuration
pod 'BoringSSL-GRPC', :git => 'https://github.com/firebase/boringssl-SwiftPM.git', :tag => '0.0.24'
EOF
    fi
    
    log_message "SUCCESS" "BoringSSL-GRPC configuration updated"
}

# Alternative BoringSSL-GRPC installation method
install_boringssl_grpc_alternative() {
    log_message "INFO" "Attempting alternative BoringSSL-GRPC installation..."
    
    cd "$IOS_DIR"
    
    # Method 1: Use specific git repository
    if ! pod install --repo-update --verbose; then
        log_message "WARN" "Standard installation failed, trying alternative method..."
        
        # Method 2: Manual download and placement
        local temp_dir=$(mktemp -d)
        cd "$temp_dir"
        
        # Clone BoringSSL-GRPC manually
        if git clone --depth 1 --branch 0.0.24 https://github.com/firebase/boringssl-SwiftPM.git BoringSSL-GRPC; then
            # Copy to Pods directory
            cp -R BoringSSL-GRPC "$IOS_DIR/Pods/" 2>/dev/null || true
            log_message "SUCCESS" "BoringSSL-GRPC manually installed"
        else
            log_message "ERROR" "Manual BoringSSL-GRPC installation failed"
            return 1
        fi
        
        # Cleanup
        cd "$IOS_DIR"
        rm -rf "$temp_dir"
    fi
}

# Fix Firebase dependencies
fix_firebase_dependencies() {
    log_message "INFO" "Fixing Firebase dependencies..."
    
    cd "$PROJECT_DIR"
    
    # Clean Flutter cache
    flutter clean
    flutter pub cache clean
    
    # Remove Firebase cache
    rm -rf ~/.pub-cache/hosted/pub.dev/firebase_* 2>/dev/null || true
    
    # Get dependencies
    flutter pub get
    
    log_message "SUCCESS" "Firebase dependencies updated"
}

# Comprehensive network fix
comprehensive_network_fix() {
    log_message "INFO" "Starting comprehensive network fix..."
    
    echo "🔧 COMPREHENSIVE FIREBASE NETWORK FIX"
    echo "🌐 Testing network connectivity..."
    
    # Test network connectivity
    if ! test_network_connectivity; then
        echo "❌ Network connectivity issues detected"
        echo "💡 Please check your internet connection and try again"
        return 1
    fi
    
    echo "✅ Network connectivity: OK"
    echo "🔧 Fixing Git configuration..."
    
    # Fix Git configuration
    fix_git_config
    
    echo "🧹 Clearing CocoaPods cache..."
    
    # Clear CocoaPods cache
    clear_cocoapods_cache
    
    echo "🔧 Fixing BoringSSL-GRPC configuration..."
    
    # Fix BoringSSL-GRPC
    fix_boringssl_grpc
    
    echo "📦 Updating Firebase dependencies..."
    
    # Fix Firebase dependencies
    fix_firebase_dependencies
    
    echo "⚡ Installing pods with network optimizations..."
    
    # Install pods with retry logic
    cd "$IOS_DIR"
    local retry_count=0
    local max_retries=3
    
    while [ $retry_count -lt $max_retries ]; do
        if pod install --repo-update --verbose; then
            echo "✅ Pod installation successful!"
            break
        else
            retry_count=$((retry_count + 1))
            echo "⚠️ Pod installation failed, retry $retry_count/$max_retries"
            
            if [ $retry_count -lt $max_retries ]; then
                echo "🔄 Trying alternative installation method..."
                install_boringssl_grpc_alternative
            fi
        fi
    done
    
    if [ $retry_count -eq $max_retries ]; then
        echo "❌ All installation methods failed"
        return 1
    fi
    
    echo "🎉 Comprehensive network fix completed successfully!"
    echo "🔄 You can now build in Xcode (Cmd+B)"
}

# Quick fix for immediate issues
quick_fix() {
    log_message "INFO" "Applying quick fix..."
    
    echo "⚡ QUICK FIREBASE NETWORK FIX"
    
    cd "$IOS_DIR"
    
    # Quick cleanup
    rm -rf Pods Podfile.lock 2>/dev/null || true
    
    # Quick pod install
    if pod install --repo-update; then
        echo "✅ Quick fix successful!"
    else
        echo "❌ Quick fix failed, trying comprehensive fix..."
        comprehensive_network_fix
    fi
}

# Main function
main() {
    echo "🔧 FIREBASE NETWORK & DEPENDENCY FIXER"
    echo "🚀 Comprehensive solution for BoringSSL-GRPC and Firebase issues"
    echo ""
    
    case "${1:-comprehensive}" in
        "quick")
            quick_fix
            ;;
        "comprehensive")
            comprehensive_network_fix
            ;;
        "test")
            test_network_connectivity
            ;;
        "clean")
            clear_cocoapods_cache
            ;;
        *)
            echo "Usage: $0 [quick|comprehensive|test|clean]"
            echo ""
            echo "Options:"
            echo "  quick         - Quick fix for immediate issues"
            echo "  comprehensive - Full network and dependency fix"
            echo "  test          - Test network connectivity"
            echo "  clean         - Clear CocoaPods cache"
            echo ""
            echo "💡 Recommended: $0 comprehensive"
            exit 1
            ;;
    esac
}

# Run main function
main "$@" 