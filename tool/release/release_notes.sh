#!/usr/bin/env bash
# Writes the title and the text of the page of a version, from the message of its
# tag. The first line is the title, which the app shows when it tells that there is
# a new version. The rest opens the text, that ends with how to install the app and
# open it for the first time.
#
# Usage: bash tool/release/release_notes.sh <tag> <folder>
# Leaves in the folder title.txt and notes.md. A tag with no message, or whose
# title is only its number, has the number as the title.
# Exit code: 0 when the two were written, 1 otherwise.

set -euo pipefail

if [ $# -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
  echo 'usage: bash tool/release/release_notes.sh <tag> <folder>'
  exit 1
fi
readonly TAG=$1 FOLDER=$2
readonly NUMBER=${TAG#v}

if ! kind=$(git cat-file -t "refs/tags/$TAG"); then
  echo "tag: expected the tag $TAG here, found the error above"
  exit 1
fi
message=
# Without a message of its own, a tag gives back the one of the commit.
if [ "$kind" = tag ]; then
  message=$(git for-each-ref --format='%(contents)' "refs/tags/$TAG")
fi

title=${message%%$'\n'*}
if [ -z "$title" ] || [ "$title" = "$TAG" ]; then
  title=$NUMBER
fi

mkdir -p "$FOLDER"
echo "$title" > "$FOLDER/title.txt"
{
  if [[ $message == *$'\n'* ]]; then
    # Without the empty lines between the title and it.
    sed '/./,$!d' <<< "${message#*$'\n'}"
    echo
  fi
  sed "s/@VERSION@/$NUMBER/g" "$(dirname "$0")/first_opening.md"
} > "$FOLDER/notes.md"

echo "title: $title"
cat "$FOLDER/notes.md"
