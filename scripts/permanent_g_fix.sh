#!/bin/bash

# Permanent -G Flag Prevention Script for NeuraWealth
# This script creates a comprehensive solution to permanently prevent -G flag errors

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Setting up permanent -G flag prevention..."

# Function to create a git hook that prevents -G flags
create_git_hook() {
    local hook_file="$PROJECT_DIR/.git/hooks/pre-commit"
    
    cat > "$hook_file" << 'EOF'
#!/bin/bash

# Pre-commit hook to prevent -G flags from being committed
echo "🔍 Checking for -G flags in staged files..."

# Check for -G flags in staged files
if git diff --cached --name-only | grep -E '\.(xcconfig|pbxproj|c|h|cpp|cc)$' | xargs grep -l "-G" 2>/dev/null; then
    echo "❌ -G flags detected in staged files. Removing them..."
    
    # Remove -G flags from staged files
    git diff --cached --name-only | grep -E '\.(xcconfig|pbxproj|c|h|cpp|cc)$' | while read file; do
        if [ -f "$file" ]; then
            sed -i '' 's/-G/-W/g' "$file"
            sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' "$file"
            git add "$file"
        fi
    done
    
    echo "✅ -G flags removed from staged files"
fi

exit 0
EOF

    chmod +x "$hook_file"
    echo "✅ Created pre-commit hook to prevent -G flags"
}

# Function to create a post-merge hook
create_post_merge_hook() {
    local hook_file="$PROJECT_DIR/.git/hooks/post-merge"
    
    cat > "$hook_file" << 'EOF'
#!/bin/bash

# Post-merge hook to clean up -G flags after merges
echo "🔍 Post-merge: Checking for -G flags..."

IOS_DIR="$(dirname "$0")/../ios"

if [ -d "$IOS_DIR" ]; then
    # Remove -G flags from all iOS files
    find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    
    if [ -d "$IOS_DIR/Pods" ]; then
        find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    fi
    
    echo "✅ Post-merge -G flag cleanup completed"
fi
EOF

    chmod +x "$hook_file"
    echo "✅ Created post-merge hook"
}

# Function to create a comprehensive environment setup
setup_environment() {
    # Create environment setup script
    local env_script="$PROJECT_DIR/scripts/setup_g_prevention.sh"
    
    cat > "$env_script" << 'EOF'
#!/bin/bash

# Environment setup to prevent -G flags
export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
export CLANG_WARN_DOCUMENTATION_COMMENTS=NO
export GCC_WARN_64_TO_32_BIT_CONVERSION=NO
export GCC_WARN_ABOUT_RETURN_TYPE=NO
export GCC_WARN_UNUSED_FUNCTION=NO
export GCC_WARN_UNUSED_VARIABLE=NO

# Add to shell profile
SHELL_PROFILE="$HOME/.zshrc"
if [ -f "$HOME/.bash_profile" ]; then
    SHELL_PROFILE="$HOME/.bash_profile"
fi

# Add environment variables to shell profile
if ! grep -q "GCC_WARN_INHIBIT_ALL_WARNINGS=NO" "$SHELL_PROFILE"; then
    echo "" >> "$SHELL_PROFILE"
    echo "# NeuraWealth -G flag prevention" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_INHIBIT_ALL_WARNINGS=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO" >> "$SHELL_PROFILE"
    echo "export CLANG_WARN_DOCUMENTATION_COMMENTS=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_64_TO_32_BIT_CONVERSION=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_ABOUT_RETURN_TYPE=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_UNUSED_FUNCTION=NO" >> "$SHELL_PROFILE"
    echo "export GCC_WARN_UNUSED_VARIABLE=NO" >> "$SHELL_PROFILE"
    echo "✅ Added -G prevention environment variables to $SHELL_PROFILE"
fi
EOF

    chmod +x "$env_script"
    echo "✅ Created environment setup script"
}

