# NOMZO – Food Hunt Adventure (v1.0 Testing Build)

**Owned and Developed by Muhammad Jawad**

A complete, playable **offline** Flutter Android game featuring a colorful 3D cartoon burger mascot, dark purple theme, orange & yellow game UI, interactive treasure map, playable treasure hunts, turn-based food battles, daily missions, mystery boxes, achievements, offline leaderboard, and bundled sound effects.

## Download APK & AAB

Download the signed testing binaries directly from the **[`v1.0-downloads` branch](https://github.com/jawadiqrar0-afk/nomzo-food-hunt/tree/v1.0-downloads)**:
- **[NOMZO_v1.0_testing.apk](https://github.com/jawadiqrar0-afk/nomzo-food-hunt/raw/v1.0-downloads/NOMZO_v1.0_testing.apk)** (`53.9 MB`) — Signed Android APK (Android 7.0+ / minSdk 24, targetSdk 36)
- **[NOMZO_v1.0_testing.aab](https://github.com/jawadiqrar0-afk/nomzo-food-hunt/raw/v1.0-downloads/NOMZO_v1.0_testing.aab)** (`53.0 MB`) — Signed Android App Bundle (for Play Console testing)
- **[NOMZO_Testing_Report_v1.0.md](https://github.com/jawadiqrar0-afk/nomzo-food-hunt/blob/v1.0-downloads/NOMZO_Testing_Report_v1.0.md)** — Automated tests, compliance audit, and SHA-256 checksums

*(Click **Code → Download ZIP** on the [`v1.0-downloads` branch](https://github.com/jawadiqrar0-afk/nomzo-food-hunt/tree/v1.0-downloads) to grab both the APK and AAB together in a single ZIP file!)*

## Strictly Offline & Ad-Free Guarantee
- Zero Google AdMob or ad SDKs
- Zero Firebase or backend APIs
- Zero login / signup
- Zero purchases or subscriptions
- Zero `INTERNET` permission required in the APK

## Features
- Animated splash screen & home dashboard
- Interactive 6-island treasure map with XP-based unlocking
- Playable grid-based Food Treasure Hunt with free radar hints & clues
- Playable turn-based Food Battles against 6 bosses
- Daily missions with free rewards & refresh
- Mystery boxes with shake-and-reveal loot table
- Coins, diamonds, XP & level-up bonuses
- Player profile (custom name & emoji avatars)
- 8 achievements & badges
- Offline demo leaderboard with live player ranking
- 10 bundled offline `.wav` sound effects & haptics
- Settings, FAQs, and WhatsApp **Contact Support** button (configured number hidden from UI)
- Local persistence via `SharedPreferences`

## Build From Source
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

*(Note: `android/key.properties` and `*.jks` are excluded from version control; if absent, Gradle falls back to debug signing for local testing.)*
