#!/bin/bash

# Firebase Module Auto-Fix Script
# This script fixes common Firebase module issues in Flutter iOS projects

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Fixing Firebase module issues..."

# Function to check if we're in the right directory
check_project_structure() {
  if [ ! -f "$PROJECT_DIR/pubspec.yaml" ] || [ ! -d "$IOS_DIR" ]; then
    echo "❌ Error: Not in a Flutter project directory"
    exit 1
  fi
}

# Function to clean and reinstall pods
fix_pods() {
  echo "📦 Cleaning and reinstalling CocoaPods..."
  
  cd "$IOS_DIR"
  
  # Remove existing Pods
  if [ -d "Pods" ]; then
    rm -rf Pods
    echo "🗑️ Removed existing Pods directory"
  fi
  
  # Remove Podfile.lock
  if [ -f "Podfile.lock" ]; then
    rm Podfile.lock
    echo "🗑️ Removed Podfile.lock"
  fi
  
  # Clean derived data
  if [ -d "$HOME/Library/Developer/Xcode/DerivedData" ]; then
    find "$HOME/Library/Developer/Xcode/DerivedData" -name "*Runner*" -type d -exec rm -rf {} + 2>/dev/null
    echo "🧹 Cleaned Xcode derived data"
  fi
  
  # Reinstall pods
  pod install --repo-update
  echo "✅ Pods reinstalled successfully"
  
  cd "$PROJECT_DIR"
}

# Function to regenerate Flutter files
regenerate_flutter_files() {
  echo "🔄 Regenerating Flutter files..."
  
  # Clean Flutter
  flutter clean
  
  # Get dependencies
  flutter pub get
  
  # Regenerate iOS files
  flutter build ios --no-codesign
  
  echo "✅ Flutter files regenerated"
}

# Function to check for specific Firebase issues
check_firebase_issues() {
  local issues_found=false
  
  # Check for missing Firebase modules in GeneratedPluginRegistrant.m
  if [ -f "$IOS_DIR/Runner/GeneratedPluginRegistrant.m" ]; then
    if grep -q "Module 'cloud_firestore' not found\|Module 'firebase_auth' not found\|Module 'firebase_core' not found" "$IOS_DIR/Runner/GeneratedPluginRegistrant.m" 2>/dev/null; then
      echo "⚠️ Found missing Firebase modules in GeneratedPluginRegistrant.m"
      issues_found=true
    fi
  fi
  
  # Check for Firebase Auth header syntax errors - more aggressive detection
  if [ -f "$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/Sources/Public/FirebaseAuth/FIRFederatedAuthProvider.h" ]; then
    if grep -q "Expected ','\|Expected ';'\|Expected ')'\|Expected '}'" "$IOS_DIR/Pods/FirebaseAuth/FirebaseAuth/Sources/Public/FirebaseAuth/FIRFederatedAuthProvider.h" 2>/dev/null; then
      echo "⚠️ Found Firebase Auth header syntax errors"
      issues_found=true
    fi
  fi
  
  # Check for any Firebase Auth header files with syntax errors
  if [ -d "$IOS_DIR/Pods/FirebaseAuth" ]; then
    if find "$IOS_DIR/Pods/FirebaseAuth" -name "*.h" -exec grep -l "Expected ','\|Expected ';'\|Expected ')'\|Expected '}'" {} \; 2>/dev/null | grep -q .; then
      echo "⚠️ Found Firebase Auth header syntax errors in multiple files"
      issues_found=true
    fi
  fi
  
  # Check for corrupted Pods.xcodeproj
  if [ -f "$IOS_DIR/Pods/Pods.xcodeproj" ]; then
    if ! xcodebuild -project "$IOS_DIR/Pods/Pods.xcodeproj" -list >/dev/null 2>&1; then
      echo "⚠️ Found corrupted Pods.xcodeproj file"
      issues_found=true
    fi
  fi
  
  # Check if Pods directory exists
  if [ ! -d "$IOS_DIR/Pods" ]; then
    echo "⚠️ Pods directory missing"
    issues_found=true
  fi
  
  # Check if Podfile.lock exists
  if [ ! -f "$IOS_DIR/Podfile.lock" ]; then
    echo "⚠️ Podfile.lock missing"
    issues_found=true
  fi
  
  if [ "$issues_found" = true ]; then
    return 0
  else
    return 1
  fi
}

# Main execution
main() {
  check_project_structure
  
  echo "🔍 Checking for Firebase issues..."
  
  if check_firebase_issues; then
    echo "🚨 Firebase issues detected. Starting auto-fix..."
    
    fix_pods
    regenerate_flutter_files
    
    echo "✅ Firebase issues should now be resolved!"
    echo "💡 Try building your project again in Xcode"
  else
    echo "✅ No Firebase issues detected"
  fi
}

# Run the script
main "$@" 