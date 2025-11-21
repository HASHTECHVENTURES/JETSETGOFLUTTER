# 🔧 Android Studio Setup - Complete Configuration

## ✅ Current Status

- ✅ Android Studio is installed
- ✅ Android SDK is installed at: `~/Library/Android/sdk`
- ✅ Java is installed (version 21)
- ⚠️ Android SDK Command-line Tools are missing
- ⚠️ ANDROID_HOME environment variable not set
- ⚠️ Android licenses not accepted

---

## 🚀 Quick Fix Steps

### Step 1: Install Android SDK Command-line Tools

#### Option A: Via Android Studio (Recommended)
1. Open Android Studio
2. Go to **Tools → SDK Manager**
3. Click on **SDK Tools** tab
4. Check **Android SDK Command-line Tools (latest)**
5. Click **Apply** and wait for installation

#### Option B: Via Command Line
```bash
# Download command-line tools
cd ~/Library/Android/sdk
mkdir -p cmdline-tools
cd cmdline-tools
# Download from: https://developer.android.com/studio#command-line-tools-only
# Extract to: ~/Library/Android/sdk/cmdline-tools/latest
```

### Step 2: Set ANDROID_HOME Environment Variable

Add to `~/.zshrc`:
```bash
# Android SDK
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
```

Then reload:
```bash
source ~/.zshrc
```

### Step 3: Accept Android Licenses

After installing command-line tools:
```bash
flutter doctor --android-licenses
# Press 'y' for each license
```

### Step 4: Verify Setup

```bash
flutter doctor -v
```

---

## 📝 Detailed Instructions

### 1. Install Command-line Tools via Android Studio

1. **Open Android Studio**
2. **Open SDK Manager**:
   - Click **More Actions** → **SDK Manager**
   - OR: **Tools** → **SDK Manager**
3. **Go to SDK Tools Tab**
4. **Check the following**:
   - ✅ Android SDK Command-line Tools (latest)
   - ✅ Android SDK Platform-Tools
   - ✅ Android SDK Build-Tools
5. **Click Apply** and wait for download/installation

### 2. Set Environment Variables

Edit `~/.zshrc`:
```bash
nano ~/.zshrc
# OR
code ~/.zshrc
```

Add these lines at the end:
```bash
# Android SDK Configuration
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
```

Save and reload:
```bash
source ~/.zshrc
```

Verify:
```bash
echo $ANDROID_HOME
# Should output: /Users/sujalpatel/Library/Android/sdk
```

### 3. Accept Android Licenses

```bash
flutter doctor --android-licenses
```

You'll see prompts like:
```
Accept? (y/N): 
```

Press `y` and Enter for each license.

### 4. Verify Complete Setup

```bash
flutter doctor -v
```

Expected output for Android:
```
[✓] Android toolchain - develop for Android devices (Android SDK version XX.X.X)
    • Android SDK at /Users/sujalpatel/Library/Android/sdk
    • Platform android-XX, build-tools XX.X.X
    • Java binary at: ...
    • Java version: ...
    • ANDROID_HOME = /Users/sujalpatel/Library/Android/sdk
```

---

## 🔍 Troubleshooting

### Issue: "cmdline-tools component is missing"

**Solution**: Install via Android Studio SDK Manager (see Step 1)

### Issue: "ANDROID_HOME not set"

**Solution**: 
1. Add to `~/.zshrc` (see Step 2)
2. Run `source ~/.zshrc`
3. Verify with `echo $ANDROID_HOME`

### Issue: "Android license status unknown"

**Solution**: 
1. Make sure command-line tools are installed
2. Run `flutter doctor --android-licenses`
3. Accept all licenses

### Issue: Java Version Mismatch

Your project requires Java 17, but you have Java 21. This should still work, but if you encounter issues:

```bash
# Install Java 17
brew install openjdk@17

# Set JAVA_HOME (add to ~/.zshrc)
export JAVA_HOME=$(/usr/libexec/java_home -v 17)
```

---

## ✅ Verification Checklist

After setup, verify:

- [ ] `echo $ANDROID_HOME` shows correct path
- [ ] `flutter doctor` shows Android toolchain as ✓
- [ ] `flutter doctor --android-licenses` shows all licenses accepted
- [ ] `flutter devices` can detect Android devices/emulators
- [ ] `flutter build apk --debug` works

---

## 🎯 Quick Commands Summary

```bash
# 1. Set environment variables (add to ~/.zshrc)
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin

# 2. Reload shell
source ~/.zshrc

# 3. Accept licenses
flutter doctor --android-licenses

# 4. Verify
flutter doctor -v
```

---

## 📱 Next Steps

Once Android setup is complete:

1. **Install iOS dependencies** (if not done):
   ```bash
   cd ios && pod install && cd ..
   ```

2. **Test Android build**:
   ```bash
   flutter build apk --debug
   ```

3. **Run on device/emulator**:
   ```bash
   flutter run
   ```

---

## 🆘 Still Having Issues?

1. **Check Android Studio SDK Manager**:
   - Ensure all SDK components are installed
   - Verify SDK location matches `$ANDROID_HOME`

2. **Restart Terminal**:
   - Close and reopen terminal after setting environment variables

3. **Check Flutter Doctor**:
   ```bash
   flutter doctor -v
   ```
   Look for specific error messages

4. **Reinstall Command-line Tools**:
   - Remove: `~/Library/Android/sdk/cmdline-tools`
   - Reinstall via Android Studio SDK Manager



