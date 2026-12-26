# What linux.sh uses to install, open, look at, close and uninstall the app: what
# scenes.sh asks of each system, and tell_state. It needs confirm.sh, scenes.sh, a
# screen with a window manager, WORK, a folder for what it writes, and photos, the
# one of the photos.
#
# A window is found by its process, and then asked for by its number: GTK makes
# others, which nobody sees.
#
# Usage: . tool/smoke/linux_app.sh
# shellcheck shell=bash

# What the app needs to draw itself, as linux/runner/my_application.cc asks.
readonly LEAST_SIZE='980 by 640'
# Of the dark, where a new database starts: the two bars, and the ground between
# them. They are read where tool/smoke/app_photo.ps1 does.
readonly SIDE_COLORS='#262624 #1F1E1D #262624'
readonly PHOTO_COLUMN=5
readonly PHOTO_INSET=10
# For apt-get, which may have to download, and for any other command. In linux.sh,
# TELL_SECONDS has to hold three of the others in a row.
readonly INSTALL_SECONDS=180
readonly ANSWER_SECONDS=15
# How long a command has to end by itself, once it is asked to.
readonly END_SECONDS=5

APP_PID=''
APP_WINDOW=''
WINDOWS='not looked for yet'

# limited <command...>: ends the command, and all that it started, when it does
# not answer. Every program that talks to the screen may wait forever for it.
limited() {
  local code=0
  timeout --kill-after="$END_SECONDS" "$ANSWER_SECONDS" "$@" || code=$?
  tell_late "$code" "$1" "$ANSWER_SECONDS"
}

# apt_get <argument...>: only root may end what root started, so the limit is
# inside of sudo.
apt_get() {
  local code=0
  sudo timeout --kill-after="$END_SECONDS" "$INSTALL_SECONDS" apt-get "$@" ||
    code=$?
  tell_late "$code" apt-get "$INSTALL_SECONDS"
}

install_app() {
  run "installing $1" apt_get install -y "$(realpath "$1")"
}

uninstall_app() {
  run "uninstalling $PACKAGE" apt_get remove -y "$PACKAGE"
}

program_paths() {
  local size
  echo "/opt/$PACKAGE"
  echo "/usr/bin/$PACKAGE"
  echo "/usr/share/applications/$APPLICATION_ID.desktop"
  for size in 48 128 256 512; do
    echo "/usr/share/icons/hicolor/${size}x$size/apps/$APPLICATION_ID.png"
  done
}

# There is no graphics card: the drawing is done by a program.
start_app() {
  LIBGL_ALWAYS_SOFTWARE=1 "/usr/bin/$PACKAGE" >> "$WORK/app.log" 2>&1 &
  APP_PID=$!
}

find_window() {
  WINDOWS=$(limited wmctrl -lp 2>&1) || true
  APP_WINDOW=$(awk -v process="$1" -v title="$TITLE" '
    $3 == process {
      number = $1
      # The number, the desktop, the process, the computer and then the title.
      sub(/^[^ ]+ +[^ ]+ +[^ ]+ +[^ ]+ /, "")
      if ($0 == title) print number
    }' <<< "$WINDOWS")
  [[ $APP_WINDOW == 0x* && $APP_WINDOW != *$'\n'* ]]
}

confirm_window() {
  local found
  found=$(limited xwininfo -id "$APP_WINDOW" 2>&1 |
    grep -e 'Map State' -e 'xwininfo:') || true
  confirm_has "$1, window" 'Map State: IsViewable' "$found"
  found=$(limited xprop -id "$APP_WINDOW" WM_NORMAL_HINTS 2>&1) || true
  confirm_has "$1, least size" "program specified minimum size: $LEAST_SIZE" "$found"
  # It is by the first of the two names that the menu knows whose window it is.
  found=$(limited xprop -id "$APP_WINDOW" WM_CLASS 2>&1) || true
  confirm_has "$1, name for the menu" "= \"$APPLICATION_ID\"," "$found"
}

window_place() {
  limited xwininfo -id "$APP_WINDOW" 2>&1 | awk '
    /Absolute upper-left [XY]:|^ *(Width|Height):/ { place = place "," $NF }
    END { print substr(place, 2) }'
}

confirm_photo() {
  local bitmap=$WORK/photo.bmp colors
  run "photo of $1" limited import -window "$APP_WINDOW" "png24:$2"
  run "reading $2" limited convert "$2" -type TrueColor "bmp3:$bitmap"
  colors=$(limited python3 -I tool/smoke/photo_colors.py "$bitmap" \
    "$PHOTO_COLUMN" "$PHOTO_INSET")
  confirm_equal "colors near the top, in the middle and near the foot of $2" \
    "$SIDE_COLORS" "$colors"
}

ask_to_close() {
  run "asking window $2 to close" limited wmctrl -i -c "$2"
}

# Killed, it would end with another code.
confirm_exit() {
  local code=0
  wait "$2" || code=$?
  confirm_equal "$1, exit code" 0 "$code"
}

# The checks cut what comes first: the errors of the app go last.
tell_state() {
  echo '--- what there is in the computer'
  echo 'end of what the app wrote:'
  tell_end < "$WORK/app.log"
  echo 'processes:'
  # By its folder: the script itself has the name of the package in its line.
  ps -eo pid,etimes,args | grep -E '/(bin|opt)/[t]erminasks' | tell_end
  if [ -n "$APP_PID" ] && has_ended "$APP_PID"; then
    wait "$APP_PID"
    echo "the last app that was opened had ended, with exit code $?"
  fi
  echo 'windows:'
  limited wmctrl -lp 2>&1 | tell_end
  limited import -window root "$photos/failure.png"
  tell_data_folders
}
