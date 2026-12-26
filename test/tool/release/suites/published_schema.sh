# The format of the database of a published version, for release_scripts_test.sh.
# shellcheck shell=bash

readonly SCHEMA=$ROOT/tool/ci/published_schema.sh
readonly FIRST=drift_schemas/drift_schema_v1.json
readonly VERSIONS=$work/schema/origin

checkouts=0

# check_out_push <branch or tag>: as the checks do, in a new folder, that it leaves
# in checkout.
check_out_push() {
  checkouts=$((checkouts + 1))
  checkout=$work/schema/checkout-$checkouts
  check_out_last "$VERSIONS" "$1" "$checkout"
}

# in_push <ref> <command...>: in the last checkout, as the push of that ref.
in_push() {
  in_folder "$checkout" env GITHUB_REF="$1" "${@:2}"
}

# start_branch <name>: from what v1.10.0 has.
start_branch() {
  git -C "$VERSIONS" checkout --quiet -b "$1" v1.10.0
}

# The two are different, to tell which one was compared.
make_versions() {
  mkdir "$work/schema"
  make_origin "$VERSIONS"
  commit_file "$VERSIONS" "$FIRST" 'the format of 1.9.0'
  tag_version "$VERSIONS" v1.9.0 sample
  commit_file "$VERSIONS" "$FIRST" 'the format of 1.10.0'
  tag_version "$VERSIONS" v1.10.0 sample
}

test_formats() {
  check_out_push main
  accepts 'the same file, and v1.10.0 is after v1.9.0' 'as v1.10.0 has them' \
    in_push refs/heads/main bash "$SCHEMA"

  start_branch new
  commit_file "$VERSIONS" drift_schemas/drift_schema_v2.json 'the next format'
  check_out_push new
  accepts 'a new file' 'as v1.10.0 has them' in_push refs/heads/new bash "$SCHEMA"

  start_branch changed
  commit_file "$VERSIONS" "$FIRST" 'another format'
  check_out_push changed
  refuses 'a file that changed' $'as v1.10.0 has them, found\nM\t'"$FIRST" \
    in_push refs/heads/changed bash "$SCHEMA"
  refuses 'the same, telling what to do when the tag has no page' \
    'If v1.10.0 has no page' in_push refs/heads/changed bash "$SCHEMA"

  start_branch deleted
  rm "${VERSIONS:?}/${FIRST:?}"
  commit_all "$VERSIONS" 'delete the format'
  check_out_push deleted
  refuses 'a file that was deleted' $'as v1.10.0 has them, found\nD\t'"$FIRST" \
    in_push refs/heads/deleted bash "$SCHEMA"

  start_branch renamed
  mv "$VERSIONS/$FIRST" "$VERSIONS/drift_schemas/other.json"
  commit_all "$VERSIONS" 'rename the format'
  check_out_push renamed
  refuses 'a file with another name' $'as v1.10.0 has them, found\nD\t'"$FIRST" \
    in_push refs/heads/renamed bash "$SCHEMA"
}

# The tag of the push is already there, and is not compared with itself.
test_its_own_tag() {
  git -C "$VERSIONS" tag v2.0.0 new
  check_out_push v2.0.0
  accepts 'the tag of a version with the same file' 'as v1.10.0 has them' \
    in_push refs/tags/v2.0.0 bash "$SCHEMA"
  git -C "$VERSIONS" tag --delete v2.0.0 > "$work/schema/told"

  git -C "$VERSIONS" tag v2.0.0 changed
  check_out_push v2.0.0
  refuses 'the tag of a version with a file that changed' 'as v1.10.0 has them, found' \
    in_push refs/tags/v2.0.0 bash "$SCHEMA"
  git -C "$VERSIONS" tag --delete v2.0.0 > "$work/schema/told"
}

# A version brought a file that this branch does not have yet: for git, it is as if
# the branch had deleted it.
test_branch_behind() {
  git -C "$VERSIONS" tag v2.0.0 new
  check_out_push main
  refuses 'a branch without the file of a newer version' \
    $'as v2.0.0 has them, found\nD\tdrift_schemas/drift_schema_v2.json' \
    in_push refs/heads/main bash "$SCHEMA"
  refuses 'the same, telling to bring main' \
    'If this branch is behind v2.0.0, bring main into it.' \
    in_push refs/heads/main bash "$SCHEMA"
  check_out_push new
  accepts 'a branch with that file' 'as v2.0.0 has them' \
    in_push refs/heads/new bash "$SCHEMA"
  git -C "$VERSIONS" tag --delete v2.0.0 > "$work/schema/told"
}

# These are on a commit with another format: compared, they would be refused.
test_other_tags() {
  local tag
  for tag in v3 3.0.0 v3.0.0-beta; do
    git -C "$VERSIONS" tag "$tag" changed
  done
  check_out_push main
  accepts 'the tags that are not of a version' 'as v1.10.0 has them' \
    in_push refs/heads/main bash "$SCHEMA"
}

test_first_version() {
  local origin=$work/schema/first
  make_origin "$origin"
  commit_file "$origin" "$FIRST" 'the first format'
  checkout=$work/schema/first-checkout
  check_out_last "$origin" main "$checkout"
  accepts 'a project with no version' 'no other version' \
    in_push refs/heads/main bash "$SCHEMA"
  tag_version "$origin" v0.1.0 sample
  accepts 'the tag of the first version' 'no other version' \
    in_push refs/tags/v0.1.0 bash "$SCHEMA"
  accepts 'the push after the first version' 'as v0.1.0 has them' \
    in_push refs/heads/main bash "$SCHEMA"
}

test_what_it_cannot_read() {
  local programs=$work/schema/programs
  check_out_push main
  refuses 'a push with no ref' 'usage: bash tool/ci/published_schema.sh' \
    in_push '' bash "$SCHEMA"
  # From another folder, nothing would have changed.
  refuses 'a folder that is not the root of the project' \
    'expected files of v1.10.0 in drift_schemas/' \
    in_folder "$checkout/drift_schemas" env GITHUB_REF=refs/heads/main bash "$SCHEMA"

  # A git that loses the network between the two questions.
  mkdir "$programs"
  printf '#!/usr/bin/env bash\nif [ "$1" = fetch ]; then exit 128; fi\nexec "%s" "$@"\n' \
    "$(command -v git)" > "$programs/git"
  chmod +x "$programs/git"
  refuses 'a version that does not come' 'expected to bring v1.10.0' \
    in_push refs/heads/main env PATH="$programs:$PATH" bash "$SCHEMA"

  git -C "$checkout" remote set-url origin "$work/schema/nowhere"
  refuses 'an origin that does not answer' 'expected the tags of origin' \
    in_push refs/heads/main bash "$SCHEMA"
}

make_versions
test_formats
test_its_own_tag
test_branch_behind
test_other_tags
test_first_version
test_what_it_cannot_read
