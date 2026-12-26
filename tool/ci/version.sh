#!/usr/bin/env bash
# Tells the steps after it which version they build. The tag is the only source
# of the number: v1.2.0 gives version 1.2.0, and a push of anything else gives
# 0.0.0, the version of the builds for tests, with names of its own.
#
# Usage: bash tool/ci/version.sh, in a step of the checks
# Reads GITHUB_REF and writes in GITHUB_ENV:
#   APP_VERSION  1.2.0, or 0.0.0
#   BUILD_NAME   --build-name=1.2.0 for `flutter build`, or nothing: then the
#                version is the one in pubspec.yaml, always 0.0.0
#   FILE_NAME    how the files to install start: terminasks-1.2.0, or
#                terminasks-teste
# Exit code: 1 when the tag is not the one of a version, 0 otherwise.

set -euo pipefail

# No zero in front: each version has one way to be written.
readonly NUMBER='(0|[1-9][0-9]*)'

version=0.0.0
build_name=
file_name=terminasks-teste

if [[ $GITHUB_REF == refs/tags/* ]]; then
  tag=${GITHUB_REF#refs/tags/}
  if [[ ! $tag =~ ^v$NUMBER\.$NUMBER\.$NUMBER$ || $tag == v0.0.0 ]]; then
    echo "tag of a version: expected v and three numbers with no zero in front," \
      "as v1.2.0, and not v0.0.0, found $tag"
    exit 1
  fi
  version=${tag#v}
  build_name=--build-name=$version
  file_name=terminasks-$version
fi

{
  echo "APP_VERSION=$version"
  echo "BUILD_NAME=$build_name"
  echo "FILE_NAME=$file_name"
} >> "$GITHUB_ENV"
echo "version $version, files $file_name-..."
