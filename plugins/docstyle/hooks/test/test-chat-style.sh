#!/usr/bin/env bash
set -euo pipefail
hook="$(dirname "$0")/../chat-style.sh"
refs="$(dirname "$0")/../../skills/docstyle/references/polish"
export CLAUDE_CONFIG_DIR="$(mktemp -d)"
trap 'rm -rf "$CLAUDE_CONFIG_DIR"' EXIT

out="$(bash "$hook")"
grep -q "docstyle chat style" <<<"$out" || { echo "FAIL: preamble missing"; exit 1; }
grep -q "second person" <<<"$out" || { echo "FAIL: structural rules missing"; exit 1; }
grep -q "Cluster rule" <<<"$out" || { echo "FAIL: cluster rule missing"; exit 1; }
grep -q "^## " <<<"$out" && { echo "FAIL: leaked a section heading"; exit 1; }

a="$(bash "$hook" polish-a)"; b="$(bash "$hook" polish-b)"
for part in "$out" "$a" "$b"; do
  [ "$(wc -m <<<"$part")" -le 10000 ] || { echo "FAIL: a part exceeds 10,000 characters"; exit 1; }
done
missing="$(cat "$refs/polish-patterns.md" "$refs/plain-polish.md" | grep -vxFf <(printf '%s\n%s\n' "$a" "$b") || true)"
[ -z "$missing" ] || { echo "FAIL: Polish reference lines missing from the hook output:"; echo "$missing"; exit 1; }

touch "$CLAUDE_CONFIG_DIR/docstyle-chat-off"
for part in core polish-a polish-b; do
  [ -z "$(bash "$hook" "$part")" ] || { echo "FAIL: output from $part while switched off"; exit 1; }
done
echo "ok"
