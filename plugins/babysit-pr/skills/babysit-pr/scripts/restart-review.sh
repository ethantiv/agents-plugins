#!/usr/bin/env bash

set -uo pipefail

command -v gh >/dev/null 2>&1 || { echo "restart-review: gh not found" >&2; exit 1; }

workflow="${1:-${BABYSIT_REVIEW_WORKFLOW:-claude-code-review.yml}}"
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")"
[ -n "$branch" ] || { echo "restart-review: not on a git branch" >&2; exit 1; }

latest="$(gh run list --workflow="$workflow" --branch="$branch" --limit 1 \
  --json databaseId -q '.[0].databaseId' 2>/dev/null || echo "")"
if [ -z "$latest" ]; then
  echo "restart-review: no '$workflow' run found for branch '$branch' — pass the" >&2
  echo "                review workflow name as an argument if it differs." >&2
  exit 0
fi

in_flight="$(gh run list --workflow="$workflow" --branch="$branch" --limit 20 \
  --json databaseId,status \
  -q '.[] | select(.status=="in_progress" or .status=="queued" or .status=="requested" or .status=="waiting") | .databaseId' \
  2>/dev/null || echo "")"

if [ -z "$in_flight" ]; then
  echo "restart-review: no in-progress '$workflow' run for '$branch'; nothing to restart"
  exit 0
fi

while IFS= read -r id; do
  [ -n "$id" ] || continue
  echo "restart-review: cancelling in-flight run $id"
  gh run cancel "$id" >/dev/null 2>&1 || true
done <<EOF
$in_flight
EOF

i=0
while [ "$i" -lt 30 ]; do
  st="$(gh run view "$latest" --json status -q .status 2>/dev/null || echo "")"
  [ "$st" = "completed" ] && break
  sleep 2
  i=$((i + 1))
done
if [ "$st" != "completed" ]; then
  echo "restart-review: run $latest still '${st:-unknown}' after ~60s; not rerunning" >&2
  exit 1
fi

echo "restart-review: rerunning review (run $latest, branch $branch)"
gh run rerun "$latest"
