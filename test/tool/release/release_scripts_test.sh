#!/usr/bin/env bash
# Proves the scripts that publish a version, in repositories and with programs
# made up for it: a mistake in them would show only on the day of a tag. All that
# it writes goes to a folder of its own, deleted at the end: no tag is ever made
# in a real repository.
#
# Usage: bash test/tool/release/release_scripts_test.sh
# Exit code: 0 when every case goes as expected, 1 otherwise.

set -euo pipefail

cd "$(dirname "$0")/../../.."
readonly ROOT=$PWD

work=$(mktemp -d)
trap 'rm -rf "${work:?}"' EXIT

. test/support/release/cases.sh
. test/support/release/sample_repository.sh

. test/tool/release/suites/ready_to_publish.sh
. test/tool/release/suites/release_notes.sh
. test/tool/release/suites/published_schema.sh
. test/tool/release/suites/mac_identifier.sh

tell_cases
