# 🛡️ Flutter iOS Watchdog System

A comprehensive monitoring and auto-fix system for Flutter iOS builds that prevents common issues from occurring and automatically resolves them when they do.

## 🚀 Quick Start

### For Build-Time Monitoring (Recommended)
```bash
# Monitor and auto-fix during builds
./scripts/flutter_watchdog.sh 'flutter build ios --no-codesign'
./scripts/flutter_watchdog.sh 'flutter build ios --release'
./scripts/flutter_watchdog.sh 'flutter run'
```

### For Continuous Monitoring
```bash
# Start background monitoring (runs every 30 seconds)
./scripts/start_watchdog.sh

# Check watchdog status
./scripts/watchdog_status.sh

# Stop watchdog
./scripts/stop_watchdog.sh
```

## 📋 Available Scripts

### Build-Time Monitoring
- **`flutter_watchdog.sh`** - Smart wrapper for Flutter commands with real-time issue detection
- **`flutter_build_watchdog.sh`** - Core build monitoring engine

### Continuous Monitoring
- **`ios_watchdog.sh`** - Comprehensive background monitoring system
- **`start_watchdog.sh`** - Start the background watchdog
- **`stop_watchdog.sh`** - Stop the background watchdog
- **`watchdog_status.sh`** - Check watchdog status

### Auto-Fix Scripts
- **`ios_autofix.sh`** - Comprehensive iOS issue resolution
- **`safe_build.sh`** - Safe build process with issue prevention

## 🔍 Issues Monitored & Auto-Fixed

### 1. Firebase Flutter Header Issues
- **Detection**: `'Flutter/Flutter.h' file not found`
- **Auto-Fix**: Regenerates Flutter iOS files and reinstalls pods
- **Prevention**: Monitors Firebase plugin files in pub cache

### 2. Pods Project Loading Issues
- **Detection**: `Couldn't load project at: /path/to/Pods.xcodeproj`
- **Auto-Fix**: Removes corrupted Pods and reinstalls
- **Prevention**: Validates project.pbxproj integrity

### 3. -G Flag Errors
- **Detection**: Compiler errors with `-G` flags
- **Auto-Fix**: Removes all `-G` flags from source files
- **Prevention**: Aggressive cleanup in BoringSSL-GRPC

### 4. BoringSSL Naming Issues
- **Detection**: References to `BoringSSL-WRPC`
- **Auto-Fix**: Replaces with correct `BoringSSL-GRPC`
- **Prevention**: Monitors project files for incorrect references

### 5. Missing LevelDB Files
- **Detection**: Missing header files in leveldb-library
- **Auto-Fix**: Reinstalls pods to restore missing files
- **Prevention**: Validates required header files exist

### 6. FirebaseAuth Syntax Issues
- **Detection**: Malformed API_UNAVAILABLE macros
- **Auto-Fix**: Corrects macro syntax
- **Prevention**: Monitors FirebaseAuth header files

### 7. gRPC Template Issues
- **Detection**: Incorrect template usage in gRPC
- **Auto-Fix**: Corrects template syntax
- **Prevention**: Monitors gRPC header files

### 8. Flutter Configuration Issues
- **Detection**: Missing xcconfig files
- **Auto-Fix**: Creates missing configuration files
- **Prevention**: Validates all required configs exist

## 🛠️ Usage Examples

### Build with Monitoring
```bash
# Build iOS with automatic issue detection and fixing
./scripts/flutter_watchdog.sh 'flutter build ios --no-codesign'

# Run with monitoring
./scripts/flutter_watchdog.sh 'flutter run'

# Test with monitoring
./scripts/flutter_watchdog.sh 'flutter test'
```

### Background Monitoring
```bash
# Start continuous monitoring
./scripts/start_watchdog.sh

# Check status
./scripts/watchdog_status.sh

# Stop monitoring
./scripts/stop_watchdog.sh
```

### Manual Fixes
```bash
# Comprehensive auto-fix
./scripts/ios_autofix.sh

# Safe build process
./scripts/safe_build.sh
```

## 🔧 How It Works

### Build-Time Monitoring
1. **Command Execution**: Wraps Flutter commands with monitoring
2. **Output Analysis**: Captures and analyzes build output in real-time
3. **Issue Detection**: Identifies known error patterns
4. **Auto-Fix**: Applies targeted fixes for detected issues
5. **Retry Logic**: Automatically retries builds after fixes (up to 3 attempts)

### Continuous Monitoring
1. **Background Process**: Runs every 30 seconds
2. **Proactive Checks**: Scans for potential issues before they occur
3. **Preventive Fixes**: Applies fixes before issues cause build failures
4. **Health Monitoring**: Tracks system health and reports status

