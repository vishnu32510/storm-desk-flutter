# Storm Desk Flutter

Mobile client for **Storm Desk** (`dev.vishnupriyan.stormdesk`) built on the modular `code_store` architecture (reusing only `code_store_core`, `code_store_theme`, and `code_store_biometrics`).

## Features
- **Source-Grounded Storm Q&A:** Multi-turn `ADK Chat` and stateless `Single` query modes over the live Storm Desk Cloud Run API (`https://storm-desk-web-gcs-5vta4wvhnq-uc.a.run.app`).
- **Curated Provider & Model Switcher:** Filtered Gemini models (`3.1 Flash-Lite`, `3.5 Flash-Lite`, `Helium`) + Groq free-tier models (`GPT-OSS 120B`, `GPT-OSS 20B`, `Qwen 3.8 27B`).
- **Synchronized Map & Table:** Interactive OpenStreetMap pins (`flutter_map`, skipping blank coordinates) + fixed-column report table synced to the selected conversation turn.
- **Verbatim Quote Inspector:** Tap any source chip, map pin, or table row to view highlighted verbatim NOAA quotes and all 8 fixed-order extracted fields.
- **Theme Switcher (`code_store_theme`):** Matches the Storm Desk web Slate + Blue 600 palette in Storm Light, Storm Dark, and System modes.
- **Biometric App Lock (`code_store_biometrics`):** Optional Face ID / Fingerprint lock gate on launch and app resume.

## Run Locally
```bash
cp .env.example .env
flutter pub get
flutter run
```

## CI/CD Publishing Setup

### Android (GitHub Actions + Fastlane → Google Play)
- **`.github/workflows/flutter_ci.yml`**: runs `dart format`, `flutter analyze`, `flutter test`, and uploads `storm-desk-debug-apk` on every push to `main`.
- **`.github/workflows/android_store_release.yml`**: on every push to `main` (or manual dispatch for `android_internal` / `android_production`), signs the release `.aab` via `android/app/build.gradle.kts`, runs `android/fastlane/Fastfile`, uploads to Google Play, and tags the release.

Add these **GitHub Actions Secrets** before enabling Play uploads:

| Secret | Description |
|---|---|
| `PLAY_SERVICE_ACCOUNT_JSON_B64` | Base64-encoded Google Play Console service account JSON key |
| `ANDROID_UPLOAD_KEYSTORE_B64` | Base64-encoded Android `.jks` upload keystore |
| `ANDROID_STORE_PASSWORD` | Upload keystore password |
| `ANDROID_KEY_PASSWORD` | Key password inside the keystore |
| `ANDROID_KEY_ALIAS` | Key alias inside the keystore |
| `ENV_FILE` *(optional)* | Override `.env` contents (defaults to `.env.example`) |

### iOS (Xcode Cloud → TestFlight / App Store Connect)
- **`ios/ci_scripts/ci_post_clone.sh`**: installs pinned Flutter (`flutter-version.txt`), precaches iOS artifacts, writes `.env` from `ENV_FILE` (or `.env.example`), runs `flutter pub get`, and runs `pod install` if a `Podfile` is present.
- Connect the GitHub repo in **App Store Connect → Xcode Cloud**, trigger on **Branch Changes (`main`)**, set Post-Action **TestFlight (Internal / External)**, and optionally add an `ENV_FILE` environment variable.
