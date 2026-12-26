# What macos.sh uses to install, open, look at, close and uninstall the app: what
# scenes.sh asks of each system, and tell_state. It needs confirm.sh, scenes.sh,
# macos_window.sh, WORK, a folder for what it writes, and photos, the one of the
# photos. Bash 3.2, the one of the Mac, runs it.
#
# The two versions have the same name inside and the same identifier: the app is
# found by the path of its program.
#
# Usage: . tool/smoke/macos_app.sh
# shellcheck shell=bash

# Where the person drags the apps to. This one belongs only to the user.
readonly APPS=$HOME/Applications
readonly DETACH_ATTEMPTS=3
# Of the dark, where a new database starts. Each screen changes the colors a
# little, up to this much in each of the three.
readonly BAR_COLOR='#262624'
readonly GROUND_COLOR='#1F1E1D'
readonly COLOR_SLACK=24
# In the margin of the app, and inside the round corner of the window.
readonly PHOTO_COLUMN=12
readonly PHOTO_INSET=12

APP_PID=''
APP_WINDOW=''
WINDOWS='not looked for yet'
# Where the image is open, while it is.
mounted=''

install_app() {
  local folder=$WORK/image
  mkdir -p "$APPS" "$folder"
  run "opening $1" limited hdiutil attach -nobrowse -readonly \
    -mountpoint "$folder" "$1"
  mounted=$folder
  confirm_equal "link in $1" /Applications "$(readlink "$folder/Applications")"
  run "copying $TITLE.app" limited ditto "$folder/$TITLE.app" "$APPS/$TITLE.app"
  close_image
}

# Something may still be reading the image that was just opened.
close_image() {
  local attempt told=''
  for ((attempt = 1; attempt <= DETACH_ATTEMPTS; attempt++)); do
    if told=$(limited hdiutil detach "$mounted" 2>&1); then
      mounted=''
      return
    fi
    sleep "$attempt"
  done
  stop "closing the image, $DETACH_ATTEMPTS attempts: $told"
}

uninstall_app() {
  rm -rf "$APPS/${TITLE:?}.app"
}

program_paths() {
  echo "$APPS/$TITLE.app"
}

start_app() {
  local program=$APPS/$TITLE.app/Contents/MacOS/terminasks
  run "opening $TITLE.app" limited open --stdout "$WORK/app.log" \
    --stderr "$WORK/app.log" "$APPS/$TITLE.app"
  if ! wait_until "$OPEN_SECONDS" find_process "$program"; then
    stop "opening $TITLE: expected a process of $program within $OPEN_SECONDS s, found $(tell_processes)"
  fi
}

# Leaves in APP_PID the process of the program in this path.
find_process() {
  APP_PID=$(ps -axww -o pid=,comm= | while read -r process path; do
    if [ "$path" = "$1" ]; then echo "$process"; fi
  done)
  [[ $APP_PID =~ ^[0-9]+$ ]]
}

tell_processes() {
  ps -axww -o pid=,etime=,comm= | grep '/terminasks$' | tell_end ||
    echo 'no process of terminasks'
}

find_window() {
  WINDOWS=$(ask_window "$1" 2>&1) || true
  APP_WINDOW=${WINDOWS#1 }
  [[ $WINDOWS == '1 '* ]]
}

confirm_window() {
  see "$1: window at $APP_WINDOW"
}

window_place() {
  echo "$APP_WINDOW"
}

# Only that the bar at the foot and the ground are there, one apart from the
# other: without the permission, the photo would have the desktop.
confirm_photo() {
  local bitmap=$WORK/photo.bmp size=${APP_WINDOW#*,*,} colors middle foot
  run "bringing $1 to the front" bring_to_front "$APP_PID"
  run "photo of $1" limited screencapture -x "-R$APP_WINDOW" "$2"
  # In a screen with more pixels, the photo goes back to the size of the window.
  run "reading $2" limited sips -s format bmp -z "${size#*,}" "${size%,*}" "$2" \
    --out "$bitmap"
  colors=$(limited python3 -I tool/smoke/photo_colors.py "$bitmap" \
    "$PHOTO_COLUMN" "$PHOTO_INSET")
  middle=${colors#* }
  middle=${middle% *}
  foot=${colors##* }
  see "$1: ground of $middle and bar of $foot in the photo"
  if [ "$middle" = "$foot" ] || ! is_near "$middle" "$GROUND_COLOR" ||
    ! is_near "$foot" "$BAR_COLOR"; then
    tell_failure "colors in the middle and near the foot of $2: expected two, close to $GROUND_COLOR and $BAR_COLOR, found $middle and $foot"
  fi
}

# is_near <color> <color>
is_near() {
  local place apart
  for place in 1 3 5; do
    apart=$((16#${1:place:2} - 16#${2:place:2}))
    if [ "${apart#-}" -gt "$COLOR_SLACK" ]; then
      return 1
    fi
  done
}

ask_to_close() {
  run "bringing $TITLE to the front" bring_to_front "$1"
  run "pressing Cmd+Q" press_quit
}

# The Mac opened it, and only the Mac knows its exit code: that it ended when it
# was asked is all there is to see.
confirm_exit() {
  :
}

# The reports that the Mac writes when an app falls.
tell_falls() {
  local folder=$HOME/Library/Logs/DiagnosticReports
  find "$folder" -name 'terminasks*' | head -n 5
}

# The checks cut what comes first: the errors of the app go last.
tell_state() {
  echo '--- what there is in the computer'
  echo 'end of what the app wrote:'
  tell_end < "$WORK/app.log"
  echo 'processes:'
  tell_processes
  echo 'windows:'
  list_windows 2>&1 | tell_end
  echo "reports of a fall: $(tell_falls)"
  limited screencapture -x "$photos/failure.png"
  tell_data_folders
}
