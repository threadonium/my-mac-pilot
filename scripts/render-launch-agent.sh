#!/bin/bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
    echo "Usage: $0 OUTPUT_PLIST BINARY_PATH LOG_DIRECTORY" >&2
    exit 2
fi

OUTPUT_PLIST="$1"
BINARY_PATH="$2"
LOG_DIRECTORY="$3"

cat > "$OUTPUT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.caelan.mymacpilot</string>
    <key>ProgramArguments</key>
    <array>
        <string>$BINARY_PATH</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>ProcessType</key>
    <string>Background</string>
    <key>StandardOutPath</key>
    <string>$LOG_DIRECTORY/launchd.stdout.log</string>
    <key>StandardErrorPath</key>
    <string>$LOG_DIRECTORY/launchd.stderr.log</string>
</dict>
</plist>
PLIST
