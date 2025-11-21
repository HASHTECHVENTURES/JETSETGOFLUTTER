# 📱 Installation Guide - Android & iOS

## 📋 Prerequisites Overview

### ✅ Already Installed (Based on Flutter Doctor)
- ✅ Flutter SDK (3.38.2)
- ✅ Xcode (26.0.1) - for iOS
- ✅ Chrome - for web testing
- ✅ iOS Device Connected

### ⚠️ Needs Setup
- ⚠️ Android SDK Command-line Tools
- ⚠️ Android Licenses

---

## 🤖 Android Installation Requirements

### 1. **Required Software**

#### A. Android Studio (Recommended)
- **Download**: https://developer.android.com/studio
- **Version**: Latest stable (recommended)
- **Size**: ~1 GB
- **Includes**:
  - Android SDK
  - Android Emulator
  - Gradle Build System
  - Android SDK Command-line Tools

#### B. OR Android SDK Command-line Tools Only
- **Download**: https://developer.android.com/studio#command-line-tools-only
- **Size**: ~200 MB
- **For**: Users who prefer command-line only

### 2. **Java Development Kit (JDK)**
- **Required Version**: JDK 17 (as per `build.gradle.kts`)
- **Check Installation**:
  ```bash
  java -version
  ```
- **Install if missing**:
  - **macOS**: `brew install openjdk@17`
  - **Windows**: Download from https://adoptium.net/
  - **Linux**: `sudo apt install openjdk-17-jdk`

### 3. **Android SDK Components**

#### Required SDK Components:
- ✅ Android SDK Platform-Tools
- ✅ Android SDK Build-Tools
- ✅ Android SDK Command-line Tools
- ✅ Android Emulator
- ✅ Android SDK Platform (API 33+ recommended)

#### Install via Android Studio:
1. Open Android Studio
2. Go to **Tools → SDK Manager**
3. Install:
   - Android SDK Platform (latest)
   - Android SDK Build-Tools
   - Android SDK Command-line Tools
   - Android Emulator

#### Install via Command Line:
```bash
# Set ANDROID_HOME (if not set)
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Install SDK components
sdkmanager "platform-tools" "platforms;android-33" "build-tools;33.0.0"
```

### 4. **Accept Android Licenses**
```bash
flutter doctor --android-licenses
# Press 'y' to accept all licenses
```

### 5. **Environment Variables (macOS/Linux)**
Add to `~/.zshrc` or `~/.bashrc`:
```bash
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
```

### 6. **Android Device/Emulator**
- **Physical Device**: Enable Developer Options & USB Debugging
- **Emulator**: Create via Android Studio AVD Manager

---

## 🍎 iOS Installation Requirements

### 1. **Required Software**

#### A. Xcode (Already Installed ✅)
- **Version**: 26.0.1 (you have this)
- **Location**: `/Users/sujalpatel/Downloads/Xcode.app`
- **Includes**:
  - iOS SDK
  - Simulator
  - Build Tools

#### B. CocoaPods (Already Installed ✅)
- **Version**: 1.16.2 (you have this)
- **Used for**: Managing iOS dependencies

### 2. **Xcode Command Line Tools**
```bash
xcode-select --install
```

### 3. **iOS Simulator**
- Included with Xcode
- Launch: `open -a Simulator`

### 4. **Apple Developer Account** (For Physical Device)
- **Free Account**: For development/testing
- **Paid Account ($99/year)**: For App Store distribution
- **Sign In**: Xcode → Preferences → Accounts

### 5. **Install iOS Dependencies**
```bash
cd ios
pod install
cd ..
```

---

## 📦 Flutter Dependencies

### Current Dependencies (from `pubspec.yaml`):
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  provider: ^6.1.1          # State Management
  http: ^1.2.0              # HTTP requests
  google_fonts: ^6.1.0      # Fonts
  intl: ^0.19.0              # Date formatting
  shared_preferences: ^2.2.2 # Local storage
  url_launcher: ^6.2.2      # URL launching
  cached_network_image: ^3.3.1 # Image caching
  flutter_dotenv: ^5.1.0    # Environment variables
```

### Install Flutter Dependencies:
```bash
cd jetset_flutter
flutter pub get
```

---

## 🚀 Setup Steps

### Step 1: Fix Android Setup (Current Issues)

```bash
# 1. Install Android Studio or command-line tools
# 2. Set ANDROID_HOME
export ANDROID_HOME=$HOME/Library/Android/sdk

# 3. Accept licenses
flutter doctor --android-licenses

# 4. Verify setup
flutter doctor
```

### Step 2: Install Flutter Dependencies

```bash
cd "/Users/sujalpatel/Documents/SKY APP 2.0 /JETSET-APP/jetset_flutter"
flutter pub get
```

### Step 3: Install iOS Dependencies

```bash
cd ios
pod install
cd ..
```

### Step 4: Verify Everything

```bash
flutter doctor -v
```

Expected output:
- ✅ Flutter
- ✅ Android toolchain
- ✅ Xcode
- ✅ Chrome
- ✅ Connected devices

---

## 🔨 Build Commands

### Android

#### Debug Build (Testing)
```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

#### Release Build (Production)
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

#### App Bundle (For Play Store)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

