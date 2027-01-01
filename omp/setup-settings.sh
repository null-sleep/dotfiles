#!/bin/bash
# Seed OMP's machine-local config and gopls LSP command.
# Preserves user overrides; forced settings are repo-owned.
# Usage: bash ~/src/dotfiles/omp/setup-settings.sh

set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq is required. Install with: brew install jq"
  exit 1
fi

if ! command -v omp >/dev/null 2>&1; then
  echo "Warning: omp is not on PATH — install it first:"
  echo "  brew install can1357/tap/omp"
  echo "Nothing to do without the CLI (the config store is YAML, written via"
  echo "\`omp config\`). Re-run this script after installing."
  exit 0
fi
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Avoid project-level config when reading global settings.
cd "$(mktemp -d)"

# OpenRouter Opus 5.6 has no ZDR route. Keep OpenRouter Opus on 5.5.
# `sonnet` and `opus` (and `plan` via `@opus`) try `@sonnet-sub`/`@opus-sub`
# first when Anthropic is logged in, falling back to OpenRouter otherwise.
# Direct Anthropic Opus/Sonnet 5.6 (`*-sub`, fallback tails) need omp > 19.8.6.
# See agents/.agents/skills/omp-models-sync/SKILL.md.
DEFAULT_ROLES='{
  "default": "openrouter/openai/gpt-6.1-terra:high",
  "haiku": "openrouter/anthropic/claude-haiku-5.5:medium",
  "terra": "openrouter/openai/gpt-6.1-terra:high",
  "sol": "openrouter/openai/gpt-6.2-sol:xhigh",
  "smol": "@haiku",
  "tiny": "@haiku",
  "slow": "@sol",
  "sonnet": "@sonnet-sub,openrouter/anthropic/claude-sonnet-5.6:high",
  "astra": "openrouter/openai/gpt-6.3-astra:high",
  "opus": "@opus-sub,openrouter/anthropic/claude-opus-5.5:high",
  "neon": "openrouter/google/gemini-4-neon:xhigh",
  "helium": "openrouter/google/gemini-helium:high",
  "vision": "openrouter/openai/gpt-6.1-terra:high",
  "plan": "@opus",
  "commit": "openrouter/anthropic/claude-haiku-5.5:medium",
  "task": "openrouter/openai/gpt-6.1-terra:high",
  "advisor": "openrouter/anthropic/claude-haiku-5.5:high",
  "med-vision": "openrouter/openai/gpt-6.1-terra:high",
  "oa-m": "openai-codex/gpt-6.1-terra:high",
  "oa-l": "openai-codex/gpt-6.2-sol:xhigh",
  "sonnet-sub": "anthropic/claude-sonnet-5-6:high",
  "opus-sub": "anthropic/claude-opus-5-6:high",
  "haiku-sub": "anthropic/claude-haiku-5-5:medium",
  "grok-sub": "xai-oauth/grok-4.7:high"
}'
DEFAULT_MODEL_TAGS='{
  "med-vision": {"name": "med-vision"},
  "oa-m": {"name": "oa-m"},
  "oa-l": {"name": "oa-l"},
  "sonnet": {"name": "sonnet"},
  "astra": {"name": "astra"},
  "opus": {"name": "opus"},
  "neon": {"name": "neon"},
  "helium": {"name": "helium"},
  "grok-sub": {"name": "grok-sub"}
}'
DEFAULT_FALLBACK_CHAINS='{
  "openrouter/openai/gpt-6.1-terra": [
    "openrouter/openai/gpt-6.2-sol:xhigh",
    "anthropic/claude-opus-5-6:high"
  ],
  "openrouter/openai/gpt-6.2-sol": [
    "openrouter/openai/gpt-6.1-terra:high",
    "anthropic/claude-opus-5-6:high"
  ],
  "openrouter/openai/gpt-6.3-astra": [
    "openrouter/anthropic/claude-opus-5.5:high",
    "anthropic/claude-opus-5-6:high"
  ],
  "openrouter/anthropic/claude-opus-5.5": [
    "openrouter/openai/gpt-6.2-sol:xhigh",
    "anthropic/claude-opus-5-6:high"
  ],
  "openrouter/anthropic/claude-sonnet-5.6": [
    "openrouter/openai/gpt-6.1-terra:high",
    "anthropic/claude-sonnet-5-6:high"
  ],
  "openrouter/anthropic/claude-haiku-5.5": [
    "openrouter/google/gemini-helium:high",
    "anthropic/claude-haiku-5-5:medium"
  ],
  "openrouter/google/gemini-4-neon": [
    "openrouter/openai/gpt-6.2-sol:xhigh",
    "anthropic/claude-opus-5-6:high"
  ],
  "openrouter/google/gemini-helium": [
    "openrouter/openai/gpt-6.1-terra:high",
    "anthropic/claude-sonnet-5-6:high"
  ],
  "anthropic/claude-sonnet-5-6": [
    "openrouter/anthropic/claude-sonnet-5.6:high",
    "openrouter/openai/gpt-6.1-terra:high"
  ],
  "anthropic/claude-opus-5-6": [
    "openrouter/anthropic/claude-opus-5.5:high",
    "openrouter/openai/gpt-6.2-sol:xhigh"
  ]
}'
# Earlier stock chains per key, migrated to the current defaults only when the
# live value still equals one of them (customized chains are left alone).
PREVIOUS_STOCK_CHAINS='{
  "openrouter/openai/gpt-6.1-terra": [
    ["openai-codex/gpt-6.1-terra:high", "openai-codex/gpt-6.2-sol:xhigh"],
    ["anthropic/claude-opus-5-5:high", "openrouter/openai/gpt-6.2-sol:xhigh"],
    ["openrouter/openai/gpt-6.2-sol:xhigh", "anthropic/claude-opus-5-5:high"]
  ],
  "openrouter/openai/gpt-6.2-sol": [
    ["openai-codex/gpt-6.2-sol:xhigh", "openai-codex/gpt-6.1-terra:high"],
    ["anthropic/claude-opus-5-5:high", "openrouter/openai/gpt-6.1-terra:high"],
    ["openrouter/openai/gpt-6.1-terra:high", "anthropic/claude-opus-5-5:high"]
  ],
  "openrouter/openai/gpt-6.3-astra": [
    ["openrouter/anthropic/claude-opus-5.6:high", "anthropic/claude-opus-5-5:high"],
    ["openrouter/anthropic/claude-opus-5.5:high", "anthropic/claude-opus-5-5:high"]
  ],
  "openrouter/anthropic/claude-opus-5.5": [
    ["openrouter/openai/gpt-6.2-sol:xhigh", "anthropic/claude-opus-5-5:high"]
  ],
  "openrouter/anthropic/claude-sonnet-5.6": [
    ["openrouter/openai/gpt-6.1-terra:high", "anthropic/claude-sonnet-5-5:high"]
  ],
  "openrouter/anthropic/claude-haiku-5.5": [
    ["anthropic/claude-haiku-5-5:medium"],
    ["openrouter/google/gemini-4-hydrogen:high", "anthropic/claude-haiku-5-5:medium"]
  ],
  "openrouter/google/gemini-4-neon": [
    ["anthropic/claude-opus-5-5:high"],
    ["openrouter/openai/gpt-6.2-sol:xhigh", "anthropic/claude-opus-5-5:high"]
  ],
  "openrouter/google/gemini-helium": [
    ["openrouter/openai/gpt-6.1-terra:high", "anthropic/claude-sonnet-5-5:high"]
  ]
}'

