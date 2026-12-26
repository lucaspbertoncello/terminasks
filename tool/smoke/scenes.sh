# The two scenes that linux.sh and macos.sh play: the whole life of one version,
# and two versions on the same computer. It needs confirm.sh, app_data.sh and,
# from the script of each system:
#   install_app <installer>, uninstall_app
#   program_paths            tells what the installer puts in the computer
#   start_app                opens the app and leaves its process in APP_PID
#   find_window <process>    leaves in APP_WINDOW its only window and in WINDOWS
#                            what there was; says no without one
#   confirm_window <what>    looks at the window in APP_WINDOW
#   window_place             tells where that window is, and its size
#   confirm_photo <what> <file>
#   ask_to_close <process> <window>
#   confirm_exit <what> <process>
#
# Usage: . tool/smoke/scenes.sh
# shellcheck shell=bash disable=SC2153

readonly OPEN_SECONDS=60
readonly SETTLE_SECONDS=5
readonly CLOSE_SECONDS=10

# What tell_state and clean_up have to look at.
data_folders=()
started=()

# From here on, the functions are about this version.
use_version() {
  # shellcheck source=/dev/null
  . tool/release/app_names.sh "$1"
  DATA_FOLDER=$(data_folder "$DATA_NAME")
}

has_ended() {
  ! kill -0 "$1" 2> /dev/null
}

tell_life() {
  if has_ended "$1"; then echo 'the app had ended'; else echo 'the app was open'; fi
}

# has_ended_or <process> <command...>: waiting stops when the app is gone.
has_ended_or() {
  has_ended "$1" || "${@:2}"
}

# confirm_installed <what> <yes or no>: all that the installer puts there, or
# nothing of it.
confirm_installed() {
  local path
  while IFS= read -r path; do
    confirm_equal "$1, $path exists" "$2" "$(tell_exists "$path")"
  done < <(program_paths)
}

# Opens the installed app, and stops the script telling how far it got. Leaves its
# process, its window and its data in APP_PID, APP_WINDOW and DATABASE.
open_app() {
  local what="opening $TITLE"
  start_app
  started+=("$APP_PID")
  wait_until "$OPEN_SECONDS" has_ended_or "$APP_PID" has_new_database || true
  if ! has_new_database; then
    stop "$what, the database: expected 5 categories in $DATA_FOLDER within $OPEN_SECONDS s, found $DATABASE, and $(tell_life "$APP_PID")"
  fi
  # The database comes before the first drawing, and the window after it.
  wait_until "$OPEN_SECONDS" has_ended_or "$APP_PID" find_window "$APP_PID" || true
  if ! find_window "$APP_PID"; then
    stop "$what, the window: expected one titled $TITLE within $OPEN_SECONDS s, found $WINDOWS, and $(tell_life "$APP_PID")"
  fi
  if wait_until "$SETTLE_SECONDS" has_ended "$APP_PID"; then
    stop "$what: expected it open for $SETTLE_SECONDS s after the window, and the app had ended"
  fi
  confirm_open "$what" "$APP_PID"
}

# confirm_open <what> <process>: the app is there, with its window.
confirm_open() {
  if ! find_window "$2"; then
    stop "$1: expected the app open with one window, found $WINDOWS, and $(tell_life "$2")"
  fi
}

# close_app <process> <window>: asks the window, as a person would.
close_app() {
  local what="closing $TITLE"
  ask_to_close "$1" "$2"
  if ! wait_until "$CLOSE_SECONDS" has_ended "$1"; then
    stop "$what: expected the app to end within $CLOSE_SECONDS s, found it open"
  fi
  confirm_exit "$what" "$1"
}

# test_whole_life <installer> <version> <folder of the photos>
test_whole_life() {
  local data place again
  use_version "$2"
  data_folders+=("$DATA_FOLDER")
  forget_data
  confirm_installed 'before installing' no
  install_app "$1"
  confirm_installed 'after installing' yes
  open_app
  data=$DATABASE
  see "$TITLE opened: $data, in $DATA_FOLDER"
  confirm_window "$TITLE"
  confirm_photo "$TITLE" "$3/$PACKAGE.png"
  place=$(window_place)
  close_app "$APP_PID" "$APP_WINDOW"
  confirm_data 'after closing' "$data"
  # One that opens a little smaller each time ends up with no room to work in.
  open_app
  again=$(window_place)
  confirm_equal "$TITLE opened again, place and size" "$place" "$again"
  close_app "$APP_PID" "$APP_WINDOW"
  confirm_data 'after closing it again' "$data"
  uninstall_app
  confirm_installed 'after uninstalling' no
  confirm_data 'after uninstalling' "$data"
  see "$TITLE opened again at $again"
  see "$TITLE closed and uninstalled: the program is gone, and the data is the same"
}

# test_side_by_side <installer> <version> <installer for tests> <its version>
# It comes after test_whole_life on both versions, which left their data there.
test_side_by_side() {
  local real_pid real_window real_data test_pid test_window test_data test_folder
  use_version "$4"
  test_folder=$DATA_FOLDER
  data_folders+=("$test_folder")
  confirm_equal "before the two, $DATA_FOLDER exists" yes "$(tell_exists "$DATA_FOLDER")"
  forget_data
  install_app "$3"
  use_version "$2"
  confirm_equal "before the two, $DATA_FOLDER exists" yes "$(tell_exists "$DATA_FOLDER")"
  forget_data
  install_app "$1"

  open_app
  real_pid=$APP_PID real_window=$APP_WINDOW real_data=$DATABASE
  confirm_equal "only $TITLE open, $test_folder exists" no "$(tell_exists "$test_folder")"
  use_version "$4"
  open_app
  test_pid=$APP_PID test_window=$APP_WINDOW test_data=$DATABASE
  if [ "$test_pid" = "$real_pid" ]; then
    stop "the two open: expected two processes, found only $real_pid"
  fi
  use_version "$2"
  confirm_open 'the two open' "$real_pid"
  confirm_data 'the two open' "$real_data"
  see "the two open: $real_data, and $test_data"

  use_version "$4"
  close_app "$test_pid" "$test_window"
  uninstall_app
  confirm_installed 'the one for tests uninstalled' no
  confirm_data 'the one for tests uninstalled' "$test_data"
  use_version "$2"
  confirm_open 'the one for tests uninstalled' "$real_pid"
  confirm_installed 'the one for tests uninstalled' yes
  confirm_data 'the one for tests uninstalled' "$real_data"
  close_app "$real_pid" "$real_window"
  uninstall_app
  confirm_installed 'the two uninstalled' no
  see 'one closed and uninstalled: the other stayed open, with its program and its data'
}

# Ends the apps that a failure left open.
end_apps() {
  local pid
  # Bash 3.2 takes an empty list for a variable that does not exist.
  for pid in ${started[@]+"${started[@]}"}; do
    if ! has_ended "$pid"; then
      kill "$pid"
      wait_until "$SETTLE_SECONDS" has_ended "$pid" || kill -9 "$pid"
    fi
  done
}

tell_data_folders() {
  local folder
  for folder in ${data_folders[@]+"${data_folders[@]}"}; do
    tell_data "$folder"
  done
}