## 📊 Monitoring Coverage

### Real-Time Detection
- ✅ Firebase Flutter header errors
- ✅ Pods project loading failures
- ✅ -G flag compiler errors
- ✅ BoringSSL naming issues
- ✅ Missing leveldb files
- ✅ FirebaseAuth syntax errors
- ✅ gRPC template issues
- ✅ Flutter configuration problems

### Preventive Monitoring
- ✅ Flutter framework path validation
- ✅ Pods project integrity checks
- ✅ Configuration file existence
- ✅ Header file availability
- ✅ Source file corruption detection

## 🚨 Error Patterns Detected

```bash
# Firebase Flutter Headers
"'Flutter/Flutter.h' file not found"

# Pods Project Loading
"Couldn't load project at: /path/to/Pods.xcodeproj"

# -G Flag Errors
"-G.*error" or "-G.*warning"

# BoringSSL Issues
"BoringSSL-WRPC"

# LevelDB Issues
"leveldb.*not found" or "leveldb.*missing"

# FirebaseAuth Issues
"FirebaseAuth.*syntax" or "API_UNAVAILABLE.*error"

# gRPC Issues
"gRPC.*template" or "CallSeqFactory.*error"

# Flutter Config Issues
"Flutter.*xcconfig.*not found" or "Pods-Runner.*xcconfig.*not found"
```

## 🔄 Auto-Fix Actions

### Firebase Flutter Headers
```bash
flutter clean && flutter pub get
cd ios && pod install --repo-update
```

### Pods Project Issues
```bash
cd ios && rm -rf Pods Podfile.lock .symlinks*
cd ios && pod install --repo-update
```

### -G Flag Removal
```bash
find ios -name "*.xcconfig" -exec sed -i '' 's/-G[^ ]*//g' {} +
find ios/Pods -type f \( -name "*.c" -o -name "*.h" -o -name "*.cpp" -o -name "*.cc" \) -exec sed -i '' 's/-G/-W/g' {} +
```

### Configuration Files
```bash
# Creates missing xcconfig files with proper includes
echo '#include "Generated.xcconfig"' > ios/Flutter/Debug.xcconfig
echo '#include "Pods/Target Support Files/Pods-Runner/Pods-Runner.debug.xcconfig"' >> ios/Flutter/Debug.xcconfig
```

## 📈 Benefits

1. **Zero Downtime**: Automatic issue resolution without manual intervention
2. **Proactive Prevention**: Detects issues before they cause build failures
3. **Comprehensive Coverage**: Monitors all common iOS build issues
4. **Intelligent Retry**: Automatically retries builds after fixes
5. **Real-Time Monitoring**: Catches issues during actual build processes
6. **Background Protection**: Continuous monitoring prevents issues from occurring

## 🎯 Best Practices

1. **Use Build Monitoring**: Always use `flutter_watchdog.sh` for builds
2. **Enable Background Monitoring**: Run `start_watchdog.sh` during development
3. **Regular Health Checks**: Use `watchdog_status.sh` to monitor system health
4. **Manual Fixes**: Use `ios_autofix.sh` for comprehensive cleanup when needed

## 🔍 Troubleshooting

### Watchdog Not Working
```bash
# Check if watchdog is running
./scripts/watchdog_status.sh

# Restart watchdog
./scripts/stop_watchdog.sh
./scripts/start_watchdog.sh
```

### Build Still Failing
```bash
# Run comprehensive auto-fix
./scripts/ios_autofix.sh

# Try safe build
./scripts/safe_build.sh
```

### Manual Issue Resolution
```bash
# Check specific issues
find ~/.pub-cache/hosted/pub.dev -name "messages.g.m" -exec grep -l "'Flutter/Flutter.h' file not found" {} \;

# Clean and rebuild
flutter clean && flutter pub get && cd ios && pod install
```

## 🚀 Advanced Usage

### Custom Monitoring
```bash
# Monitor specific Flutter command
./scripts/flutter_watchdog.sh 'flutter build ios --release --no-codesign'

# Monitor with custom flags
./scripts/flutter_watchdog.sh 'flutter run --debug --hot'
```

### Integration with CI/CD
```bash
# Use in build scripts
./scripts/flutter_watchdog.sh 'flutter build ios --release' || {
    echo "Build failed, running auto-fix..."
    ./scripts/ios_autofix.sh
    ./scripts/flutter_watchdog.sh 'flutter build ios --release'
}
```

This watchdog system ensures your Flutter iOS builds are always successful by automatically detecting and fixing the most common issues that cause build failures. 