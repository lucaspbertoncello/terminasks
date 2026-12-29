#!/usr/bin/env bash
# Checks that the format of the database of a published version is still the same:
# who has that version has data in it, and a new one changes it only with a new
# number and a file of its own in drift_schemas/. It compares this commit with the
# greatest tag of a version, without the one of this push. It cannot tell a tag that
# was refused from a published one: left there, it becomes what is compared, in
# place of the version that people have. So a refused tag is deleted, as
# docs/releasing.md says in "If the checks refuse it".
#
# Usage: bash tool/ci/published_schema.sh, in a step of the checks, from the root
#        of the project, with the ref of the push in GITHUB_REF
# It brings only that tag, with no history: in a repository with all of it, git
# would stop showing what came before the tag.
# Exit code: 0 when they are the same or there is no other version, 1 otherwise.

set -euo pipefail

if [ -z "${GITHUB_REF:-}" ]; then
  echo 'usage: bash tool/ci/published_schema.sh, with the ref of the push in GITHUB_REF'
  exit 1
fi

readonly SCHEMAS=drift_schemas/
version_script=$(dirname "$0")/version.sh

# is_version <ref>: the tag is one that the checks publish.
is_version() {
  GITHUB_REF=$1 GITHUB_ENV=/dev/null bash "$version_script" > /dev/null
}

# Leaves in published the greatest tag, or nothing.
find_published() {
  local refs ref
  if ! refs=$(git ls-remote --tags --refs --sort=-v:refname origin); then
    echo 'versions: expected the tags of origin, found the error above'
    exit 1
  fi
  published=
  while IFS=$'\t' read -r _ ref; do
    if [ -n "$ref" ] && [ "$ref" != "$GITHUB_REF" ] && is_version "$ref"; then
      published=${ref#refs/tags/}
      return
    fi
  done <<< "$refs"
}

find_published
if [ -z "$published" ]; then
  echo 'there is no other version to compare with'
  exit 0
fi

if ! git fetch --quiet --no-tags --depth 1 origin "refs/tags/$published"; then
  echo "versions: expected to bring $published, found the error above"
  exit 1
fi
# With the wrong folder, nothing would have changed.
if [ -z "$(git ls-tree --name-only FETCH_HEAD "$SCHEMAS")" ]; then
  echo "expected files of $published in $SCHEMAS, found none"
  exit 1
fi
changed=$(git diff --name-status --no-renames --diff-filter=a FETCH_HEAD HEAD \
  -- "$SCHEMAS")
if [ -n "$changed" ]; then
  echo "expected the files of $SCHEMAS as $published has them, found"
  echo "$changed"
  echo "The format of a published version never changes: a new one has a number" \
    "of its own. If this branch is behind $published, bring main into it." \
    "If $published has no page in the releases, delete that tag:" \
    "docs/releasing.md, \"If the checks refuse it\"."
  exit 1
fi
echo "the files of $SCHEMAS are as $published has them"
