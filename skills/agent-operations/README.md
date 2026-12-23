# Agent Operations

Skills for starting an agent session with the right context and handing it over without losing any.

- [starting-project-session](starting-project-session/SKILL.md): load project context at session start, confirm phase, next step, and files, then wait for go-ahead. (original)
- [handoff](handoff/SKILL.md): compact the current conversation into a document the next session can pick up. (mattpocock)

The two are a pair: `handoff` writes to the location and filename pattern that `starting-project-session` searches.
