# Storm Desk Flutter

Mobile client for **Storm Desk** built on the modular `code_store` architecture (reusing only `code_store_core`, `code_store_theme`, and `code_store_biometrics`).

## Features
- **Source-Grounded Storm Q&A:** Multi-turn `ADK Chat` and stateless `Single` query modes over the live Storm Desk Cloud Run API (`https://storm-desk-web-gcs-5vta4wvhnq-uc.a.run.app`).
- **Curated Provider & Model Switcher:** Filtered Gemini models (`3.1 Flash-Lite`, `3.5 Flash-Lite`, `Helium`) + Groq free-tier models (`GPT-OSS 120B`, `GPT-OSS 20B`, `Qwen 3.8 27B`).
- **Synchronized Map & Table:** Interactive OpenStreetMap pins (`flutter_map`, skipping blank coordinates) + fixed-column report table synced to the selected conversation turn.
- **Verbatim Quote Inspector:** Tap any source chip, map pin, or table row to view highlighted verbatim NOAA quotes and all 8 fixed-order extracted fields.
- **Theme Switcher (`code_store_theme`):** Matches the Storm Desk web Slate + Blue 600 palette in Storm Light, Storm Dark, and System modes.
- **Biometric App Lock (`code_store_biometrics`):** Optional Face ID / Fingerprint lock gate on launch and app resume.

## Run
```bash
flutter pub get
flutter run
```

Configure `API_BASE_URL` in `.env` (see `.env.example`) to switch between the GCS preview service, `https://stormdesk.vishnupriyan.dev`, or a local backend.