get() { omp config get "$1" --json | jq -r '.value'; }

roles="$(omp config get modelRoles --json | jq -c '.value // {}')"
# The cycle uses model-named roles. On the first run, move the old slow
# selector to sol and copy the old default to terra (default itself is left
# alone), and alias the built-in smol/tiny/slow roles to the new names so
# background features keep a cheap or strong model.
# Match retired providers and models in role values, chain keys and chain steps.
# Treat OpenRouter Opus 5.6 as unavailable until it has a ZDR endpoint.
# A role whose value
# (string or array) matches, or is an `@alias` to a deleted role, is reset to
# its DEFAULT_ROLES value; one with no default is kept. Both are named on
# stderr. Chain keys and steps are dropped below.
RETIRED_RE='deepseek|moonshotai|z-ai/|gpt-6-luna|gpt-6(\.[0-2])?-astra|gemini-4-carbon|gemini-4-hydrogen|openrouter/auto-code|claude-fable|openrouter/anthropic/claude-opus-5\.6($|[:@"])'
migration="$(jq -c --arg re "$RETIRED_RE" --argjson defaults "$DEFAULT_ROLES" '
  ["default-cheap", "cheap-alt", "dseek", "kimi", "glm-l", "glm-fast", "cheap-l", "luna", "oa-s", "carbon", "oa-xl", "argon", "auto-code", "hydrogen", "fable", "fable-sub"] as $gone
  | def bad: (type == "string" or type == "array")
      and ((tostring | test($re))
           or (type == "string" and startswith("@") and (.[1:] as $a | $gone | index($a)) != null));
  del(.[$gone[]])
  | if has("terra") then . else
      (if has("slow") then .sol = .slow else . end)
      | (if has("default") then .terra = .default else . end)
      | .smol = "@haiku" | .tiny = "@haiku" | .slow = "@sol"
    end
  | [to_entries[] | select(.value | bad) | .key] as $bad
  | {
      roles: with_entries(.key as $k | if (.value | bad) and ($defaults | has($k)) then .value = $defaults[$k] else . end),
      reset: [$bad[] | select(. as $k | $defaults | has($k))],
      stale: [$bad[] | select(. as $k | $defaults | has($k) | not)]
    }
