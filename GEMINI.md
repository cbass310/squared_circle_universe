# GEMINI.md — Squared Circle Tycoon (`squared_circle_universe`)

> **Authoritative Engineering & Design Reference (Branch: `v1.1`)**
> Read this file before modifying code, schemas, providers, auth/monetization flows, or UI screens. It documents the verified architecture, state management, Isar/Supabase contracts, auth & monetization flows, comic-book noir UI rules, and platform/build invariants of **Squared Circle Tycoon**.

---

## 1. Project Overview, Tech Stack & Platform Build Invariants

- **App Name:** Squared Circle Tycoon (`name: squared_circle_tycoon` in `pubspec.yaml`, v1.0.0+1)
- **Studio:** Terminal Software
- **Framework:** Flutter (tested on Flutter `3.50.3` / Dart `3.14.3`, `pubspec.yaml` SDK constraint `>=3.2.0 <4.0.0`) — cross-platform (Windows, macOS, Linux, Android, iOS, Web; all 4 orientations unlocked).
- **Core Dependencies (`pubspec.yaml`):**
  - **State Management:** `flutter_riverpod: ^2.5.1` (classic `StateNotifierProvider`, `Provider`, `StreamProvider`, `FutureProvider`, `StateProvider` — no Riverpod codegen).
  - **Local Persistence:** `isar: ^3.1.0+1`, `isar_flutter_libs: ^3.1.0+1`, `isar_generator: ^3.1.0+1`, `build_runner: ^2.4.9`, `path_provider: ^2.1.2`, `shared_preferences: ^2.5.4`.
  - **Backend & Auth:** `supabase_flutter: ^2.4.0`, `supabase_auth_ui: ^0.4.1`, `flutter_dotenv: ^5.1.0`, `google_sign_in: ^6.2.1`, `sign_in_with_apple: ^7.0.1`, `app_links: ^3.5.1`, `url_launcher: ^6.2.5`, `crypto: ^3.0.7`.
  - **Desktop / Platform / Media:** `windows_single_instance: ^1.1.0`, `audioplayers: ^6.6.0`, `file_picker: ^10.3.10`, `easy_localization: ^3.0.8`, `intl: ^0.20.2`, `csv: ^7.1.0`.
- **Registered Asset Roots (`pubspec.yaml`):**
  - `.env` (must exist locally; never commit real secrets — holds `SUPABASE_URL` and `SUPABASE_ANON_KEY`)
  - `assets/images/`
  - `assets/audio/` (`bell.mp3`, `slam.mp3`, `crowd_pop.mp3`, `crowd_boo.mp3`, `crowd_normal.mp3`)
  - `assets/translations/` (`en.json`, `es.json`, `pt.json`)

### Platform & SDK Build Guardrails
- **Flutter 3.47+ / 3.50+ Import Rule:** `CupertinoPageTransitionsBuilder` is no longer re-exported from `package:flutter/material.dart`. `lib/main.dart` explicitly imports `package:flutter/cupertino.dart show CupertinoPageTransitionsBuilder;`.
- **Windows / Visual Studio 2026 (MSVC 14.52+):** `windows/CMakeLists.txt` defines `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` alongside `_CRT_SECURE_NO_WARNINGS` so `audioplayers_windows` compiles cleanly under newer MSVC toolchains. Do **not** remove it.
- **Windows ARM64 Caveat:** `isar_flutter_libs-3.1.0+1/windows/isar.dll` ships as **x64 (`0x8664`) only**. On `windows-arm64` hosts, `flutter build windows` produces a native ARM64 executable (`build/windows/arm64/runner/Release/squared_circle_tycoon.exe`), which cannot load an x64 `isar.dll` at runtime unless an ARM64 `isar.dll` is bundled or an x64 target build is used.
- **Web / Chrome Guardrails:** All `dart:io` (`Platform.*`, `Process.runSync`, `HttpServer`, `File`), `WindowsSingleInstance`, `getApplicationDocumentsDirectory()`, and `Isar.open()` paths must remain guarded with `kIsWeb` / `!kIsWeb`. Isar 3.1.0+1 has no web runtime (`openIsar` throws `IsarError` on web), so web testing runs in-memory without Isar persistence.

---

## 2. Application Architecture

### 2.1 Bootstrapping Sequence (`lib/main.dart`)
Preserve the exact initialization order in `main(List<String> args)`:
1. `WidgetsFlutterBinding.ensureInitialized()`
2. **Windows URL Protocol Registration (`if (!kIsWeb && Platform.isWindows)`):** Writes `HKCU\Software\Classes\io.supabase.squaredcircle` pointing to `Platform.resolvedExecutable` so browser OAuth redirects back to the executable.
3. `EasyLocalization.ensureInitialized()`
4. `SystemChrome.setPreferredOrientations(...)` — unlocks all 4 orientations.
5. `dotenv.load(fileName: ".env")`
6. `Supabase.initialize(url: ..., anonKey: ...)`
7. **Windows Single Instance ("Highlander Rule", `if (!kIsWeb && Platform.isWindows)`):** `WindowsSingleInstance.ensureSingleInstance(args, "squared_circle_tycoon_app_id", onSecondWindow: ...)` intercepts OAuth redirect deep links from a second launched process and forwards them to `Supabase.instance.client.auth.getSessionFromUrl(uri)`.
8. `runApp(ProviderScope(child: EasyLocalization(supportedLocales: [en, es, pt], child: MyApp())))`

