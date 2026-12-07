---
name: refine
description: >-
  This skill should be used when the user wants a raw, chaotic, stream-of-consciousness prompt cleaned up before it is executed: filler words, false starts, typos, self-corrections, contradictions, and scattered ideas rewritten into a clear, structured prompt that keeps every real requirement. Shows the refined prompt and asks the user to accept it (then carries it out), revise it with notes, copy it to the clipboard, or reject it. Triggers: "popraw ten prompt", "uporządkuj prompt", "wyczyść mój prompt", "zrób z tego porządny prompt", "refine this prompt", "clean up my prompt", "tidy this prompt", "/refine".
argument-hint: "<raw, unpolished prompt>"
---

# refine — clean up a messy prompt, then confirm before acting

Take the raw prompt from the user's request (the text after the invocation or the message that triggered this skill). If there is no prompt text at all, ask in one sentence for the prompt and stop.

## Step 1 — refine

Rewrite the raw prompt into a clear, well-structured prompt that faithfully preserves the user's intent. Follow these rules:

- Preserve the original meaning and EVERY genuine requirement, constraint, and detail. Do not add new requirements and do not drop real ones.
- Resolve contradictions and self-corrections in favor of the user's LATEST stated intent (later statements override earlier ones).
- Remove filler ("um", "uh", "er", "like", "you know"; in Polish "yyy", "no", "jakby", "wiesz", "w sumie"), false starts, and redundant repetition.
- Fix typos, grammar, punctuation, and inconsistent terminology.
- Group related points together; use short paragraphs or bullet lists only where they improve clarity.
- Keep the user's voice and level of technical detail. Do not make it more formal or verbose than the original.
- Write the refined prompt in the language of the raw prompt; keep mixed-language technical terms as the user wrote them.
- Do NOT answer, solve, or act on the prompt in this step. Do NOT expand the scope, invent details, or add suggestions. Only clean up what is already there.
- Preserve code, file paths, commands, URLs, and identifiers verbatim.

Example:

- Input: "ok so i want to uh add a login page, actually make it a login AND signup page, use react, oh and it should you know validate the email, wait no just the password for now, min 8 chars"
- Output: Add a combined login and signup page built with React. For now, validate only the password (minimum 8 characters).

## Step 2 — show and ask

Print the refined prompt as plain text, with no blockquote (`>`), code fence, tags, preamble, or commentary. Then ask one closed question in the conversation language using the current harness's interactive question tool (`AskUserQuestion` in Claude Code, `ask_question` in Antigravity, or a plain numbered list if no interactive question tool is available) with exactly these four options (translate the labels and descriptions to the user's language):

1. **Accept** — run this prompt now.
2. **Revise** — give notes and get a new version.
3. **Copy prompt** — output only the refined prompt ready to copy, run nothing (in Claude Code, `/copy` copies the last response).
4. **Reject** — drop it, do nothing.

## Step 3 — act on the choice

- **Accept** → treat the refined prompt as the user's new request and carry it out now, exactly as if the user had typed it. The refinement rules no longer apply; work normally.
- **Revise** → ask in one sentence what to change and wait. Apply the notes to the current refined prompt (the notes override it where they conflict, under the same rules as Step 1), then repeat Step 2. Loop until the user accepts or rejects.
- **Copy prompt** → run no tools. Reply with the refined prompt exactly as shown and nothing else (no preamble, confirmation, fence, or blockquote), and stop so the user can copy the response cleanly (in Claude Code, `/copy` copies it directly, including inside containers and over SSH). Do not act on the raw or the refined prompt.
- **Reject** → reply with one short line confirming nothing was done, and stop. Do not act on the raw or the refined prompt.
- **Any other free-text answer** → treat it as revision notes (the **Revise** path).
