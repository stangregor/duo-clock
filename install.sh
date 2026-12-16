#!/bin/bash
# Builds DuoClock, copies the clock page, and starts it now and at every login.
set -euo pipefail
cd "$(dirname "$0")"

APP="$HOME/Applications/DuoClock.app"
WEB="$HOME/Library/Application Support/DuoClock/web"
LABEL="com.duoclock.agent"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

command -v swiftc >/dev/null || { echo "swiftc not found. Install Xcode or run: xcode-select --install"; exit 1; }

echo "Building the app..."
mkdir -p "$APP/Contents/MacOS"
swiftc -O -o "$APP/Contents/MacOS/DuoClock" DuoClock.swift -framework AppKit -framework WebKit
cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>com.duoclock.app</string>
  <key>CFBundleName</key><string>DuoClock</string>
  <key>CFBundleExecutable</key><string>DuoClock</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PL
codesign --force --sign - "$APP" >/dev/null 2>&1 || true

echo "Copying the clock page..."
mkdir -p "$WEB"
# Keep your own wallpaper if you already put one there.
rsync -a --ignore-existing web/wallpaper/ "$WEB/wallpaper/"
cp web/index.html "$WEB/index.html"

echo "Starting at login..."
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/DuoClock</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/DuoClock.log</string>
</dict></plist>
PL
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Done. The clock is on every screen."
echo "Your own pictures: $WEB/wallpaper/light.png and dark.png (then edit CONFIG in index.html)."
