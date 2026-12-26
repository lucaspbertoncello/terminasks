#!/usr/bin/env bash
# Copies the app out of the disk image of the Mac, opens it, closes it and deletes
# it, as a person would. With the image for tests too, then has the two open
# together: neither may touch anything of the other.
#
# Usage: bash tool/smoke/macos.sh <image> <version> <folder of the photos>
#          [<image for tests> <version>], from the root of the project
#
# It starts by deleting the data that the app of these versions keeps for the
# user, so it only runs on GitHub. What it saw is written as a notice of the
# checks; what is not as expected goes at the end, after what there was in the
# computer.
# Exit code: 0 when everything is as expected, another otherwise.
if [ -z "${GITHUB_ACTIONS:-}" ]; then
  echo 'macos.sh deletes the data of the app: it only runs on GitHub'
  exit 1
fi

set -euo pipefail

. tool/smoke/confirm.sh
. tool/smoke/app_data.sh
. tool/smoke/scenes.sh
. tool/smoke/macos_window.sh
. tool/smoke/macos_app.sh

# Before deleting anything.
for file in "$1" ${4:+"$4"}; do
  if [ ! -f "$file" ]; then
    stop "installers: found no file $file"
  fi
done

WORK=$(mktemp -d)

clean_up() {
  end_apps
  if [ -n "$mounted" ]; then
    limited hdiutil detach -force "$mounted"
  fi
  rm -rf "$WORK"
}

photos=$3
mkdir -p "$photos"
touch "$WORK/app.log"
watch_the_end

test_whole_life "$1" "$2" "$photos"
if [ $# -gt 3 ]; then
  test_side_by_side "$1" "$2" "$4" "$5"
fi
