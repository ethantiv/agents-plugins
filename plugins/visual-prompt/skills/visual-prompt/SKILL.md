---
name: visual-prompt
description: This skill should be used when the user asks to generate text-to-image prompts for AI image generators (Midjourney, DALL-E, Flux, Stable Diffusion, nano banana) — for artwork, posters, photography and key visuals, OR for artistic mockups of interfaces, websites, dashboards, landing pages and mobile screens. Also triggers on "design brief for AI", "image generation prompt", "UI mockup prompt", "interface concept", "website mockup prompt".
allowed-tools: Read, Glob, Write, Agent, Workflow
---

## Agent compatibility

For the independent directions, use Claude Code’s Workflow/Agent tools, Codex’s native `spawn_agent` and wait tools, or Copilot CLI’s `task` tool and its available completion/status mechanism. Start all of them before waiting for completion. The Workflow/Agent examples below apply only to Claude Code. If delegation is unavailable, ask whether to produce the directions sequentially and wait for the answer. Only with that agreement may the orchestrator write the prompts itself; never claim agents ran.

Use the host’s native tools: Claude Code tool names below describe capabilities, not requirements to call missing tools. Invoke this skill as `/visual-prompt:visual-prompt` in Claude Code, `$visual-prompt:visual-prompt` in Codex, or `/visual-prompt` in Copilot CLI (use its skill picker if names collide). Take arguments from the user’s message when `$ARGUMENTS` is unavailable. Resolve relative resource paths from this SKILL.md, never from the working directory. For optional helper skills, use the host’s skill tool when available, otherwise read the installed skill’s SKILL.md; continue without helpers that are not installed. Cross-plugin references use the invocation syntax of the current host.

# Visual Prompt — Orchestrator

Produces **N `.txt` files** (three by default, see Inputs), each holding one text-to-image prompt rooted in a different invented design philosophy. Two profiles available:

- **`art` profile** — artwork, posters, photography, key visuals, illustration, magazine spreads.
- **`ui` profile** — artistic mockups of interfaces (dashboards, landings, mobile screens, marketing sites, product UI). Same artistic register as `art`, applied to interface description.

Both profiles produce artistic prompts — the `ui` profile is **not** a wireframe spec. The output is a mockup-as-art-piece: an interface rendered as if photographed for a design publication or framed for a museum exhibit.

Explicit entry points (sibling skills in this plugin, slash-invocable):
- `visual-prompt-art` (`/visual-prompt-art <topic>`) → forces `art` profile.
- `visual-prompt-ui` (`/visual-prompt-ui <topic>`) → forces `ui` profile.
- Natural-language trigger → this orchestrator infers the profile (mentions of `dashboard`, `interface`, `landing page`, `mobile screen`, `website mockup`, `admin panel` → `ui`; otherwise `art`). If unsure, ask once before dispatching.

Normally N independent subagents, one per file, write the prompts in parallel. The only exception is the user-approved sequential fallback described above.

## Inputs

- **Topic given**: use it directly as the seed concept.
- **Topic missing**: ask one short question — what should the image be about? Wait for the answer.
- **Profile unclear**: ask which profile (`art` / `ui`).
- **Count**: N, the number of files. Take it from the request when the user states one (`--count 5`, `5 prompts`, `pięć wariantów`) and keep it out of the topic; otherwise N = 3. Never ask for it. The range is 1–9: for a larger number use 9 and say so in one line.

## Output language

