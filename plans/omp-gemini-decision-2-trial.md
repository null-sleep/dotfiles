# Gemini Decision 2 as omp’s Auto judge

## Decision to make

Should the local omp profile replace its default `judge` for **Thinking → Auto** with Gemini Decision 2 through OpenRouter? Auto chooses a reasoning effort for the active coding model. Test a judge swap, not a new chat model, a new cycle rung, or a substitute for OpenRouter Auto Code.

Keep the trial local to this profile, on synthetic inputs only. Keep OpenRouter Zero Data Retention (ZDR) on. Do not change global `modelRoles` or fallback chains, the [terminal cycle or subagent allowlist](../omp/setup-settings.sh#L200), the [generated ACP picker](../omp/setup-zed-models.sh), Zed favorites, or auto-prewalk.

## Setup and smoke check

1. From a fresh temp directory, record the omp version and profile. Confirm `omp models --kind judge` lists `openrouter/google/gemini-decision-2`, [ZDR is enabled for the OpenRouter account](https://openrouter.ai/settings/privacy), and the [public ZDR endpoint list](https://openrouter.ai/api/v1/endpoints/zdr) still includes `google-vertex/global` for that model. Public eligibility is not proof the current key can route. Use the existing key without printing it; if the pinned request fails, stop rather than unpinning or relaxing ZDR.
2. Create `decision2.yml` in that directory. The overlay selects Gemini and clears the built-in judge retry chain for this launch only. It does not prevent Auto from continuing at a concrete effort on failure.

   ```yaml
   modelRoles:
     judge: openrouter/google/gemini-decision-2@google-vertex/global
   retry:
     fallbackChains:
       judge: []
   ```

3. Run a synthetic prompt with stock Auto, then the trial overlay. Pin the same coding model and use explicit `--thinking auto`: the [role selectors](../omp/setup-settings.sh#L29) and [Zed defaults](../zed/.config/zed/settings.json#L418) can otherwise select a fixed effort. Example invocation from the temp directory, with `prompt` set to the fixture text:

   ```sh
   # For arm A, omit --config ./decision2.yml and use a separate session dir.
   omp --config ./decision2.yml --model openrouter/openai/gpt-6.1-terra \
     --thinking auto --no-title --no-tools --no-context-files --no-rules --no-skills \
     --session-dir ./gemini-sessions --max-time 60s --max-cost 0.25 -p "$prompt"
   ```

4. Require a clean baseline smoke and record the judge that actually answered; don't assume it was Jev. For the trial, require a `model_usage` entry with `purpose: "auto-thinking"`, `api: "openrouter-decisions"`, `provider: "openrouter"`, `model: "google/gemini-decision-2"`, `stopReason: "stop"`, and a nonempty `judgment.answers`. Capture `errorMessage`, `duration`, and `usage` too. The journal proves the model, not the OpenRouter upstream endpoint; the selector pin and account policy enforce routing. If either smoke has missing evidence, a timeout, or an unexpected fallback, resolve it before timing the arms. A normal chat reply alone is not proof: [Auto can continue when the judge fails](https://github.com/can1357/oh-my-pi/blob/main/packages/coding-agent/src/session/model-controls.ts).

## Paired comparison

- Freeze 12 public or synthetic prompts and pass criteria before running: four mechanical changes, four bounded code-reading/debugging tasks, and four tasks with an invariant or ordering edge case. Supply all code as small inline fixtures. Score answers against explicit expected behavior, blind to the judge when practical. Do not score agreement with the baseline judge as correctness.
- Run both arms on GPT‑6.1 Terra with fresh sessions and identical flags apart from the overlay and journal directory. Alternate which arm runs first. Put a unique run/fixture ID near the start of each prompt, shared by both arms, and keep smoke prompts distinct. A fully cached judgment emits no usage row; a missing row is **unmeasured**, not a success or proof of fallback. Don't clear shared caches or silently replace failed or missing pairs.
- Record each prompt’s pass/fail, judge identity, chosen effort, judge latency, whole-turn wall time, and judge plus coding-model spend. Read the applied effort from the `thinking_level_change` state at dispatch, carrying forward the startup level if no change was logged; cross-check against the judge’s answer when recorded. Check the assistant message's model as well: a coding-model fallback invalidates the comparison. Keep the [Auto ceiling](https://github.com/can1357/oh-my-pi/blob/main/docs/settings.md#thinking) identical, and record judge timeouts, fallbacks, and run-cap exits separately. Stop and revise both arms if caps prevent a fair comparison; don't relax them for one arm.
- Smoke two more fresh prompts on the trial overlay with OpenRouter Sonnet 5.5 and Gemini 4 Neon. In a terminal trial session, switch to a fixed effort and verify the next prompt produces no `auto-thinking` usage. Keep Zed out of the timed comparison; this trial does not change its Model or Thinking defaults.

## Retain or discard

Consider keeping the override only if all 12 pairs are measured on their intended coding model; all four hard fixtures pass with Gemini; total passes match or beat baseline; all trial classifications are attributable to Gemini without timeouts or fallback; and Gemini either cuts median judge latency by at least 20% or reduces total spend. Require no increase in median whole-turn time or total spend. Report raw paired results; 12 prompts are a screening test, not a broad quality claim.

If it passes, review other [shared `judge` consumers](https://github.com/can1357/oh-my-pi/issues/21513#issuecomment-7368241806), especially judged `find`, before deciding whether to pin the role outside the trial. If it fails or results are inconclusive, quit the overlay-launched sessions and keep the stock judge. Either way, ending those processes drops the overlay; no reversal patch or setup-script rerun is needed.
