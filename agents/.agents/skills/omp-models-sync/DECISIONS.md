# omp models sync: decisions and rationale

Companion to `SKILL.md` in this directory. Read it before changing a role,
chain, allowlist rule or Zed setting, so a deliberate choice is not "fixed" as
drift.

Standing decisions only: what was chosen, why, and what would reopen it.
Per-round changelogs (which ids moved where) belong in commit messages. When
a decision changes, rewrite or delete its entry (git keeps the history)
instead of stacking a superseding one. Mark entries recommended but not yet
applied as PROPOSED.

## Per-call allowlist and `*-sub` roles

- `task.perCallModelAllow` is derived from `CYCLE_ORDER` + `SUB_ROLES` as
  canonical `provider/id` without `:level`, so the user picks the thinking
  level per call.
- A bare role name (`sonnet`, `opus`, `haiku`) is the OpenRouter model;
  `X-sub` is the direct Anthropic subscription twin ("the sonnet sub model").
  Agents resolve it from the role name shown in the task tool's model
  listing, which works in any project; don't rely on a repo `AGENTS.md`.
- Rejected: a `before_subagent_spawn` extension that rewrites models.
- Revisit if omp adds provider-aware model aliases, or the listing stops
  showing role names.

## ZDR stays on; Fable is subscription-only

- ZDR is the user's deliberate choice: never suggest lifting it. Treat
  ZDR-hidden models (OpenRouter Fable, Qwen `flash`/`max`) as unavailable and
  use a subscription id instead.
- `fable` and `fable-sub` are both `anthropic/claude-fable-5-2:high`; keeping
  both preserves the "X sub" naming, and the allowlist and Zed scope
  de-duplicate. To remove a role, delete it from `DEFAULT_ROLES`/`SUB_ROLES`
  first and then live (`jq 'del(."fable-sub")'`), or the fill-in seed re-adds
  it.
- The `anthropic/claude-fable-5-2` -> OpenRouter Opus fallback chain covers a
  hit cap or expired login for the main session and role-routed subagents.
  Per-call spawns never fall back (omp design); the unavailable-model rule in
  `SKILL.md` covers them: substitute and report, deliberately not automated by
  a hook or mapping. Revisit if omp adds a per-call fallback chain or
  substitutions often go wrong.
- Accepted: Fable bypasses ZDR and uses the subscription's weekly cap; the
  native cost segment shows subscription-equivalent spend, while
  `/openrouter-cost` only reports OpenRouter generations.
- Revisit if ZDR is lifted or Anthropic changes subscription limits.

## OpenRouter OpenAI roles are not pinned to an upstream

- No `@azure` (or other `@upstream`) on OpenRouter OpenAI roles. With ZDR on,
  the only ZDR endpoints for GPT-6 Luna, 6.1 Terra, 6.2 Sol and 6.2 Astra are
  Azure (`azure`, `azure/us` +10%, `azure/eu` +20%;
  `curl -s https://openrouter.ai/api/v1/endpoints/zdr`), so traffic stays on
  Azure and OpenRouter can fail over between its regions. Each answered from
  `provider: Azure` unpinned (2026-11-17).
- Revisit if ZDR is lifted: routing could then reach OpenAI direct (`flex`,
  cheap but slow; `fast`/`ultrafast`, 2-3x price). Re-pin or set provider
  preferences then.

## Zed ACP is supported; the dropdown model is not tracked

- ACP must keep working. A fresh `omp acp` with Zed's flags gets the global
  `AGENTS.md`, `RULES.md`, the per-call `model` field and the role-named
  model listing (probed on omp 18.20.2); every round ends with `SKILL.md`
  Procedure step 5.
- Out of scope (user): the model picked in Zed's dropdown
  (`default_config_options.model`) and fallback chains for it, including
  `*-sub` -> OpenRouter twin chains; whether chains honour `enabledModels`.
- Revisit if omp ACP starts reloading context per thread, or the user relies
  on a fixed subscription model as the Zed default.

## Zed picker scope

- Regenerated from roles every run. `*/*<id>` patterns match every provider,
  so extras (a second, unlabelled direct Gemini 4 Neon) are tolerated and
  reported; a missing model is not. `(sub)` labels come from
  `setup-model-labels.sh`, which `setup-settings.sh` does not run (`SKILL.md`
  Procedure step 4).
