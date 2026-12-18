# MOTHERMIND — Manual Firebase & Deployment Setup Guide

This guide lists the manual credentials and Firebase Console steps required to connect a live Firebase project and optional Gemini Cloud Function.

## 1. Android Firebase Configuration (`mothermind1-7605b`)
1. Firebase project **`mothermind1-7605b`** is wired into `android/app/google-services.json` with Android package name **`com.example.mothermind`** (matching `android/app/build.gradle.kts`).
2. Add your Android signing certificate **SHA-1** and **SHA-256** fingerprints in **Project Settings → Your Apps → Android app (`com.example.mothermind`)** and re-download `google-services.json` once Google Sign-In OAuth clients are generated (currently `oauth_client` is `[]` until SHA-1 + Google Auth are enabled).
   - Debug SHA-1 command:
     `keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android`
3. Enable **Google** under **Authentication → Sign-in method**.
   - **Important if OAuth lives in a separate GCP project (`mothermind4`) vs Firebase (`mothermind1-7605b`):**
     - An `"installed"` (Desktop) OAuth JSON cannot be used directly for Android Google Sign-In.
     - In `mothermind4` (or `mothermind1-7605b`), create an **Android OAuth client** (`com.example.mothermind` + SHA-1 `BB:15:B2:FA:04:FF:A0:9F:3C:89:F8:EA:43:94:A9:3F:8A:C5:EA:49`) AND a **Web application OAuth client**.
     - If the Web client is in `mothermind4`, whitelist its Web Client ID in **Firebase Console (`mothermind1-7605b`) → Authentication → Sign-in method → Google → Safelist client IDs from external projects**, and pass that Web Client ID to `AuthService(serverClientId: ...)`.
     - Otherwise, simply adding the SHA-1 inside `mothermind1-7605b` and re-downloading `google-services.json` handles Google Sign-In automatically without cross-project whitelisting.
4. Firebase Realtime Database URL (for reference): `https://mothermind1-7605b-default-rtdb.asia-southeast1.firebasedatabase.app/` (primary clinical/wellness collections use **Cloud Firestore**).
5. Optional: Generate `lib/firebase_options.dart` using FlutterFire CLI if targeting additional platforms:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## 2. Cloud Firestore & Security Rules
1. Enable **Cloud Firestore** in Production Mode.
2. Deploy security rules and indexes from the project root:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```

## 3. Optional Gemini AI Proxy (Backend-Only Secret)
The Gemini API key is **never** stored inside the Flutter app or APK. It is stored exclusively in Firebase Secret Manager for the `supportiveGuidance` Cloud Function:
```bash
cd functions
npm install
firebase functions:secrets:set GEMINI_API_KEY
firebase deploy --only functions
```
Also update `AppConstants.cloudFunctionBaseUrl` or use `cloud_functions` if pointing to a custom region/project.
