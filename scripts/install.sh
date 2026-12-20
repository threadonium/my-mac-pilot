#!/bin/bash
set -euo pipefail

LABEL="com.caelan.mymacpilot"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_SUPPORT_DIR="$HOME/Library/Application Support/MyMacPilot"
BIN_DIR="$APP_SUPPORT_DIR/bin"
LOG_DIR="$HOME/Library/Logs/MyMacPilot"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"
PLIST_PATH="$LAUNCH_AGENTS_DIR/$LABEL.plist"
DOMAIN="gui/$(id -u)"

cd "$PROJECT_DIR"
swift build -c release
BUILD_BIN_DIR="$(swift build -c release --show-bin-path)"

mkdir -p "$BIN_DIR" "$LOG_DIR" "$LAUNCH_AGENTS_DIR"
install -m 755 "$BUILD_BIN_DIR/MyMacPilot" "$BIN_DIR/MyMacPilot"

"$PROJECT_DIR/scripts/render-launch-agent.sh" \
    "$PLIST_PATH" \
    "$BIN_DIR/MyMacPilot" \
    "$LOG_DIR"

plutil -lint "$PLIST_PATH"
launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
launchctl bootstrap "$DOMAIN" "$PLIST_PATH"
launchctl enable "$DOMAIN/$LABEL"

echo "Installed and started $LABEL"
echo "Log: $LOG_DIR/MyMacPilot.log"
