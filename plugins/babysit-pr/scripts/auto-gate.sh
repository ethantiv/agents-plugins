#!/usr/bin/env bash

set -uo pipefail

command -v jq >/dev/null 2>&1 || { echo "auto-gate: jq not found" >&2; exit 1; }

snapshot="$(cat)"
[ -n "$snapshot" ] || { echo "auto-gate: empty snapshot on stdin" >&2; exit 1; }

number="$(printf '%s' "$snapshot" | jq -r '.number // empty' 2>/dev/null)"
[ -n "$number" ] || { echo "auto-gate: snapshot has no PR number" >&2; exit 1; }

head_sha="$(printf '%s' "$snapshot" | jq -r '.head_sha // empty' 2>/dev/null)"
[ -n "$head_sha" ] || { echo "auto-gate: snapshot has no head_sha" >&2; exit 1; }

clean="$(printf '%s' "$snapshot" | jq -r '
  (.status == "ok")
  and (.mergeStateStatus == "CLEAN")
  and (.has_conflicts == false)
  and ((.failing_checks // []) | length == 0)
  and ((.pending_checks // []) | length == 0)
  and ((.review_threads // []) | length == 0)
  and ((.changes_requested // []) | length == 0)
  and (.unpushed_local_commits == false)
' 2>/dev/null)"
[ "$clean" = "true" ] || clean="false"

jq -n --argjson clean "$clean" --arg sha "$head_sha" '{clean:$clean, sha:$sha}'
