# agent-skills

[![CI](https://github.com/JaydotMurf/agent-skills/actions/workflows/ci.yml/badge.svg)](https://github.com/JaydotMurf/agent-skills/actions/workflows/ci.yml)
[![View on GitHub](https://img.shields.io/badge/GitHub-JaydotMurf%2Fagent--skills-blue?logo=github)](https://github.com/JaydotMurf/agent-skills)

A small, personal, open library of reusable agent skills. Each skill is a single markdown file that any harness reading the `SKILL.md` convention can load and run — Claude Code, Codex, Gemini Antigravity, and others.

## Why this exists

This is my working arsenal of agentic procedures: the tasks I repeat as a senior engineer and want an agent to perform the same way every time, across projects and tools. It builds on the Open Skills framework and its conventions for how a skill file and a runbook should be structured, so each procedure is explicit, inspectable, and portable rather than trapped in one machine's system prompt.

Most agent setups keep their knowledge in one sprawling system prompt that gets re-explained every session and rewritten for every tool. This library captures that knowledge as small, verifiable procedures instead. A prompt is something you say once; a skill is something your agent knows how to do from now on. The repo is public because the procedures are general, and sharing them costs nothing.

## Which skill, when

15 skills in five categories. A skill marked "type it" runs only when you enter its slash command; the others also start when your request matches their description.

```mermaid
flowchart TD
    start{How big is the work?} -->|Too big for one session| wayfinder["/wayfinder<br/>map of decision tickets"]
    start -->|Fits one session, plan still open| grill["/grill-with-docs in a repo<br/>grilling anywhere else"]
    start -->|Small and clear| build
    wayfinder --> prd
    grill --> unsure{Only running code<br/>can settle it?}
    unsure -->|Yes| proto["/prototype<br/>throwaway build"]
    unsure -->|No| prd
    proto --> prd["/to-prd<br/>written spec"]
    prd --> issues["/to-issues<br/>small vertical slices"]
    issues --> build["tdd<br/>tests first, then code"]
    build -->|Something breaks| bugs["diagnosing-bugs<br/>reproduce, then fix"]
    bugs --> build
    build --> review["/simplify, then /code-review<br/>built into Claude Code"]
```

In a cloud session or project thread, install the [build-kit plugin](INSTALLATION.md#cloud-sessions-the-build-kit-plugin) and type `/build-kit:to-prd` instead of `/to-prd`.

Skip any box that adds nothing. A one-line fix needs no spec, and most features need only `/grill-with-docs` and `tdd`.

### Plan

| Use this | When | You get | Starts by |
|---|---|---|---|
| [setup-skills](skills/software-engineering/setup-skills/) | Once per repo, before the planning skills | Issue tracker, labels, and doc layout recorded for the agent | Type it |
| [wayfinder](skills/software-engineering/wayfinder/) | The work is too big to plan in one session | A shared map of decision tickets, resolved one at a time | Type it |
| [grilling](skills/research-and-thinking/grilling/) | A plan needs stress-testing and there is no repo to update | An interview that ends with the open decisions settled | Asking or typing |
| [grill-with-docs](skills/research-and-thinking/grill-with-docs/) | The same, inside a repo | The interview, plus an updated glossary and decision records | Type it |
| [prototype](skills/software-engineering/prototype/) | A question needs running code to answer | A throwaway app or several UI variations | Type it |
| [to-prd](skills/software-engineering/to-prd/) | The conversation has settled what to build | A spec published to the issue tracker | Type it |
| [to-issues](skills/software-engineering/to-issues/) | The spec needs splitting into work | Independent issues, each a thin working slice | Type it |

### Build and fix

| Use this | When | You get | Starts by |
|---|---|---|---|
| [tdd](skills/testing-and-quality/tdd/) | Building a feature or fix test-first | A failing test, then the code that passes it | Asking or typing |
| [diagnosing-bugs](skills/testing-and-quality/diagnosing-bugs/) | Something is broken, failing, or slow and the cause is unclear | A reproduction, a confirmed cause, and a fix | Asking or typing |
| [codebase-design](skills/software-engineering/codebase-design/) | A module is hard to test, change, or name | A simpler interface and a better boundary | Asking or typing |
| [domain-modeling](skills/software-engineering/domain-modeling/) | The team or the code uses one word for two things | A glossary in `CONTEXT.md` and decision records | Asking or typing |

### Any time

| Use this | When | You get | Starts by |
|---|---|---|---|
| [starting-project-session](skills/agent-operations/starting-project-session/) | Picking a project back up in a fresh session | Current phase, next step, and files, then a wait for go-ahead | Asking or typing |
| [handoff](skills/agent-operations/handoff/) | A session is full or the work moves to another one | A summary the next session finds and reads | Type it |
| [current-info-search](skills/core-infrastructure/current-info-search/) | The answer may have changed recently | A dated answer with sources; needs a Perplexity key | Asking or typing |
| [attack-surface](skills/testing-and-quality/attack-surface/) | A system, vendor, or credential store is added or changed | A current inventory of what is exposed | Asking or typing |

### Pairs that are easy to confuse

- `grilling` only interviews; `grill-with-docs` runs the same interview and writes the results into the repo.
- `wayfinder` settles decisions before a spec exists; `to-issues` splits a finished spec into work.
- `diagnosing-bugs` finds an unknown cause; `tdd` builds once you know what the code should do.
- `handoff` writes the summary at the end of a session; `starting-project-session` reads it at the start of the next.

## Structure

| Category | What it holds |
|---|---|
| [software-engineering](skills/software-engineering/) | Architecture, domain modeling, prototyping, and the planning-to-issues flow. |
| [testing-and-quality](skills/testing-and-quality/) | Test-first development, bug diagnosis, and the attack-surface inventory. |
| [research-and-thinking](skills/research-and-thinking/) | Interviews that stress-test a plan. |
| [agent-operations](skills/agent-operations/) | Starting a session and handing one over. |
| [core-infrastructure](skills/core-infrastructure/) | Live search that other skills can call. |

A runbook chains several skills toward one outcome. There are none at present; the [convention](runbooks/) and [template](templates/RUNBOOK-TEMPLATE.md) remain for when one is needed. Build prompts for generated skills live under [`meta-prompts/`](meta-prompts/).

## Retired skills

The library was cut from 58 top-level skills to 15 in December 2026, because a small set that gets used is easier to know and maintain than a large one. The seven runbooks were retired with them. Everything removed is still in git at [commit 48651bd](https://github.com/JaydotMurf/agent-skills/tree/48651bd15d5016b8a54b5237a1d136b58542dded). To bring one back:

```bash
git checkout 48651bd -- skills/<category>/<skill-name>
bash scripts/gen-index.sh --write
```

## Built to be trusted

Three properties keep the library auditable rather than a black box:

- Every skill states its proof standard up front, so "done" means evidence exists rather than confident language.
- Skills never store secrets; each reads its API key from `~/.config/agent-skills/.env` at runtime, with only the [`.env.example`](.env.example) contract committed.
- A deterministic CI gate checks every skill, and a [verification ledger](docs/verification-ledger.md) records dated live runs of the API-backed one; see [CONTRIBUTING.md](CONTRIBUTING.md).

## Install

See [INSTALLATION.md](INSTALLATION.md) for install methods: a bulk installer (`scripts/install.sh`) that puts every skill where Claude Code finds them, plus manual global, project-level, and auto-invoke-on-session-start options.

## Who this is for

- Anyone who wants a version-controlled way to give their agents repeatable procedures instead of re-explaining a setup every session.
- Engineers working across several AI tools and data-heavy workflows — transfer, extraction, and transformation pipelines — who want their agent procedures captured, inspectable, and portable.
- Anyone who finds a skill here useful: everything is open and copies into any harness.

## Contributing

Contributions are welcome. A skill should be self-contained and general — no classified content, no org-specific tooling — so it works for anyone who installs it. See [CONTRIBUTING.md](CONTRIBUTING.md) for the full process and the required skill structure.

---

Built by [JaydotMurf](https://github.com/JaydotMurf).
