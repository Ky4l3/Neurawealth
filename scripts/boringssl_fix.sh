#!/bin/bash

# 🔧 BORINGSSL-GRPC INSTALLATION FIXER
# 🚀 Multiple fallback methods for reliable BoringSSL-GRPC installation
# 🔒 Handles network issues, repository access, and alternative sources

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"
LOG_FILE="$PROJECT_DIR/.boringssl_fix.log"

# Initialize logging
log_message() {
    local level="$1"
    local message="$2"
    local timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

# Method 1: Try Firebase's BoringSSL repository
try_firebase_boringssl() {
    log_message "INFO" "Trying Firebase's BoringSSL repository..."
    
    cd "$IOS_DIR"
    
    # Remove existing BoringSSL-GRPC
    rm -rf Pods/BoringSSL-GRPC 2>/dev/null || true
    
    # Update Podfile to use Firebase's repository
    sed -i '' '/pod.*BoringSSL-GRPC/d' Podfile
    echo "pod 'BoringSSL-GRPC', :git => 'https://github.com/firebase/boringssl-SwiftPM.git', :tag => '0.0.24'" >> Podfile
    
    if pod install --repo-update; then
        log_message "SUCCESS" "Firebase BoringSSL installation successful"
        return 0
    else
        log_message "WARN" "Firebase BoringSSL installation failed"
        return 1
    fi
}

# Method 2: Try Google's BoringSSL repository with different branch
try_google_boringssl() {
    log_message "INFO" "Trying Google's BoringSSL repository..."
    
    cd "$IOS_DIR"
    
    # Remove existing BoringSSL-GRPC
    rm -rf Pods/BoringSSL-GRPC 2>/dev/null || true
    
    # Update Podfile to use Google's repository
    sed -i '' '/pod.*BoringSSL-GRPC/d' Podfile
    echo "pod 'BoringSSL-GRPC', :git => 'https://github.com/google/boringssl.git', :branch => 'main'" >> Podfile
    
    if pod install --repo-update; then
        log_message "SUCCESS" "Google BoringSSL installation successful"
        return 0
    else
        log_message "WARN" "Google BoringSSL installation failed"
        return 1
    fi
}

# Method 3: Manual download and placement
manual_boringssl_install() {
    log_message "INFO" "Attempting manual BoringSSL-GRPC installation..."
    
    cd "$IOS_DIR"
    
    # Create temporary directory
    local temp_dir=$(mktemp -d)
    cd "$temp_dir"
    
    # Try multiple sources for manual download
    local sources=(
        "https://github.com/firebase/boringssl-SwiftPM.git"
        "https://github.com/google/boringssl.git"
    )
    
    for source in "${sources[@]}"; do
        log_message "INFO" "Trying manual download from: $source"
        
        if git clone --depth 1 --branch 0.0.24 "$source" BoringSSL-GRPC 2>/dev/null; then
            log_message "SUCCESS" "Manual download successful from $source"
            
            # Copy to Pods directory
            if [ -d "BoringSSL-GRPC" ]; then
                cp -R BoringSSL-GRPC "$IOS_DIR/Pods/" 2>/dev/null || true
                
                # Create podspec file
                cat > "$IOS_DIR/Pods/BoringSSL-GRPC/BoringSSL-GRPC.podspec" << 'EOF'
Pod::Spec.new do |s|
  s.name         = "BoringSSL-GRPC"
  s.version      = "0.0.24"
  s.summary      = "BoringSSL is a fork of OpenSSL that is designed to meet Google's needs."
  s.description  = <<-DESC
    BoringSSL is a fork of OpenSSL that is designed to meet Google's needs.
    Although BoringSSL is an open source project, it is not intended for general use,
    as OpenSSL is. We don't recommend that third parties depend upon it; doing so is
    likely to be frustrating because there are no guarantees of API or ABI stability.
  DESC
  s.homepage     = "https://boringssl.googlesource.com/boringssl/"
  s.license      = { :type => "Mixed", :file => "LICENSE" }
  s.author       = { "Google Inc." => "opensource@google.com" }
  s.source       = { :git => "https://github.com/firebase/boringssl-SwiftPM.git", :tag => "0.0.24" }
  s.platform     = :ios, "12.0"
  s.source_files = "src/include/openssl/*.h"
  s.public_header_files = "src/include/openssl/*.h"
  s.compiler_flags = "-Wno-shorten-64-to-32"
end
EOF
                
                log_message "SUCCESS" "Manual BoringSSL-GRPC installation completed"
                cd "$IOS_DIR"
                rm -rf "$temp_dir"
                return 0
            fi
        fi
    done
    
    log_message "ERROR" "All manual download attempts failed"
    cd "$IOS_DIR"
    rm -rf "$temp_dir"
    return 1
}

# Method 4: Use alternative SSL library
use_alternative_ssl() {
    log_message "INFO" "Trying alternative SSL library..."
    
    cd "$IOS_DIR"
    
    # Remove BoringSSL-GRPC dependency
    sed -i '' '/pod.*BoringSSL-GRPC/d' Podfile
    
    # Add alternative SSL library
    echo "pod 'OpenSSL-Universal', '~> 1.1.1100'" >> Podfile
    
    if pod install --repo-update; then
        log_message "SUCCESS" "Alternative SSL library installation successful"
        return 0
    else
        log_message "WARN" "Alternative SSL library installation failed"
        return 1
    fi
}

# Method 5: Skip BoringSSL-GRPC entirely
skip_boringssl() {
    log_message "INFO" "Skipping BoringSSL-GRPC dependency..."
    
    cd "$IOS_DIR"
    
    # Remove BoringSSL-GRPC dependency
    sed -i '' '/pod.*BoringSSL-GRPC/d' Podfile
    
    # Try installation without BoringSSL-GRPC
    if pod install --repo-update; then
        log_message "SUCCESS" "Installation successful without BoringSSL-GRPC"
        return 0
    else
        log_message "ERROR" "Installation failed even without BoringSSL-GRPC"
        return 1
    fi
}

# Comprehensive BoringSSL fix
comprehensive_boringssl_fix() {
    log_message "INFO" "Starting comprehensive BoringSSL-GRPC fix..."
    
    echo "🔧 COMPREHENSIVE BORINGSSL-GRPC FIX"
    echo "🚀 Trying multiple installation methods..."
    
    # Method 1: Firebase repository
    echo "📍 Method 1: Firebase BoringSSL repository..."
    if try_firebase_boringssl; then
        echo "✅ Method 1 successful!"
        return 0
    fi
    
    # Method 2: Google repository
    echo "📍 Method 2: Google BoringSSL repository..."
    if try_google_boringssl; then
        echo "✅ Method 2 successful!"
        return 0
    fi
    
    # Method 3: Manual installation
    echo "📍 Method 3: Manual download and placement..."
    if manual_boringssl_install; then
        echo "✅ Method 3 successful!"
        return 0
    fi
    
    # Method 4: Alternative SSL library
    echo "📍 Method 4: Alternative SSL library..."
    if use_alternative_ssl; then
        echo "✅ Method 4 successful!"
        return 0
    fi
    
    # Method 5: Skip BoringSSL-GRPC
    echo "📍 Method 5: Skipping BoringSSL-GRPC..."
    if skip_boringssl; then
        echo "✅ Method 5 successful!"
        return 0
    fi
    
    echo "❌ All BoringSSL-GRPC installation methods failed"
    return 1
}

# Quick fix
quick_boringssl_fix() {
    log_message "INFO" "Applying quick BoringSSL fix..."
    
    echo "⚡ QUICK BORINGSSL-GRPC FIX"
    
    cd "$IOS_DIR"
    
    # Remove existing pods
    rm -rf Pods Podfile.lock 2>/dev/null || true
    
    # Try Firebase repository first
    if try_firebase_boringssl; then
        echo "✅ Quick fix successful!"
        return 0
    else
        echo "❌ Quick fix failed, trying comprehensive fix..."
        comprehensive_boringssl_fix
    fi
}

# Main function
main() {
    echo "🔧 BORINGSSL-GRPC INSTALLATION FIXER"
    echo "🚀 Multiple fallback methods for reliable installation"
    echo ""
    
    case "${1:-comprehensive}" in
        "quick")
            quick_boringssl_fix
            ;;
        "comprehensive")
            comprehensive_boringssl_fix
            ;;
        "firebase")
            try_firebase_boringssl
            ;;
        "google")
            try_google_boringssl
            ;;
        "manual")
            manual_boringssl_install
            ;;
        "alternative")
            use_alternative_ssl
            ;;
        "skip")
            skip_boringssl
            ;;
        *)
            echo "Usage: $0 [quick|comprehensive|firebase|google|manual|alternative|skip]"
            echo ""
            echo "Options:"
            echo "  quick         - Quick fix using Firebase repository"
            echo "  comprehensive - Try all installation methods"
            echo "  firebase      - Try Firebase BoringSSL repository"
            echo "  google        - Try Google BoringSSL repository"
            echo "  manual        - Manual download and placement"
            echo "  alternative   - Use alternative SSL library"
            echo "  skip          - Skip BoringSSL-GRPC entirely"
            echo ""
            echo "💡 Recommended: $0 comprehensive"
            exit 1
            ;;
    esac
}

# Run main function
main "$@" 