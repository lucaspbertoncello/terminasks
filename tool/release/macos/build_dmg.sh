#!/usr/bin/env bash
# Makes the disk image of the Mac from the app that
# `bash tool/release/build_app.sh macos` left in build/, with the identifier of its
# version: the app beside a link to the folder of the applications, to drag one onto
# the other.
#
# Usage: bash tool/release/macos/build_dmg.sh
# The version and the name of the file come from the environment, where
# tool/ci/version.sh put them. The image goes to dist/. Bash 3.2, the one of the
# Mac, runs it.

set -euo pipefail

: "${APP_VERSION:?expected the version of the app, found nothing. Run tool/ci/version.sh before}"
: "${FILE_NAME:?expected how the name of the file starts, found nothing. Run tool/ci/version.sh before}"

cd "$(dirname "$0")/../../.."
. tool/release/app_names.sh "$APP_VERSION"

readonly BUILT=build/macos/Build/Products/Release/terminasks.app
readonly DMG=dist/$FILE_NAME-macos-universal.dmg
readonly ATTEMPTS=3
readonly PAUSE_SECONDS=5

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# What the image has in it.
image=$work/image
app=$image/$TITLE.app

# Expects a program to run on the Macs of Intel and of Apple.
confirm_universal() {
  local found
  found=$(lipo -archs "$1")
  if [[ " $found " != *' x86_64 '* || " $found " != *' arm64 '* ]]; then
    echo "$1: expected x86_64 and arm64, found $found"
    exit 1
  fi
  echo "${1#"$app"/}: $found"
}

# With the identifier of the other version, the two would be one app for the Mac,
# and share the place that it keeps for the window.
confirm_identifier() {
  local found
  found=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")
  if [ "$found" != "$APPLICATION_ID" ]; then
    echo "identifier of $TITLE.app: expected $APPLICATION_ID, found $found"
    exit 1
  fi
  echo "identifier: $found"
}

confirm_app() {
  local framework
  confirm_identifier
  codesign --verify --deep --strict "$app"
  confirm_universal "$app/Contents/MacOS/terminasks"
  # With no framework there, this goes on with the pattern and lipo fails.
  for framework in "$app"/Contents/Frameworks/*.framework; do
    confirm_universal "$framework/$(basename "$framework" .framework)"
  done
}

# The Mac may still hold the image that it is making.
make_image() {
  local attempt told
  for ((attempt = 1; attempt <= ATTEMPTS; attempt++)); do
    if told=$(hdiutil create -volname "$TITLE" -srcfolder "$image" -ov \
      -format UDZO "$DMG" 2>&1); then
      echo "$told"
      return
    fi
    echo "attempt $attempt of $ATTEMPTS: $told"
    if [[ $told != *'Resource busy'* ]]; then
      exit 1
    fi
    sleep "$PAUSE_SECONDS"
  done
  exit 1
}

mkdir -p "$image" dist
# The signature does not cover the name of the app.
ditto "$BUILT" "$app"
confirm_app
ln -s /Applications "$image/Applications"
make_image
