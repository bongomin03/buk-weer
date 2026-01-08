# Buk Weer Setup Guide

This guide will walk you through setting up the Buk Weer Flutter app from scratch.

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

1. **Flutter SDK** (3.0.0 or higher)
   ```bash
   flutter --version
   ```
   If not installed, visit: https://docs.flutter.dev/get-started/install

2. **Dart SDK** (3.0.0 or higher)
   - Comes bundled with Flutter

3. **Git**
   ```bash
   git --version
   ```

4. **IDE** (Choose one)
   - Android Studio with Flutter & Dart plugins
   - VS Code with Flutter & Dart extensions
   - IntelliJ IDEA with Flutter & Dart plugins

5. **Firebase Account**
   - Create at: https://console.firebase.google.com

## 🚀 Step-by-Step Setup

### Step 1: Project Setup

1. Navigate to your project directory:
   ```bash
   cd path/to/buk_weer
   ```

2. Get Flutter dependencies:
   ```bash
   flutter pub get
   ```

3. Verify installation:
   ```bash
   flutter doctor
   ```
   Resolve any issues shown by `flutter doctor`

### Step 2: Firebase Configuration

#### Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add Project"
3. Enter project name: `buk-weer` (or your preference)
4. Enable Google Analytics (optional)
5. Create project

#### Configure Android App

1. In Firebase Console, click "Add app" → Android icon
2. Enter package name: `com.bukweer.buk_weer`
3. Download `google-services.json`
4. Create Android folder structure (if not exists):
   ```bash
   mkdir -p android/app
   ```
5. Place `google-services.json` in `android/app/`
6. Edit `android/build.gradle`:
   ```gradle
   buildscript {
       dependencies {
           // Add this line
           classpath 'com.google.gms:google-services:4.3.15'
       }
   }
   ```
7. Edit `android/app/build.gradle`:
   ```gradle
   // Add at the bottom of the file
   apply plugin: 'com.google.gms.google-services'
   ```

#### Configure iOS App

1. In Firebase Console, click "Add app" → iOS icon
2. Enter bundle ID: `com.bukweer.bukWeer`
3. Download `GoogleService-Info.plist`
4. Open Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```
5. Drag `GoogleService-Info.plist` into `Runner` folder in Xcode
6. Ensure "Copy items if needed" is checked

### Step 3: Enable Firestore

1. In Firebase Console, navigate to "Firestore Database"
2. Click "Create Database"
3. Choose **Production mode** for now (we'll set rules later)
4. Select your region (closest to your users)
5. Click "Enable"

### Step 4: Set Firestore Security Rules

1. In Firestore Database, go to "Rules" tab
2. Replace with:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       // Allow public read for hymns
       match /hymns/{hymnId} {
         allow read: if true;
         allow create, update, delete: if false; // Admin only via console
       }
       
       // Allow authenticated users to manage their favorites
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
         
         match /favorites/{hymnId} {
           allow read, write: if request.auth != null && request.auth.uid == userId;
         }
       }
     }
   }
   ```
3. Click "Publish"

### Step 5: Seed Sample Data

1. In Firestore Console, click "Start collection"
2. Collection ID: `hymns`
3. Add documents manually or use the Firebase Admin SDK

**Sample Document Structure:**
```json
{
  "number": 1,
  "title": "Holy, Holy, Holy",
  "author": "Reginald Heber",
  "category": "Adoration",
  "lyrics": [
    "Holy, holy, holy! Lord God Almighty!\nEarly in the morning our song shall rise to Thee;\nHoly, holy, holy, merciful and mighty!\nGod in three Persons, blessed Trinity!"
  ],
  "tune": "Nicaea",
  "yearWritten": 1826
}
```

**Quick Seed (Optional):**
Create a Node.js script to seed data:

```javascript
// seed.js
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();
const hymnsData = [
  // Copy sample hymns from lib/core/utils/sample_data.dart
];

async function seedData() {
  for (const hymn of hymnsData) {
    await db.collection('hymns').add(hymn);
  }
  console.log('Seeding complete!');
}

seedData();
```

### Step 6: Enable Firebase Authentication (Optional)

1. In Firebase Console, go to "Authentication"
2. Click "Get Started"
3. Enable sign-in methods:
   - Email/Password
   - Google Sign-In (optional)
4. Save

### Step 7: Run the App

#### For Android:

1. Connect Android device or start emulator
2. Run:
   ```bash
   flutter run
   ```

#### For iOS:

1. Open iOS simulator or connect iPhone
2. Run:
   ```bash
   flutter run
   ```

#### For Web (Optional):

```bash
flutter run -d chrome
```

## 🔧 Configuration Options

### Customize Theme

Edit `lib/core/theme/app_theme.dart`:

```dart
// Change colors
static const Color backgroundDeep = Color(0xFF0B121E);
static const Color primaryBlue = Color(0xFF007AFF);
static const Color neonPink = Color(0xFFFF2D55);
```

### Adjust Responsive Sizing

Edit `lib/main.dart`:

```dart
ScreenUtilInit(
  designSize: const Size(375, 812), // Change base size if needed
  ...
)
```

## 🐛 Troubleshooting

### Common Issues

1. **Firebase not initialized**
   - Ensure `google-services.json` / `GoogleService-Info.plist` are in correct locations
   - Clean and rebuild: `flutter clean && flutter pub get`

2. **Gradle build errors**
   - Check `android/build.gradle` has correct dependencies
   - Update Gradle version if needed

3. **CocoaPods errors (iOS)**
   ```bash
   cd ios
   pod install --repo-update
   cd ..
   ```

4. **Firestore permission denied**
   - Check security rules in Firebase Console
   - Ensure user is authenticated for protected routes

5. **Package version conflicts**
   ```bash
   flutter pub upgrade
   flutter pub get
   ```

### Debug Mode

Enable debug logging:

```dart
// In main.dart
void main() {
  if (kDebugMode) {
    print('Running in debug mode');
  }
  // ...
}
```

## 📱 Building for Production

### Android

1. Generate signing key:
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties`:
   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=<path-to-keystore>
   ```

3. Build:
   ```bash
   flutter build apk --release
   # or
   flutter build appbundle --release
   ```

### iOS

1. Open Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. Configure signing in Xcode
3. Build:
   ```bash
   flutter build ipa
   ```

## 🚢 Deployment

### Google Play Store
1. Create developer account
2. Upload AAB file from `build/app/outputs/bundle/release/`
3. Complete store listing
4. Publish

### Apple App Store
1. Create Apple Developer account
2. Use Xcode or Transporter to upload IPA
3. Complete App Store Connect listing
4. Submit for review

## 📚 Additional Resources

- [Flutter Documentation](https://docs.flutter.dev)
- [Firebase Documentation](https://firebase.google.com/docs)
- [flutter_bloc Documentation](https://bloclibrary.dev)
- [Material Design Guidelines](https://material.io/design)

## 💡 Next Steps

After successful setup:

1. ✅ Test all features
2. ✅ Add your own hymns to Firestore
3. ✅ Customize theme colors
4. ✅ Implement user authentication
5. ✅ Add offline support
6. ✅ Create custom playlists
7. ✅ Add search history
8. ✅ Implement sharing features

## 🆘 Getting Help

- Open an issue on GitHub
- Check Flutter community forums
- Review Firebase documentation
- Contact: support@bukweer.com

---

Happy coding! 🎉
