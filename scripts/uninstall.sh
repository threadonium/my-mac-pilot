#!/bin/bash
set -euo pipefail

LABEL="com.caelan.mymacpilot"
APP_SUPPORT_DIR="$HOME/Library/Application Support/MyMacPilot"
BIN_DIR="$APP_SUPPORT_DIR/bin"
LOG_DIR="$HOME/Library/Logs/MyMacPilot"
PLIST_PATH="$HOME/Library/LaunchAgents/$LABEL.plist"
DOMAIN="gui/$(id -u)"
PURGE=false

case "${1:-}" in
    "") ;;
    --purge) PURGE=true ;;
    *) echo "Usage: $0 [--purge]" >&2; exit 2 ;;
esac

launchctl bootout "$DOMAIN/$LABEL" 2>/dev/null || true
rm -f "$BIN_DIR/MyMacPilot" "$PLIST_PATH"
rmdir "$BIN_DIR" 2>/dev/null || true

if [[ "$PURGE" == true ]]; then
    rm -f "$APP_SUPPORT_DIR/config.json"
    rmdir "$APP_SUPPORT_DIR" 2>/dev/null || true
    rm -rf "$LOG_DIR"
    echo "Uninstalled $LABEL and removed configuration and logs"
else
    echo "Uninstalled $LABEL; configuration and logs were preserved"
fi
