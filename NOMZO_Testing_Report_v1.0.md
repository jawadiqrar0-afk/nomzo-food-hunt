# NOMZO – Food Hunt Adventure (v1.0 Testing Build) — Testing Report

**Project Owner / Developer Credit:** Owned and Developed by Muhammad Jawad  
**Brand:** NOMZO – FOOD HUNT ADVENTURE  
**Package Name:** `com.muhammadjawad.nomzo`  
**Version:** `1.0.0` (versionCode `1`)  
**Platform:** Android (minSdk `24` / Android 7.0+, targetSdk `36` / compileSdk `36`)  
**Framework:** Flutter `3.50.0` (Dart `3.14.0`, `material_ui`)

---

## 1. Deliverables

All final files are saved in `/home/antigravity/nomzo_deliverables/` and the full Flutter project lives in `/home/antigravity/nomzo/`:

| Deliverable | Path | Size | SHA-256 |
|---|---|---|---|
| **Release APK (Signed)** | [NOMZO_v1.0_testing.apk](file:///home/antigravity/nomzo_deliverables/NOMZO_v1.0_testing.apk) | 54 MB (`56.5 MB` decimal) | `83065fa664b246ec727c69ca245670d92cc4338144d22d75ace8be8ed023f9fe` |
| **Release AAB (Signed)** | [NOMZO_v1.0_testing.aab](file:///home/antigravity/nomzo_deliverables/NOMZO_v1.0_testing.aab) | 53 MB (`55.5 MB` decimal) | `934a84b236f96d1a7e3084637dc7eb74db96a8751e04eab371f25eb5c4cb2650` |
| **Flutter Source Archive** | [NOMZO_v1.0_source.zip](file:///home/antigravity/nomzo_deliverables/NOMZO_v1.0_source.zip) | 1.8 MB | Complete source, assets, tests, Android config |
| **App Icon (512×512 PNG)** | [nomzo_app_icon_512.png](file:///home/antigravity/nomzo_deliverables/nomzo_app_icon_512.png) | 367 KB | Also installed in `mipmap-*` & adaptive XML |

### Signing Details (Testing Release Keystore)
- **Keystore:** [nomzo-release-key.jks](file:///home/antigravity/nomzo/android/app/nomzo-release-key.jks)
- **Properties:** [key.properties](file:///home/antigravity/nomzo/android/key.properties)
- **Alias:** `nomzo_release`
- **DN:** `CN=Muhammad Jawad, OU=NOMZO, O=NOMZO Games, L=Pakistan, ST=PK, C=PK`
- **Certificate SHA-256:** `512314ea1fb73ec33bcb4023dd73c539c75434a212da604c3574ea926c7cf927`
- **Signature Verification:** Passed `apksigner verify --print-certs`.

> **Important:** Back up `nomzo-release-key.jks` and `key.properties` securely, or replace them with your own production keystore before publishing to Google Play.

---

## 2. Strict Offline & Ad-Free Compliance Audit

| Requirement | Status | Verification |
|---|---|---|
| Google AdMob removed | PASS | Not in `pubspec.yaml`, `lib/`, or `AndroidManifest.xml` |
| Reward / Hint / Level / Interstitial / Banner ads removed | PASS | Zero ad SDKs or ad placeholders anywhere |
| Firebase removed | PASS | Zero Firebase dependencies or config files |
| Backend APIs removed | PASS | Zero API calls; no `INTERNET` permission requested |
| Login & signup removed | PASS | Launches directly into game (`SplashScreen` → `MainShell`) |
| Paid / subscription features removed | PASS | 100% free gameplay rewards & coin crafting |
| APK permissions check (`aapt2 dump permissions`) | PASS | Only `com.muhammadjawad.nomzo.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` |
| WhatsApp support button label | PASS | Exact visible text: `Contact Support` |
| Configured WhatsApp contact hidden from UI | PASS | Number stored only inside `SupportService._configuredWhatsAppDigits` (`lib/services/support_service.dart`); verified absent from rendered widgets in Help & Support and Settings |
| Developer credit displayed | PASS | `Owned and Developed by Muhammad Jawad` on Splash, Home, Profile, Settings, and Help & Support |

---

## 3. Implemented Game Features (100% Local Data)

1. **Animated Splash Screen** — Floating 3D burger mascot, radial glow ring, progress loader, version badge, developer credit, tap-to-skip.
2. **Home Dashboard** — Live currency bar (coins, diamonds, free hints, level badge), mascot hero card with XP progress bar, Play Hunt CTA, Daily Free Gift banner, quick-access grid to all modes, free hint refill bar.
3. **Interactive Treasure Map** — Custom-painted winding golden trail across 6 food islands (`Burger Bay`, `Pizza Volcano`, `Taco Canyon`, `Donut Clouds`, `Ramen Market`, `Feast Castle`), pulsing nodes, star ratings (0–3), XP-based island unlocks, bottom sheet with **Start Treasure Hunt** & **Challenge Boss**.
4. **Playable Food Treasure Hunt** — Grid discovery mini-game (`4×4`, `4×5`, `5×5`), hidden foods, coin caches, bonus diamonds, spicy chili traps, neighbor proximity numbers, **Free Hint Radar** with witty clues, combos, star ratings, Victory/Out-of-Moves dialogs, replay & next-zone flow.
5. **Playable Food Battles** — Turn-based arena against 6 bosses (`King Fry`, `Pepperoni Titan`, `El Taco Loco`, `Glaze Golem`, `Wasabi Ninja`, `Feast Dragon`) with telegraphed boss intents, **Cheese Blast**, **Spicy Crunch** (crit chance), **Lettuce Shield** (heal + block), **Mega Nomzo Combo** at 100% energy, win streak rewards, and animations.
6. **Daily Missions** — 5 real-progress missions (`Snack Hunter`, `Island Explorer`, `Grill Champion`, `Box Breaker`, `Smart Scout`) with free claimable coins, diamonds, XP, and hints, plus daily reset / manual testing refresh.
7. **Mystery Boxes** — Shake-and-reveal chest opening animation using the 3D treasure chest asset, Common/Rare/Epic loot table, free Testing Reward Box claim, and 100-coin crafting option.
8. **Coins, Diamonds, XP & Levels** — 100 XP per level with automatic level-up celebration dialog, bonus level-up rewards, and zone/boss unlocks.
9. **Player Profile** — Editable nickname and 10 emoji avatars, live stats grid, hub navigation.
10. **Achievements & Badges** — 8 trackable achievements with progress bars and free claim buttons.
11. **Offline Leaderboard** — Demo challengers + live player ranking sorted by XP, Coins, or Battles Won, with Top 3 podium.
12. **Sound Effects & Animations** — 10 bundled offline `.wav` SFX (`tap`, `coin`, `hint`, `found`, `chest_open`, `hit`, `damage`, `win`, `lose`, `level_up`), haptics, and independent Settings toggles.
13. **Settings & Help/Support** — Sound/vibration/animation toggles, Reset Progress confirmation dialog, FAQ accordions, and WhatsApp **Contact Support** launcher (number hidden from UI).
14. **Local Persistence** — Full JSON state saved via `SharedPreferences` (`nomzo_player_state_v1`), surviving restarts automatically.

> **Visual Reference Note:** No reference image was attached to the prompt. Artwork and styling were designed directly from your written specification (colorful 3D cartoon burger mascot, dark purple theme, orange and yellow chunky buttons, treasure map, glowing reward box, game-style interface).

---

## 4. Automated Test & Static Analysis Results

### Static Analysis (`flutter analyze`)
- **Result:** `No issues found!` (0 errors, 0 warnings, 0 infos)

### Automated Test Suite (`flutter test` — 9/9 Passed)
| Test Case | Result |
|---|---|
| `Progress persists across simulated restart` | PASS |
| `XP unlocks new zones and levels up automatically` | PASS |
| `Free missions, hints, and achievements work without ads` | PASS |
| `Help & Support shows Contact Support and hides phone number` | PASS |
| `Settings shows Contact Support, toggles, and hides phone number` | PASS |
| `No layout overflow on small_320x640 across main tabs & screens` | PASS |
| `No layout overflow on standard_360x800 across main tabs & screens` | PASS |
| `No layout overflow on large_412x915 across main tabs & screens` | PASS |
| `No layout overflow on tablet_800x1280 across main tabs & screens` | PASS |

### Issues Found & Fixed During Testing
1. **Material 3 `ListTile` assertion** in `SettingsScreen` & `HelpSupportScreen` — fixed by wrapping `NomzoCard` children in `Material(type: MaterialType.transparency)`.
2. **12 px bottom overflow** on `LeaderboardScreen` Rank 3 podium card — fixed by raising podium heights to `112 / 124 / 140`.
3. **Deprecated Flutter import lint** on Flutter `3.50.0` — migrated all `package:flutter/material.dart` imports to `package:material_ui/material_ui.dart`.

---

## 5. Manual Testing Limits
- Because this environment has no attached physical Android device or emulator, audio playback, haptic motor feel, and launching the external WhatsApp app intent could not be manually exercised on real hardware. Installing `NOMZO_v1.0_testing.apk` on an Android phone (Android 7.0+) will let you verify those directly.
