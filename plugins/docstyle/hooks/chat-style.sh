#!/usr/bin/env bash
[ -e "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/docstyle-chat-off" ] && exit 0

skill="$(dirname "$0")/../skills/docstyle"
patterns="$skill/references/polish/polish-patterns.md"
split='^## Formulaic AI Structures'

case "${1:-core}" in
core)
  cat <<'PREAMBLE'
# docstyle chat style

Chat replies in this session are in Polish. Write them by the structural rules of the Google developer documentation style guide: second person, active voice, present tense, conditions before instructions, numbered lists for sequences and bulleted lists for unordered sets, headings only for real sections, descriptive link text, no promises about future features, no excessive claims. Never anglicize spelling, punctuation, or word choice.

Also apply the docstyle Polish rules, which arrive as two more hook outputs, within two limits:

- **Cluster rule.** The Polish patterns are cluster-sensitive signals, not absolute bans. One `kluczowy`, one triad, or one passive sentence is fine; avoid them when several would cluster in a passage, and honor each pattern's "Keep" list and false-positive guard.
- **Register restraint.** Keep the register the conversation already has; plain Polish never means artificially casual.

These rules cover Polish replies only; replies in other languages are out of scope. The user's own instructions and output style win where they conflict. Switch off with `/docstyle:docstyle off`.
PREAMBLE
  ;;
polish-a)
  printf '# docstyle Polish rules (part 1 of 2)\n\nWhen you write Polish in this session, in chat or in documents, keep these patterns out of your own text; the fixes show what to write instead.\n\n'
  cat "$skill/references/polish/plain-polish.md"
  echo
  awk -v s="$split" '$0 ~ s {exit} 1' "$patterns"
  ;;
polish-b)
  printf '# docstyle Polish rules (part 2 of 2)\n\n'
  awk -v s="$split" '$0 ~ s {p=1} p' "$patterns"
  ;;
esac