### 2.2 Directory Structure
```text
lib/
├── main.dart                     # Boot sequence, Noir ThemeData, SplashScreen entry
├── core/
│   └── constants.dart            # Currently empty placeholder
├── data/
│   ├── models/                   # Isar @collection entities (+ .g.dart) & DTOs
│   └── services/
│       └── roster_generator.dart # Legacy standalone roster generator (main seeding is in RosterNotifier)
├── logic/                        # Riverpod providers, simulation engines, cloud sync, importers
└── ui/
    ├── components/               # Canonical shared widgets (WrestlerAvatar, GlobalNetworkButton, TVWatermark)
    ├── widgets/                  # Legacy duplicate wrestler_avatar.dart (still imported by booking_hub_screen.dart)
    ├── screens/                  # Top-level navigation: SplashScreen, HubScreen, Settings, CommunityRosters, ShowHistory, PromoterAuthGateScreen
    └── modes/
        ├── promoter/             # Offline Promoter Tycoon mode (4-tab shell + 20+ management screens)
        ├── network/              # Online Global Network Pick 'Em mode (Auth, Player Pick Sheet, Commissioner Desk)
        └── leaderboard/          # Global Hall of Fame (Tycoon & Pick 'Em tabs)
```

### 2.3 Navigation & Core Game Loops
- **App Entry:** `SplashScreen` (simulated terminal boot sequence) → `HubScreen`.
- **Hub Modes:**
  1. **Promoter Mode:** Fresh careers route to `WelcomeLetterScreen` → `PromoterHomeScreen`; returning saves route straight to `PromoterHomeScreen`.
  2. **Global Network (Pick 'Em):** Requires Supabase login (`authState == AuthState.authenticated`). Regular users → `PlayerPickSheetScreen(leagueId: 'global')`. Users in `HubScreen.adminEmails` get a bottom sheet offering `PlayerPickSheetScreen` or `CommissionerDashboardScreen` (Event Creator & Event Grader).
  3. **Hall of Fame:** `LeaderboardScreen` (dual tabs: Tycoon Scores & Pick 'Em Scores).
  4. **Settings:** `SettingsScreen` (SFX volume, Difficulty, Manual Save, Save & Quit, Trophy Room, Factory Reset).
- **Promoter Shell (`PromoterHomeScreen`):**
  - Uses an `IndexedStack` + `BottomNavigationBar` with 4 tabs:
    - `HOME` (`DashboardTab`) → Roster, Communications (`NewsScreen`), Finances (`ReportScreen`), Broadcasting (`BroadcastingHubScreen`), Ratings War (`RatingsWarScreen`)
    - `BOOKING` (`BookingHubScreen`) → Kickoff Pre-Show (on PPV weeks) → `BookingScreen` (3-match card builder + live play-by-play simulation)
    - `OFFICE` (`OfficeScreen`) → Sponsorships, Titles, Rivalries/Creative Hub, Ratings War, Venues
    - `ACADEMY` (`DevelopmentScreen`) → Regional Scouting, Prospects, Training/Sparring
- **Weekly Show Execution (`BookingHubScreen._executeShow` → `GameNotifier.processWeek`):**
  1. Generates `SocialFeedGenerator.generateLivingFeed(...)` and shows the Social Feed Reaction dialog.
  2. Runs weekly pipeline: `evaluateShowForNewFeuds` → `decayRivalries` → `processContracts` → `rivalProvider.runAIWeeklyLogic` → `newsProvider.generateWeeklyNews` → `gameProvider.processWeek`.
  3. Post-week routing:
     - `cash < 0` → `BankruptcyScreen` (clears nav stack)
     - `year == 3 && week == 52` → `EndGameScreen`
     - `week == 52` → `SeasonRecapScreen` (triggers `processYearEnd()`, archives to `YearlyArchive`, wipes weekly `showHistorys`/`financialRecords`, pushes to `tycoon_scores`, resets week to `1` and increments `year`)
     - Otherwise → `PostShowRecapScreen`

---

## 3. State Management (Riverpod)

All global state uses `flutter_riverpod` `StateNotifierProvider`s under `lib/logic/`. Do **not** introduce competing state frameworks (`Bloc`, `Provider`, `GetX`) or Riverpod code-generation annotations without migrating cleanly.

| Provider | File | Scope / Responsibility |
| :--- | :--- | :--- |
| `gameProvider` | `lib/logic/game_state_provider.dart` | Master tycoon state (`GameState`): cash, fans, rep, week, year, `currentCard`, `bookedTitles`, `ledger`, `activeTvDeal`, `activeSponsors`, `availableOffers`, tech levels (`techBroadcast`, `techPyro`, `techAudio`, `techMedical`), `venueLevel`, `ppvNames`, `premierPpvIndex`, `isFullGameUnlocked`. Persists to `GameSave(id: 1)`. |
| `rosterProvider` | `lib/logic/promoter_provider.dart` | Talent & feuds (`RosterState`): `roster` (active, cap 12), `injuredReserve` (cap 3), `freeAgents`, `unscoutedProspects`, `activeRivalries` (`UIRivalry`), `titleHistory`. Owns `calculateDynamicSalary()`, scouting, training, practice matches, contract processing, rivalry updates, and `factoryReset()`. |
| `bookingProvider` | `lib/logic/booking_provider.dart` | **`.autoDispose`** transient match builder & live simulator (`BookingState`): participants, `MatchType`, `AgentNote`, `selectedTitle`, `selectedWinner`, `Timer.periodic` play-by-play logs (Vic & Cyrus), creative control hijack check, sound cues. |
| `authStateProvider` | `lib/logic/auth_provider.dart` | Supabase auth lifecycle (`AuthState` enum), native/OAuth Google & Apple sign-in, `AppLinks` deep-link listener, desktop `localhost:3000/auth/callback` HTTP listener, Solana wallet linking. |
| `rivalProvider` | `lib/logic/rival_provider.dart` | AI competitor **Empire Wrestling** (`companyId == 1`): weekly show rating calculation, free-agent signings, and unhappy-talent poaching. |
| `inboxProvider` | `lib/logic/inbox_provider.dart` | Reads/mutates Isar `NewsItem` records (`EMAIL`, `DIRT_SHEET`, `SOCIAL`), unread/action-required flags, batch mark-read/delete. |
| `newsProvider` | `lib/logic/news_provider.dart` | Generates post-show dirt-sheet rumors & social reactions into Isar `NewsItem`. |
| `settingsProvider` | `lib/logic/settings_provider.dart` | `SharedPreferences`-backed `AppSettings`: `musicVolume`, `sfxVolume`, `difficulty` (`EASY`, `NORMAL`, `HARD`, `TYCOON`). |
| `soundProvider` | `lib/logic/sound_manager.dart` | `Provider<SoundManager>` wrapping `audioplayers` (`assets/audio/*`). |
| `rivalryProvider` | `lib/logic/rivalry_provider.dart` | Legacy mock weekly ratings-war provider (real war record is derived from `gameProvider.ledger`). |
| `leaderboardProvider` | `lib/logic/leaderboard_provider.dart` | Legacy mock leaderboard provider (real `LeaderboardScreen` queries Supabase directly). |

**Screen-Local Providers (Isar Streams / Futures / UI State):**
- `availableTvDealsProvider` (`broadcasting_hub_screen.dart`), `scoutingLimitsProvider` (`development_screen.dart`), `liveNewsProvider` (`news_screen.dart`), `unreadMessagesCountProvider` (`promoter_home_screen.dart`), `financialHistoryProvider` (`report_screen.dart`), `liveRivalriesProvider` / `liveHistoryProvider` / `liveLegacyProvider` (`rivalry_screen.dart`).

### Name-Collision Rule
`auth_provider.dart` defines `enum AuthState`, which collides with `supabase_flutter`'s `AuthState`. Any file importing both **must** write:
```dart
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
```

---

## 4. Data Layer: Isar (Local) & Supabase (Cloud)

### 4.1 Isar Database Setup
- Uses the single default unnamed Isar instance stored in `getApplicationDocumentsDirectory()` on native platforms (skipped on web via `kIsWeb`).
- **Active Collections Opened in `GameNotifier._getDb()` (11 schemas):**
  1. `WrestlerSchema` (`wrestler.dart`) — stats (`pop`, `ringSkill`, `micSkill`, `stamina`, `condition`, `morale`, `popPotential`, `matchesWorked`), `WrestlingStyle`, `ContractType`, `companyId`, injury/IR flags, `hasCreativeControl`, `isHoldingOut`, `cooldownUntilWeek`, `activePromise`/`promiseDeadline`, `imagePath`/`imageUrl`.
  2. `MatchSchema` (`match.dart`) — `MatchType`, `AgentNote`, `winnerName`, `loserName`, `finishType`, `rating`, `duration`, `heat`, `IsarLinks<Wrestler>`.
  3. `ShowHistorySchema` (`show_history.dart`) — indexed `timestamp`, `week`, `year`, `showName`, `avgRating`, `totalProfit`, `attendance`, `highlights`, `IsarLinks<Match>`.
  4. `GameSaveSchema` (`game_save.dart`) — singleton record `id = 1`; stores scalar save fields, `isFullGameUnlocked`, and `ledgerJson` (`List<String>`).
  5. `TvNetworkDealSchema` (`tv_network_deal.dart`) — 4 tiers of broadcast networks, `targetMinimumRating`, `cannibalizesPPVs`, `ppvBonusMultiplier`, `promotionId`.
  6. `SponsorshipDealSchema` (`sponsorship_deal.dart`) — `RealEstateSlot` (`turnbuckle`, `canvas`, `eventName`, `titantron`), `SponsorArchetype` (`consistency`, `upfrontCash`, `performance`), `promotionId`.
  7. `FinancialRecordSchema` (`financial_record.dart`) — weekly revenue/expense buckets + `@ignore` computed totals.
  8. `NewsItemSchema` (`news_item.dart`) — `sender`, `subject`, `body`, `timestamp`, `isRead`, `actionRequired`, `type` (`EMAIL` | `DIRT_SHEET` | `SOCIAL`).
  9. `RivalrySchema` (`rivalry.dart`) — `wrestler1Name`, `wrestler2Name`, `heat` (`0–100`), `durationWeeks`, `RivalryStatus` (`active`, `coolingDown`, `concluded`).
  10. `MilestoneSchema` (`milestone.dart`) — unique indexed `key`, `title`, `description`, `iconCode`, `isUnlocked`, `unlockDate` (50 seeded milestones).
  11. `YearlyArchiveSchema` (`yearly_archive.dart`) — annual summary snapshots (`year`, W-L-D, `totalProfit`, `bestShowName`, `bestShowRating`, `wrestlerOfTheYear`).
- **Dormant / Legacy Model Files:** `championship.dart`, `company.dart`, `event.dart`, `show_card.dart` (have `.g.dart` files; only `ShowCardSchema` is currently referenced in `RosterNotifier._init()`).
- **Empty Placeholders:** `prediction.dart`, `user_profile.dart`.

#### Critical Isar Rules & v1.1 Migration Guardrails
1. **v1.1 Backward-Compatibility Rule (Nullable New Fields — MANDATORY):** Existing v1.0 players have live Isar databases on disk. **Every new field added to any existing `@collection` (`Wrestler`, `GameSave`, `FinancialRecord`, `Match`, `Rivalry`, `ShowHistory`, `NewsItem`, `TvNetworkDeal`, `SponsorshipDeal`, `Milestone`, `YearlyArchive`) in v1.1 MUST be nullable (`int?`, `String?`, `bool?`, `double?`, `List<String>?`) and read with safe fallback defaults (`field ?? defaultValue`) — NEVER `late` non-nullable.** Do **not** delete, rename, change the Dart type of, or reorder existing `@enumerated` values on v1.0 fields, or existing v1.0 saves will fail to deserialize or corrupt data.
2. **Schema Drift Hazard (DO NOT IGNORE):** `GameNotifier._getDb()` and `RosterNotifier._init()` BOTH call `Isar.open(...)` if `Isar.instanceNames.isEmpty`, but currently pass **different schema lists** (`RosterNotifier` includes `ShowCardSchema` and omits `MilestoneSchema` & `YearlyArchiveSchema`; `GameNotifier` includes `MilestoneSchema` & `YearlyArchiveSchema` and omits `ShowCardSchema`). Whichever provider initializes first locks the schema list for the entire session. When touching Isar setup or adding a collection in `v1.1`, **unify and keep every `Isar.open(...)` schema list identical**.
3. **Codegen & 64-Bit Web-Safe Schema IDs:** After modifying any `@collection` model, run:
   ```powershell
   dart run build_runner build --delete-conflicting-outputs
   ```
   `isar_generator` emits raw 64-bit `xxHash64` `id:` literals in `*.g.dart` which `dart2js` rejects (`> 2^53`). To keep **both** native Isar (which requires the exact 64-bit `xxHash64` hash!) **and** `flutter build web` working, convert 16+ digit `id:` literals in `lib/data/models/*.g.dart` to exact 32-bit `const` expressions `(<high> * 0x100000000) + <low>`. **Do NOT run legacy `sweep.py` on native builds**, as replacing hashes with sequential IDs like `500001` breaks native Isar collection/index/link lookups.
4. **Ledger Serialization Workaround:** `GameSave.ledgerJson` intentionally stores `FinancialEntry` objects as JSON strings (`List<String>`) to avoid Isar embedded-object codegen bugs. Keep `FinancialEntry.toMap()` / `fromMap()` backward-compatible with `?? 0` / `?? ''` defaults for any new v1.1 keys.
5. **Company / Promotion Ownership IDs:**
   - `-1` = Free Agent / Unsigned / Available
   - `0` = Player Promotion (`Squared Circle Wrestling`)
   - `1` = AI Rival Promotion (`Empire Wrestling` on `Wrestler`)
   - *(Note: `SponsorshipDeal` & `TvNetworkDeal` comments reference `2` for Empire; player is always `0`, unsigned is `-1`.)*
6. **Null-Safe `Isar.getInstance()`:** Screens and `StreamProvider`s (`news_screen.dart`, `promoter_home_screen.dart`, `report_screen.dart`, `rivalry_screen.dart`, `roster_screen.dart`, `trophy_room_screen.dart`, `broadcasting_hub_screen.dart`) call `Isar.getInstance()` directly. Always guard against `isar == null` and `return;` immediately in `async*` generators before querying.

### 4.1.1 Master Ledger Rules (Financial Integrity Contract)
- **Single Treasury Source of Truth:** `gameProvider` (`GameState.cash`, persisted to `GameSave(id: 1)`) is the **only** authoritative cash balance. Never read or mutate the legacy `RosterState.bankAccount` / `RosterNotifier.deductCash()`.
- **Zero-Bypass Rule:** **Every** cash inflow or outflow—whether weekly show economics (tickets, merch, TV, PPV, sponsors, payroll, production, venue rent, facilities) OR mid-week operations (Training / Performance Center fees, scouting fees, medical rehab, holdout bonuses, contract buyouts, signing bonuses, sponsor upfront bonuses, tech upgrades, venue deeds, and RPG event rewards/fines)—**must** route through a centralized `GameNotifier` transaction API so it is captured in the active week's Master Ledger (`FinancialRecord` in Isar + `FinancialEntry` in `GameSave.ledgerJson`).
- **Dual-Ledger Parity:** `FinancialRecord` (Executive Ledger in `ReportScreen`) and `FinancialEntry` (War Room / Season Profit in `GameState.ledger`) must track the **exact same** income and expense buckets (including PPV revenue, facility/training/scouting/talent/capex/event items) so `totalIncome - totalExpense == netProfit` and weekly cash deltas reconcile 100%.
- **Difficulty Modifiers Before Ledger Write:** Any difficulty expense multiplier (e.g., `TYCOON` 1.2x expenses) must be applied **before** computing `profit`, `newCash`, `FinancialRecord`, and `FinancialEntry`.

### 4.2 Supabase Backend Tables
- **Environment Vault:** `.env` (loaded via `flutter_dotenv`) provides `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
- **Supabase Tables Used:**
  | Table | Columns Accessed | Used By |
  | :--- | :--- | :--- |
  | `tycoon_scores` | `user_id`, `promotion_name`, `score` | `LeaderboardScreen` (read), `GameNotifier.processYearEnd`, `SeasonRecapScreen`, `EndGameScreen` (insert) |
  | `pickem_scores` | `user_id`, `player_name`, `score`, `wallet_address` | `LeaderboardScreen` (read), `PlayerPickSheetScreen`, `CommissionerEventGraderScreen`, `AuthNotifier` |
  | `pickem_events` | `id`, `league_id`, `event_name`, `event_date`, `is_graded` | `CommissionerDashboardScreen`, `CommissionerEventCreatorScreen`, `CommissionerEventGraderScreen`, `PlayerPickSheetScreen` |
  | `pickem_questions` | `id`, `event_id`, `question_text`, `points`, `correct_answer`, `created_at` | Pick 'Em Creator, Grader, and Player Pick Sheet |
  | `pickem_picks` | `question_id`, `user_id`, `user_answer` | `PlayerPickSheetScreen`, `CommissionerEventGraderScreen` |
  | `community_rosters` | `id`, `mod_name`, `creator_name`, `description`, `downloads`, `json_data` | `CommunityRostersScreen` |
  | `promoter_scores` | `user_id`, `promotion_name`, `score`, `updated_at` | `CloudSyncService.syncScoreToCloud` (upserted on `user_id`) |
  | `leaderboard` | `user_id`, `promoter_name`, `current_year`, `current_week`, `total_score`, `updated_at` | `GameNotifier.processWeek` (silent weekly upsert) |
- **Community Mods Memory Constraint:** In `CommunityRostersScreen._fetchRosters()`, **never** `select('*')` or include `json_data` in the list query. Fetch only metadata (`id, mod_name, creator_name, description, downloads`) and fetch `json_data` on-demand for the single selected mod to prevent mobile RAM crashes.

---

## 5. Authentication & Monetization Flows

### 5.1 Authentication Architecture (`AuthNotifier` + `GlobalNetworkButton` + `GlobalNetworkAuthScreen`)
- **State Machine (`lib/logic/auth_provider.dart`):** `AuthState { initial, authenticating, authenticated, unauthenticated, error }`, driven by `Supabase.instance.client.auth.currentSession` and `onAuthStateChange`.
- **Primary Auth Entry Points:**
  - `GlobalNetworkButton` (`lib/ui/components/global_network_button.dart`): Floating top-right pill on `HubScreen` and `PromoterHomeScreen`. Opens a quick-connect modal (Google & Apple) when logged out, or profile/logout dialog when logged in.
  - `GlobalNetworkAuthScreen` (`lib/ui/modes/network/global_network_auth_screen.dart`): Full-screen Noir Connection Portal; auto-pops as soon as `authStateProvider` emits `AuthState.authenticated`.
  - `PromoterAuthGateScreen` (`lib/ui/screens/promoter_auth_gate_screen.dart`): Optional sign-in upsell gate routing to `GlobalNetworkAuthScreen` (its "Skip for now" button is currently a placeholder SnackBar).
- **Platform OAuth Matrix (`AuthNotifier`):**
  | Platform | Apple Sign-In | Google Sign-In | Redirect / Callback Mechanism |
  | :--- | :--- | :--- | :--- |
  | **iOS** | Native `SignInWithApple` (SHA-256 nonce) → `signInWithIdToken` | Native `GoogleSignIn` (`iosClientId` + `webClientId`) → `signInWithIdToken` | `io.supabase.squaredcircle://login-callback/` via `AppLinks` |
  | **Android** | Browser OAuth (`signInWithOAuth`) | Native `GoogleSignIn` (`webClientId`) → `signInWithIdToken` | `io.supabase.squaredcircle://login-callback/` via `AppLinks` |
  | **macOS** | Native `SignInWithApple` (SHA-256 nonce) → `signInWithIdToken` | Browser OAuth (`signInWithOAuth`) | Local HTTP server `http://localhost:3000/auth/callback` |
  | **Windows / Linux** | Browser OAuth (`signInWithOAuth`) | Browser OAuth (`signInWithOAuth`) | Local HTTP server `http://localhost:3000/auth/callback` (+ Windows registry `io.supabase.squaredcircle://` & `windows_single_instance` fallback) |
  | **Web** | Browser OAuth (`signInWithOAuth`) | Browser OAuth (`signInWithOAuth`) | `https://terminal.online/` |
- **Offline-First Invariant:** Promoter Tycoon mode must **always** remain playable offline without logging in (`CloudSyncService.syncScoreToCloud` silently no-ops when `currentUser == null`). Only Global Network (Pick 'Em), Community Rosters, and Cloud Leaderboard sync require Supabase auth.
- **Commissioner / Admin Access Gate:** `HubScreen.adminEmails` gates access to `CommissionerDashboardScreen` (Event Creator & Event Grader). Do not expose admin tools to regular users, and replace placeholder emails (`test@test.com`, `your_real_email@gmail.com`) or migrate to a Supabase role claim in `v1.1`.

### 5.2 Monetization, Demo Gate & Store Compliance
- **Distribution & Unlock Model (`isFullGameUnlocked`):**
  - Persisted on `GameSave.isFullGameUnlocked` (defaults to `false`) and mirrored in `GameState.isFullGameUnlocked`.
  - **Desktop (`Windows`, `macOS`, `Linux`) & Web (`kIsWeb`):** Auto-unlocked (`isFullGameUnlocked = true`) in `GameNotifier._initDb()` (premium upfront purchase / Steam model).
  - **Mobile (`iOS`, `Android`):** Free-to-try demo up to **Week 12**. Reads `existingSave.isFullGameUnlocked`; when `false` and `state.week >= 12`, `GameNotifier.processWeek()` throws `Exception("DEMO_LIMIT_REACHED")`.
  - **Current `v1.1` Wiring Status:** No native IAP package (`in_app_purchase`, RevenueCat, etc.) is installed in `pubspec.yaml` yet, and `BookingHubScreen._executeShow()` does not yet `try/catch` `DEMO_LIMIT_REACHED`. When building the `v1.1` mobile paywall:
    1. Catch `DEMO_LIMIT_REACHED` in `BookingHubScreen._executeShow()` before popping/routing.
    2. Present a Noir Full-Game Unlock modal with **Purchase** and **Restore Purchases** actions (Apple/Google requirement).
    3. Persist `isFullGameUnlocked = true` to `GameSave(id: 1)` (and optionally mirror to Supabase user metadata/profile for cross-device restore).
- **Web3 / Solana Store-Compliance Guardrails:**
  - `GlobalNetworkAuthScreen` defines `const bool isSolanaStoreBuild = bool.fromEnvironment('SOLANA_STORE', defaultValue: false);` (for `--dart-define=SOLANA_STORE=true` Solana dApp Store / Web builds).
  - Solana Wallet UI buttons in both `GlobalNetworkButton` and `GlobalNetworkAuthScreen` are **intentionally commented out** for Apple App Store, Google Play, and Steam compliance. Do **not** re-enable them in standard store builds.
  - `AuthNotifier.signInWithSolana(context)` remains intact in `lib/logic/auth_provider.dart` (requires an active Apple/Google Supabase session first, links Phantom/Solflare via universal link, updates `pickem_scores.wallet_address`).
  - **Copy Audit Note:** `GlobalNetworkButton` copy is already scrubbed of blockchain text, but `GlobalNetworkAuthScreen` line 172 still says `"claim your spot on the blockchain."` — scrub this copy if exposing that screen in Apple/Google/Steam builds.
- **Localization UI Hidden for V1:** `EasyLocalization` is initialized in `main.dart`, but the language selector in `SettingsScreen` is intentionally commented out and `assets/translations/*.json` only define `main_menu.*` keys.

---

## 6. Comic-Book Noir & Broadcast UI Rules

Every new screen or component must adhere to the established **Comic-Book Noir / AAA Wrestling Broadcast** visual language so the app remains cohesive across desktop and mobile.

### 6.1 Color System (Dark-Only Noir Palette)
- **Theme Brightness:** Strictly `Brightness.dark` (configured in `lib/main.dart`). Never add light-mode white surfaces.
- **Backgrounds & Surfaces:**
  - Deep Void / Frame Gutter: `Colors.black` (`#000000`) and `Color(0xFF0A0A0A)`
  - Scaffold Charcoal: `Color(0xFF121212)`
  - Panel / Card Surface: `Color(0xFF1E1E1E)` and `Color(0xFF1A1A1A)`
- **Accent Hierarchy:**
  - **Primary Gold (`Color(0xFFFFD740)` / `Colors.amber`):** Promoter Mode branding, primary CTAs (with `Colors.black` text), AppBar titles, booked match highlights, active nav tab. Pure Gold `Color(0xFFFFD700)` is reserved for World Heavyweight Champion borders/badges.
  - **Secondary Cyan (`Color(0xFF18FFFF)` / `Colors.cyanAccent`):** Global Network, Online status, Pick 'Em, Community Mods, Auth dialogs.
  - **Semantic Broadcast Accents:**
    - `Colors.redAccent` / `Colors.red[800]` — `GO LIVE!`, PPV Kickoff, War Room, Urgent pulsing alerts, Bankruptcy, Heel/Cyrus commentary, Danger Zone.
    - `Colors.greenAccent` — Cash/profit readouts, accepted contracts, online badges, win/finish indicators.
    - `Colors.blueAccent` — Fans, Roster, SCW Academy, Vic commentary.
    - `Colors.purpleAccent` — Hall of Fame, Commissioner Desk, Broadcasting.
    - Silver `Color(0xFFC0C0C0)` & Bronze `Color(0xFFCD7F32)` — 2nd/3rd leaderboard ranks; bright silver (`Colors.grey.shade300`) for TV Champion aura.

### 6.2 Typography & Layout Readability
- **Primary Font:** `Roboto` (global default).
- **Monospace (`fontFamily: 'Monospace'`):** Numeric KPIs (Cash, Fans, Rep) and terminal boot log (`SplashScreen`).
- **Script (`fontFamily: 'DancingScript'`):** Executive Board signature (`WelcomeLetterScreen`).
- **Headline Style:** `UPPERCASE`, `FontWeight.w900` (or `bold`), wide `letterSpacing` (`1.0`–`3.0`). Subtitles use `Colors.white54` / `Colors.white70` / `Color(0xFFAAAAAA)`.
- **Overflow Protection:** Dynamic titles, show names, and single-line banners must be wrapped in `FittedBox(fit: BoxFit.scaleDown)` or constrained with `maxLines: 1, overflow: TextOverflow.ellipsis`.

### 6.3 Responsive "Smart Layout Builder" Pattern
Every major screen uses `LayoutBuilder` to switch between Desktop/Tablet and Mobile (breakpoint `constraints.maxWidth > 600` or `> 800`):
- **Desktop / Tablet (Wide):** `Row` with a **40 / 60 split**:
  - `Expanded(flex: 4)`: Left control/dashboard column (`Colors.black` or `#121212`) with a crisp right divider (`Border(right: BorderSide(color: Colors.white10, width: 1–2))`).
  - `Expanded(flex: 6)`: Right full-bleed comic/noir scene artwork with a **left-to-right black gradient vignette** (`Colors.black` → `Colors.black.withOpacity(0.4–0.5)` → `Colors.transparent`) and `TVWatermark(isMobile: false)` in the bottom-right corner.
- **Mobile (Narrow):** `Column` with a **40 / 60 vertical split**:
  - `Expanded(flex: 4)`: Top cinematic hero viewport with a **top-to-bottom black gradient** fading seamlessly into `Colors.black`, overlaid with `SafeArea` back/settings button and bold screen title.
  - `Expanded(flex: 6)`: Bottom scrollable action/data panel on `Colors.black`.
  - Secondary detail views (e.g., `RosterScreen` wrestler bio on mobile) open in a `DraggableScrollableSheet` modal with rounded top corners (`24px`) and top `Colors.white24` border.

### 6.4 Panels, Comic Speech Bubbles, Portraits & Feedback
- **Noir Action Panels:** `BorderRadius.circular(8–12)`, subtle left-to-right gradient (`[#1A1A1A, accent.withOpacity(0.05–0.1)]`), crisp `1–2px` border (`accent.withOpacity(0.3–0.5)` or `Colors.white10`), and deep dark `BoxShadow` (`Colors.black.withOpacity(0.5–0.8)`).
- **Comic Dialogue / Commentary Bubbles:** Use directional asymmetric `BorderRadius` (leaving top-left or top-right sharp at `0` for the speaker tail), dark panel fill (`#1A1A1A` or `Colors.black.withOpacity(0.85)`), brand-colored `1.5–2px` portrait ring, and uppercase speaker tag (`VIC` = `Colors.blueAccent`, `CYRUS` = `Colors.redAccent`).
- **Portrait Face Framing Rule:** **Always** render wrestler/staff portraits with `fit: BoxFit.cover` and `alignment: const Alignment(0.0, -0.6)` so heads and faces are never clipped in circular avatars.
- **Mandatory Image Fallback Rule:** **Every** `Image.asset(...)` call must provide an `errorBuilder` (e.g., styled initials + archetype icon for avatars; `#121212`/`#0A0A0A` container or `office_background.png` for scene backgrounds) so missing assets or community mods never break rendering.
- **Championship Aura & Status Badges (`lib/ui/components/wrestler_avatar.dart`):**
  - World Champion (`isChampion`): `3.5px` `#FFD700` border + dual gold `BoxShadow` glow + bottom-right trophy badge.
  - TV Champion (`isTVChampion`): `3.5px` silver border + white/blue glow + bottom-right TV icon badge.
  - Injured/Fatigued (`condition < 60`): top-right white circle with red medical cross badge.
- **Urgent Action Pulse:** Missing sponsors, missing TV deals, or unread inbox items pulse with an animated red glow (`AnimationController` + `!` badge) on `DashboardTab`.
- **Floating Top-Right Network Pill:** `GlobalNetworkButton` floats at `top: isDesktop ? 40 : 50, right: isDesktop ? 40 : 20` on `HubScreen` and `PromoterHomeScreen`. Keep top-right screen headers clear of this zone.
- **Tactile & Audio Polish:** Trigger `HapticFeedback.selectionClick()` / `mediumImpact()` / `heavyImpact()` on buttons and `SoundManager` (`bell.mp3`, `slam.mp3`, `crowd_pop.mp3`, `crowd_boo.mp3`) during match simulation.

---

## 7. Core Simulation Invariants & Known Tech Debt

### 7.1 Core Simulation Invariants
- **Roster & IR Caps:** Active roster max = `12`, Injured Reserve max = `3`. `BookingScreen` blocks booking if fewer than `2` healthy, non-IR, non-holding-out wrestlers are available.
- **Card & Title Alignment:** `GameState.bookedTitles` (`List<String>`) is strictly index-aligned with `GameState.currentCard` (`List<Match>`). Always call `gameProvider.notifier.stageTitleMatch(titleName)` before `addMatchToCard(match)`.
- **Special Attraction Rule (`pop >= 90`):** Automatically upgrades wrestler to `ContractType.specialAttraction`, grants `hasCreativeControl = true`, caps contracts at `12` weeks, recalculates salary via `calculateDynamicSalary()`, and applies an `8`-week free-agency cooldown (`cooldownUntilWeek`) upon expiration.
- **Creative Control Hijack:** In `BookingNotifier._finishMatch()`, if the designated loser has `hasCreativeControl == true` and the player manually picked a winner, the wrestler hijacks the finish and wins instead.
- **Broadcast Rating Caps:** In `GameNotifier.processWeek()`, `techBroadcast == 1` caps final show rating at `3.5`; `techBroadcast == 2` caps at `4.2`; `>= 3` is uncapped.
- **Chemistry & Alignment Math (`MatchRatingEngine`):**
  - Style buffs/penalties: Powerhouse vs HighFlyer (`1.25x`), Tech vs Tech (`1.20x`), Brawler vs Brawler (`1.15x`), Tech vs Brawler (`0.90x`), Powerhouse vs Powerhouse (`0.80x`).
  - Alignment penalties: Heel vs Heel (`-1.0` star), Face vs Face (`-0.5` star).
- **Community Roster Mod Format (`RosterImporter`):** Expects JSON with required `roster` array and optional `mod_name` and `promotion` (`promotionName`, `tvShowName`). Importing **wipes and resets** the current save before injecting wrestlers.

### 7.2 Known Tech Debt & Pitfalls (Do Not Accidentally Break or Compound)
1. **Duplicate `WrestlerAvatar` Widgets:**
   - Canonical: `lib/ui/components/wrestler_avatar.dart` (props: `wrestler`, `size`, `showLabel`, championship glow & style fallbacks).
   - Legacy: `lib/ui/widgets/wrestler_avatar.dart` (props: `wrestler`, `radius`, `Hero` wrapper) — still imported by `booking_hub_screen.dart`. Use `components/wrestler_avatar.dart` for all new work.
2. **Duplicate Contract Dialog File:** `lib/ui/modes/promoter/contract_negotiation_dialog.dart` is imported by `roster_screen.dart`; `contract_negotation_dialog.dart` (misspelled) is an identical duplicate. Always edit `contract_negotiation_dialog.dart` (or remove the typo file when cleaning up).
3. **Weekly Contract / Rivalry Multi-Tick:** `BookingHubScreen._executeShow()` invokes `rosterNotifier.decayRivalries()` and `rosterNotifier.processContracts()` *before* `gameProvider.processWeek()`, and `GameNotifier.processWeek()` invokes them *again* at the end (and also decrements `w.contractWeeks -= 1` inside its own roster loop). Be careful when modifying weekly contract or rivalry math so you don't introduce unintended regressions.
4. **Venue Level Indexing Mismatch:** `GameState.venueLevel` is `1..4` (1 = Gym 500, 2 = Civic 2,500, 3 = Arena 15,000, 4 = Stadium 60,000), while `MatchRatingEngine._getAtmosphereModifier` switches on `1→2500, 2→15000, 3→60000, default→500`. Audit this carefully if rebalancing match ratings.
5. **Multiple Cloud Score Tables:** `CloudSyncService` writes to `promoter_scores` (called from `PromoterHomeScreen` with hardcoded `"SCW"`), `GameNotifier.processWeek()` upserts to `leaderboard`, and `processYearEnd` / `SeasonRecapScreen` / `EndGameScreen` insert into `tycoon_scores` (which `LeaderboardScreen` reads). Verify target tables before changing leaderboard sync logic.
6. **Dashboard TV Deal Property Check:** `DashboardTab._buildDashboardContent` checks `gameState.activeTvDeals` / `gameState.tvDeals` inside a `try/catch` instead of `gameState.activeTvDeal == null`, so `isMissingTvDeal` currently falls back to `false`.
7. **iOS `Info.plist` Duplicate Key:** `ios/Runner/Info.plist` currently declares two separate `CFBundleURLTypes` keys (one for `io.supabase.squaredcircle`, one for Google Sign-In). Merge them into a single `CFBundleURLTypes` array if modifying iOS deep links.
8. **Unused Legacy Artifacts:** `firebase.json`, `lib/logic/league_provider.dart`, `lib/ui/modes/promoter/promoter_dashboard_screen.dart`, and `lib/data/services/roster_generator.dart` are superseded by the Supabase + `PromoterHomeScreen` + `RosterNotifier` implementation.