#### Install on Connected Device
```bash
flutter install
# OR
flutter run
```

### iOS

#### Debug Build (Testing)
```bash
flutter build ios --debug
```

#### Release Build (Production)
```bash
flutter build ios --release
```

#### Build IPA (For App Store)
```bash
flutter build ipa --release
# Output: build/ios/ipa/jetset_flutter.ipa
```

#### Install on Connected Device
```bash
flutter install
# OR
flutter run
```

#### Open in Xcode (For Advanced Configuration)
```bash
open ios/Runner.xcworkspace
```

---

## 📱 Device Setup

### Android Physical Device

1. **Enable Developer Options**:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times

2. **Enable USB Debugging**:
   - Settings → Developer Options
   - Enable "USB Debugging"

3. **Connect Device**:
   ```bash
   flutter devices
   # Should show your Android device
   ```

### iOS Physical Device

1. **Connect Device via USB**

2. **Trust Computer** (on device):
   - Tap "Trust" when prompted

3. **Configure Signing**:
   ```bash
   open ios/Runner.xcworkspace
   # In Xcode: Select your device, configure signing
   ```

4. **Verify Connection**:
   ```bash
   flutter devices
   # Should show your iOS device
   ```

---

## 🧪 Testing Installation

### Test Android Build
```bash
# 1. Check devices
flutter devices

# 2. Run on device/emulator
flutter run -d <device-id>

# 3. Or build APK
flutter build apk --debug
```

### Test iOS Build
```bash
# 1. Check devices
flutter devices

# 2. Run on device/simulator
flutter run -d <device-id>

# 3. Or build for iOS
flutter build ios --debug
```

---

## ⚠️ Common Issues & Solutions

### Android Issues

#### Issue: "cmdline-tools component is missing"
**Solution**:
```bash
# Install via Android Studio SDK Manager
# OR download from: https://developer.android.com/studio#command-line-tools-only
```

#### Issue: "Android license status unknown"
**Solution**:
```bash
flutter doctor --android-licenses
# Accept all licenses
```

#### Issue: "ANDROID_HOME not set"
**Solution**:
```bash
export ANDROID_HOME=$HOME/Library/Android/sdk
# Add to ~/.zshrc or ~/.bashrc
```

### iOS Issues

#### Issue: "CocoaPods not installed"
**Solution**:
```bash
sudo gem install cocoapods
cd ios
pod install
```

#### Issue: "Signing for Runner requires a development team"
**Solution**:
1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner target
3. Go to Signing & Capabilities
4. Select your Apple Developer Team

#### Issue: "No iOS devices found"
**Solution**:
- Connect device via USB
- Trust computer on device
- Check: Xcode → Window → Devices and Simulators

---

## 📊 System Requirements Summary

### Minimum Requirements

| Platform | OS | RAM | Storage | Additional |
|----------|----|----|---------|-----------|
| **Android** | macOS 10.14+ | 8 GB | 4 GB | Android Studio |
| **iOS** | macOS 10.15+ | 8 GB | 4 GB | Xcode |

### Recommended Requirements

| Platform | OS | RAM | Storage | Additional |
|----------|----|----|---------|-----------|
| **Android** | macOS 12+ | 16 GB | 8 GB | Android Studio |
| **iOS** | macOS 13+ | 16 GB | 8 GB | Xcode 14+ |

---

## ✅ Quick Start Checklist

### Android Setup
- [ ] Install Android Studio
- [ ] Install Android SDK components
- [ ] Set ANDROID_HOME environment variable
- [ ] Accept Android licenses (`flutter doctor --android-licenses`)
- [ ] Create Android Emulator (optional)
- [ ] Connect Android device (optional)
- [ ] Run `flutter doctor` to verify

### iOS Setup
- [x] Xcode installed ✅
- [x] CocoaPods installed ✅
- [ ] Install iOS dependencies (`cd ios && pod install`)
- [ ] Configure code signing in Xcode
- [ ] Connect iOS device (optional)
- [ ] Run `flutter doctor` to verify

### Flutter Setup
- [x] Flutter SDK installed ✅
- [ ] Run `flutter pub get`
- [ ] Run `flutter doctor -v`
- [ ] Test build: `flutter build apk --debug` (Android)
- [ ] Test build: `flutter build ios --debug` (iOS)

---

## 🎯 Next Steps After Installation

1. **Fix Android Setup**:
   ```bash
   flutter doctor --android-licenses
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   cd ios && pod install && cd ..
   ```

3. **Test Build**:
   ```bash
   flutter build apk --debug  # Android
   flutter build ios --debug   # iOS
   ```

4. **Run on Device**:
   ```bash
   flutter run
   ```

---

## 📚 Additional Resources

- **Flutter Setup**: https://docs.flutter.dev/get-started/install
- **Android Setup**: https://docs.flutter.dev/get-started/install/macos#android-setup
- **iOS Setup**: https://docs.flutter.dev/get-started/install/macos#ios-setup
- **Troubleshooting**: https://docs.flutter.dev/get-started/install/macos#troubleshooting

---

## 🆘 Need Help?

If you encounter issues:
1. Run `flutter doctor -v` for detailed diagnostics
2. Check Flutter documentation
3. Search Flutter GitHub issues
4. Ask in Flutter community forums



