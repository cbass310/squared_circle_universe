# Squared Circle Tycoon — Steam & Multi-Platform Release Kit (v1.2.5+6)

This folder contains everything required to build, stage, and publish both the **Full Application** and the **4-Week Playable Demo** (`--dart-define=DEMO_MODE=true`) for **Steam**, **itch.io**, **Web**, **Android**, and **macOS / Linux / iOS**.

---

## Folder Structure

```text
steam_release/
├── README.md                        # This guide
├── RELEASE_CHECKLIST.md             # Pre-upload QA & store compliance checklist
├── steam_config.example.json        # Template for your real Steam AppIDs & DepotIDs
├── vdf/
│   ├── app_build_full.vdf           # SteamPipe App Build script (Full Game)
│   ├── app_build_demo.vdf           # SteamPipe App Build script (4-Week Demo)
│   ├── depot_build_win64_full.vdf   # Windows x64 Full Depot
│   ├── depot_build_win64_demo.vdf   # Windows x64 Demo Depot
│   ├── depot_build_macos_full.vdf   # macOS Full Depot
│   ├── depot_build_macos_demo.vdf   # macOS Demo Depot
│   ├── depot_build_linux_full.vdf   # Linux x64 Full Depot
│   └── depot_build_linux_demo.vdf   # Linux x64 Demo Depot
├── scripts/
│   ├── build_all.ps1                # Windows build & zip packager (Full, Demo, Web, Android)
│   ├── build_all.sh                 # macOS / Linux build & zip packager
│   ├── upload_steam.ps1             # Windows SteamPipe uploader (steamcmd)
│   └── upload_steam.sh              # macOS / Linux SteamPipe uploader (steamcmd)
├── content/                         # (Gitignored) Staged builds ready for SteamPipe
│   ├── win64_full/                  # Put Windows x64 Full build files here
│   ├── win64_demo/                  # Put Windows x64 Demo build files here
│   ├── macos_full/                  # Put macOS Full .app here
│   ├── macos_demo/                  # Put macOS Demo .app here
│   ├── linux_full/                  # Put Linux x64 Full bundle here
│   ├── linux_demo/                  # Put Linux x64 Demo bundle here
│   └── web_demo/                    # Put Web 4-Week Demo build here
├── dist/                            # (Gitignored) Packaged .zip / .apk / .aab uploads for itch.io & mobile
└── output/                          # (Gitignored) SteamPipe build cache, logs, and generated VDFs
```

> **Why are compiled binaries/zips gitignored?**
> GitHub enforces a **100 MB per-file limit** on git commits. Source configs, SteamPipe `.vdf` scripts, and build/upload scripts live here in git, while compiled release archives are produced cleanly by GitHub Actions (`.github/workflows/release-builds.yml`) or locally into `steam_release/dist/` and `steam_release/content/`.

---

## Important Note for Windows ARM64 PCs

`isar_flutter_libs 3.1.0+1` bundles an **x64-only (`0x8664`) `isar.dll`**. Building locally on a **Windows ARM64** machine produces an ARM64 executable that cannot load `isar.dll` on standard x64 Steam PCs.

**Recommended workflow to get clean Windows x64 builds (Full + Demo):**
1. Open **GitHub → Actions → `Multi-Platform Release Builds`** (`.github/workflows/release-builds.yml`).
2. Click **Run workflow** on branch `main` and choose the targets you want (Windows x64 Full & Demo, Web Demo, Android APK & AAB, macOS, Linux).
3. Download the completed build artifacts:
   - `SquaredCircleTycoon_v<version>_Win64_Full` → extract into `steam_release/content/win64_full/`
   - `SquaredCircleTycoon_v<version>_Win64_Demo` → extract into `steam_release/content/win64_demo/`
   - `SquaredCircleTycoon_v<version>_WebDemo` → upload `.zip` directly to **itch.io** (HTML5 game)
   - `SquaredCircleTycoon_v<version>_Android_AAB` → upload to **Google Play Console**
   - `SquaredCircleTycoon_v<version>_Android_APK` → upload to **itch.io** / sideload testing

*(If you are on an **x64 Windows PC**, you can also build locally with `.\steam_release\scripts\build_all.ps1 -Targets win64_full,win64_demo,web_demo`.)*

---

## Step-by-Step: Uploading Full Game & Demo to Steam

### 1. Configure Steamworks Partner Dashboard
- Create/verify your **Full Game AppID** and **Demo AppID** (linked to the Full Game in Steamworks → *Associated Packages & DLC*).
- Create one depot per OS for each AppID (e.g., Windows x64 Full Depot, Windows x64 Demo Depot).
- Set the **Launch Options** in Steamworks → *Installation → General*:
  - **Windows:** `squared_circle_tycoon.exe`
  - **macOS:** `squared_circle_universe.app/Contents/MacOS/squared_circle_universe`
  - **Linux:** `squared_circle_universe`

### 2. Create Your Local Steam Config (Never Committed)
Copy `steam_release/steam_config.example.json` to `steam_release/steam_config.local.json` and fill in your real IDs and `steamcmd` path:
```json
{
  "version": "1.2.5+6",
  "steamcmd_path": "C:\\steamcmd\\steamcmd.exe",
  "steam_username": "your_steam_build_account",
  "set_live_branch": "",
  "full": {
    "app_id": "1234560",
    "win64_depot_id": "1234561",
    "macos_depot_id": "1234562",
    "linux_depot_id": "1234563"
  },
  "demo": {
    "app_id": "1234570",
    "win64_depot_id": "1234571",
    "macos_depot_id": "1234572",
    "linux_depot_id": "1234573"
  }
}
```
*(Leave `"set_live_branch": ""` to stage builds in Steamworks first before setting them live on `default` or `beta`.)*

### 3. Dry-Run Preview, Then Upload
```powershell
# 1. Dry-run preview (verifies staged files and VDFs without uploading)
.\steam_release\scripts\upload_steam.ps1 -Edition both -Preview

# 2. Upload both Full App and 4-Week Demo to Steamworks
.\steam_release\scripts\upload_steam.ps1 -Edition both -Description "v1.2.5+6 Wave 1 & Wave 2 Backstage Plays"
```

### 4. Set Build Live in Steamworks
1. Go to **Steamworks → SteamPipe → Builds**.
2. Select the uploaded build for the **Full App** (and **Demo App**), choose your branch (`beta` for testing, `default` for public), and click **Preview Change → Set Build Live Now**.

---

## Uploading to Other Platforms

| Platform | Artifact / Command | Notes |
| :--- | :--- | :--- |
| **itch.io (Web Demo)** | `SquaredCircleTycoon_v<ver>_WebDemo.zip` | Upload as HTML5 ("This file will be played in the browser"). Runs 4-week demo via `DEMO_MODE=true` + in-memory Web Isar shim. |
| **itch.io (Desktop)** | `SquaredCircleTycoon_v<ver>_Win64_Full.zip` / `_Demo.zip` | Can upload via web dashboard or `butler push`. |
| **Google Play** | `SquaredCircleTycoon_v<ver>_Android.aab` | Sign with your upload keystore (`android/key.properties`) before uploading to Play Console. |
| **Apple App Store (iOS)** | `flutter build ipa --release` (on macOS) | Archive & upload via Xcode Organizer or Transporter. |
| **macOS / Linux** | `SquaredCircleTycoon_v<ver>_macOS_*.zip` / `_Linux_*.zip` | Available via `.github/workflows/release-builds.yml` or `steam_release/scripts/build_all.sh`. |
