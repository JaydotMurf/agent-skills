# Meta-prompts

The build prompts behind skills in this library that were generated from one. Running a build prompt against an agent, then packaging the result to this repo's authoring standard, produces the skill.

The layout mirrors `skills/`: `meta-prompts/<category>/<skill-name>.md`. Only [current-info-search](core-infrastructure/current-info-search.md) has one at present; the other skills were written directly or adopted from an upstream library.

Keeping the build prompt lets a skill be regenerated or improved later without reconstructing the original intent.