' <<<"$roles")"
migrated_roles="$(jq -c '.roles' <<<"$migration")"
reset="$(jq -r '.reset | join(", ")' <<<"$migration")"
stale="$(jq -r '.stale | join(", ")' <<<"$migration")"
[ -z "$reset" ] || echo "note: roles with retired or dangling selectors reset to defaults: $reset" >&2
[ -z "$stale" ] || echo "warning: roles with retired or dangling selectors and no default, left as-is: $stale" >&2
# Search preferences moved from providers.webSearch* to the web model role.
# Keep these two entries repo-owned while preserving other roles and chains.
merged_roles="$(jq -c --argjson defaults "$DEFAULT_ROLES" '$defaults + . + {web: "web/parallel"}' <<<"$migrated_roles")"
if [ "$merged_roles" != "$roles" ]; then
  omp config set modelRoles "$merged_roles"
else
  echo "modelRoles presets already set — left as-is."
fi

tags="$(omp config get modelTags --json | jq -c '.value // {}')"
merged_tags="$(jq -c --argjson defaults "$DEFAULT_MODEL_TAGS" '$defaults + . | del(.argon, ."glm-l", ."glm-fast", ."oa-s", ."oa-xl", .carbon, ."auto-code", .hydrogen, .fable)' <<<"$tags")"
if [ "$merged_tags" != "$tags" ]; then
  omp config set modelTags "$merged_tags"
else
  echo "modelTags presets already set — left as-is."
fi

fallback_chains="$(omp config get retry.fallbackChains --json | jq -c '.value // {}')"
# Web search: only engines that answered without a key when tested 2026-12-31
# (see plans/omp-integration.md). Public Web is last: it is the slowest and
# already queries the scraped engines. Hosted search is omitted because it can
# use the active Anthropic model.
# Drop every chain key and string step naming a retired selector (RETIRED_RE,
# any version or thinking suffix); non-string entries are kept.
# Migrate earlier stock chains (PREVIOUS_STOCK_CHAINS) without overwriting
# customized chains.
merged_fallback_chains="$(jq -c --arg re "$RETIRED_RE" --argjson defaults "$DEFAULT_FALLBACK_CHAINS" --argjson prev "$PREVIOUS_STOCK_CHAINS" '
  def retired: type == "string" and test($re);
  $defaults + . + {web: ["web/exa", "web/firecrawl", "web/duckduckgo", "web/public"]}
  | reduce ($prev | keys[]) as $k (.; if (.[$k] as $v | any($prev[$k][]; . == $v)) then .[$k] = $defaults[$k] else . end)
  | with_entries(select(.key | retired | not))
  | map_values(if type == "array" then map(select(retired | not)) else . end)
' <<<"$fallback_chains")"
if [ "$merged_fallback_chains" != "$fallback_chains" ]; then
  omp config set retry.fallbackChains "$merged_fallback_chains"
else
  echo "retry.fallbackChains presets already set — left as-is."
fi

CYCLE_ORDER='["default","helium","sol","sonnet","neon","opus","astra","grok-sub"]'
# Roles kept out of the Ctrl+P/Alt+O cycle but still in use: haiku backs smol,
# tiny, commit and advisor (cheap background work) and stays selectable per
# call. Removed from the cycle 2026-12-20 (unused there); keep the role.
# sonnet returned to the cycle after sol on 2026-12-21 (OpenRouter 5.6 launch).
# fable / fable-sub retired 2026-12-29 (Opus 5.6 outperforms it at ~1/3 cost/task).
OFF_CYCLE_ROLES='["haiku"]'
# Off-cycle Anthropic subscription models, selectable per call.
SUB_ROLES='["sonnet-sub","opus-sub","haiku-sub"]'
omp config set cycleOrder "$CYCLE_ORDER"
# Per-call subagent models: cycle, off-cycle and subscription roles,
# at any thinking level. Entries are canonical provider/id (no :level, no
# globs), derived from the roles so the lists cannot drift.
per_call_allow="$(jq -c --argjson cycle "$CYCLE_ORDER" --argjson sub "$SUB_ROLES" --argjson off "$OFF_CYCLE_ROLES" '
  # A role value is a string, comma list, or array; `@alias` entries are skipped.
  def entries: (if type == "array" then .[] else . end) | tostring | split(",")[] | gsub("^\\s+|\\s+$"; "");
  [ ($cycle + $off + $sub)[] as $r | .[$r] // empty | entries
    | select(length > 0 and (startswith("@") | not))
    | sub(":(off|minimal|low|medium|high|xhigh|max|auto|inherit)$"; "") ] | unique
