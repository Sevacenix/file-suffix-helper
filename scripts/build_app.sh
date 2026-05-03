#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="SuffixPolishingStudio"
BUILD_DIR="$ROOT_DIR/.build/manual-release"
DIST_DIR="$ROOT_DIR/dist"

MODE="${1:-all}"

cd "$ROOT_DIR"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR" "$DIST_DIR"
export TMPDIR="$BUILD_DIR/tmp"
mkdir -p "$TMPDIR"

swiftc \
  -j 1 \
  -Onone \
  -parse-as-library \
  -emit-module \
  -emit-module-path "$BUILD_DIR/SuffixPolishingCore.swiftmodule" \
  -emit-library \
  -static \
  -module-name SuffixPolishingCore \
  Sources/SuffixPolishingCore/*.swift \
  -o "$BUILD_DIR/libSuffixPolishingCore.a"

build_bundle() {
  local lang="$1"
  local app_bundle_name="$2"
  local bundle_identifier="$3"
  local display_name="$4"
  local region="$5"
  local define_flag="$6"
  local release_zip_name="$7"

  local executable_dir="$BUILD_DIR/$lang"
  local app_dir="$ROOT_DIR/.build/$app_bundle_name.app"
  local contents_dir="$app_dir/Contents"
  local macos_dir="$contents_dir/MacOS"
  local resources_dir="$contents_dir/Resources"
  local zip_path="$DIST_DIR/$release_zip_name"

  rm -rf "$executable_dir" "$app_dir" "$zip_path"
  mkdir -p "$executable_dir" "$macos_dir" "$resources_dir"

  local swift_flags=()
  if [[ -n "$define_flag" ]]; then
    swift_flags+=("-D" "$define_flag")
  fi

  swiftc \
    -j 1 \
    -Onone \
    "${swift_flags[@]}" \
    -I "$BUILD_DIR" \
    -L "$BUILD_DIR" \
    -lSuffixPolishingCore \
    Sources/SuffixPolishingStudio/*.swift \
    -o "$executable_dir/$APP_NAME"

  cp "$executable_dir/$APP_NAME" "$macos_dir/$APP_NAME"
  cp "$ROOT_DIR/Resources/AppIcon.icns" "$resources_dir/AppIcon.icns"

  cat > "$contents_dir/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>$APP_NAME</string>
  <key>CFBundleIdentifier</key>
  <string>$bundle_identifier</string>
  <key>CFBundleName</key>
  <string>$display_name</string>
  <key>CFBundleDisplayName</key>
  <string>$display_name</string>
  <key>CFBundleDevelopmentRegion</key>
  <string>$region</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
PLIST

  chmod +x "$macos_dir/$APP_NAME"
  ditto -c -k --keepParent "$app_dir" "$zip_path"
  echo "$app_dir"
  echo "$zip_path"
}

case "$MODE" in
  zh)
    build_bundle "zh" "文件后缀助手" "com.local.SuffixPolishingStudio.zh" "文件后缀助手" "zh_CN" "" "File-Suffix-Helper-zh-CN.zip"
    ;;
  en)
    build_bundle "en" "File Suffix Helper" "com.local.SuffixPolishingStudio.en" "File Suffix Helper" "en" "APP_LANG_EN" "File-Suffix-Helper-en.zip"
    ;;
  all)
    build_bundle "zh" "文件后缀助手" "com.local.SuffixPolishingStudio.zh" "文件后缀助手" "zh_CN" "" "File-Suffix-Helper-zh-CN.zip"
    build_bundle "en" "File Suffix Helper" "com.local.SuffixPolishingStudio.en" "File Suffix Helper" "en" "APP_LANG_EN" "File-Suffix-Helper-en.zip"
    ;;
  *)
    echo "Usage: scripts/build_app.sh [all|zh|en]" >&2
    exit 1
    ;;
esac
