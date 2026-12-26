#!/usr/bin/env bash
# test.sh: Tier 1 of the quality-test system — deterministic, offline behavioral
# tests for every script-bearing skill. No API keys, no network, no spend, so it
# runs on the same CI gate as scripts/check.sh.
#
# What it covers:
#   - the installer links every skill and clears links to retired ones
#   - "clean no-key failure": key-guarded scripts exit non-zero with a helpful
#     message when no key is present (run in a scrubbed env)
#   - the build-kit plugin lists only skills that exist
#   - "usage / arg validation": scripts reject missing or malformed arguments
#     before doing any real work
#
# Usage: scripts/test.sh        (exit 0 = all green)

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

pass=0; fail=0
green() { printf '  ok   %s\n' "$1"; pass=$((pass+1)); }
red()   { printf '  FAIL %s\n' "$1"; [[ -n "${2:-}" ]] && printf '       %s\n' "$2"; fail=$((fail+1)); }

# run a command in a scrubbed env (no leaked API keys); capture combined output.
# usage: run_scrubbed ENVFILE -- cmd args...   -> sets $RC and $OUT
run_scrubbed() {
  local envfile="$1"; shift; [[ "$1" == "--" ]] && shift
  OUT="$(env -i PATH="$PATH" HOME="$HOME" AGENT_SKILLS_ENV="$envfile" "$@" 2>&1)"
  RC=$?
}

# assert a command fails (non-zero) and its output contains a substring.
expect_fail_contains() { # label envfile substr -- cmd...
  local label="$1" envfile="$2" substr="$3"; shift 3; [[ "$1" == "--" ]] && shift
  run_scrubbed "$envfile" -- "$@"
  if [[ $RC -ne 0 && "$OUT" == *"$substr"* ]]; then green "$label"
  else red "$label" "rc=$RC, wanted non-zero and output containing: $substr"; fi
}

# a dummy env file so arg-validation paths run without a real key (and never
# reach the network, because we deliberately pass invalid/missing arguments).
DUMMY_ENV="$(mktemp)"
cat > "$DUMMY_ENV" <<'EOF'
PERPLEXITY_API_KEY=dummy
EOF
TMP_ROOT=""
trap 'rm -f "$DUMMY_ENV"; [[ -n "$TMP_ROOT" ]] && rm -rf "$TMP_ROOT"' EXIT

echo "== clean no-key failure (scrubbed env, /dev/null env file) =="
expect_fail_contains "current-info-search no key"   /dev/null "no API key" -- bash skills/core-infrastructure/current-info-search/search.sh "q"

echo "== usage / arg validation (dummy key present, no network reached) =="
expect_fail_contains "search usage (no question)"   "$DUMMY_ENV" "usage"   -- bash skills/core-infrastructure/current-info-search/search.sh

echo "== installer (temporary directory) =="
# install.sh must link every skill, clear a stale link into this repo, and leave
# a broken link that points somewhere else alone. The path holds an apostrophe
# and a command substitution, which the installer must treat as plain text.
TMP_ROOT="$(mktemp -d)"
TMP_PROJECT="$TMP_ROOT/it's \$(touch injected)"
mkdir -p "$TMP_PROJECT/.claude/skills"
ln -s "$REPO_ROOT/skills/retired-category/retired-skill" "$TMP_PROJECT/.claude/skills/retired-skill"
# git leaves a retired folder behind when it holds ignored files such as __pycache__
FAKE_REPO="$TMP_ROOT/repo"
mkdir -p "$FAKE_REPO/scripts" "$FAKE_REPO/skills/retired-category/leftover-skill/__pycache__"
cp scripts/install.sh "$FAKE_REPO/scripts/"
mkdir -p "$TMP_ROOT/leftover/.claude/skills"
ln -s "$FAKE_REPO/skills/retired-category/leftover-skill" "$TMP_ROOT/leftover/.claude/skills/leftover-skill"
ln -s /nonexistent/elsewhere "$TMP_PROJECT/.claude/skills/not-ours"
if bash scripts/install.sh --project "$TMP_PROJECT" >/dev/null 2>&1; then green "installer exits zero"; else red "installer exits zero" "rc=$?"; fi
want="$(find skills -mindepth 3 -maxdepth 3 -name SKILL.md | wc -l)"
got="$(find "$TMP_PROJECT/.claude/skills/" -mindepth 2 -maxdepth 2 -path '*/SKILL.md' -follow 2>/dev/null | wc -l)"
if [[ "$want" -eq "$got" ]]; then green "links every skill"; else red "links every skill" "want $want, got $got"; fi
if [[ ! -L "$TMP_PROJECT/.claude/skills/retired-skill" ]]; then green "clears a stale link into this repo"; else red "clears a stale link into this repo"; fi
bash "$FAKE_REPO/scripts/install.sh" --project "$TMP_ROOT/leftover" >/dev/null 2>&1
if [[ ! -L "$TMP_ROOT/leftover/.claude/skills/leftover-skill" ]]; then green "clears a link to a leftover folder"; else red "clears a link to a leftover folder"; fi
if [[ -L "$TMP_PROJECT/.claude/skills/not-ours" ]]; then green "leaves other broken links alone"; else red "leaves other broken links alone"; fi

echo "== build-kit plugin =="
missing=0
while IFS= read -r dir; do
  [[ "$(sed -n 's/^name: *//p' "$dir/SKILL.md" 2>/dev/null | head -1)" == "$(basename "$dir")" ]] || { missing=$((missing+1)); echo "       bad entry: $dir"; }
done < <(jq -r '.skills[]' .claude-plugin/plugin.json)
if [[ "$missing" -eq 0 && "$(jq '.skills | length' .claude-plugin/plugin.json)" -gt 0 ]]; then green "every listed skill exists"; else red "every listed skill exists"; fi

echo
echo "passed: $pass   failed: $fail"
[[ $fail -eq 0 ]] || { echo "TESTS FAILED"; exit 1; }
echo "ALL GREEN"
