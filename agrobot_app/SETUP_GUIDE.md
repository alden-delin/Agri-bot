# AgroBot Mobile App - Setup & Run Guide

## 🚀 Quick Start

### Step 1: Update Backend URL

Open the file: `agrobot_app/lib/utils/constants.dart`

Change line 4:
```dart
static const String baseUrl = 'http://localhost:8000';
```

**Choose the correct URL based on your testing device:**

#### For Android Emulator:
```dart
static const String baseUrl = 'http://10.0.2.2:8000';
```

#### For Physical Android/iOS Device:
```dart
static const String baseUrl = 'http://YOUR_COMPUTER_IP:8000';
```

**Finding Your Computer IP:**
- Windows: Open Command Prompt → `ipconfig` → Look for "IPv4 Address"
- Example: `http://192.168.1.100:8000`

---

### Step 2: Start the Backend Server

Open a new terminal in the `Agri-bot` folder:

```powershell
cd "D:\College\Final Year Project\Agrobot\Agri-bot"
uvicorn app:app --host 0.0.0.0 --port 8000
```

**Important:** Keep this terminal running!

You should see:
```
INFO:     Uvicorn running on http://0.0.0.0:8000
```

---

### Step 3: Run the Flutter App

Open a new terminal:

```powershell
cd "D:\College\Final Year Project\Agrobot\agrobot_app"
flutter run
```

**For specific device:**
```powershell
# List connected devices
flutter devices

# Run on specific device
flutter run -d <device-id>
```

---

## 📱 Testing the App

### First Launch:
1. **Language Selection** - Choose your preferred language from the 6 options
2. **Permissions** - Grant microphone and location access when prompted

### Using the Chat:
1. **Hold** the green microphone button
2. **Speak** your question in your selected language
3. **Release** the button to send
4. Bot will respond with audio that plays automatically

### Accessing Weather:
- Tap the **sun icon** in the top-right of chat screen
- View weather information
- Use back button to return to chat

### Changing Settings:
- Tap the **profile icon** in bottom navigation
- Change language (requires app restart)
- Update location

---

## ⚠️ Common Issues

### "Connection refused" Error

**Problem:** App can't reach backend

**Solutions:**
1. Check backend is running (see Step 2)
2. Verify the IP address in `constants.dart`
3. If using physical device:
   - Ensure phone and computer are on **same WiFi network**
   - Check Windows Firewall (allow port 8000)
   - Try disabling antivirus temporarily

**Test Backend Access:**
Open in your phone's browser: `http://YOUR_IP:8000/docs`
You should see the FastAPI documentation page.

---

### Location/Microphone Permission Issues

**Android:**
- Settings → Apps → AgroBot → Permissions → Enable Location & Microphone

**iOS:**
- Settings → AgroBot → Enable Location & Microphone

---

### Audio Not Playing

**Check:**
1. Device volume is up
2. No other app is using audio
3. Try with headphones
4. Restart the app

---

## 🔧 Development Commands

### Analyze Code
```powershell
cd agrobot_app
flutter analyze
```

### Check for Package Updates
```powershell
flutter pub outdated
```

### Clean Build
```powershell
flutter clean
flutter pub get
```

### Hot Reload (while app is running)
Press `r` in the terminal where `flutter run` is active

### Hot Restart
Press `R` in the terminal

---

## 📦 Building Release Version

### Android APK
```powershell
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Install APK on Device
```powershell
flutter install
```

---

## 🎯 Testing Checklist

- [ ] Language selection shows all 6 languages in native scripts
- [ ] Microphone permission granted
- [ ] Location permission granted
- [ ] Hold-to-record works (green button)
- [ ] Voice recording sends to backend
- [ ] Bot response plays automatically
- [ ] Chat bubbles display correctly
- [ ] Weather screen loads data
- [ ] Profile shows device info
- [ ] Language can be changed
- [ ] Chat history persists across app restarts
- [ ] Back button from weather returns to chat

---

## 📝 Project Structure Reminder

```
agrobot_app/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/                  # UI screens
│   ├── services/                 # Backend integration
│   ├── models/                   # Data models
│   ├── widgets/                  # Reusable UI components
│   └── utils/                    # Constants & localization
├── android/                      # Android configuration
├── ios/                          # iOS configuration
└── pubspec.yaml                  # Dependencies
```

---

## 🐛 Debugging Tips

### Enable Verbose Logging
```powershell
flutter run -v
```

### View Android Logs
```powershell
adb logcat
```

### Check Backend Logs
Look at the terminal where `uvicorn` is running for API request logs

---

## 📞 Need Help?

If something doesn't work:

1. Check all terminals for error messages
2. Verify backend URL is correct
3. Ensure backend is running
4. Check device permissions
5. Try restarting both app and backend
6. Run `flutter clean` and `flutter pub get`

---

## ✅ Success Indicators

**Backend Running:**
```
INFO:     Uvicorn running on http://0.0.0.0:8000 (Press CTRL+C to quit)
```

**App Running:**
```
Flutter run key commands.
r Hot reload. 🔥🔥🔥
R Hot restart.
```

**Working Chat:**
- Green microphone button responds to hold
- "Recording..." appears when holding
- "Processing..." shows after release
- Bot response appears in green bubble
- Audio plays automatically

---

**Ready to Go! 🎉**

Start the backend → Run the app → Test the features!
