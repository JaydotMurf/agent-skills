# Verification ledger

Tier 2 of the quality-test system: dated evidence from real, paid, or
hardware-dependent runs that the deterministic gate cannot produce. Each row records when a skill was last validated against its real
external dependency, what it cost, and what shape it returned. The per-`SKILL.md`
Verification standard holds the detail; this table is the at-a-glance index.

Status: `live` = validated against the real API/hardware; `static` = syntax,
schema, and no-key/arg behavior verified, live run still deferred.

## Paid API paths

| Skill | Status | Last validated | Cost | Evidence |
|---|---|---|---|---|
| current-info-search | live | 2026-07-01 | $0.00525 / query | Dated, sourced answer via Perplexity `/chat/completions`; fixed a broken `/v1/sonar` endpoint and added real cost output. |

## How to add a row

Run the skill against its real dependency, record cost and output shape in the
skill's Verification standard with the date, then add or update its row here.
Keep this table and the per-skill notes in sync.
