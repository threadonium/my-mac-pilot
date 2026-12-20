#!/bin/bash
set -euo pipefail

LABEL="com.caelan.mymacpilot"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_SUPPORT_DIR="$HOME/Library/Application Support/MyMacPilot"
BIN_DIR="$APP_SUPPORT_DIR/bin"
LOG_DIR="$HOME/Library/Logs/MyMacPilot"
PLIST_PATH="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"

if [[ ! -f "$PLIST_PATH" ]]; then
    echo "MyMacPilot is not installed; run scripts/install.sh first." >&2
    exit 1
fi

cd "$PROJECT_DIR"
swift build -c release
BUILD_BIN_DIR="$(swift build -c release --show-bin-path)"

mkdir -p "$BIN_DIR" "$LOG_DIR"
STAGED_BIN="$BIN_DIR/.MyMacPilot.new.$$"
trap 'rm -f "$STAGED_BIN"' EXIT
install -m 755 "$BUILD_BIN_DIR/MyMacPilot" "$STAGED_BIN"

launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
mv -f "$STAGED_BIN" "$BIN_DIR/MyMacPilot"
plutil -lint "$PLIST_PATH"
launchctl bootstrap "$DOMAIN" "$PLIST_PATH"
launchctl enable "$DOMAIN/$LABEL"

echo "Updated and restarted $LABEL"
