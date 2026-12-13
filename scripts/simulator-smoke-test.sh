#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED_DATA="${DERIVED_DATA:-${TMPDIR:-/tmp}/SourceEaterSimulatorDerivedData}"
SCREENSHOT_PATH="${SCREENSHOT_PATH:-${TMPDIR:-/tmp}/source-eater-launch.png}"
BUNDLE_ID="com.yuanshizhe.familyrecipes"

cd "$PROJECT_ROOT"

DEVICE_ID="$(
  xcrun simctl list devices available -j | python3 -c '
import json
import sys

devices = json.load(sys.stdin)["devices"]
candidates = []

for runtime, items in devices.items():
    if "iOS" not in runtime:
        continue
    for device in items:
        if device.get("isAvailable") and "iPhone" in device.get("name", ""):
            candidates.append((runtime, device["udid"], device["name"]))

if not candidates:
    raise SystemExit("No available iPhone Simulator was found")

candidates.sort(reverse=True)
print(candidates[0][1])
'
)"

echo "Selected simulator: $DEVICE_ID"

xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE_ID" -b

xcodebuild \
  -project "源食者.xcodeproj" \
  -scheme "源食者" \
  -configuration Debug \
  -sdk iphonesimulator \
  -destination "id=$DEVICE_ID" \
  -derivedDataPath "$DERIVED_DATA" \
  build

APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/源食者.app"

if [[ ! -d "$APP_PATH" ]]; then
  echo "Simulator app bundle was not found at $APP_PATH" >&2
  exit 1
fi

echo "Installing simulator app: $APP_PATH"
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
echo "Launching simulator app: $BUNDLE_ID"
LAUNCH_OUTPUT="$(xcrun simctl launch --terminate-running-process "$DEVICE_ID" "$BUNDLE_ID")"
echo "Launch result: $LAUNCH_OUTPUT"

sleep 5
mkdir -p "$(dirname "$SCREENSHOT_PATH")"
echo "Capturing simulator screenshot: $SCREENSHOT_PATH"
xcrun simctl io "$DEVICE_ID" screenshot "$SCREENSHOT_PATH"

if [[ ! -s "$SCREENSHOT_PATH" ]]; then
  echo "Simulator screenshot was not created" >&2
  exit 1
fi

xcrun simctl terminate "$DEVICE_ID" "$BUNDLE_ID" 2>/dev/null || true
echo "Simulator smoke test passed: $SCREENSHOT_PATH"
