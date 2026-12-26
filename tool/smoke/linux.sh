#!/usr/bin/env bash
# Installs the package of Linux, opens the app, closes and uninstalls it, as a
# person would. With the package for tests too, then has the two open together:
# neither may touch anything of the other.
#
# Usage: bash tool/smoke/linux.sh <package> <version> <folder of the photos>
#          [<package for tests> <version>], from the root of the project
#
# It starts by deleting the data that the app of these versions keeps for the
# user, so it only runs on GitHub. It needs xvfb, dbus, openbox, wmctrl, x11-utils
# and imagemagick. What it saw is written as a notice of the checks; what is not as
# expected goes at the end, after what there was in the computer.
# Exit code: 0 when everything is as expected, another otherwise.
if [ -z "${GITHUB_ACTIONS:-}" ]; then
  echo 'linux.sh deletes the data of the app: it only runs on GitHub'
  exit 1
fi

set -euo pipefail

. tool/smoke/confirm.sh
. tool/smoke/app_data.sh
. tool/smoke/scenes.sh
. tool/smoke/linux_app.sh

# Two minutes less than the step has: past it, nothing would be told.
readonly LIMIT_SECONDS=480
# How long the script has, after that, to tell what there was and to clean. The
# signal waits for the command that is running, and two more may not answer.
readonly TELL_SECONDS=80
# For a session or a screen that never comes, or never ends.
readonly SESSION_SECONDS=570
readonly SCREEN='-screen 0 1280x1024x24'
readonly MANAGER_SECONDS=10

# Before deleting anything.
for file in "$1" ${4:+"$4"}; do
  if [ ! -f "$file" ]; then
    stop "installers: found no file $file"
  fi
done

# Runs this script again with a screen and a session of its own: without the
# session, the app never finds out that it is already open. A service that the
# session started may outlive it, and would hold the output of the checks open
# forever: it gets a file.
#
# The limit of the script is inside, and only for it: the signal of the one
# outside goes to the screen, the window manager and the app too, and there would
# be nothing left to tell.
if [ -z "${SMOKE_SESSION:-}" ]; then
  told=$(mktemp)
  code=0
  SMOKE_SESSION=yes timeout --kill-after=5 "$SESSION_SECONDS" \
    dbus-run-session -- xvfb-run -a -s "$SCREEN" \
    timeout --foreground --kill-after="$TELL_SECONDS" "$LIMIT_SECONDS" \
    bash "$0" "$@" > "$told" 2>&1 < /dev/null || code=$?
  cat "$told"
  rm -f "$told"
  # The second is the one of a script that did not answer to the first signal.
  if [ "$code" -eq 124 ] || [ "$code" -eq 137 ]; then
    echo "expected linux.sh to end within $LIMIT_SECONDS s, found it running"
  fi
  exit "$code"
fi

WORK=$(mktemp -d)
manager_pid=''

clean_up() {
  end_apps
  if [ -n "$manager_pid" ]; then
    kill "$manager_pid"
  fi
  rm -rf "$WORK"
}

has_window_manager() {
  limited wmctrl -m > /dev/null 2>&1
}

photos=$3
mkdir -p "$photos"
touch "$WORK/app.log"
watch_the_end

openbox > "$WORK/openbox.log" 2>&1 &
manager_pid=$!
if ! wait_until "$MANAGER_SECONDS" has_window_manager; then
  stop "window manager: expected openbox within $MANAGER_SECONDS s, found: $(tell_end < "$WORK/openbox.log")"
fi

test_whole_life "$1" "$2" "$photos"
# The data outlive the package.
confirm_equal "permissions of $DATA_FOLDER" 700 "$(stat -c %a "$DATA_FOLDER")"
if [ $# -gt 3 ]; then
  test_side_by_side "$1" "$2" "$4" "$5"
fi
