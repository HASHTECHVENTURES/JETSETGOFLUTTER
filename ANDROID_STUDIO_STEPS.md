# 📱 Android Studio Setup - Step by Step

## Step 1: Install Command-line Tools in Android Studio

### Detailed Instructions:

1. **Open Android Studio**
   - Launch the Android Studio application

2. **Open SDK Manager**
   - Click on **"More Actions"** or **"Configure"** (bottom right)
   - OR go to menu: **Tools → SDK Manager**
   - OR if you have a project open: **File → Settings** (Windows/Linux) or **Android Studio → Preferences** (macOS) → **Appearance & Behavior → System Settings → Android SDK**

3. **Go to SDK Tools Tab**
   - Click on the **"SDK Tools"** tab at the top
   - Make sure **"Show Package Details"** is checked (bottom right)

4. **Install Command-line Tools**
   - Scroll down to find **"Android SDK Command-line Tools (latest)"**
   - Check the checkbox next to it
   - You'll see it expand showing the version (e.g., "11.0")
   - Also check **"Android SDK Platform-Tools"** if not already installed
   - Click **"Apply"** button (bottom right)

5. **Wait for Installation**
   - A dialog will appear showing download/installation progress
   - Wait for it to complete (may take a few minutes)
   - Click **"Finish"** when done

6. **Verify Installation**
   - The command-line tools should now show as installed
   - Close the SDK Manager window

---

## Step 2: Run Terminal Commands

After installing command-line tools, come back here and I'll run the terminal commands for you.

Or you can run them manually:

```bash
# 1. Reload environment variables
source ~/.zshrc

# 2. Accept Android licenses
flutter doctor --android-licenses
# Press 'y' for each license

# 3. Verify setup
flutter doctor -v
```

---

## Visual Guide

### Android Studio SDK Manager Location:
```
Android Studio
  └─ More Actions / Configure
      └─ SDK Manager
          └─ SDK Tools Tab
              └─ Android SDK Command-line Tools (latest) ✓
```

### Alternative Path:
```
Android Studio
  └─ Tools (Menu)
      └─ SDK Manager
          └─ SDK Tools Tab
              └─ Android SDK Command-line Tools (latest) ✓
```

---

## ⚠️ Important Notes

- **Installation takes time**: The command-line tools download is ~100-200 MB
- **Internet required**: You need an active internet connection
- **After installation**: Close and reopen Android Studio if needed
- **Then run terminal commands**: Come back here after installation

---

## ✅ After Installation

Once you've installed the command-line tools in Android Studio, let me know and I'll:
1. Run `source ~/.zshrc` to reload environment
2. Run `flutter doctor --android-licenses` to accept licenses
3. Run `flutter doctor -v` to verify everything is working

Or you can tell me "done" and I'll run all the commands automatically!



