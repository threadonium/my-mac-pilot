#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/mymacpilot-test.XXXXXX")"
AGENT_PID=""

cleanup() {
    if [[ -n "$AGENT_PID" ]] && kill -0 "$AGENT_PID" 2>/dev/null; then
        kill "$AGENT_PID" 2>/dev/null || true
        wait "$AGENT_PID" 2>/dev/null || true
    fi
    rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

cd "$PROJECT_DIR"

swift build
DEBUG_BIN_DIR="$(swift build --show-bin-path)"
MYMACPILOT_STATE_ROOT="$TEST_ROOT/debug" "$DEBUG_BIN_DIR/MyMacPilot" &
AGENT_PID=$!

for _ in {1..100}; do
    if [[ -f "$TEST_ROOT/debug/Logs/MyMacPilot/MyMacPilot.log" ]] \
        && grep -q "current macOS theme" "$TEST_ROOT/debug/Logs/MyMacPilot/MyMacPilot.log"; then
        break
    fi
    sleep 0.1
done

grep -q '"vmName" : "Windows 11"' \
    "$TEST_ROOT/debug/Application Support/MyMacPilot/config.json"
grep -q "current macOS theme" \
    "$TEST_ROOT/debug/Logs/MyMacPilot/MyMacPilot.log"
kill "$AGENT_PID"
wait "$AGENT_PID" 2>/dev/null || true
AGENT_PID=""

LEGACY_ROOT="$TEST_ROOT/legacy"
mkdir -p "$LEGACY_ROOT/Application Support/MyMacPilot"
cat > "$LEGACY_ROOT/Application Support/MyMacPilot/config.json" <<'JSON'
{
  "parallels": { "prlctlPath": "/usr/local/bin/prlctl" },
  "themeSync": {
    "enabled": true,
    "scriptPath": "C:\\home\\Script\\ThemeSync\\Set-Theme.ps1",
    "vmName": "Windows 11"
  }
}
JSON

MYMACPILOT_STATE_ROOT="$LEGACY_ROOT" "$DEBUG_BIN_DIR/MyMacPilot" &
AGENT_PID=$!
for _ in {1..100}; do
    if [[ -f "$LEGACY_ROOT/Application Support/MyMacPilot/config.json.backup" ]] \
        && grep -q '"windowsThemeScriptPath"' \
            "$LEGACY_ROOT/Application Support/MyMacPilot/config.json"; then
        break
    fi
    sleep 0.1
done
grep -q '"vmName" : "Windows 11"' \
    "$LEGACY_ROOT/Application Support/MyMacPilot/config.json"
grep -q '"windowsThemeScriptPath"' \
    "$LEGACY_ROOT/Application Support/MyMacPilot/config.json"
test -f "$LEGACY_ROOT/Application Support/MyMacPilot/config.json.backup"
kill "$AGENT_PID"
wait "$AGENT_PID" 2>/dev/null || true
AGENT_PID=""

swift build -c release
RELEASE_BIN_DIR="$(swift build -c release --show-bin-path)"
"$RELEASE_BIN_DIR/MyMacPilot" --diagnostic-notification-test \
    | tee "$TEST_ROOT/release-diagnostic.log"
grep -q "DIAGNOSTIC PASSED" "$TEST_ROOT/release-diagnostic.log"

echo "MyMacPilot integration tests passed"
