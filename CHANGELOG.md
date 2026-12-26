# Changelog

All notable changes to this project are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

---

## [Unreleased]

### Added

- `build-kit`, a plugin holding the 11 plan and build skills, so cloud sessions and project threads can load them (see INSTALLATION.md).
- `setup-skills` now records `gh api` forms for GitHub issues, because cloud sessions refuse `gh issue`.
- A test that every skill the plugin lists exists.

### Fixed

- `starting-project-session` no longer tells the agent to run `/init`, which can create or rewrite `CLAUDE.md` before the user has approved any edit.
- `starting-project-session` no longer mistakes the handoff of a similarly named project, such as `app-api` for `app`, for its own.

### Changed

- `starting-project-session` now says when the handoff and the plan disagree, which one it followed, and why.
- `handoff` now starts the document with the date and time, tells the next agent to check current state before acting on it, and marks unchecked claims as unverified.

---

## [2.0.0] — 2026-12-23

### Removed

- 43 of 58 top-level skills, and the video, web-publishing, and writing categories.
- All 7 runbooks, whose steps depended on retired skills.
- The Tier 2 evals under `tests/evals/`, because every case targeted a retired skill or runbook.
- Provider keys in `.env.example` that no remaining skill reads.

Everything removed is still in git at commit `48651bd`.

### Added

- A README guide to which skill to use when, with a flow diagram.
- `scripts/install.sh` now removes links to skills that have left the library.
- Installer tests in `scripts/test.sh`.

### Changed

- References in `setup-skills`, `grill-with-docs`, and `diagnosing-bugs` now point to skills that remain.
- `setup-skills` no longer asks whether external pull requests are a triage surface, because only the retired `triage` skill read the answer.

---

## [1.1.0] — 2026-06-01

### Changed

- Renamed meta-prompt-composer to prompt-builder for clarity with a
  non-technical audience.
- Implemented progressive disclosure in prompt-builder: extracted inline
  example from SKILL.md into references/examples.md. SKILL.md now
  references the file rather than embedding the content.

---

## [1.0.0] — 2026-05-17

### Added

- `starting-project-session` skill: structured session warm-up that loads project context, reads implementation plans and design docs, confirms the current phase and next step, and waits for explicit go-ahead before any action is taken.
- `meta-prompt-composer` skill: turns raw notes and constraints into a structured, reusable prompt with Role, Instructions, Output format, and Guardrails sections — no prompt engineering background required.
- `session-handoff` skill stub: placeholder for a coming-soon end-of-session routine that captures decisions, open loops, and next steps so they survive context resets.
- `templates/SKILL-TEMPLATE.md`: commented template for contributors building new skills, covering all required frontmatter and sections.
- `INSTALLATION.md`: three install methods — global, project-level, and auto-invoke on session start.
- `CONTRIBUTING.md`: submission process, required skill structure, and acceptance criteria.
- `CODE_OF_CONDUCT.md`: Contributor Covenant 2.1.
