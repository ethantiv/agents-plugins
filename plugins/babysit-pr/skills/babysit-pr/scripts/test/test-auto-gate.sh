#!/usr/bin/env bash

set -uo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
gate="$script_dir/../auto-gate.sh"

fail=0
field() { printf '%s' "$1" | jq -r ".$2"; }
assert() {
  local label="$1" got="$2" want="$3"
  if [ "$got" = "$want" ]; then
    echo "ok   - $label"
  else
    echo "FAIL - $label: got '$got' want '$want'" >&2
    fail=1
  fi
}

clean_snapshot='{"status":"ok","number":42,"head_sha":"abc123","mergeStateStatus":"CLEAN","has_conflicts":false,"failing_checks":[],"pending_checks":[],"review_threads":[],"changes_requested":[],"unpushed_local_commits":false}'
variant() { printf '%s' "$clean_snapshot" | jq -c "$1"; }
gate_clean() { field "$(printf '%s' "$1" | bash "$gate")" clean; }

out="$(printf '%s' "$clean_snapshot" | bash "$gate")"
assert "clean" "$(field "$out" clean)" "true"
assert "clean sha is PR head" "$(field "$out" sha)" "abc123"

assert "blocked not clean" "$(gate_clean "$(variant '.mergeStateStatus="BLOCKED"')")" "false"

assert "open thread not clean" "$(gate_clean "$(variant '.review_threads=[{"thread_id":"x"}]')")" "false"

assert "pending check not clean" "$(gate_clean "$(variant '.pending_checks=[{"name":"ci"}]')")" "false"

assert "unpushed not clean" "$(gate_clean "$(variant '.unpushed_local_commits=true')")" "false"

printf '%s' "$(variant 'del(.head_sha)')" | bash "$gate" >/dev/null 2>&1
assert "missing head_sha fails" "$?" "1"

exit $fail
