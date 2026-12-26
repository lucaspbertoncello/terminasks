# What the tests of the scripts of a version use to run a case and to compare what
# it did with what was expected. One that fails does not stop the others.
#
# Usage: . test/support/release/cases.sh, and tell_cases at the end.
# shellcheck shell=bash

cases=0
failures=()

tell_failed_case() {
  failures+=("FAILED $1")
  echo "FAILED $1"
}

# confirm_case <what> <exit code> <text> <command...>: the command ends with this
# exit code and says this text, errors included.
confirm_case() {
  local what=$1 expected=$2 text=$3 code=0 said
  shift 3
  cases=$((cases + 1))
  said=$("$@" 2>&1) || code=$?
  if [ "$code" -ne "$expected" ] || [[ $said != *"$text"* ]]; then
    tell_failed_case "$what: expected exit code $expected and '$text', found $code and '$said'"
  else
    echo "ok $what"
  fi
}

# accepts <what> <text> <command...>
accepts() {
  confirm_case "accepts $1" 0 "${@:2}"
}

# refuses <what> <text> <command...>. The text tells one refusal from another, and
# from a script that did not even start.
refuses() {
  confirm_case "refuses $1" 1 "${@:2}"
}

# confirm_text <what> <expected> <file>: all that the file has.
confirm_text() {
  local apart
  cases=$((cases + 1))
  if ! apart=$(diff <(printf '%s\n' "$2") "$3" 2>&1); then
    tell_failed_case "$1: expected nothing apart (<) from what was found (>), found
$apart"
  else
    echo "ok $1"
  fi
}

# in_folder <folder> <command...>
in_folder() {
  (cd "$1" && "${@:2}")
}

# The checks keep only the end of what is said: what failed goes there again.
tell_cases() {
  echo "$cases cases, ${#failures[@]} failed"
  if [ "${#failures[@]}" -gt 0 ]; then
    printf '%s\n' "${failures[@]}"
    return 1
  fi
}
