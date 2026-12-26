# Makes the repositories of the tests of the scripts of a version. Every command of
# git that changes something names, with -C, a folder inside work, the one of the
# test.
#
# Usage: . test/support/release/sample_repository.sh
# shellcheck shell=bash

# Nothing of the computer goes in: neither its settings nor who uses it.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_CEILING_DIRECTORIES=${work:?expected the folder of the test}
export GIT_AUTHOR_NAME=Sample GIT_AUTHOR_EMAIL=sample@example.invalid
export GIT_COMMITTER_NAME=Sample GIT_COMMITTER_EMAIL=sample@example.invalid

# make_origin <folder>: what is on GitHub, with one commit in main.
make_origin() {
  git init --quiet --initial-branch=main "$1"
  commit_file "$1" README.md sample
}

# commit_file <repository> <file> <text>
commit_file() {
  mkdir -p "$(dirname "$1/$2")"
  echo "$3" > "$1/$2"
  commit_all "$1" "write $2"
}

# commit_all <repository> <message>
commit_all() {
  git -C "$1" add --all
  git -C "$1" commit --quiet --message "$2"
}

# tag_version <repository> <tag> [<message>]: with no message, the tag is only a
# name for the commit.
tag_version() {
  if [ $# -gt 2 ]; then
    git -C "$1" tag --annotate "$2" --message "$3"
  else
    git -C "$1" tag "$2"
  fi
}

# check_out_whole <origin> <ref> <folder>: as the checks do for a tag, with the
# whole history.
check_out_whole() {
  git init --quiet "$3"
  git -C "$3" remote add origin "$1"
  git -C "$3" fetch --quiet origin
  git -C "$3" fetch --quiet origin '+refs/tags/*:refs/tags/*'
  git -C "$3" checkout --quiet --detach "$2"
}

# check_out_last <origin> <ref> <folder>: as the checks do in a push, with the last
# commit alone and no other tag.
check_out_last() {
  git init --quiet "$3"
  git -C "$3" remote add origin "$1"
  git -C "$3" fetch --quiet --no-tags --depth 1 origin "$2"
  git -C "$3" checkout --quiet --detach FETCH_HEAD
}
