#!/usr/bin/env bash
# Runs one command of the checks and, if it fails, writes the end of its output
# into an annotation: reading the log needs a login, the annotation does not.
#
# Usage: bash tool/ci/report.sh "<title>" <command...>
# Ends with the exit code of the command.

set -u

readonly LIMIT=3500

title=$1
shift

log=$(mktemp)
trap 'rm -f "$log"' EXIT

"$@" 2>&1 | tee "$log"
code=${PIPESTATUS[0]}
if [ "$code" -eq 0 ]; then
  exit 0
fi

# Counts letters, not bytes: on Windows the shell starts without a language.
{ LC_ALL=C.UTF-8; } 2>/dev/null

# A letter takes up to four bytes, so this holds the last $LIMIT letters.
end=$(tail -c $((LIMIT * 4)) "$log")
if [ "${#end}" -gt "$LIMIT" ]; then
  end=${end: -LIMIT}
fi
if [ -z "$end" ]; then
  end="no output, exit code $code"
fi

# An annotation is a single line. The percent sign goes first: it starts the
# codes of the other two.
end=${end//'%'/%25}
end=${end//$'\r'/%0D}
end=${end//$'\n'/%0A}

# The output may have ended in the middle of a line.
printf '\n::error title=%s::%s\n' "$title" "$end"
exit "$code"
