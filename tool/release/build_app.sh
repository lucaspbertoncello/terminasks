#!/usr/bin/env bash
# Builds the app of one system, with the number and the names of its version.
#
# Usage: bash tool/release/build_app.sh <windows, linux or macos>
# The version comes from the environment, where tool/ci/version.sh put it.

set -euo pipefail

if [ $# -ne 1 ]; then
  echo 'usage: bash tool/release/build_app.sh <windows, linux or macos>'
  exit 1
fi
: "${APP_VERSION:?expected the version of the app, found nothing. Run tool/ci/version.sh before}"

. "$(dirname "$0")/app_names.sh" "$APP_VERSION"

# A build for tests is another app for the Mac, that keeps the place of the window
# by this identifier. Flutter gives Xcode what comes after FLUTTER_XCODE_, and it
# goes over what the project says. A published build, the one with a number, is
# made with the project as it is. The other systems do not read this.
if [ -z "${BUILD_NAME:-}" ]; then
  export FLUTTER_XCODE_PRODUCT_BUNDLE_IDENTIFIER=$APPLICATION_ID
fi

flutter build "$1" --release ${BUILD_NAME:+"$BUILD_NAME"}
