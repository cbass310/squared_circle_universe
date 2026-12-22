#!/usr/bin/env bash
# Build and package Squared Circle Tycoon (Full App + 4-Week Demo) on macOS / Linux.
# Usage:
#   ./steam_release/scripts/build_all.sh macos_full macos_demo
#   ./steam_release/scripts/build_all.sh linux_full linux_demo web_demo
#   ./steam_release/scripts/build_all.sh android_apk android_aab
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RELEASE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(cd "$RELEASE_ROOT/.." && pwd)"
CONTENT_DIR="$RELEASE_ROOT/content"
DIST_DIR="$RELEASE_ROOT/dist"

cd "$REPO_ROOT"

FULL_VERSION="$(grep -E '^version:' pubspec.yaml | head -n1 | awk '{print $2}' | tr -d '\r')"
SHORT_VERSION="${FULL_VERSION%%+*}"

echo "=== Squared Circle Tycoon Release Packager (v$FULL_VERSION) ==="

mkdir -p "$CONTENT_DIR" "$DIST_DIR"

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <target> [target...]"
  echo "Targets: macos_full macos_demo linux_full linux_demo web_demo android_apk android_aab ios_ipa"
  exit 1
fi

if [[ "${SKIP_PUB_GET:-0}" != "1" ]]; then
  echo "[1/2] Running flutter pub get..."
  flutter pub get
fi

if [[ "${SKIP_TESTS:-0}" != "1" ]]; then
  echo "[2/2] Running flutter test..."
  flutter test
fi

package_dir() {
  local src="$1"
  local stage="$2"
  local zip_name="$3"

  rm -rf "$stage"
  mkdir -p "$stage"
  cp -R "$src"/. "$stage"/

  local zip_path="$DIST_DIR/$zip_name"
  rm -f "$zip_path"
  (cd "$stage" && zip -r -q "$zip_path" .)
  echo "  Staged: $stage"
  echo "  Zipped: $zip_path"
}

for target in "$@"; do
  case "$target" in
    macos_full)
      echo "--- Building macOS FULL (v$FULL_VERSION) ---"
      flutter build macos --release
      rm -rf "$CONTENT_DIR/macos_full"
      mkdir -p "$CONTENT_DIR/macos_full"
      cp -R "build/macos/Build/Products/Release/squared_circle_universe.app" "$CONTENT_DIR/macos_full/"
      (cd "$CONTENT_DIR/macos_full" && zip -r -y -q "$DIST_DIR/SquaredCircleTycoon_v${SHORT_VERSION}_macOS_Full.zip" .)
      echo "  Staged: $CONTENT_DIR/macos_full"
      ;;
    macos_demo)
      echo "--- Building macOS 4-WEEK DEMO (v$FULL_VERSION) ---"
      flutter build macos --release --dart-define=DEMO_MODE=true
      rm -rf "$CONTENT_DIR/macos_demo"
      mkdir -p "$CONTENT_DIR/macos_demo"
      cp -R "build/macos/Build/Products/Release/squared_circle_universe.app" "$CONTENT_DIR/macos_demo/"
      (cd "$CONTENT_DIR/macos_demo" && zip -r -y -q "$DIST_DIR/SquaredCircleTycoon_v${SHORT_VERSION}_macOS_Demo.zip" .)
      echo "  Staged: $CONTENT_DIR/macos_demo"
      ;;
    linux_full)
      echo "--- Building Linux x64 FULL (v$FULL_VERSION) ---"
      flutter build linux --release
      package_dir "build/linux/x64/release/bundle" "$CONTENT_DIR/linux_full" "SquaredCircleTycoon_v${SHORT_VERSION}_Linux_Full.zip"
      ;;
    linux_demo)
      echo "--- Building Linux x64 4-WEEK DEMO (v$FULL_VERSION) ---"
      flutter build linux --release --dart-define=DEMO_MODE=true
      package_dir "build/linux/x64/release/bundle" "$CONTENT_DIR/linux_demo" "SquaredCircleTycoon_v${SHORT_VERSION}_Linux_Demo.zip"
      ;;
    web_demo)
      echo "--- Building Web 4-WEEK DEMO (v$FULL_VERSION) ---"
      flutter build web --release --dart-define=DEMO_MODE=true
      package_dir "build/web" "$CONTENT_DIR/web_demo" "SquaredCircleTycoon_v${SHORT_VERSION}_WebDemo.zip"
      ;;
    android_apk)
      echo "--- Building Android Release APK (v$FULL_VERSION) ---"
      flutter build apk --release
      cp "build/app/outputs/flutter-apk/app-release.apk" "$DIST_DIR/SquaredCircleTycoon_v${SHORT_VERSION}_Android.apk"
      echo "  Output: $DIST_DIR/SquaredCircleTycoon_v${SHORT_VERSION}_Android.apk"
      ;;
    android_aab)
      echo "--- Building Android Play Store AAB (v$FULL_VERSION) ---"
      flutter build appbundle --release
      cp "build/app/outputs/bundle/release/app-release.aab" "$DIST_DIR/SquaredCircleTycoon_v${SHORT_VERSION}_Android.aab"
      echo "  Output: $DIST_DIR/SquaredCircleTycoon_v${SHORT_VERSION}_Android.aab"
      ;;
    ios_ipa)
      echo "--- Building iOS IPA (v$FULL_VERSION) ---"
      flutter build ipa --release
      cp -R build/ios/ipa/*.ipa "$DIST_DIR/"
      echo "  Output copied to $DIST_DIR/"
      ;;
    *)
      echo "Unknown target: $target" >&2
      exit 1
      ;;
  esac
done

echo "Done! Check steam_release/content/ and steam_release/dist/."
