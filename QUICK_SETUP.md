# ⚡ Quick Setup Guide

## 🎯 What You Need to Install

### ✅ Already Installed
- ✅ Flutter SDK (3.38.2)
- ✅ Xcode (26.0.1) - for iOS
- ✅ CocoaPods (1.16.2) - for iOS dependencies
- ✅ Chrome - for web testing

### ⚠️ Need to Install/Setup

#### Android (Required for Android builds)
1. **Android Studio** OR **Android SDK Command-line Tools**
   - Download: https://developer.android.com/studio
   - Size: ~1 GB

2. **Accept Android Licenses**
   ```bash
   flutter doctor --android-licenses
   ```

3. **Set Environment Variables** (add to `~/.zshrc`):
   ```bash
   export ANDROID_HOME=$HOME/Library/Android/sdk
   export PATH=$PATH:$ANDROID_HOME/tools
   export PATH=$PATH:$ANDROID_HOME/platform-tools
   ```

#### iOS (Already Ready ✅)
- Just need to install dependencies:
  ```bash
  cd ios && pod install && cd ..
  ```

---

## 🚀 Quick Start (3 Steps)

### Step 1: Fix Android Setup
```bash
# Install Android Studio from: https://developer.android.com/studio
# Then accept licenses:
flutter doctor --android-licenses
```

### Step 2: Install Dependencies
```bash
cd "/Users/sujalpatel/Documents/SKY APP 2.0 /JETSET-APP/jetset_flutter"
flutter pub get
cd ios && pod install && cd ..
```

### Step 3: Verify
```bash
flutter doctor
```

---

## 📱 Build Commands

### Android
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Install on device
flutter install
```

### iOS
```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release

# Install on device
flutter install
```

---

## 📦 Dependencies Already Configured

All Flutter dependencies are in `pubspec.yaml`:
- ✅ provider (State Management)
- ✅ http (API calls)
- ✅ google_fonts (Fonts)
- ✅ cached_network_image (Image caching)
- ✅ shared_preferences (Local storage)
- ✅ url_launcher (URL handling)
- ✅ intl (Date formatting)
- ✅ flutter_dotenv (Environment variables)

**Install with**: `flutter pub get`

---

## 🔧 Current Status

| Component | Status | Action Needed |
|-----------|--------|---------------|
| Flutter SDK | ✅ Installed | None |
| Xcode | ✅ Installed | None |
| CocoaPods | ✅ Installed | None |
| Android SDK | ⚠️ Partial | Install Android Studio |
| Android Licenses | ⚠️ Not Accepted | Run `flutter doctor --android-licenses` |
| Flutter Dependencies | ✅ Installed | None |
| iOS Dependencies | ⚠️ Not Installed | Run `cd ios && pod install` |

---

## ⚡ Fastest Path to Build

### For Android:
1. Install Android Studio
2. Run: `flutter doctor --android-licenses`
3. Run: `flutter build apk --debug`

### For iOS:
1. Run: `cd ios && pod install && cd ..`
2. Run: `flutter build ios --debug`

---

## 📚 Full Details

See `INSTALLATION_GUIDE.md` for complete setup instructions.



