#!/usr/bin/env bash
# Upload staged Full App and/or 4-Week Demo builds to Steam via SteamPipe (steamcmd).
# Usage:
#   ./steam_release/scripts/upload_steam.sh full --preview
#   ./steam_release/scripts/upload_steam.sh both
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RELEASE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_PATH="$RELEASE_ROOT/steam_config.local.json"
CONTENT_DIR="$RELEASE_ROOT/content"
OUTPUT_DIR="$RELEASE_ROOT/output"

EDITION="${1:-full}"
PREVIEW="0"
if [[ "${2:-}" == "--preview" ]]; then
  PREVIEW="1"
fi

if [[ ! -f "$CONFIG_PATH" ]]; then
  echo "Missing $CONFIG_PATH. Copy steam_config.example.json to steam_config.local.json and fill in your Steamworks IDs." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required to parse steam_config.local.json." >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

run_upload() {
  local ed="$1"
  python3 - "$CONFIG_PATH" "$CONTENT_DIR" "$OUTPUT_DIR" "$ed" "$PREVIEW" <<'PY'
import json, os, subprocess, sys

cfg_path, content_dir, output_dir, ed, preview = sys.argv[1:6]
with open(cfg_path, "r", encoding="utf-8") as f:
    cfg = json.load(f)

steamcmd = cfg["steamcmd_path"]
user = cfg["steam_username"]
ed_cfg = cfg[ed]
app_id = ed_cfg["app_id"]

if not app_id or "YOUR_" in app_id or "YOUR_" in user:
    sys.exit(f"Placeholder IDs still present in {cfg_path} for '{ed}'.")

platforms = [
    ("win64_depot_id", f"win64_{ed}", ["*.pdb", "*.ilk", "*.exp", "*.lib", ".gitkeep"]),
    ("macos_depot_id", f"macos_{ed}", ["*.dSYM", ".DS_Store", ".gitkeep"]),
    ("linux_depot_id", f"linux_{ed}", [".gitkeep"]),
]

depots = []
for key, folder, excludes in platforms:
    stage = os.path.join(content_dir, folder)
    if os.path.isdir(stage) and any(x != ".gitkeep" for x in os.listdir(stage)):
        depot_id = ed_cfg.get(key, "")
        if not depot_id or "YOUR_" in depot_id:
            sys.exit(f"Missing real DepotID for {ed}.{key} in {cfg_path}.")
        depot_vdf = os.path.join(output_dir, f"generated_depot_{folder}.vdf")
        exc_lines = "\n".join(f'\t"FileExclusion" "{e}"' for e in excludes)
        with open(depot_vdf, "w", encoding="utf-8") as df:
            df.write(
                f'"DepotBuild"\n{{\n'
                f'\t"DepotID" "{depot_id}"\n'
                f'\t"ContentRoot" "{stage}"\n'
                f'\t"FileMapping"\n\t{{\n'
                f'\t\t"LocalPath" "*"\n'
                f'\t\t"DepotPath" "."\n'
                f'\t\t"recursive" "1"\n\t}}\n'
                f'{exc_lines}\n}}\n'
            )
        depots.append((depot_id, depot_vdf, folder))

if not depots:
    sys.exit(f"No staged build files found for '{ed}' in {content_dir}.")

app_vdf = os.path.join(output_dir, f"generated_app_build_{ed}.vdf")
depot_entries = "\n".join(f'\t\t"{d_id}" "{d_vdf}"' for d_id, d_vdf, _ in depots)
with open(app_vdf, "w", encoding="utf-8") as af:
    af.write(
        f'"AppBuild"\n{{\n'
        f'\t"AppID" "{app_id}"\n'
        f'\t"Desc" "Squared Circle Tycoon v{cfg.get("version", "")} ({ed})"\n'
        f'\t"Preview" "{preview}"\n'
        f'\t"Local" ""\n'
        f'\t"SetLive" "{cfg.get("set_live_branch", "")}"\n'
        f'\t"ContentRoot" "{content_dir}"\n'
        f'\t"BuildOutput" "{output_dir}"\n'
        f'\t"Depots"\n\t{{\n{depot_entries}\n\t}}\n}}\n'
    )

print(f"=== Uploading Steam [{ed}] (AppID: {app_id}, Preview: {preview}) ===")
subprocess.check_call([steamcmd, "+login", user, "+run_app_build", app_vdf, "+quit"])
PY
}

if [[ "$EDITION" == "both" ]]; then
  run_upload "full"
  run_upload "demo"
else
  run_upload "$EDITION"
fi
