#!/usr/bin/env bash
# Answers the two questions that a version has to pass before its page is made.
# They are apart because the checks ask the one of the files in every push.
#
# Usage: bash tool/release/ready_to_publish.sh main
#          the commit that is checked out is in main. It needs the whole history.
#        bash tool/release/ready_to_publish.sh files <folder> <start of the names>
#          the folder has the installers of the three systems and nothing else,
#          all of this version: the start is the FILE_NAME of tool/ci/version.sh
# Exit code: 0 when it is ready, 1 otherwise.

set -euo pipefail

# One for each system.
readonly INSTALLERS=3

confirm_main() {
  local commit code=0
  commit=$(git rev-parse --short HEAD)
  git merge-base --is-ancestor HEAD origin/main || code=$?
  case $code in
    0) echo "commit $commit is in main" ;;
    1)
      echo "commit $commit: expected one that is in main, found it only outside"
      exit 1
      ;;
    *)
      echo "origin/main: expected it in the checkout, that asks for it with" \
        "fetch-depth: 0, found the error above"
      exit 1
      ;;
  esac
}

# confirm_files <folder> <start of the names>
confirm_files() {
  local files file
  shopt -s nullglob dotglob
  files=("$1"/*)
  if [ "${#files[@]}" -ne "$INSTALLERS" ]; then
    echo "installers in $1: expected $INSTALLERS files, found ${#files[@]}:" \
      "${files[*]##*/}"
    exit 1
  fi
  for file in "${files[@]}"; do
    if [ ! -f "$file" ] || [[ ${file##*/} != "$2"-* ]]; then
      echo "installers in $1: expected only files called $2-..., found ${file##*/}"
      exit 1
    fi
  done
  echo "ready: ${files[*]##*/}"
}

if [ "$*" = main ]; then
  confirm_main
elif [ $# -eq 3 ] && [ "$1" = files ] && [ -n "$2" ] && [ -n "$3" ]; then
  confirm_files "$2" "$3"
else
  echo 'usage: bash tool/release/ready_to_publish.sh main'
  echo '       bash tool/release/ready_to_publish.sh files <folder> <start of the names>'
  exit 1
fi
