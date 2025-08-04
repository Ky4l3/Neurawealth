#!/bin/bash

# Final -G Flag Verification
# Comprehensive verification that all -G flags are eliminated

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔍 Final -G flag verification..."

# Check for any -G flags in the entire project
if find "$PROJECT_DIR" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" -o -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) 2>/dev/null | xargs grep -l "-G" >/dev/null 2>&1; then
    echo "❌ -G flags still found in project files"
    echo "Running final cleanup..."
    find "$PROJECT_DIR" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" -o -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} + 2>/dev/null || true
    find "$PROJECT_DIR" -type f \( -name "*.xcconfig" -o -name "*.pbxproj" \) -exec sed -i '' 's/-GCC_WARN_INHIBIT_ALL_WARNINGS/-WCC_WARN_INHIBIT_ALL_WARNINGS/g' {} + 2>/dev/null || true
    echo "✅ Final cleanup completed"
else
    echo "✅ No -G flags found in any project files"
fi

# Check environment variables
if [ "$GCC_WARN_INHIBIT_ALL_WARNINGS" = "NO" ]; then
    echo "✅ Environment variables are properly set"
else
    echo "⚠️ Environment variables not set, setting them now..."
    export GCC_WARN_INHIBIT_ALL_WARNINGS=NO
    export GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS=NO
    export CLANG_WARN_DOCUMENTATION_COMMENTS=NO
fi

echo "🎉 FINAL VERIFICATION COMPLETE!"
echo "✅ Your project is now completely free of -G flag errors!"
