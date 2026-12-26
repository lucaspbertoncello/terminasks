# What linux.sh and macos.sh use to wait, to compare what they see with what they
# expect, and to tell it. The checks show only the end of what a script wrote:
# that is where each thing that is not as expected goes. Bash 3.2, the one of the
# Mac, runs it.
#
# Usage: . tool/smoke/confirm.sh, and watch_the_end as soon as there is something
# to clean. The script has two functions of its own for it:
#   tell_state  tells what there is in the computer, when something went wrong
#   clean_up    ends what the script started
# shellcheck shell=bash

readonly POLL_SECONDS=0.2
# How much of what a program wrote goes to the checks. All that tell_state tells
# has to fit in the end that tool/ci/report.sh keeps.
readonly TOLD_LINES=8
readonly TOLD_COLUMNS=120

failures=''
seen=''
stopped_at=''

watch_the_end() {
  set -E
  trap 'stopped_at=$BASH_COMMAND' ERR
  # Without its own exit, a script that time ended would look like one that saw
  # everything as expected. It tells the functions, and not the command: in the
  # bash of the Mac, BASH_COMMAND is here the one of this trap.
  trap 'stopped_at="a signal to end, in ${FUNCNAME[*]-the script}"
    exit 143' TERM INT
  trap finish EXIT
}

# Tells what the script saw. The exit code is 0 when everything was as expected.
finish() {
  local code=$? text
  trap - EXIT ERR
  # What there was is told to the end.
  trap : TERM INT
  set +e
  if [ "$code" -eq 0 ] && [ -n "$failures" ]; then
    code=1
  fi
  if [ "$code" -ne 0 ]; then
    tell_state
  fi
  clean_up
  if [ "$code" -eq 0 ]; then
    # An annotation is a single line. The percent sign goes first: it starts the
    # code of the other.
    text=${seen//'%'/%25}
    text=${text//$'\n'/%0A}
    echo "::notice::$text"
  else
    printf 'NOT AS EXPECTED\n%s' "$failures"
    if [ -n "$stopped_at" ] || [ -z "$failures" ]; then
      echo "stopped at: ${stopped_at:-exit code $code}"
    fi
  fi
  exit "$code"
}

# The end of what comes in, with its long lines cut.
tell_end() {
  tail -n "$TOLD_LINES" | cut -c "1-$TOLD_COLUMNS"
}

see() {
  echo "$1"
  if [ -n "$seen" ]; then
    seen=$seen$'\n'
  fi
  seen=$seen$1
}

tell_failure() {
  echo "FAILED $1"
  failures=$failures$1$'\n'
}

# Tells why the script cannot go on, and ends it. Not for a $(...), which would
# only end itself and take the text.
stop() {
  tell_failure "$1"
  exit 1
}

# confirm_equal <what> <expected> <found>
confirm_equal() {
  if [ "$3" != "$2" ]; then
    tell_failure "$1: expected $2, found $3"
  fi
}

# confirm_has <what> <expected> <found>: what was found has the text in it.
confirm_has() {
  if [[ $3 != *"$2"* ]]; then
    tell_failure "$1: expected $2, found $3"
  fi
}

# wait_until <seconds> <command...>: asks again and again until the command says
# yes. It says no when time is up, never before it.
wait_until() {
  local end=$((SECONDS + $1 + 1))
  shift
  until "$@"; do
    if [ "$SECONDS" -ge "$end" ]; then
      return 1
    fi
    sleep "$POLL_SECONDS"
  done
}

# tell_late <exit code> <command> <seconds>: says which command was ended for not
# answering in time, and gives back its exit code. For the limited of each system:
# bash only listens to a signal when the command it runs ends, so one that never
# ends would take with it all that there was to tell.
tell_late() {
  case $1 in
    # Of timeout, of the signal that nothing refuses, and of the alarm of the Mac.
    124 | 137 | 142) echo "$2: no answer within $3 s" >&2 ;;
  esac
  return "$1"
}

# run <what> <command...>: runs a command that has to work, with nobody to answer
# it, and stops the script with the end of what it wrote when it does not.
run() {
  local what=$1 told
  shift
  if ! told=$("$@" 2>&1 < /dev/null); then
    stop "$what: it failed with
$(tell_end <<< "$told")"
  fi
}
