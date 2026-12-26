# The identifier that the Mac knows each build by, for release_scripts_test.sh.
# The programs of Flutter and of the Mac are made up here.
# shellcheck shell=bash

readonly PROJECT=$work/mac/project
readonly PROGRAMS=$work/mac/programs
readonly PUBLISHED_ID=dev.terminasks.terminasks
readonly TEST_ID=dev.terminasks.terminasks.teste

# make_program <name>: what it does comes in.
make_program() {
  { echo '#!/usr/bin/env bash' && cat; } > "$PROGRAMS/$1"
  chmod +x "$PROGRAMS/$1"
}

make_programs() {
  mkdir -p "$PROGRAMS"
  make_program flutter << 'END'
echo "flutter $*, identifier ${FLUTTER_XCODE_PRODUCT_BUNDLE_IDENTIFIER-of the project}"
END
  make_program ditto <<< 'cp -r "$1" "$2"'
  make_program codesign <<< ':'
  make_program lipo <<< 'echo x86_64 arm64'
  # The file of the made up app has nothing but its identifier.
  make_program plutil << 'END'
[ "$1 $2 $3" = '-extract CFBundleIdentifier raw' ] && cat "$4"
END
  # In Git Bash, a link to a folder that is not there fails.
  make_program ln <<< ':'
  make_program hdiutil <<< 'echo "made ${*: -1}"'
}

# as_version <number> <command...>: with what tool/ci/version.sh leaves.
as_version() {
  local ref=refs/heads/main left=$work/mac/left
  if [ "$1" != 0.0.0 ]; then ref=refs/tags/v$1; fi
  : > "$left"
  GITHUB_REF=$ref GITHUB_ENV=$left bash "$ROOT/tool/ci/version.sh" > "$work/mac/told"
  (
    set -a
    . "$left"
    PATH=$PROGRAMS:$PATH
    "${@:2}"
  )
}

test_build() {
  local build=$ROOT/tool/release/build_app.sh
  accepts 'a build for tests, with an identifier of its own' \
    "flutter build macos --release, identifier $TEST_ID" \
    as_version 0.0.0 bash "$build" macos
  accepts 'a published build, with the identifier of the project' \
    'flutter build macos --release --build-name=9.9.9, identifier of the project' \
    as_version 9.9.9 bash "$build" macos
  refuses 'a build of no system' 'usage: bash tool/release/build_app.sh' \
    as_version 0.0.0 bash "$build"
}

# built_with <identifier>: the app that Flutter would leave in the project.
built_with() {
  local app=$PROJECT/build/macos/Build/Products/Release/terminasks.app
  mkdir -p "$app/Contents/Frameworks/Sample.framework"
  echo "$1" > "$app/Contents/Info.plist"
}

test_image() {
  local image=$PROJECT/tool/release/macos/build_dmg.sh
  mkdir -p "$PROJECT/tool/release/macos"
  cp "$ROOT/tool/release/app_names.sh" "$PROJECT/tool/release/"
  cp "$ROOT/tool/release/macos/build_dmg.sh" "$image"

  built_with "$TEST_ID"
  accepts 'the image for tests of the app for tests' \
    'made dist/terminasks-teste-macos-universal.dmg' as_version 0.0.0 bash "$image"
  refuses 'the published image of the app for tests' \
    "expected $PUBLISHED_ID, found $TEST_ID" as_version 9.9.9 bash "$image"
  built_with "$PUBLISHED_ID"
  accepts 'the published image of the published app' \
    'made dist/terminasks-9.9.9-macos-universal.dmg' as_version 9.9.9 bash "$image"
  refuses 'the image for tests of the published app' \
    "expected $TEST_ID, found $PUBLISHED_ID" as_version 0.0.0 bash "$image"
}

make_programs
test_build
test_image
