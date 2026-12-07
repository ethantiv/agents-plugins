#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

err() {
  echo "FAIL - $*" >&2
  fail=1
}

ok() {
  echo "ok   - $*"
}

# 1. Check SKILL.md files for Claude-only placeholders
while IFS= read -r skill_file; do
  rel="${skill_file#"$repo_root"/}"
  # shellcheck disable=SC2016
  if grep -nE '\$ARGUMENTS|\$\{CLAUDE_PLUGIN_ROOT\}' "$skill_file" >/dev/null; then
    err "$rel contains Claude-only placeholder (\$ARGUMENTS or \${CLAUDE_PLUGIN_ROOT})"
  else
    ok "portability: $rel"
  fi
done < <(find "$repo_root/plugins" -path '*/skills/*/SKILL.md' | sort)

# 2. Check relative markdown links and marketplace <-> plugin.json sync
python3 - "$repo_root" <<'PY' || fail=1
import json
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
errors = []

for skill in sorted(root.glob("plugins/*/skills/*/SKILL.md")):
    text = skill.read_text(encoding="utf-8")
    for match in re.finditer(r"\[[^\]]+\]\(([^)]+)\)", text):
        target = match.group(1).split("#", 1)[0].strip()
        if not target or "://" in target or target.startswith(("mailto:", "/")):
            continue
        if not (skill.parent / target).exists():
            errors.append(f"{skill.relative_to(root)}: broken link '{target}'")

marketplace_path = root / ".claude-plugin/marketplace.json"
marketplace = json.loads(marketplace_path.read_text(encoding="utf-8"))
listed = {entry["name"]: entry for entry in marketplace.get("plugins", [])}
found = {}

for plugin_json in sorted(root.glob("plugins/*/.claude-plugin/plugin.json")):
    data = json.loads(plugin_json.read_text(encoding="utf-8"))
    name = data["name"]
    found[name] = data
    if name not in listed:
        errors.append(f"marketplace.json is missing plugin '{name}'")
        continue
    if listed[name].get("description") != data.get("description"):
        errors.append(f"description mismatch between marketplace.json and {plugin_json.relative_to(root)}")
    expected_source = f"./plugins/{plugin_json.parent.parent.name}"
    if listed[name].get("source") != expected_source:
        errors.append(f"source mismatch for '{name}': got {listed[name].get('source')!r}, want {expected_source!r}")

for extra in sorted(set(listed) - set(found)):
    errors.append(f"marketplace.json lists unknown plugin '{extra}'")

if errors:
    for item in errors:
        print(f"FAIL - {item}", file=sys.stderr)
    sys.exit(1)
print("ok   - markdown links and marketplace manifest sync")
PY

# 3. Run executable tests
for test_script in "$repo_root"/plugins/*/skills/*/scripts/test/test-*.sh; do
  if [ -f "$test_script" ]; then
    echo "run  - ${test_script#"$repo_root"/}"
    bash "$test_script" || fail=1
  fi
done

exit "$fail"
