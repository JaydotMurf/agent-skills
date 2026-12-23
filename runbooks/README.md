# Runbooks

A runbook chains existing skills into one repeatable outcome. A skill answers what an agent can do; a runbook answers what the system can reliably produce.

There are no runbooks at present. The seven that existed were retired in December 2026 together with the skills they called, and remain in git at [commit 48651bd](https://github.com/JaydotMurf/agent-skills/tree/48651bd15d5016b8a54b5237a1d136b58542dded/runbooks).

To add one, create `runbooks/<runbook-name>/RUNBOOK.md` from [`templates/RUNBOOK-TEMPLATE.md`](../templates/RUNBOOK-TEMPLATE.md). A runbook may only name skills already in the library, and must compose at least two.
