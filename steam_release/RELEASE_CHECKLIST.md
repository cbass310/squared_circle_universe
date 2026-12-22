# Pre-Release QA & Store Compliance Checklist

Run through this checklist before promoting a new build live on Steam, itch.io, Google Play, or the Apple App Store.

## 1. Version & Code Quality
- [ ] `pubspec.yaml` `version:` bumped (currently `1.2.5+6`).
- [ ] `flutter pub get`, `flutter analyze` (0 errors), and `flutter test` (all passing) verified.
- [ ] All generated Isar `lib/data/models/*.g.dart` files use web-safe split 64-bit `id:` expressions (no raw 16+ digit literals that break `flutter build web`).
- [ ] New Isar schema fields are backward-compatible with existing v1.0 / v1.1 player saves.

## 2. Full App Smoke Test (Windows x64 / macOS / Linux / Mobile)
- [ ] Launches cleanly offline without requiring Supabase sign-in.
- [ ] `squared_circle_tycoon.exe` loads `isar.dll` cleanly on Windows x64 (verify build came from an x64 host / GitHub Actions `windows-latest`, not ARM64).
- [ ] Full game is unlocked (`isFullGameUnlocked == true` on Desktop).
- [ ] Book and simulate at least one full week including Backstage Plays, Match Simulation, Post-Show Recap, and Save & Reload persistence.
- [ ] Verify Steam Launch Options point to `squared_circle_tycoon.exe` (Win), `squared_circle_universe.app` (macOS), and `squared_circle_universe` (Linux).

## 3. 4-Week Demo Smoke Test (`--dart-define=DEMO_MODE=true`)
- [ ] Top `DEMO • WEEK X/4` banner appears during Promoter mode.
- [ ] Week 1–4 progression works through the Month 1 PPV, then triggers the **DEMO COMPLETE** modal after Week 4.
- [ ] **Steam Demo Store Policy Check:** Verify storefront links in `lib/core/constants.dart` (`kSteamStoreUrl`) point to your exact Steam AppID page (`https://store.steampowered.com/app/YOUR_FULL_APP_ID/`). Note that Steam store guidelines restrict promoting competing PC storefronts (e.g., itch.io) inside a Steam-hosted Demo — review `lib/ui/components/demo_gate_widgets.dart` before submitting the Steam Demo for Valve review!

## 4. Store Compliance (Steam / Apple / Google)
- [ ] No Web3 / Solana wallet buttons visible in standard builds (`SOLANA_STORE` remains `false`).
- [ ] No real secrets or `steam_config.local.json` committed to GitHub.
- [ ] Crash/debug files (`*.pdb`, `*.dSYM`, `.DS_Store`) excluded by SteamPipe depot VDFs.
