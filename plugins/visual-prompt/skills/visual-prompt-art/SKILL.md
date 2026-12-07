---
name: visual-prompt-art
description: This skill should be used when the user wants to "generate an artwork prompt", "poster prompt", "photography prompt", "key visual prompt", or explicitly invokes /visual-prompt-art — forcing the `art` profile of the visual-prompt orchestrator (artwork, posters, photography, illustration, key visuals). For interface mockups use visual-prompt-ui instead.
argument-hint: "<topic, e.g. cyberpunk samurai walking through neon Tokyo> [--count N]"
allowed-tools: Read, Glob, Write, Agent, Workflow
---

# Visual Prompt — `art` profile entry point

Force the **`art` profile** of the shared visual-prompt orchestrator.

## Topic

The topic is the text given with the invocation of this skill. If there is none, take the topic from the user's message that triggered this skill; if there is still no topic, ask one short question — what should the image be about? — and wait for the answer.

## Steps

Read the orchestrator and the `art` brief, then follow the orchestrator exactly:

1. Read `../visual-prompt/SKILL.md` (the orchestrator).
2. Read `../visual-prompt/references/subagent-brief-art.md`.
3. Run the orchestrator steps with the profile fixed to `art`:
   - Determine the count N (stated in the request, for example `--count 5`; otherwise 3) and the output language (the session's configured response language, otherwise the language of the user's request), and translate the header labels into it.
   - Reserve N file numbers in the current working directory.
   - Seed N contrasting `art`-profile directions (movement, essence, hidden reference, axis), using the `art` contrast axes.
   - Dispatch N subagents in parallel as the orchestrator's step 4 describes — each pasted the verbatim content of `subagent-brief-art.md` plus its seeded direction, the output language, the header labels, assigned file path, and the absolute path of `examples/example-art.txt`.
   - Report back with exactly N lines: `<path> — <axis>`.

Use N independent subagents unless the user approved the sequential fallback described in the orchestrator's step 4.
