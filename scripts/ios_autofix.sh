#!/bin/bash
echo "🔍 Running iOS Auto‑Repair..."

# Ensure we're at project root
cd "$(dirname "$0")/.."

# Run flutter pub get to ensure Generated.xcconfig exists
flutter pub get

# Ensure xcconfig includes exist
mkdir -p ios/Flutter
echo '#include "Generated.xcconfig"' > ios/Flutter/Debug.xcconfig
echo '#include "Generated.xcconfig"' > ios/Flutter/Release.xcconfig

# Pod install
cd ios && pod install --repo-update && cd ..

# Aggressively remove -G flags from all build files
echo "🔧 Removing -G flags from build files..."
find ios -name "*.xcconfig" -exec sed -i '' 's/-G[^ ]*//g' {} + 2>/dev/null || true
find ios -name "project.pbxproj" -exec sed -i '' 's/-G[^ ]*//g' {} + 2>/dev/null || true
find ios/Pods -name "*.xcconfig" -exec sed -i '' 's/-G[^ ]*//g' {} + 2>/dev/null || true
find ios/Pods -name "project.pbxproj" -exec sed -i '' 's/-G[^ ]*//g' {} + 2>/dev/null || true

# Ensure Flutter.framework is linked
PBXPROJ="ios/Runner.xcodeproj/project.pbxproj"
if [ -f "$PBXPROJ" ] && ! grep -q "Flutter.framework" "$PBXPROJ"; then
  FLUTTER_PATH="ios/Flutter/Flutter.framework"
  if [ -d "$FLUTTER_PATH" ]; then
    echo "Linking Flutter.framework..."
    cp -R "$FLUTTER_PATH" ios/Runner/
  fi
fi

echo "✅ iOS Auto‑Repair Complete." 