---
name: visual-prompt-ui
description: >-
  This skill should be used when the user wants to "generate a UI mockup prompt", "dashboard mockup prompt", "landing page prompt", "mobile screen prompt", "website mockup prompt", or explicitly invokes /visual-prompt-ui — forcing the `ui` profile of the visual-prompt orchestrator (artistic interface mockups: dashboards, landings, mobile screens, marketing sites, product UI). For artwork, posters or photography use visual-prompt-art instead.
argument-hint: "<interface description, e.g. operational dashboard for marine fleet monitoring> [--count N]"
allowed-tools: Read, Glob, Write, Agent, Workflow
---

# Visual Prompt — `ui` profile entry point

Force the **`ui` profile** of the shared visual-prompt orchestrator.

## Interface description

The interface description is the text given with the invocation of this skill. If there is none, take the description from the user's message that triggered this skill; if there is still none, ask one short question — what interface should the mockup show? — and wait for the answer.

## Steps

Read the orchestrator and the `ui` brief, then follow the orchestrator exactly:

1. Read `../visual-prompt/SKILL.md` (the orchestrator).
2. Read `../visual-prompt/references/subagent-brief-ui.md`.
3. Run the orchestrator steps with the profile fixed to `ui`:
   - Determine the count N (stated in the request, for example `--count 5`; otherwise 3) and the output language (the session's configured response language, otherwise the language of the user's request), and translate the header labels into it.
   - Reserve N file numbers in the current working directory.
   - Seed N contrasting `ui`-profile directions (movement, essence, hidden reference, axis), using the `ui` contrast axes.
   - Dispatch N subagents in parallel as the orchestrator's step 4 describes — each pasted the verbatim content of `subagent-brief-ui.md` plus its seeded direction, the output language, the header labels, assigned file path, and the absolute path of `examples/example-ui.txt`.
   - Report back with exactly N lines: `<path> — <axis>`.

The deliverable is an artistic prompt for a text-to-image generator describing a **mockup-as-art-piece** — not a wireframe spec, not a flat product screenshot, not a UX deliverable.

Use N independent subagents unless the user approved the sequential fallback described in the orchestrator's step 4.