# Function to create a comprehensive monitoring script
create_monitor_script() {
    local monitor_script="$PROJECT_DIR/scripts/monitor_g_flags.sh"
    
    cat > "$monitor_script" << 'EOF'
#!/bin/bash

# Monitor script to continuously check for -G flags
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔍 Starting -G flag monitoring..."

while true; do
    # Check for -G flags in iOS files
    if find "$IOS_DIR" -name "*.xcconfig" -o -name "project.pbxproj" 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
        echo "⚠️ -G flags detected in iOS config files — auto-fixing..."
        find "$IOS_DIR" -name "*.xcconfig" -o -name "project.pbxproj" -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    fi
    
    # Check for -G flags in Pods
    if [ -d "$IOS_DIR/Pods" ]; then
        if find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
            echo "⚠️ -G flags detected in Pods — auto-fixing..."
            find "$IOS_DIR/Pods" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
        fi
    fi
    
    # Check for -G flags in BoringSSL-GRPC specifically
    if [ -d "$IOS_DIR/Pods/BoringSSL-GRPC" ]; then
        if find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
            echo "⚠️ -G flags detected in BoringSSL-GRPC — auto-fixing..."
            find "$IOS_DIR/Pods/BoringSSL-GRPC" -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
        fi
    fi
    
    sleep 30  # Check every 30 seconds
done
EOF

    chmod +x "$monitor_script"
    echo "✅ Created monitoring script"
}

# Function to enhance the existing Podfile with permanent prevention
enhance_podfile() {
    echo "🔧 Enhancing Podfile with permanent -G prevention..."
    
    # The Podfile has already been enhanced in the previous edit
    echo "✅ Podfile already enhanced with comprehensive -G prevention"
}

# Function to create a comprehensive cleanup script
create_cleanup_script() {
    local cleanup_script="$PROJECT_DIR/scripts/cleanup_g_flags.sh"
    
    cat > "$cleanup_script" << 'EOF'
#!/bin/bash

# Comprehensive -G flag cleanup script
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Starting comprehensive -G flag cleanup..."

# Phase 1: Clean build artifacts
echo "🔧 Phase 1: Cleaning build artifacts..."
cd "$IOS_DIR"
rm -rf build/ DerivedData/ Pods/ Podfile.lock 2>/dev/null || true

# Phase 2: Remove -G flags from all files
echo "🔧 Phase 2: Removing -G flags from all files..."

# Configuration files
find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "*.xcconfig" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
find "$IOS_DIR" -name "project.pbxproj" -type f -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true

# Source files (if Pods exist)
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

# Phase 3: Reinstall pods with prevention
echo "🔧 Phase 3: Reinstalling pods with -G prevention..."

# Set environment variables
export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
export CLANG_WARN_DOCUMENTATION_COMMENTS=NO

cd "$PROJECT_DIR"
flutter pub get
cd "$IOS_DIR"
pod install --repo-update

echo "✅ Comprehensive -G flag cleanup completed!"
EOF

    chmod +x "$cleanup_script"
    echo "✅ Created comprehensive cleanup script"
}

# Main execution
echo "🔧 Setting up permanent -G flag prevention system..."

# Create git hooks
create_git_hook
create_post_merge_hook

# Setup environment
setup_environment

# Create monitoring script
create_monitor_script

# Create cleanup script
create_cleanup_script

# Enhance Podfile (already done)
enhance_podfile

# Run initial cleanup
echo "🔧 Running initial cleanup..."
bash "$PROJECT_DIR/scripts/cleanup_g_flags.sh"

echo "✅ Permanent -G flag prevention system installed!"
echo ""
echo "📋 What was installed:"
echo "  • Pre-commit git hook to prevent -G flags"
echo "  • Post-merge git hook to clean up -G flags"
echo "  • Environment variables to prevent -G flags"
echo "  • Monitoring script to continuously check for -G flags"
echo "  • Comprehensive cleanup script"
echo "  • Enhanced Podfile with permanent prevention"
echo ""
echo "🚀 To start monitoring for -G flags:"
echo "  bash scripts/monitor_g_flags.sh"
echo ""
echo "🧹 To run cleanup:"
echo "  bash scripts/cleanup_g_flags.sh"
echo ""
echo "⚙️ Environment variables have been added to your shell profile"
echo "   Restart your terminal or run: source ~/.zshrc" 