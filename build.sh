#!/bin/bash
# Build script for 桌面猫猫 (CatPet)
# Usage: ./build.sh

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
APP_BUNDLE="$PROJECT_DIR/CatPet.app"

echo "==> Cleaning previous build..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

echo "==> Checking app icon source..."
ICON_SOURCE="$PROJECT_DIR/AppIconSource.png"
if [ ! -f "$ICON_SOURCE" ]; then
    echo "ERROR: AppIconSource.png not found at $ICON_SOURCE"
    exit 1
fi
echo "    Source: $ICON_SOURCE ($(file "$ICON_SOURCE" 2>/dev/null | awk -F, '{print $1}'))"

echo "==> Detecting SDK path..."
SDKROOT=$(xcrun --show-sdk-path --sdk macosx 2>/dev/null)
if [ -z "$SDKROOT" ]; then
    SDKROOT="/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk"
fi
echo "    SDK: $SDKROOT"

echo "==> Compiling icon tools..."
CLANG_MODULE_CACHE_PATH="$BUILD_DIR/module-cache" \
    swiftc \
    -o "$BUILD_DIR/png2icns" \
    "$PROJECT_DIR/tools/png2icns.swift" \
    -target arm64-apple-macosx14.0 \
    -sdk "$SDKROOT" \
    -framework AppKit 2>/dev/null

echo "==> Compiling..."

CLANG_MODULE_CACHE_PATH="$BUILD_DIR/module-cache" \
    swiftc \
    -o "$BUILD_DIR/CatPet" \
    "$PROJECT_DIR/Sources/CatPet/"*.swift \
    -target arm64-apple-macosx14.0 \
    -sdk "$SDKROOT"

# Verify compilation produced a binary
if [ ! -f "$BUILD_DIR/CatPet" ]; then
    echo "ERROR: Compilation failed — binary not found."
    exit 1
fi
echo "==> Compilation successful."

echo "==> Creating app bundle..."
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
cp "$BUILD_DIR/CatPet" "$APP_BUNDLE/Contents/MacOS/CatPet"
chmod +x "$APP_BUNDLE/Contents/MacOS/CatPet"

# Copy Info.plist if it exists in project root
if [ -f "$PROJECT_DIR/Info.plist" ]; then
    cp "$PROJECT_DIR/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
fi

echo "==> Generating app icon..."
if [ -f "$BUILD_DIR/png2icns" ]; then
    "$BUILD_DIR/png2icns" "$ICON_SOURCE" "$BUILD_DIR/CatPet.icns"
    if [ ! -f "$BUILD_DIR/CatPet.icns" ]; then
        echo "ERROR: Failed to generate CatPet.icns"
        exit 1
    fi
    cp "$BUILD_DIR/CatPet.icns" "$APP_BUNDLE/Contents/Resources/CatPet.icns"
    echo "    Icon: $APP_BUNDLE/Contents/Resources/CatPet.icns"
fi
# Also copy PNG as fallback (macOS 11+ supports .png app icons directly)
cp "$ICON_SOURCE" "$APP_BUNDLE/Contents/Resources/CatPet.png"

echo "==> Copying sprite resources..."
RESOURCES_DIR="$PROJECT_DIR/Sources/CatPet/Resources/Images"
APP_RESOURCES="$APP_BUNDLE/Contents/Resources/Images"
mkdir -p "$APP_RESOURCES"

RES_COUNT=$(ls "$RESOURCES_DIR"/*.png 2>/dev/null | wc -l | tr -d ' ')
if [ "$RES_COUNT" -eq 0 ]; then
    echo "ERROR: No sprite images found in $RESOURCES_DIR"
    exit 1
fi
cp "$RESOURCES_DIR"/*.png "$APP_RESOURCES/"

# Create sleep placeholder from fall frame 1 (until proper sleep sprite is available)
# TODO: replace with real sleep sprite
cp "$APP_RESOURCES/cat_fall_1.png" "$APP_RESOURCES/cat_sleep_1.png"

echo "==> Build complete."
echo "    Compiled binary:  $(file "$BUILD_DIR/CatPet" 2>/dev/null | awk -F: '{print $2}')"
echo "    Resources copied: $(ls "$APP_RESOURCES"/*.png | wc -l | tr -d ' ') frames"
echo "    App icon:         $(ls "$APP_BUNDLE/Contents/Resources/CatPet.icns" 2>/dev/null && echo 'yes' || echo 'no (using PNG fallback)')"
echo "    App bundle:       $APP_BUNDLE"
echo ""
echo "To run: open $APP_BUNDLE"
echo "   or : $APP_BUNDLE/Contents/MacOS/CatPet"
echo ""
echo "=== Icon cache refresh ==="
echo "If the Dock still shows the old icon, run:"
echo "  touch \"$APP_BUNDLE\""
echo "  killall Dock"
