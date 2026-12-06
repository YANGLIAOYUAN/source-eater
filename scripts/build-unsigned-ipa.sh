#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DERIVED_DATA="${TMPDIR:-/tmp}/SourceEaterDerivedData"
OUTPUT_DIR="${1:-$PROJECT_ROOT/build}"
APP_PATH="$DERIVED_DATA/Build/Products/Release-iphoneos/源食者.app"

cd "$PROJECT_ROOT"

xcodebuild \
  -project "源食者.xcodeproj" \
  -scheme "源食者" \
  -configuration Release \
  -sdk iphoneos \
  -destination "generic/platform=iOS" \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  build

if [[ ! -d "$APP_PATH" ]]; then
  echo "Build succeeded, but the app bundle was not found at $APP_PATH" >&2
  exit 1
fi

rm -rf "$OUTPUT_DIR/Payload"
mkdir -p "$OUTPUT_DIR/Payload"
ditto "$APP_PATH" "$OUTPUT_DIR/Payload/源食者.app"

(
  cd "$OUTPUT_DIR"
  rm -f "源食者-unsigned.ipa"
  zip -qry "源食者-unsigned.ipa" Payload
  shasum -a 256 "源食者-unsigned.ipa" | tee "源食者-unsigned.ipa.sha256"
)

echo "IPA: $OUTPUT_DIR/源食者-unsigned.ipa"
