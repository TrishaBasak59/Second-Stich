# Setup & Android Build Guide

## 1. Prerequisites
- **Node.js**: v20+ (verified on v26.13.1)
- **MongoDB**: Local MongoDB Community Server running on `127.0.0.1:27017` or MongoDB Atlas URI
- **Flutter SDK**: 3.27+ (verified on 3.47.9 / Dart 3.13.7)
- **Android Studio / Android SDK**: Required for building APKs / running Android emulator

## 2. Backend Environment Setup
1. Copy `backend/.env.example` to `backend/.env`.
2. Set `MONGODB_URI`, `JWT_ACCESS_SECRET`, and `JWT_REFRESH_SECRET`.
3. Optional integrations (leave blank for local dev):
   - `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`
   - `FIREBASE_SERVICE_ACCOUNT_PATH` or `FIREBASE_PROJECT_ID` / `FIREBASE_CLIENT_EMAIL` / `FIREBASE_PRIVATE_KEY`
   - `GOOGLE_MAPS_API_KEY`
4. Install, seed, and start:
   ```bash
   cd backend
   npm install
   npm run seed
   npm run dev
   ```

## 3. Running on Android Emulator
1. Launch the emulator:
   ```bash
   flutter emulators --launch Medium_Phone_API_37.0
   ```
2. Run the app (already defaults Android to `http://10.0.2.2:5000`):
   ```bash
   cd mobile
   flutter run
   ```

## 4. Building Android Release APK / App Bundle
1. Configure signing in `mobile/android/key.properties` and `mobile/android/app/build.gradle.kts` for Play Store release.
2. Provide your production HTTPS API URL using `--dart-define`:
   ```bash
   cd mobile
   flutter build apk --release --dart-define=API_BASE_URL=https://api.secondstitch.example.com
   ```
   Or for Google Play App Bundle:
   ```bash
   flutter build appbundle --release --dart-define=API_BASE_URL=https://api.secondstitch.example.com
   ```
3. Before publishing to production, set `android:usesCleartextTraffic="false"` in `mobile/android/app/src/main/AndroidManifest.xml` so all traffic uses HTTPS.
