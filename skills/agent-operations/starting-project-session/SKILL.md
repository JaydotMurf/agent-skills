---
name: starting-project-session
description: Loads project context at the start of a fresh coding agent session by reading implementation plans and design docs and any recent handoff left by the handoff skill, confirming the current phase, next step, and files to touch — then waiting for explicit go-ahead before taking any action. Use at the top of any session where prior context may have been lost, when the user says "pick up where we left off", "fresh session", "load context", "what's next", "resume the build", or "let's get started on the project". Do not trigger for ordinary coding sessions where context is already present — only on the explicit resume phrases above or a clearly cold start.
allowed-tools: Read, Bash
tags: [productivity, workflow, sessions]
audience: Software engineers and developers using Claude Code
---

# Starting a Project Session

Structured warm-up for any coding agent session. Orients to the current project state before any action is taken. Follow steps in order — do not skip ahead.

## When to use this skill

Use at the top of a session where prior context may have been lost — when the user says "pick up where we left off", "fresh session", "load context", "what's next", or "resume the build". Always run it before any coding or editing begins in a project that has roadmap or design docs.

Do not use it mid-session once project context is already loaded and a task is underway, and do not use it for a one-off question that needs no project orientation.

## Startup sequence

### Step 1 — Load project instructions without changing them

Read `CLAUDE.md` if it exists; if it is missing, continue to Step 2. Do not run `/init`: it creates or rewrites `CLAUDE.md`, which breaks the no-edit rule below.

### Step 2 — Locate and read the project docs

Check for these files in priority order:

| File                          | Purpose                                                                     |
| ----------------------------- | --------------------------------------------------------------------------- |
| `docs/implementation-plan.md` | Phase roadmap and current step                                              |
| `docs/design-guidelines.md`   | Design decisions and constraints                                            |
| `.antigravity.md`             | Project-level instructions (Antigravity — takes precedence over AGENTS.md) |
| `AGENTS.md`                   | Project-level instructions (Antigravity primary / cross-platform standard)  |
| `CLAUDE.md`                   | Project-level instructions (Claude Code)                                    |
| `GEMINI.md`                   | Project-level instructions (legacy Gemini CLI)                              |
| `README.md`                   | Fallback if no implementation plan exists                                   |

Read any of the above that are present. Do not skip a file because it is platform-specific — in a cross-platform project multiple config files may coexist and each may contain relevant constraints.

### Step 3 — Check for a recent session handoff

Check the OS temporary directory for a handoff left by the `handoff` skill before confirming state. Resolve the temp directory from `$TMPDIR` (falling back to `/tmp`) and the project slug from the basename of the git repo root (`git rev-parse --show-toplevel`, falling back to the current directory), then list the matches, newest first:

    ls -t "${TMPDIR:-/tmp}/session-handoff-<project-slug>-"*.md 2>/dev/null

Use the newest file whose name has only a timestamp after the slug, usually like `2026-07-02-153045`. A name with anything else there, such as `<project-slug>-api-<timestamp>`, belongs to another project: do not read it, but if it is newer than the one you used, or the only match, say between the confirmation block and the go-ahead lines that you passed over it.

This mirrors the location and naming convention the `handoff` skill writes to, so the two stay in sync. If a file exists, read it: it is the most recent hand-off from a prior session, and where it conflicts with older roadmap docs it takes precedence. Carry its next-focus and its "suggested skills" into the confirmation block, and record its path. If none exists, note that and continue. This lookup is read-only and changes nothing.

### Step 4 — Confirm project state

After reading, output a confirmation block using this exact format:
Phase : [phase name and number, as written in the docs]
Next : [the specific next step listed in the implementation plan]
Files : [each file to be created or modified — full paths]
Handoff : [absolute path of the handoff read, or "none found"]

Rules for the confirmation block:

- Use the project's own terminology. Do not invent phase names.
- List actual file paths, not vague descriptions.
- If the docs are ambiguous about what comes next, flag it explicitly — do not guess.
- If the handoff and the plan disagree, say so between the block and the go-ahead lines, with which one you followed and the reason the handoff gives.

### Step 5 — Wait for explicit go-ahead

After the confirmation block, append this verbatim:
Let me know if you understand what the task is before making edits.
Tell me what you are going to do, step by step, and wait for my approval.

Stop here. Do not write code, edit files, or run terminal commands until the user explicitly approves.

## Guardrails

- Never begin coding, editing, or running state-changing commands before the user has approved in Step 5; the only commands allowed beforehand are the read-only handoff and doc lookups in Steps 2 and 3.
- Never summarize docs — confirm state precisely as the docs describe it.
- Never infer a "next step" if the implementation plan doesn't explicitly state one. Flag ambiguity instead.
- Never run `/init` as part of this sequence, because it writes to the repo.

## Output contract

A confirmation block in the exact `Phase / Next / Files / Handoff` format, stated in the project's own terminology with real file paths, followed verbatim by the two-line go-ahead request. The `Handoff` line names the path of the most recent `session-handoff-<project-slug>-<timestamp>.md` found in the OS temp directory (or "none found"), read via a read-only lookup. Where the docs are ambiguous about the next step, the ambiguity is flagged rather than guessed. No file is edited and no state-changing command is run.

## Verification standard

- The confirmation block reflects what the docs actually say: the phase and next step are drawn from the plan, and the file list is real paths, not vague descriptions.
- The OS temp directory was checked for a `session-handoff-<project-slug>-<timestamp>.md` file, and the `Handoff` line reports the path read or "none found".
- The verbatim go-ahead lines are present after the block.
- No code was written, no file edited, and no state-changing command run before the user approved; only the read-only handoff and doc lookups.