The files come out in the language of the conversation, not in English by default. Determine it once, before dispatching: the response language configured for this session (for example a `Language:` instruction in `CLAUDE.md` or the user's settings) wins; if none is configured, use the language the user wrote the request in. Pass the result to every subagent as `Output language: <language>`.

The whole file is in that language: the header labels, their values and the prompt. Translate the four labels once, here, and pass them to every subagent as `Header labels: <label 1> | <label 2> | <label 3> | <label 4>`, so all files of one run carry identical labels. For English they are the labels of the example files (`TOPIC` or `INTERFACE`, `PHILOSOPHY`, `HIDDEN REFERENCE`, `AXIS`); for Polish use `TEMAT` (`INTERFEJS` in the `ui` profile), `FILOZOFIA`, `UKRYTE ODNIESIENIE`, `OŚ`.

## Orchestrator steps

### 1. Load the brief for the chosen profile

| Profile | Subagent brief | Example output |
|---|---|---|
| `art` | `../visual-prompt/references/subagent-brief-art.md` | `../visual-prompt/examples/example-art.txt` |
| `ui` | `../visual-prompt/references/subagent-brief-ui.md` | `../visual-prompt/examples/example-ui.txt` |

Read the corresponding brief once (Read tool). Paste it verbatim into each subagent call. Note the absolute path of the example file — each subagent gets that path as a format reference.

### 2. Reserve N file numbers

Filename pattern: `visual-prompt-<slug>-<n>.txt` (the profile is reflected inside the file, not in the name).

Glob the working directory for `visual-prompt-<slug>-*.txt`, then continue after the highest existing number:

```
slug    = topic lowercased, hyphenated, max 40 chars
n_start = highest existing <n> + 1   (1 when nothing matches)
numbers = n_start .. n_start + N - 1
```

Reserve all N numbers at once before dispatching — don't let two subagents race to the same numbers.

### 3. Seed N contrasting directions

For each direction define:

- **Movement name** — 1–2 words, freshly invented (`Brutalist Joy`, `Ledger Calm`, `Chromatic Silence`, `Lacquered Stillness`).
- **Philosophy essence** — 2–3 sentences capturing the movement's logic. The subagent expands this into a full mental model.
- **Hidden reference** — one line, a niche conceptual thread tied to the topic.
- **Axis label** — short label naming the visual register.

The N directions MUST differ from each other on multiple axes simultaneously. If two feel adjacent, replace one before dispatching.

### Contrast axes — `art` profile

| Axis | Poles |
|---|---|
| Medium | photographic / painterly / graphic poster |
| Density | maximal density / extreme negative space |
| Structure | architectural / organic / typographic |
| Color | monochromatic restraint / chromatic field / analog warmth |
| Scale | macro intimacy / monumental / diagrammatic distance |

### Contrast axes — `ui` profile

| Axis | Poles |
|---|---|
| Surface | data-dense admin / marketing landing / onboarding wizard / mobile feed / settings panel |
| Information density | dense data grid / sparse hero composition / mixed editorial |
| Tone | clinical restraint / warm editorial / brutalist editorial |
| Typography role | system-driven hierarchy / monospace gravitas / display-driven |
| Reference culture | Swiss-grid / Bloomberg-terminal / Memphis revival / Bauhaus-modernist / brutalist-web |

### Hidden reference — what it looks like in practice

The reference is felt by someone familiar with the source; everyone else sees a masterful composition. It is never named in the prompt.

`art` example, topic `cyberpunk samurai walking through neon Tokyo`:
- `Edo-period ukiyo-e sequencing`
- `Tokyo 1964 Olympic graphic system`
- `Hiroshi Sugimoto long-exposure stillness`

`ui` example, topic `operational dashboard for marine fleet`:
- `Bloomberg terminal monospace gravitas`
- `Swiss railway timetable typographic discipline`
- `1970s NASA mission-control panel layout`

Same topic, different cultural angle each time.

### 4. Dispatch N subagents in parallel

Use the host-specific delegation described in Agent compatibility — invoking this skill is the opt-in to run it. In Claude Code prefer the **Workflow tool**, then the `Agent` fallback below. N is the cap — one subagent per direction, and no extra agent to review, compare, or re-rank what they returned. The refinement checklist inside the brief is the quality gate; the orchestrator only reports paths.

Each subagent prompt contains:

1. The verbatim content of the profile-appropriate brief (`subagent-brief-art.md` or `subagent-brief-ui.md`).
2. The seeded direction (movement, essence, hidden reference, axis).
3. The user's topic.
4. The output language (`Output language: <language>`) and the translated header labels (`Header labels: ...`).
5. The assigned absolute file path: `<cwd>/visual-prompt-<slug>-<n>.txt`.
6. The absolute path of the profile example file (`example-art.txt` / `example-ui.txt`) — a format reference the subagent Reads before writing. The examples are English; they show the layout, not the language or the labels.

Each subagent writes exactly one file and replies with its absolute path.

Reference workflow script:

```javascript
export const meta = {
  name: 'visual-prompt-directions',
  description: 'One subagent per direction writes one text-to-image prompt file',
  phases: [{ title: 'Write' }],
}
// args: { brief, topic, language, labels, examplePath, directions: [{ movement, essence, reference, axis, path }] }
const paths = await parallel(args.directions.map(d => () =>
  agent(
    `${args.brief}\n\nTopic: ${args.topic}\nOutput language: ${args.language}\nHeader labels: ${args.labels}\nMovement name: ${d.movement}\nPhilosophy essence: ${d.essence}\nHidden reference: ${d.reference}\nAxis label: ${d.axis}\nFile path: ${d.path}\nFormat example (Read it before writing): ${args.examplePath}`,
    { label: `write:${d.axis}`, phase: 'Write' })))
return paths.filter(Boolean)
```

**Fallback (no Workflow tool):** in **one** assistant message, call the `Agent` tool N times with `subagent_type: "general-purpose"` — one call per direction, same prompt contents. Identical logic, same N-agent cap.

### 5. Report back

After all N return, send **one** chat message with exactly N lines, one per file:

```
<absolute path 1> — <axis label 1>
<absolute path 2> — <axis label 2>
...
```

No summary of the prompts. No usage hints. No offer to generate more.

## Common mistakes

- Writing the prompts yourself without approval for the sequential fallback.
- N flavours of the same idea instead of N genuinely contrasting directions.
- Mixing profiles inside one run — all directions stay on one profile.
- Using `art` axes for a `ui` topic or vice versa — each profile has its own contrast table.
- Skipping the number reservation, so two subagents collide on the same `-N` number.
- Waiting for one subagent before starting the others. Start all of them with the host’s native delegation tools before waiting.
- Forgetting to pass `Output language:` or `Header labels:` — the subagent then falls back to English, or the files mix English labels with values in another language.
- Asking how many files to generate, or treating the count as part of the topic. No count stated means three.
- Naming the hidden reference inside the seed text the subagent will read — it's a conceptual thread, not a label to mention.
- Summarising prompts in the report-back. One line per file, that's it.
- Treating the `ui` profile as a wireframe spec or a UX deliverable. It produces an artistic prompt that describes a mockup as an art piece — same 80–140 word artistic register as `art`.