' <<<"$merged_roles")"
omp config set task.perCallModelAllow "$per_call_allow"

bash "$SCRIPT_DIR/setup-zed-models.sh"

if [ "$(get defaultThinkingLevel)" = "high" ]; then
  omp config set defaultThinkingLevel medium
else
  echo "defaultThinkingLevel already customized — left as-is."
fi

if [ "$(get startup.quiet)" = "false" ]; then
  omp config set startup.quiet true
else
  echo "startup.quiet already set — left as-is."
fi

# Repo-owned display, theme, and status line.
omp config set theme.dark ayu-dark
# Keep reasoning summaries available to Ctrl+T, but hidden until requested.
omp config set hideThinkingBlock true
# Let a task call pick its subagent's model ("spawn a scout on opus").
omp config set task.perCallModel on

omp config set theme.light light-catppuccin
omp config set statusLine.preset custom
omp config set statusLine.separator none
omp config set statusLine.transparent true
omp config set statusLine.compactThinkingLevel true
omp config set statusLine.contextLine percentage
omp config set statusLine.leftSegments '["model","context_pct","cache_hit"]'
omp config set statusLine.rightSegments '["cost"]'
# Keep the thinking indicator compact.
omp config set statusLine.segmentOptions '{"model":{"showThinkingLevel":true}}'

# Don't send Auto QA tool-issue reports to omp's developers.
omp config set dev.autoqaConsent denied
omp config set dev.autoqa false

# Local project summaries.
omp config set memory.backend local
# Pin gopls for workers without the shell PATH.
LSP_CONFIG_DIR="$(omp config path)"
LSP_CONFIG="$LSP_CONFIG_DIR/lsp.json"
if gopls_path="$(command -v gopls 2>/dev/null)"; then
  mkdir -p "$LSP_CONFIG_DIR"
  if [[ -e "$LSP_CONFIG" && ! -f "$LSP_CONFIG" ]]; then
    echo "Warning: $LSP_CONFIG is not a regular file — gopls LSP override left unchanged." >&2
  elif [[ -f "$LSP_CONFIG" ]] && ! jq -e 'type == "object"' "$LSP_CONFIG" >/dev/null; then
    echo "Warning: $LSP_CONFIG is not a JSON object — gopls LSP override left unchanged." >&2
  elif [[ -f "$LSP_CONFIG" ]] \
    && jq -e 'has("servers") and ((.servers | type) != "object" or (.servers.gopls? != null and (.servers.gopls | type) != "object"))' "$LSP_CONFIG" >/dev/null; then
    echo "Warning: $LSP_CONFIG has an invalid gopls server entry — left unchanged." >&2
  else
    if [[ -f "$LSP_CONFIG" ]] \
      && jq -e 'if has("servers") then (.servers.gopls.command? // "") else (.gopls.command? // "") end | strings | length > 0' "$LSP_CONFIG" >/dev/null; then
      echo "gopls LSP command already configured in $LSP_CONFIG — left as-is."
    else
      lsp_tmp="$(mktemp "${LSP_CONFIG}.XXXXXX")"
      if [[ -f "$LSP_CONFIG" ]] && jq -e 'has("servers")' "$LSP_CONFIG" >/dev/null; then
        jq --arg command "$gopls_path" '.servers.gopls = ((.servers.gopls // {}) + {command: $command})' \
          "$LSP_CONFIG" >"$lsp_tmp"
      elif [[ -f "$LSP_CONFIG" ]]; then
        jq --arg command "$gopls_path" '.gopls = ((.gopls // {}) + {command: $command})' \
          "$LSP_CONFIG" >"$lsp_tmp"
      else
        jq -n --arg command "$gopls_path" '{servers: {gopls: {command: $command}}}' >"$lsp_tmp"
      fi
      mv "$lsp_tmp" "$LSP_CONFIG"
      echo "Configured OMP gopls command: $gopls_path"
    fi
  fi
else
  echo "Warning: gopls is not on PATH — install it with: go install golang.org/x/tools/gopls@latest" >&2
fi

echo
echo "Resulting omp config:"
for key in modelRoles modelTags retry.fallbackChains cycleOrder \
  task.perCallModel task.perCallModelAllow \
  defaultThinkingLevel startup.quiet memory.backend \
  hideThinkingBlock \
  theme.dark theme.light statusLine.preset statusLine.separator \
  statusLine.transparent statusLine.compactThinkingLevel statusLine.contextLine \
  statusLine.leftSegments statusLine.rightSegments statusLine.segmentOptions; do
  echo "  $key = $(omp config get "$key" --json | jq -c '.value')"
done

echo
echo "Set OPENROUTER_API_KEY in ~/.zshenv (README → \"OpenRouter\"), then run \`omp\`."