- `oa-*` (Codex) roles are skipped (user, 2026-11-16): their ids pulled in
  near-identical older-generation rows (Codex and OpenRouter GPT-5.6 Terra
  beside the intended GPT-6.1 Terra), and a Zed plan ran on the wrong one.
  Claude twins don't have this problem: both rows are intended, the same
  model on two billing routes, told apart by `(sub)`. Covered by
  `omp/tests/zed-models-config.sh`.
- The `openai-codex` provider is also in the scope's `disabledProviders`
  (user, 2026-12-20, "for now"): the id-wide patterns for GPT-6.1 Terra and
  GPT-6.2 Sol matched Codex's own copies and added `(sub)` duplicates of the
  OpenRouter rows. ACP only; terminal and subagent routing still reach Codex.
  Revisit with the `oa-` skip if a Codex subscription becomes a regular Zed
  choice.
- Untried: provider-scoped patterns for roles that name a provider, which
  would drop the cross-provider extras.
- Revisit if a Codex subscription becomes a regular Zed choice: delete the
  `oa-` skip in `setup-zed-models.sh`, re-run `omp/setup-settings.sh`, and
  re-probe.

## In Zed, plan mode uses the thread's model

- In ACP, Plan keeps the thread's model and thinking and ignores the `plan`
  role; a model picked in Plan applies at once and stays after leaving
  (probed on omp 18.20.2; details in `plans/omp-plan-mode-models.md`).
- The user prefers this per-thread choice: don't force the `plan` role in
  ACP or build `/planopus`-style commands for Zed (`sessionModes` is
  undefined in ACP). The `plan` role stays maintained for the terminal.
- Revisit if an omp release makes ACP apply the `plan` role (flag it: the
  per-thread choice would be lost).

<a id="native-zed-agent-favorites"></a>
## Native Zed Agent favorites mirror the omp cycle

- User (2026-11): one zed.dev favorite per omp cycle model, so the native
  picker matches the ladder. Use the newest generation Zed hosts for each
  family. Models outside the cycle stay out, except Sonnet (user, 2026-12-20:
  still important, out of the cycle for now, kept because Zed's selection is
  smaller). Zed only, not omp.
- Zed can't hide models (`hidden_models`, zed-industries/zed#52347, closed
  unmerged; `available_models` only adds), so `agent.favorite_models` pins
  instead, and shows the pins in Zed's catalog order, not the settings order.
  Starring in the UI rewrites the list; commit those diffs.
- Not omp: Zed 1.28.1's native Agent (1.29.1 unchanged in source) can fail on Claude with
  `unknown variant 'between_tools'`, mostly during compaction; reloading the
  agent clears it. Don't change model settings for it.
- Revisit if Zed ships a hide/allowlist setting or changes the hosted
  models available for a cycle family.

## Standing notes for each round

- DeepSeek, Kimi and GLM are retired by the user (never used): no `dseek`,
  `kimi`, `glm-*` or `cheap-l` roles, cycle slots, tags or chain entries;
  `setup-settings.sh` strips them from a live config. Don't re-add them as "newest
  generation" drift.
