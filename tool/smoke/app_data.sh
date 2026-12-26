# What linux.sh and macos.sh use to delete the data of the app, to wait for its
# database and to read it. It needs confirm.sh and the limited of each system, and
# DATA_FOLDER has the folder of the version that is being looked at.
#
# Usage: . tool/smoke/app_data.sh
# shellcheck shell=bash

# How much of the log of errors goes to the checks: how many errors, and how many
# steps of the path of the last one.
readonly LOG_ERRORS=3
readonly LOG_STEPS=3

# What the last read_database said.
DATABASE='not read yet'

# data_folder <name>: where the app keeps its data, as
# lib/data/database/app_database_file.dart says.
data_folder() {
  if [ "$(uname -s)" = Darwin ]; then
    echo "$HOME/Library/Application Support/$1"
  elif [[ ${XDG_DATA_HOME:-} == /* ]]; then
    echo "$XDG_DATA_HOME/$1"
  else
    echo "$HOME/.local/share/$1"
  fi
}

# Deletes the data, to start over. That the folder is the right one is proved
# later, when the app makes it again.
forget_data() {
  : "${GITHUB_ACTIONS:?only GitHub may delete the data of the app}"
  rm -rf "${DATA_FOLDER:?}"
  confirm_equal "starting over, $DATA_FOLDER exists" no "$(tell_exists "$DATA_FOLDER")"
}

# Says yes for a link too, even to a file that is gone.
tell_exists() {
  if [ -e "$1" ] || [ -L "$1" ]; then echo yes; else echo no; fi
}

# Leaves in DATABASE one line about what the database has.
read_database() {
  DATABASE=$(limited python3 -I tool/smoke/read_database.py \
    "$DATA_FOLDER/terminasks.sqlite" 2>&1) || true
}

# Reads the database and says whether it is whole, with the five categories of a
# new one. The app may still be making it.
has_new_database() {
  read_database
  [[ $DATABASE == '5 categories, '*', check ok' ]]
}

# confirm_data <what> <expected>: the database still has what it had.
confirm_data() {
  read_database
  confirm_equal "$1, $DATA_FOLDER/terminasks.sqlite" "$2" "$DATABASE"
}

# tell_errors <log>: the first line of each of the last errors, which says what it
# was, and where in the code the last one was. The end of the file would be only
# the foot of a long path. What it reads is what lib/data/logs/error_log.dart
# writes.
tell_errors() {
  awk -v errors="$LOG_ERRORS" -v steps="$LOG_STEPS" '
    /^[0-9]+-[0-9]+-[0-9]+ / { error[++total] = $0; step = 0; next }
    NF && step < steps { path[++step] = $0 }
    END {
      for (i = total - errors + 1; i <= total; i++) if (i > 0) print error[i]
      for (i = 1; i <= step; i++) print path[i]
    }' "$1" | cut -c "1-$TOLD_COLUMNS"
}

# tell_data <folder>: the files of the data and the last errors.
tell_data() {
  if [ ! -d "$1" ]; then
    echo "no folder $1"
    return
  fi
  echo "in $1:"
  ls -A "$1"
  if [ -f "$1/erros.log" ]; then
    echo 'the last of its erros.log:'
    tell_errors "$1/erros.log"
  fi
}
