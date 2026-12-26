# The commit in main and the three installers, for release_scripts_test.sh.
# shellcheck shell=bash

readonly READY=$ROOT/tool/release/ready_to_publish.sh

test_commit_in_main() {
  local place=$work/commit origin=$work/commit/origin
  mkdir "$place"
  make_origin "$origin"
  git -C "$origin" branch behind
  commit_file "$origin" later.txt later
  git -C "$origin" branch tip
  git -C "$origin" checkout --quiet -b outside
  commit_file "$origin" outside.txt outside

  check_out_whole "$origin" origin/tip "$place/tip"
  accepts 'the last commit of main' 'is in main' \
    in_folder "$place/tip" bash "$READY" main
  check_out_whole "$origin" origin/behind "$place/behind"
  accepts 'a commit that main has left behind' 'is in main' \
    in_folder "$place/behind" bash "$READY" main
  check_out_whole "$origin" origin/outside "$place/outside"
  refuses 'a commit that is only in another branch' 'expected one that is in main' \
    in_folder "$place/outside" bash "$READY" main
  check_out_last "$origin" tip "$place/shallow"
  refuses 'a checkout with no history' 'fetch-depth: 0' \
    in_folder "$place/shallow" bash "$READY" main
}

# put_files <folder> <name...>
put_files() {
  local name
  mkdir "$1"
  for name in "${@:2}"; do
    echo sample > "$1/$name"
  done
}

test_three_files() {
  local place=$work/files start=terminasks-1.2.0
  mkdir "$place"

  put_files "$place/three" "$start-a.exe" "$start-b.deb" "$start-c.dmg"
  accepts 'three files with the number' "$start-b.deb" \
    bash "$READY" files "$place/three" "$start"
  put_files "$place/two" "$start-a.exe" "$start-b.deb"
  refuses 'two files' 'expected 3 files, found 2' \
    bash "$READY" files "$place/two" "$start"
  put_files "$place/four" "$start-a.exe" "$start-b.deb" "$start-c.dmg" "$start-d.zip"
  refuses 'four files' 'expected 3 files, found 4' \
    bash "$READY" files "$place/four" "$start"
  put_files "$place/other" "$start-a.exe" terminasks-1.2.1-b.deb "$start-c.dmg"
  refuses 'a file with another number' 'found terminasks-1.2.1-b.deb' \
    bash "$READY" files "$place/other" "$start"
  put_files "$place/longer" "$start-a.exe" terminasks-1.2.01-b.deb "$start-c.dmg"
  refuses 'a file whose number only starts like it' 'found terminasks-1.2.01-b.deb' \
    bash "$READY" files "$place/longer" "$start"
  # What comes when each file stays in a folder with the name of its artifact.
  put_files "$place/folders" "$start-a.exe" "$start-b.deb"
  mkdir "$place/folders/$start-c.dmg"
  refuses 'a folder in the place of a file' "found $start-c.dmg" \
    bash "$READY" files "$place/folders" "$start"
  refuses 'a folder that is not there' 'expected 3 files, found 0' \
    bash "$READY" files "$place/none" "$start"
}

test_arguments_of_ready() {
  local usage='usage: bash tool/release/ready_to_publish.sh'
  refuses 'no question' "$usage" bash "$READY"
  refuses 'a question that it does not know' "$usage" bash "$READY" other
  refuses 'the files with no name' "$usage" bash "$READY" files "$work"
  refuses 'the files with an empty name' "$usage" bash "$READY" files "$work" ''
}

test_commit_in_main
test_three_files
test_arguments_of_ready