- The cycle is an escalation ladder with `default` (Terra) in the middle:
  `default`, `helium` (trial), `sol`, `neon`, `astra`, `opus`, `fable`.
  `sonnet` is **off-cycle but kept** (user, 2026-12-20: Helium and Neon cover
  its tier cheaper per task, $10 and 32 min per index task at Max vs Neon's
  $6.44 and 21.5; the user expects it to return). Role, tag, chain and
  `sonnet-sub` stay (Helium's and Terra's chains end on Sonnet sub) and it is
  in `OFF_CYCLE_ROLES`. **Sonnet is still important**: it is only out of the
  cycle for now, and it **stays in both Zed favorite lists** (omp's and the
  native Zed Agent's) because Zed's model selection is smaller, so the cycle
  rule "one favorite per cycle model" has this exception. To bring it back to
  the cycle, move it from `OFF_CYCLE_ROLES` to `CYCLE_ORDER`.
  `haiku` is **off-cycle but kept** (user, 2026-12-20: rarely cycled
  to, Terra is good enough as the bottom rung). It stays a role because it backs
  `smol`, `tiny`, `commit` and `advisor` at 10x below Terra's price, so don't
  delete it as "unused": it is listed in `OFF_CYCLE_ROLES` so it remains in the
  per-call allowlist, and in the Zed picker via its role. It has no omp or native
  Zed favorite. New sessions start on the `default` role (not the first
  slot or last used model), so slot order only sets what `Ctrl+P` /
  `Shift+Ctrl+P` reach next; keep `terra` out of the cycle (`default` is it) and
  Sol in. `luna` is out too (user, 2026-11): Haiku 5.5 scores 36 vs Luna's 28 at
  the same list price, and one step-down slot is enough. Rationale: Artificial
  Analysis 2026-11 (Sol 6.2 beats Terra on index at similar cost per task) and
  the coding note below.
- Every role and chain uses only cycle models (or their
  `*-sub` / Codex twins, or the off-cycle `haiku` above) (user, 2026-11, consistency over Luna's small savings).
  `commit` -> Haiku `:medium`, `advisor` -> Haiku `:high` (cheap, different
  family from the Terra default; its 100K window means more advisor
  compaction). The `luna` and `oa-s` roles and the Luna chain are gone; `RETIRED_RE` in `setup-settings.sh` strips them from a
  live config.
- **No OpenRouter Auto Code router** (user, removed 2026-11-19). Tested with
  the pool narrowed to one model per request: Sol, Sonnet and Opus routed;
  Gemini 4 Neon and Hydrogen failed with "No measured models satisfy the Auto
  Code policy" (OpenRouter only routes models it has measured, so new releases
  are left out), and GPT-6.1 Terra with "No router pool model is routable". The
  six-model pool was really three. omp also records and shows
  `openrouter/auto-code`, not the routed model (only in the response `model`
  field or the generation record), so you can't tell what ran. The role, tag,
  empty fallback chain, cycle slot, Zed favorite, `setup-auto-code.sh` and its
  test are gone; `RETIRED_RE` and the role/tag `del` lists strip them from a
  live config. Revisit only if the router covers new models promptly and omp
  shows the routed model; run the router check in `SKILL.md` Gotchas first.
- Coding benchmarks decide the top of the ladder. Neon runs at `xhigh`, its
  measured setting, and keeps its codebase Q&A rung. Astra runs at `high` as
  the step before Opus for terminal work and migrations: use the cheaper
  per-task effort level when it stays close to Max on those tasks. Opus
  remains the Claude option for codebase Q&A and screenshot-reported bugs.
  See the model ladder for benchmark sources and harness differences.
- Every OpenRouter cycle model has a chain: a cross-vendor OpenRouter peer
  first (survives a single-provider outage and spends pay-per-token before the
  capped subscription), then a direct Anthropic subscription model last as the
  exit from an OpenRouter-wide failure (user, 2026-11-30). Opus and Neon: Sol,
  then Opus sub. Sonnet and Helium: Terra, then Sonnet sub. Haiku: Helium,
  then Haiku sub. Terra and Sol: each other, then Opus sub. Astra: OpenRouter
  Opus, then Opus sub. Fable: OpenRouter Opus. Neon/Helium borrow Opus/Sonnet
  sub by tier. Revisit if peers prove flaky or the sub cap bites often.
- The old Terra/Sol chains named Codex ids absent from the installed catalog,
  which produced startup warnings. Keep `oa-*` as optional roles, but only
  configure fallback targets that resolve.
- `helium` is a **trial** (user, 2026-12-20): Gemini Helium at `high`, right
  after `default`. It replaced `hydrogen` (Gemini 4 Hydrogen, trial since
  2026-11-19) at the same $1.50/$7.50 list price; Google reports a general
  index of about 55 (Terra and Hydrogen 51, Sonnet 52, Neon 61) with over 40%
  fewer output tokens. `high` is a default, not a measured setting, and its
  Coding Agent Index score is unmeasured here. Reports conflict on whether it
  hallucinates more than other Gemini 4 models, so watch it. `hydrogen` is in
  `RETIRED_RE` and the role/tag `del` lists, so a live config drops it. To end
  the trial: drop `helium` from `DEFAULT_ROLES`, `DEFAULT_MODEL_TAGS` and
  `CYCLE_ORDER`, add `.helium` to the role and tag `del` lists, remove it from
  the omp Zed favorite list, and update the docs and ladder record.
