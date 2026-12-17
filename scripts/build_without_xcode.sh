#!/bin/zsh
# Builds the Docky executable with the Command Line Tools toolchain (no Xcode)
# and wraps it in a copy of an installed Docky.app, reusing that bundle's
# compiled resources (asset catalog, nibs, strings), frameworks and watchdog.
#
#   scripts/build_without_xcode.sh [/path/to/base/Docky.app] [output dir]
#
# The Command Line Tools lack Xcode's macro plugins, so:
#  - DOCKY_CLI_BUILD drops the FoundationModels features (@Generable);
#  - a copy of the sources spells `@State` as a typealias of the SwiftUI
#    property wrapper, since the SDK now resolves `@State` to a macro.
# The result is ad-hoc signed: macOS asks again for Accessibility and the
# other permissions the first time it runs.
set -euo pipefail

ROOT="${0:A:h:h}"
BASE_APP="${1:-/Applications/Docky.app}"
OUT_DIR="${2:-$ROOT/build-cli}"
SDK="$(xcrun --sdk macosx --show-sdk-path)"
TARGET="arm64-apple-macos14.0"

rm -rf "$OUT_DIR/src"
mkdir -p "$OUT_DIR/obj" "$OUT_DIR/src"
rsync -a --include='*/' --include='*.swift' --exclude='*' "$ROOT/Docky/" "$OUT_DIR/src/"
find "$OUT_DIR/src" -name '*.swift' -exec perl -pi -e 's/\@State\b(?!Object)/\@DockyCLIState/g' {} +
cat > "$OUT_DIR/src/DockyCLIState.swift" <<'SWIFT'
import SwiftUI
typealias DockyCLIState = SwiftUI.State
SWIFT
SOURCES=("${(@f)$(find "$OUT_DIR/src" -name '*.swift' | sort)}")

swiftc \
  -sdk "$SDK" -target "$TARGET" \
  -module-name Docky -swift-version 5 -O -wmo \
  -default-isolation MainActor \
  -enable-upcoming-feature MemberImportVisibility \
  -enable-upcoming-feature NonisolatedNonsendingByDefault \
  -enable-upcoming-feature InferIsolatedConformances \
  -enable-upcoming-feature InferSendableFromCaptures \
  -enable-upcoming-feature GlobalActorIsolatedTypesUsability \
  -enable-upcoming-feature DisableOutwardActorInference \
  -parse-as-library -D DOCKY_CLI_BUILD \
  -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
  -module-cache-path "$OUT_DIR/obj/modcache" \
  -o "$OUT_DIR/obj/Docky" \
  "${SOURCES[@]}"

APP="$OUT_DIR/Docky.app"
rm -rf "$APP"
ditto "$BASE_APP" "$APP"
cp "$OUT_DIR/obj/Docky" "$APP/Contents/MacOS/Docky"
# Sparkle is not linked by this build; drop it from the bundle.
rm -rf "$APP/Contents/Frameworks/Sparkle.framework"
/usr/libexec/PlistBuddy -c "Delete :SUFeedURL" "$APP/Contents/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Delete :SUPublicEDKey" "$APP/Contents/Info.plist" 2>/dev/null || true

ENTITLEMENTS="$OUT_DIR/obj/Docky.entitlements"
codesign -d --entitlements - --xml "$BASE_APP" > "$ENTITLEMENTS" 2>/dev/null

codesign --force --sign - "$APP/Contents/Frameworks/MediaRemoteAdapter.framework"
codesign --force --sign - "$APP/Contents/Library/LoginItems/DockyDockWatchdog.app"
codesign --force --sign - --entitlements "$ENTITLEMENTS" "$APP"
codesign --verify --deep --strict "$APP"
echo "Built $APP"
