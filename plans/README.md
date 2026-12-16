# plans/ — index

Design and feature-planning docs for this dotfiles repo (mostly the Neovim
config). This index is orientation only — **the code is the source of truth**;
a plan may be stale or superseded by what actually shipped. Plans are pruned
as they land (see git history for removed ones).

## TODO — things to act on

A running checklist of what I actually want to do next across these plans
(distinct from the index below, which just catalogs everything). Check items
off or delete them as they land; add new ones freely.

- [ ] **Decide on the Cloudflare `cf` CLI** (deferred 2026-12-06) — the
  Cloudflare plugin + MCP are installed (README → Cloudflare plugin); the
  optional beta `cf` CLI was skipped. To adopt: `npm install -g cf`, run
  `cf auth login` (browser), add a "use `cf` unless the project has a Wrangler
  config" line to a stowed global agent-instructions file (not the rtk-managed
  `RTK.md`), and move `cf` from "Not installed" to a setup step in the README
  section. Skip if the MCP server + Wrangler cover your Workers work.

- [ ] **Per-model plan commands for omp** (wanted 2026-11-16) — `/planopus`,
  `/planopussub`, `/plansol`, ...: a small stowed extension that starts plan
  mode on a named model without editing the `plan` role (bare name =
  OpenRouter, `sub` = direct Anthropic subscription). Design sketch, the
  extension APIs it would use, and the open questions to settle first are in
  [omp-plan-mode-models.md](omp-plan-mode-models.md) → Wanted: plan commands.
  Nothing built; TUI-only (`sessionModes` is unavailable in print, RPC, ACP
  and subagents).

- [x] **Reconsider `skipDangerousModePermissionPrompt` and
  `skipAutoPermissionPrompt`** — settled 2026-08-12 in favour of the
  least-disruptive shape, in both repos. Neither key is a behaviour switch:
  they record *consent to a one-time dialog*, and Claude Code writes them
  back itself on accept.
  - `skipDangerousModePermissionPrompt` is now `true`. At `false` the
    bypass-permissions dialog reappears, and accepting it writes `true`
    straight through the stow symlink into the repo — dirtying the tree and
    failing the invariants test. Pinning `true` makes that write-back a
    no-op, so this can never dirty the repo again. What's given up: the
    "are you sure" dialog on entering bypass mode. Entering it still needs
    the explicit flag.
  - `skipAutoPermissionPrompt` is now **absent**, not `false`. It was a
    no-op either way — the auto-mode notice is an AND of this key and
    `hasSeenAutoModeEntryWarning` in `~/.claude.json`, which is already
    `true` here. And setting it `true` would be worse: a CLI migration
    *deletes* the key when `permissions.defaultMode !== "auto"` (it's
    unset), which is another unprompted write-through. Absent means there
    is nothing to strip and nothing to assert.
  - `claude/tests/settings-invariants.sh` updated in both repos to match
    (`== true`, and `has(...) | not`).
- [x] **Document Zed's native vim workflows** — done 2026-11-14 as the
  companion `docs/zed-vim.md` (navigation in-file / across files / tabs /
  panes / panels, Zed-specific `g`/`]`/`ctrl-w` maps, `:` commands,
  opt-ins), defaults only.
- [ ] **Adopt the Zed vim-mode keymap** — the per-key recommendations
  (borrow / default / try / skip) and the pasteable block are in
  `docs/zed-vim-keymap.md` (2026-11-14); its Status line is the tracker.
  Remaining work is living with it: paste the block (or adopted rows) into
  `zed/.config/zed/keymap.json`, where the borrow rows are staged but commented
  out (alongside `alt-]` / `alt-[`, `cmd-k cmd-v`, `cmd-k cmd-m`; the stale draft
  mirroring non-existent nvim keys and binding `g r` was removed
  2026-11-14), then flip rows to *adopted* or back to *default* as they
  prove themselves. GUIDE.md stays the owner of nvim's keys.
- [ ] **Try two cheap Zed settings** (found 2026-11-14) — both go in
  `zed/.config/zed/settings.json`; document whichever sticks in
  `docs/zed.md`.
  - `terminal.env` with `EDITOR`/`VISUAL` = `zed --wait`: `git commit` run in
    Zed's terminal then opens the message in a Zed tab, while terminals
    outside Zed keep nvim
    ([Hidden Gems 4](https://zed.dev/blog/hidden-gems-part-4)).
  - `command_aliases`: short palette names, like `gd` → `git::Diff`, `gbd` →
    `git::BranchDiff`, `tsd` → `editor::ToggleSplitDiff`. A light
    alternative to filling `keymap.json` while still learning.
- [ ] **Pick a reading font for Zed agent replies and markdown preview**
  (found 2026-11-15) — keep Hack for code, use a font made for long text
  for prose. Keys and installed candidates are in
  [zed-agent-panel-fonts.md](zed-agent-panel-fonts.md) → "Next: separate
  reading and code fonts".
- [ ] **Try resuming Zed Terminal Threads after a restart** (found
  2026-11-14) — Zed 1.28.1 recreates each thread as an empty shell, so the
  omp session has to be resumed by hand. Steps and the full background are in
  `docs/zed.md` → "Terminal Threads after a restart".
  - Cheapest: set `agent.terminal_init_command` to `"omp -c"` in
    `zed/.config/zed/settings.json`, restart Zed, and check that a restored
    thread continues the right session and starts in the project cwd. Fine
    with one thread per project; several threads would share one session.
    Keep it, or revert and note why in `docs/zed.md`.
  - If per-thread resume matters: build Zed from
    [PR #65484](https://github.com/zed-industries/zed/pull/65484)
    (`ZED_TERMINAL_THREAD_ID`) and write an omp hook plus wrapper that map
    thread id to session id. Only worth it if the cheap option isn't enough.
  - Revisit when stock Zed gets it: watch
    [zed#57428](https://github.com/zed-industries/zed/discussions/57428) and
    the release notes; drop the workaround then.
- [ ] **Resume terminal-created omp sessions as Zed ACP chats** (found
  2026-11-17) — omp ACP lists and loads terminal-owned sessions, but Zed does
  not expose them in Thread History. A generic ACP session picker/load flow is
  a good private-fork candidate; scope, verified protocol evidence, patch map,
  and acceptance test are in
  [zed-omp-external-session-resume.md](zed-omp-external-session-resume.md).
- [ ] **Richer Terminal Thread notifications in the Zed fork** (found
  2026-11-15) — the remaining gaps against omp's ACP pop-ups need Zed changes.
  Scoped in
  [zed-fork-terminal-thread-notifications.md](zed-fork-terminal-thread-notifications.md).
- [ ] **List user tasks in the Zed command palette (fork)** (found 2026-11-22)
  — the palette shows actions only, so the `cheatsheet` task can't be run from
  `cmd-shift-p` without `task: spawn`. Scoped in
  [zed-fork-palette-tasks.md](zed-fork-palette-tasks.md).
- [ ] **Look into quieting omp's "Run Command" cards in Zed** (found
  2026-11-14) — every `bash` call in an omp ACP thread draws a card with the
  full command; output is already collapsed (`expand_terminal_card: false`)
  but the header can't be hidden through Zed settings or omp config. The only
  route found is a small stdio filter between Zed and `omp acp` that drops
  `kind: "execute"` tool-call updates (execute-only variant keeps edit cards
  and Review Changes). Findings, options, and costs in
  [zed-omp-tool-call-noise.md](zed-omp-tool-call-noise.md); nothing built.
- [ ] **Get omp to show the full plan in Zed's approval card** (found
  2026-11-16) — omp's ACP plan approval sends only the first 12 lines, as
  plain text in a form, and never posts the plan to the chat. Codex and
  Claude send the full plan and approve through
  `session/request_permission`. Next: patch omp in a new session and send a
  PR (post the plan to the chat, then ask), or file the drafted issue
  instead, but not both. Patch map, tests, Zed test setup, the draft issue,
  and the open-the-file workaround are in
  [zed-omp-plan-approval-preview.md](zed-omp-plan-approval-preview.md).
- [ ] **Verify Zed autosave and the stale-buffer fix** (shipped 2026-11-14) —
  `autosave` is now `after_delay` 1000 ms to stop `settings.json` tabs going
  stale. Still to check in Zed: the `●` clears after 1s, an outside change
  reaches an open tab, and agent edits in the review view behave. If the
  stale tab returns, try `session.restore_unsaved_buffers: false`. Reasoning,
  nvim comparison, and the format-on-save policy in
  [zed-buffer-sync-and-formatting.md](zed-buffer-sync-and-formatting.md).
- [ ] **Evaluate omp local memory before enabling autolearn** —
  `memory.backend: local` is now repo-pinned through
  `omp/setup-settings.sh`. Use the automatic summary pipeline for several
  real sessions, inspect `/memory view` and `memory://root/MEMORY.md`, and
  record omissions, stale guidance, startup/model cost, and whether recalled
  context changes decisions correctly. Only then decide whether explicit
  `learn` capture earns its extra prompting surface; if it does, enable
  `autolearn.enabled` with `autoContinue: false` first and audit
  `memory://root/learned.md` before considering automatic capture turns.
  Backend comparison and data-residency questions remain in
  [omp-integration.md](omp-integration.md) → TODO.
- [ ] **Explore forking omp to customize past the extension API** —
  **reopened 2026-11-30 (omp 19.x):** `SEGMENTS` is no longer exported and
  `turn-count.ts` was removed, so the "no fork needed" conclusion below no
  longer holds; see [omp-fork-customization.md](omp-fork-customization.md).
  Previously mostly defused 2026-08-13: the status-line `SEGMENTS` record turned out to be
  importable and live-mutable from extensions, so `turn-count.ts` now
  registers a real `turn_count` segment and `#N ▂▅█` renders inside the
  native status line — no fork needed. What's left for a fork/upstream PR:
  configurable thresholds/formats, a working `setFooter`, blessing the
  registry mutation as an actual API, and the PR-ready native-segment patch
  already sitting uncommitted in `~/src/oh-my-pi`. Options ladder and costs
  in [omp-fork-customization.md](omp-fork-customization.md).
- [ ] **Revisit tracking omp settings in the repo** — `omp config set`
  rewrites `~/.omp/agent/config.yml` via atomic rename (verified 2026-08-12:
  inode changes), so stowing it would break the same way pi's `settings.json`
  would; for now `omp/setup-settings.sh`'s forced block is the repo-owned
  settings surface. If more settings need tracking, evaluate a stowed
  read-only `--config` overlay (omp never writes overlays) vs its costs —
  wrapping every launch path and shadowing `/settings` edits. Details in
  [omp-integration.md](omp-integration.md) → TODO.
- [ ] **Build the Windows WSL2 + tmux remote omp host** — run omp and all
  development tools inside Ubuntu, use `/collab` as the phone/laptop UI, and
  keep Tailscale + Windows OpenSSH as the private recovery path for starting
  WSL or reattaching after disconnects. The self-contained implementation,
  security, reboot-recovery, and Plex-regression checklist is in
  [omp-wsl2-remote-access.md](omp-wsl2-remote-access.md).
- [x] **`sync-upstream`: make `finish` verify before advancing the marker** —
  done 2026-08-12 in the private downstream fork (where the skill lives).
  `finish` was advancing `UPSTREAM_HEAD` unconditionally, so a failed
  cherry-pick chained into it silently marked the pending commits synced —
  they'd never be offered again. It now lists any pending commit with no
  evidence it landed and refuses, with `--force` for deliberate skips.
  Evidence is the `-x` provenance trailer (now added to the picks, and the
  only durable link back since the two histories share no commits) or a
  patch-id match, which alone can't survive a hand resolution against the
  fork's divergent files. Both paths are covered by fixture tests.
- [ ] **Agent view — all phases + UX follow-ups + review fixes shipped
  2026-08-10; interactive verification and branch merge outstanding** —
  cmux-style dashboard: [sidekick-agent-view.md](sidekick-agent-view.md),
  with operational internals (state machine, invariants, test recipes)
  in [sidekick-agent-view-internals.md](sidekick-agent-view-internals.md).
  On the `agent-view` branch: the view + rings + Phase 3 emitters
  (opencode/pi/cursor), then the UX-critique follow-ups (ack repair with
  defer-not-drop + `<M-u>` dismiss, leading glyph column,
  `! <label> +N` identity badge, urgent-only desktop notification via
  terminal-notifier), a three-reviewer adversarial pass (11 defects, all
  fixed), and a committed regression suite
  (`nvim/.config/nvim/tests/agentview/run.sh`). Still to do: the plan's
  interactive checklist (items 1–17) in a real UI session, then **merge
  the branch to main**; after that, the plan's "TRY THIS NEXT":
  click-to-focus notifications, and follow-up 4 (OSC 9/777 via
  TermRequest — deserves its own plan).
- [ ] **Verify the sidekick session labels + the 4-agent pool** — shipped
  2026-08-07 (display labels on `<leader>ar`/`<M-r>`/`<C-r>`; `opencode` and
  `pi` added to `AGENTS`). Everything testable headlessly passed — namespace
  collisions both directions, label GC, auto-name skipping label-occupied
  numbers, the four presets resolving to the right binaries. What's left needs
  a real UI, in one `env -u NVIM nvim` session:
  1. **`<C-r>` in the `<leader>al` picker.** It closes, prompts, then reopens
     (`vim.ui.input` is async and snacks owns the picker's own input window).
     Confirm the reopen isn't jarring; if a nested input turns out fine, the
     hook can switch to an in-place `picker:find()`.
  2. **`<M-r>` from terminal mode.** No precedent in this config for prompting
     out of a terminal buffer, and sidekick's own WinEnter/TermEnter autocmds
     call `startinsert`/`stopinsert` — check the input takes keystrokes and
     returns focus in the right mode.
  3. **`u` in an opencode and a pi panel.** Both should undo the last input
     edit. 0x1F is right per vendor docs + pi-tui's decoder, but neither was
     pressed for real. If opencode misbehaves, do **not** try Ctrl+Z — that's
     its `terminal_suspend` (only its Windows build reuses `ctrl+z` for undo).
  4. ~~**Context refs on the new agents.**~~ *Closed 2026-08-07 — no change
     needed, nothing to test.* `<leader>at`/`af`/`ac` send `ai_context.lua`'s
     `@file#L<n>` globally, and the worry was that opencode/pi would choke on
     the `#L` suffix. They can't: **neither resolves a pasted `@` ref into an
     attachment at all.** pi calls `processFileArguments` only on command-line
     `@file` args (`main.js:141`) — its TUI `@` is an autocomplete trigger with
     no post-submit text scan. opencode is the same by its own issue tracker
     (#2129): a literal `@path:10:20` doesn't pre-create an attachment, "the
     agent will usually naturally make the tool call to read the file". So on
     those two the ref is text the model acts on, and the shape only has to be
     legible — which `#L` is, while also being the machine-parsed form on
     claude and cursor. Per-agent overrides would buy nothing.
- [ ] **Verify the opencode + pi themes by eye** — both were wired into the
  `theme` switcher on 2026-08-07 but neither could be confirmed from an agent
  session: opencode's appearance detection needs a real terminal to answer its
  OSC 11 background query (a captured pty has nothing to reply), and pi won't
  start in a pty *and* needs `OPENROUTER_API_KEY` set. Three checks, in a real
  Ghostty window:
  1. **opencode follows the terminal.** `theme dark`, launch `opencode`, confirm
     it comes up dark; `theme light`, launch a *new* one, confirm light. Already-
     open sessions are expected NOT to change — it reads the background once at
     startup. If it doesn't follow, the `system` theme isn't picking up
     Ghostty's background; try `catppuccin` (true-color, adaptive, but Mocha
     instead of Dracula on the dark side).
  2. **pi recolors live.** With `pi` open, run `theme toggle` in another pane —
     the running session should repaint. This is the one behavior taken purely
     from pi's docs ("pi reloads the active custom theme file automatically");
     if it doesn't fire, the fallback is restarting pi, and the palettes are
     still correct. Treat the doc claim as unproven — opencode's docs promised
     custom-theme support its binary doesn't implement.
  3. **The ported palettes look right.** `pi/.pi/agent/themes/{catppuccin-latte,
     dracula}.json` were validated against pi's schema (all 51 required tokens,
     no unknown keys, every `vars` reference resolves) but never rendered. Check
     the syntax-highlighting and diff colors in particular, since those were
     mapped by hand rather than copied from an existing pi theme.
- [ ] **Does Ghostty repaint on a scripted appearance change?** — open question
  from 2026-08-07. After `theme light`, macOS reported light through both
  `defaults read -g AppleInterfaceStyle` (absent) and System Events (`dark mode:
  false`), and all three theme state files were Latte, but the Ghostty window
  was still rendering dark. Ghostty is supposed to resolve `theme = light:…,dark:…`
  (`ghostty/.config/ghostty/config:12`) against the system appearance on its own,
  which is exactly why the `theme` script doesn't touch it. Unresolved whether
  it's a stale-notification bug in Ghostty 1.3.1, something specific to
  `osascript`-driven changes, or just a screenshot taken mid-flip. Next time it
  happens: press **Cmd+Shift+,** (reload config) and see if it repaints. If it
  does, the script may need to nudge Ghostty rather than assuming the native
  follow works — which would undo the "Ghostty needs no script involvement"
  premise the [Unified theme switching](../README.md#unified-theme-switching)
  section is built on, and applies equally to opencode, which rides the same
  terminal palette.
- [ ] **Restow pi on any machine deployed at 85823a2** — for the few commits
  before 141c441, pi was a full stow package including `settings.json`, so a
  machine set up in that window has `~/.pi/agent/settings.json` symlinked into
  the repo — pi would write its runtime state (`lastChangelogVersion`,
  `/settings` edits) straight into the working tree. After pulling: `stow -R
  --no-folding pi` then `bash pi/setup-settings.sh`. Machines set up before or
  after the window are unaffected; delete this once every machine has pulled
  past it (2026-08-07).
- [ ] **Re-enable Ghostty `copy-on-select` once multi-line copies work** —
  disabled 2026-07-20 because Ghostty writes hard line breaks to the macOS
  pasteboard as NUL instead of newline, so every multi-line selection pastes
  as a single line. When re-enabling, the value must be `clipboard`, not
  `true`. Details and the byte-level evidence in [Ghostty copy-on-select
  mangles multi-line copies](#ghostty-copy-on-select-mangles-multi-line-copies)
  below; still unverified whether it's Ghostty-wide or specific to the Claude
  Code pane.
- [ ] **Adopt zmx for persistent terminal sessions** — nvim terminals and
  sidekick Claude sessions currently die with nvim, and Ghostty restores layout
  but not contents; all three are the same root cause (the client owns the PTY).
  Background, goals, and open questions in
  [zmx-session-persistence.md](zmx-session-persistence.md) (2026-07-26).
  Reboot ending every session is accepted and out of scope. Next step is a
  spec: session naming, lifecycle/reaping, and the Ghostty launch shape — not
  installing anything yet.
- [ ] **Evaluate the dropbar breadcrumb, and tune what it shows per filetype** —
  on trial 2026-07-28 behind `<leader>tw` (2nd attempt; first reverted
  2026-07-03). Two decisions, in order:
  1. *Does it earn its row?* It duplicates the treesitter-context sticky
     header's scope chain; the two stack, but cost up to 4 rows off the top of
     **every** window (1 winbar + `max_lines = 3`, multiwindow). If the
     duplication is the problem rather than dropbar itself, try `max_lines = 1`
     before dropping either.
  2. *If it stays, tune the contents.* `bar.sources` is already a
     `fun(buf, win)` upstream, so per-filetype content is a supported hook —
     stock is `path + markdown` / `terminal` / `path + (lsp || treesitter)`.
     Knobs: drop `path` where the statusline already shows the filename;
     `sources.path.max_depth` (16); `sources.lsp.valid_symbols` and
     `sources.treesitter.valid_types` to cut noisy kinds down to the
     `module > Class > method` spine; `bar.truncate`.
  Verdict → [nvim-backlog.md](nvim-backlog.md)'s dropbar entry; setup in
  `nvim/.config/nvim/lua/breadcrumbs.lua`, prose in [GUIDE.md → Breadcrumbs
  (dropbar)](../nvim/.config/nvim/GUIDE.md#breadcrumbs-dropbar).
- [ ] **Saved picker searches** — save a search when you run it so you can
  re-run it later. A feature to add to the picker.
- [ ] **Fuzzy-filter the grep-selection picker (`<leader>ss`) on the whole
  match, not just its first line** — a word on a match's 2nd/3rd line can't
  currently narrow the list (2026-07-21). Trade-off: noisier matching. Knob
  is the `text` field in `pickers/grepselection.lua`'s `parse()`. Option to
  try, not a decision.
- [ ] **Review and adopt the plans/ hygiene conventions** — status-header
  template, prune-on-land rule, anchor-citation convention, `plans-audit`
  skill sketch. Proposal saved in [plans-hygiene.md](plans-hygiene.md)
  (2026-07-18); nothing in force until adopted.
- [ ] **Try smart path shortening in the symbol picker's path column** — the
  column now truncates from the left (`…s/pickers/symbols.lua:42`, 2026-07-20)
  so the filename always survives, but a component-wise squeeze
  (`n/./n/l/pickers/symbols.lua`) would fit the *whole* path in the same 38
  cells. Option to try, not a decision; `PATH_WIDTH` in
  `nvim/.config/nvim/lua/pickers/symbols.lua` is the other knob.
- [ ] **Try filename-first path display in snacks pickers** — list currently
  left-truncates (40-cell default, 60 for files/`<leader>sf`);
  `formatters.file.filename_first = true` would show `order.go packages/…/`
  instead. Option to try; see
  [GUIDE.md → Path display](../nvim/.config/nvim/GUIDE.md#picker-path-display).
- [ ] **Tune picker path display `PATH_MAX` / `PATH_MAX_BY_SOURCE`** — default
  40 cells, `files = 60` for `<leader>sf` in `picker.lua` (2026-07-23); raise
  or lower per source if a list feels too tight or too long. See
  [GUIDE.md → Path display](../nvim/.config/nvim/GUIDE.md#picker-path-display).
- [ ] **Try on-demand full-path notify in pickers** — flash/notify the full
  path for the current row without changing list/border chrome (`<C-y>`
  already yanks it). Option to try; see
  [GUIDE.md → Path display](../nvim/.config/nvim/GUIDE.md#picker-path-display).
- [ ] **Try an LSP-only custom path format** — per-source `format` on
  `lsp_references` / `lsp_definitions` only (e.g. two-line path + snippet),
  leaving files/grep alone. Option to try; see
  [GUIDE.md → Path display](../nvim/.config/nvim/GUIDE.md#picker-path-display).
- [ ] **Review snacks' default picker keymaps for inspiration** — hoisted from
  [telescope-vs-snacks-picker.md](telescope-vs-snacks-picker.md)'s
  post-migration TODO (#2) when that doc was shrunk (2026-07-18).
- [ ] **Mine linkarzu's snacks-picker post for setup ideas** — hoisted from the
  same post-migration TODO (#8).
- [ ] **Finish large-file protection's deferred per-subsystem guards**
  (gitsigns / satellite / auto-save + `:LargeFileRestore`) — see
  [large-file-protection.md](large-file-protection.md) → TODO. The sidekick-NES
  guard that was also on this list is moot: NES was removed 2026-07-20.
- [ ] **Finish verifying Go debug/test** — two interactive checks never closed.
  (1) The `-test.run` **state-leak**: `<leader>nd` on `TestDescribe`, terminate,
  then `<leader>nd` on `TestMax` — the second session must stop in `TestMax`, not
  back in `TestDescribe`. The fix (a `dap_manual_config` *function*, not a table)
  is proven in a simulated harness but never on a real session. (2) The targets
  picker's **abort/kill**: `<leader>dR` on a big module, `<Esc>` mid-load, then
  `pgrep -f "go list"` — nothing should linger. See
  [go-run-debug-test.md](go-run-debug-test.md) → Verification.
- [x] **Unify yank.lua's `yc`/`yC` ref format with sidekick's `#L`** — done
  2026-08-07. They emitted `@path:42-58` while `ai_context.lua` emitted
  `@path#L42-58`; the colon shape turned out to be documented nowhere, and
  `@file#L100-110` is Claude Code's actual mention syntax, so `yc`/`yC` were
  producing a "Claude reference" Claude doesn't parse as a range. Both now emit
  `#L`, which also matches GitHub permalinks. Not routed through
  `ai_context.M.ref` on purpose — that one is cwd-relative and self-quotes,
  while `yc`/`yC` are repo-relative/absolute for sharing outside the checkout.
- [ ] **Collapse the sidekick detach sweep's 9 `State.get` calls into 1** — all
  9 filter the same snapshot, so the sweep re-scans the world 9× for nothing.
  Harmless today (~0.05ms/call post-`88cb662`), but it's the multiplier that
  turned a 65ms backend scan into a ~590ms freeze — do it before enabling mux.
  See "Performance" in
  [sidekick-multi-claude-sessions.md](sidekick-multi-claude-sessions.md).
- [ ] **Evaluate [edgy.nvim](https://github.com/folke/edgy.nvim) per-edge** —
  UI/UX evaluation plan in [edgy-ui-ux.md](edgy-ui-ux.md) (2026-07-27):
  staged bottom → left → right trial, verdict per edge. Start with Stage 0
  (`splitkeep = "screen"` + a run-output marker filetype), which pays off
  even if edgy is rejected. Supersedes nvim-backlog.md's one-paragraph
  "Unified stacked edgebar" entry.
- [ ] **Evaluate [avante.nvim](https://github.com/yetone/avante.nvim)** — a
  Cursor-style AI plugin (inline suggest + one-click apply, "Zen Mode" agent,
  multi-provider, project `avante.md` instructions). Overlaps sidekick.nvim
  (CLI agents), so the question is whether it *replaces* it or just adds a
  second AI surface — and since Copilot's removal (2026-07-20) it would also be
  the only inline-suggestion source, which changes the calculus. Note the costs:
  needs a build step (Rust/Cargo or a prebuilt binary fetch) and its own API
  keys, plus plenary + nui.
- [ ] **Wire treesitter text objects and navigation** — `af`/`if`, `ac`/`ic`,
  `aa`/`ia`, `al`/`il` select, plus `]f`/`[f`/`]F`/`[F`/`]k`/`[k` jump. Plugin
  already installed. See [treesitter-textobjects.md](treesitter-textobjects.md).
  Related: the [mini.ai](https://github.com/nvim-mini/mini.ai) eval below —
  that plan defers the `o`/`d`/next-last text objects to it.
- [ ] **Evaluate [mini.ai](https://github.com/nvim-mini/mini.ai)** — fits the
  existing mini.* family (mini.icons/notify/bufremove are in use; mini.surround
  itself is still only queued in [nvim-backlog.md](nvim-backlog.md), not
  installed). Would unblock the
  `o`/`d`/next-last text objects that
  [treesitter-textobjects.md](treesitter-textobjects.md) defers on needing it
  (its "Shortlist of shortcuts to consider" table).
- [ ] **Evaluate [claudecode.nvim](https://github.com/coder/claudecode.nvim)** —
  implements the Claude Code IDE protocol (what `/ide` and the VS Code
  extension speak). Why: it adds what sidekick's terminal embedding can't —
  Claude's proposed edits arrive as **native nvim diffs** to accept/reject
  in-editor, and selection/open-file context is shared automatically instead
  of via explicit `<leader>at`/`<leader>ap` sends. Would complement, not
  replace, the sidekick setup in `ai.lua`; evaluate coexistence first.
- [ ] **Evaluate [flash.nvim](https://github.com/folke/flash.nvim)** — labeled
  jump motion, already scoped in [nvim-backlog.md](nvim-backlog.md) ("Editing
  power & motions"): `s` labeled jump, `S` treesitter-node select, `r`/`R`
  remote in operator-pending. Known conflicts noted there (`s` = core
  substitute, `S` overlaps the hand-built structural select). Config example:
  <https://tduyng.com/blog/neovim-enhance-editing-experiences/> (2026-07-21);
  same post's other picks: grug-far already shipped, noice.nvim rejected,
  yanky.nvim in nvim-backlog.md's Smaller wishlist as a maybe.
- [ ] **Adapt neotest to the workflow** — see
  [neotest-workflow.md](neotest-workflow.md). Three parts: a fuzzy test
  picker (`<leader>ns`'s tree lists every test but isn't *searchable*), the
  panel placement (neotest is entirely unconfigured, so the summary opens on
  the **right edge — the same one sidekick's CLI owns** — and is registered
  in none of the three panel registries), and a run-the-whole-suite key
  (`<leader>nf` stops at file scope). Main open decision in the plan: move
  the summary to the left edge and join the `<leader>e`/`<leader>o` swap
  group, or generalize the coordinator to per-edge groups.
- [ ] **Build the Python debug/test stack** — spec'd and thrice-reviewed in
  [python-debug-test.md](python-debug-test.md). Two follow-on decisions it
  deliberately leaves open: (1) **what is a Python "run target"?** — the
  `pickers/pytargets.lua` analogue of `go list` (`__main__` scripts?
  `[project.scripts]`? `python -m pkg`?), which is what finally binds
  `<leader>dR` for Python; (2) whether `dap-python.debug_selection()` (debug a
  visual selection — no neotest equivalent) deserves a key.
- [ ] **Evaluate [vim-herdr-navigation](https://github.com/paulbkim-dev/vim-herdr-navigation)**
  — a herdr plugin (`herdr plugin install paulbkim-dev/vim-herdr-navigation`),
  not an nvim one: unifies `Ctrl+h/j/k/l` across herdr panes and nvim splits
  (vim-tmux-navigator ported to herdr). This config already binds those keys
  to `<C-w>h/j/k/l` (`nvim/.config/nvim/lua/keymaps.lua:122-125`) plus
  terminal-mode versions for sidekick terminals
  (`nvim/.config/nvim/lua/utils.lua:40-43`), so it would extend an existing
  keybinding rather than add a new one. Caveat found before adopting: its
  nvim-side maps are normal-mode only, so sidekick's terminal-mode
  `<C-h/j/k/l>` wouldn't fall through to herdr panes without also extending
  `utils.lua` — decide whether that's worth doing before installing. Needs
  `jq` (already a dependency here) and herdr ≥0.7.0 (have 0.8.0). See
  README → "Herdr".
- [ ] **Evaluate [llmtrim-herdr](https://github.com/fkiene/llmtrim-herdr)** —
  a herdr plugin (`herdr plugin install fkiene/llmtrim-herdr`) that
  compresses every agent pane's requests (-31% input / -74% output, per its
  own measurements) with a per-pane savings badge — the herdr-pane equivalent
  of the `rtk` hook already wired into Claude Code
  (`claude/.claude/settings.json`). Check whether it double-compresses
  alongside rtk on the same Claude pane (rtk hooks Claude's own PreToolUse
  Bash output; this operates at the terminal-pane layer, so they may not
  actually overlap — unverified) before enabling both.
- [ ] **Sync Vorssaint settings across machines** — installed 2026-08-23
  (README → "Vorssaint"); nothing is tracked yet. It keeps everything in the
  plain `NSUserDefaults` domain `com.vorssaint.utils` (no sandbox container, no
  `Application Support` dir), so stowing the plist under `~/Library/Preferences`
  can't work: verified 2026-08-23 that the first `cfprefsd` write replaces the
  symlink with a regular file and the repo copy never sees the change — reads
  follow the symlink until then, so it looks managed right up to the moment it
  silently detaches (same class as omp's `config.yml` above). Pick between the
  app's own export/import (writes `Vorssaint Settings.plist`, GUI-only) and
  `defaults export`/`import com.vorssaint.utils` in a
  `vorssaint/setup-settings.sh`, on the `omp/`/`pi/` pattern. The domain is 16
  real keys plus ~50 `featureAvailable.*` booleans and no secrets, so either is
  repo-safe; the open cost is re-exporting after every settings change.

- [ ] **Look into Orca Bots** (wanted 2026-11-22) — Orca's persistent agents
  that take jobs from chat, Slack, GitHub, Linear, a schedule, or a webhook and
  hand code changes to workers in their own worktrees (docs:
  <https://orca.dev/docs/bots>). Open questions: whether they earn a place next
  to [Herdr](../README.md#herdr); the connector trade-offs (Slack/GitHub/Linear
  need an Orca sign-in, and Slack config tokens are stored in Orca Cloud); that
  bots live in Orca's app state, so they won't carry across Macs via stow; and
  that the default chat permission is "Full access". Nothing set up.

## Known fragility

Deliberate dependencies on other plugins' *private* internals. Each breaks
silently (or throws) when upstream refactors — nothing else will flag them, so
re-check this list after a `:PackUpdate`. Add an entry whenever a change
knowingly reaches into private API.

- **`picker.lua` → snacks picker internals (two monkey-patches).**
  `Snacks.picker.format.filename` is wrapped relying on the private
  `{ '', resolve = fn }` chunk shape (path-width cap), and
  `Snacks.picker.preview.file` is wrapped copying upstream's
  `preview_title`/`title` precedence (full path in the preview border). A
  snacks refactor makes both stop applying *silently* — paths expand to full
  width, preview titles revert to basename. Check: open `<leader>sg`, confirm
  paths are capped and the preview border shows the item's path.
- **`grugfar.lua` → grug-far private fields.** The `<localleader>S`
  search/replace swap reads `inst._context` / `inst._buf` and the internal
  `grug-far.inputs` module, with no pcall — an upstream rename throws on
  keypress. Check: `<leader>sR`, type something in search, `<localleader>S`.
- **`plan-critique.ts` → omp `InteractiveMode.prototype.showPlanReview`.**
  Wraps the unexported TUI host method from `@oh-my-pi/pi-coding-agent/modes/interactive-mode`
  (plus `config/registry` and `config/model-resolver`) to inject **Critique plan (subagent)**,
  shadow `slider.onChange`, and funnel selection into `onFeedbackChange` + `"refine"`.
  Degrades to stock `Plan Review` if the module or method moves. Check after `brew upgrade omp`:
  `bun omp/tests/plan-critique-smoke.ts`; details in [omp-plan-critique.md](omp-plan-critique.md#upkeep).

---

<a id="ghostty-copy-on-select-mangles-multi-line-copies"></a>

## Ghostty copy-on-select mangles multi-line copies

Findings from the 2026-07-20 investigation, kept here rather than as its own
plan — it's a one-setting problem with a one-line workaround.

**Symptom.** Selecting multi-line text in Ghostty and pasting it into nvim
yields a single line, with the line breaks rendered as `^@`.

**Cause.** Ghostty writes hard line breaks to the macOS pasteboard as NUL
(`0x00`) rather than newline (`0x0A`). Confirmed with `od -c` straight off
the pasteboard, no editor in the path:

```
$ pbpaste | od -c | head -2
0000000    S   a   m   p   l   e       H   e   a   d   i   n   g  \0  \0
0000020    T   h   i   s       i   s       a       b   o   l   d       s
```

Everything downstream is behaving correctly: `systemlist('pbpaste')` returns
one item because there is nothing to split on, and nvim renders the NULs as
`^@`. Soft-wrapped continuation lines are joined with a space correctly — only
hard breaks are affected.

**Ruled out.** nvim's clipboard provider (stock `pbcopy`/`pbpaste`, health
check clean), `g:clipboard` (nil, and no plugin sets it), this repo's
`setreg` calls, and any multiplexer (none in use). A headless run of the same
config pastes multi-line text correctly.

**The `true` vs `clipboard` trap.** `copy-on-select = true` prefers the
*selection* clipboard, which on macOS `pbpaste` and other apps cannot read —
so it silently copies nothing to the system clipboard. It does not avoid the
NUL bug either. If the setting is ever re-enabled, it must be `clipboard`.

**Current state.** `copy-on-select = false` in
`ghostty/.config/ghostty/config`. ⌘C is unaffected and still copies
multi-line text correctly.

**Open.** Whether this affects all Ghostty selections on macOS or only the
Claude Code pane — the minimal shell reproduction (select three lines of
`printf` output, then `pbpaste | od -c`) was never run to completion. Worth
settling before filing upstream, since a terminal mangling every multi-line
copy is a big enough bug that it would likely already be known. Ghostty
1.3.1, installed 2026-03-13; the setting itself landed 2026-07-17 in
`7d5912a`, which is why this appeared to be a recent regression.

**Workaround if upstream is slow.** A custom `g:clipboard` whose paste
function splits on `\0` as well as `\n` makes nvim immune regardless of
fault, and would let `copy-on-select` be re-enabled for nvim's benefit even
while the bug is live. Goes in `nvim/.config/nvim/lua/configs.lua`, next to
the existing clipboard comment (~line 15):

```lua
-- Ghostty writes hard line breaks to the macOS pasteboard as NUL, so the
-- stock provider sees one line. Split on both NUL and newline.
local function paste()
  local f = io.popen('pbpaste', 'r')
  if not f then return {} end
  local raw = f:read('*a') or ''
  f:close()
  return vim.split(raw, '[\n%z]')
end

vim.g.clipboard = {
  name = 'pbcopy-nul-tolerant',
  copy = { ['+'] = 'pbcopy', ['*'] = 'pbcopy' },
  paste = { ['+'] = paste, ['*'] = paste },
}
```

`io.popen` is load-bearing: `vim.fn.system()` converts NUL to SOH (`\1`) on
the way back, so a `%z` split against it silently matches nothing. Verified
2026-07-20 against a NUL-separated pasteboard (splits correctly), a normal
newline pasteboard (unchanged), and copying (still writes newlines).

Cost of adopting it: this config currently sets no `g:clipboard` at all, so
it trades a stock, zero-maintenance provider for a hand-rolled one that is
macOS-only and papers over someone else's bug. Prefer the upstream fix if it
arrives.

---

Grouped by state, not priority.

## Active — outstanding work with momentum

- [omp-gemini-decision-2-trial.md](omp-gemini-decision-2-trial.md) — compare
  Gemini Decision 2 with omp’s stock Auto judge on paired prompts, keeping
  OpenRouter ZDR on and leaving the coding-model ladder and Zed defaults alone.
- [nvim-parallel-agents/](nvim-parallel-agents/README.md) — research and
  scoping (started 2026-11-22) for Zed-style parallel agents in nvim: a Zed
  feature survey, Zed design lessons for Lua, keep-vs-replace sidekick,
  isolation/topology models, and worktree switching from the main root.
  Research done; triage not started. Mirrored in the private fork.
- [sidekick-agent-event-pipeline.md](sidekick-agent-event-pipeline.md) — a
  cmux-style event pipeline so nvim knows which Claude session needs input / is
  done / is idle (pipeline first, UI later). The UI now has its own plan:
  sidekick-agent-view.md below.
- [sidekick-agent-view.md](sidekick-agent-view.md) — the agent view MVP:
  `<leader>av` dedicated tabpage with a left agent-list sidebar +
  embedded agent terminal, cycling, and two-tier attention glyphs
  consuming the event pipeline (`agentview.lua` + `agent_events.lua`).
  All three phases + the UX-critique follow-ups + review fixes landed
  2026-08-10; interactive verification of the full checklist is the
  remaining open item, then merging the `agent-view` branch.
- [sidekick-agent-view-internals.md](sidekick-agent-view-internals.md) —
  agent-facing companion to the above: the shipped state machine as a
  truth table, the invariants, the sidekick internals we depend on,
  headless-testing recipes, retreat positions, and the regression suite
  (`nvim/.config/nvim/tests/agentview/run.sh`). Read before editing
  `agent_events.lua`/`agentview.lua`.
- [sidekick-windowless-prewarm.md](sidekick-windowless-prewarm.md) — real
  windowless CLI-start API to replace the hidden-float pre-warm hack; interim
  hack shipped, Phase C (upstream PR) + Phase D (simplify `ai.lua`) still open.
- [sidekick-cursor-support.md](sidekick-cursor-support.md) — add Cursor
  (`cursor-agent`) as a second agent beside Claude in the flat session pool
  (`<leader>an` agent picker is the single creation door, agent-aware
  naming/fork, pool-wide switch/cycle). UX locked 2026-07-21 (rev. 2026-07-22);
  implemented 2026-07-22, all manual verification passed. **Partly superseded
  2026-08-07** — `opencode` and `pi` joined `AGENTS` (so "the two agents" reads
  as four) and the `u` handling became an allowlist table; the UX rationale
  still holds. Only open item left from it: the hardcoded picker ranking.
- [rustrover-nvim-parity.md](rustrover-nvim-parity.md) — how much of RustRover's
  edge (SSR, batch clippy fixes, refactor previews, debugger visuals, DB/HTTP/
  coverage tooling) can be closed in the existing rustaceanvim setup.
  SSR (`<leader>cs`) and batch clippy-fix (`<leader>cF`) shipped 2026-07-17;
  the rest (refactor preview, debugger visuals, bundled tooling, and the
  genuinely protocol-level gaps — Cargo.toml-aware rename,
  move-with-import-fixup, data breakpoints, memory view) still open.

## Ready to build — self-contained specs, not started

- [omp-wsl2-remote-access.md](omp-wsl2-remote-access.md) — deploy a Windows
  desktop as a 24/7 omp host without running omp on Windows: Ubuntu WSL2 owns
  the Linux-native repositories and tools, tmux survives client disconnects,
  `/collab` serves the phone/laptop UI, and Tailscale + Windows OpenSSH provides
  a private start/recovery path. Includes exact phases, security boundaries,
  reboot behavior, operations, and end-to-end/Plex acceptance checks.
- [python-debug-test.md](python-debug-test.md) — Python debugging (nvim-dap-python
  + debugpy) and testing (neotest-python), the Rust/Go stacks' missing sibling —
  plus the venv convention neither of them needed (`uv` creates it,
  `<project>/.venv` is the contract, one resolver feeds pyright + debugpy +
  neotest). Three times adversarially reviewed; the targets picker is deferred.
- [neotest-workflow.md](neotest-workflow.md) — use neotest more by removing the
  friction: a fuzzy test picker, panel placement (it's unconfigured today, so
  the summary contests the right edge with sidekick), and a suite-run key.
- [harpoon2.md](harpoon2.md) — persistent, ordered per-project file bookmarks
  (`<leader>1`–`<leader>5`).
- [treesitter-textobjects.md](treesitter-textobjects.md) — semantic
  select/move/swap text objects (`af`/`if`/`ac`/…), plus a LazyVim mini.ai delta.
- [neovide-path-env.md](neovide-path-env.md) — a stow-managed `~/.zshenv` so
  GUI-launched Neovide inherits the terminal PATH (LSPs/formatters).
- [ghostty-followups.md](ghostty-followups.md) — successor to the now-deleted
  `ghostty.md` migration plan. Two leftover open items (status bar,
  `ApplePressAndHoldEnabled`), plus a
  researched list of Ghostty 1.3 features (command palette, quick terminal,
  split zoom, `window-save-state`, shaders, …) not yet used in the config.

## Backlog

- [nvim-backlog.md](nvim-backlog.md) — the single Neovim enhancement backlog
  (consolidated from the Zed/VS Code/JetBrains gap analyses + the LazyVim /
  LunarVim comparison passes + the old TODO wishlist; 2026-07-18 it also
  absorbed the edgy.nvim unified-edgebar research, the sidekick split↔float
  toggle sketch, and keymap-tracker's Track C2/C3 promotion candidates).
- [edgy-ui-ux.md](edgy-ui-ux.md) — per-edge UI/UX evaluation of edgy.nvim
  (2026-07-27): what each screen edge gains, the hand-rolled layout code a
  successful adoption would delete (`buffers.lua` coordinator, QuitPre
  sidebars-quit, stickybuf, sidekick's edge promotion), staged trial with
  kill criteria. Expected verdict: bottom likely, left maybe, right no.
- [zmx-session-persistence.md](zmx-session-persistence.md) — background +
  motivation (no spec yet, 2026-07-26): adopt [zmx](https://github.com/neurosnap/zmx)
  so the shell outlives its client — nvim terminals and Claude sessions survive
  `:qa` and crashes, and Ghostty gets contents back to pair with the layout
  `window-save-state` already restores. Persistence without a multiplexer; it
  re-hydrates clients using Ghostty's own extracted VT engine. Carries the
  Ghostty #1847 status (open 2 years, no maintainer design engagement) so that
  isn't re-researched.
- [dap-breakpoint-persistence.md](dap-breakpoint-persistence.md) — research:
  persist nvim-dap breakpoints across restarts (plugin pair vs an ~80-line
  DIY, git-root-keyed); read harpoon2's storage model before deciding.
- [git-worktree-nvim-plugin.md](git-worktree-nvim-plugin.md) — research:
  worktree-switching plugins vs plain `cd` + fresh nvim; narrowed to
  do-nothing / Juksuu / afonsofrancof. Reach for it if worktree switching
  gets frequent.
- [plans-hygiene.md](plans-hygiene.md) — proposal (not adopted): conventions
  for this directory itself — status headers, prune-on-land, anchor citations,
  a `plans-audit` skill — distilled from the 2026-07-18 consolidation. See the
  TODO entry above.
- [zed-omp-preset-agents.md](zed-omp-preset-agents.md) — parked option
  (2026-11-14): extra `agent_servers` entries running `omp acp --model
  @<role>` so Zed's new-thread menu doubles as an omp preset picker with the
  role's thinking level. The scoped model dropdown shipped instead; revisit
  if most Zed omp threads start on the same one or two non-default presets.
- [zed-terminal-thread-agent-picker.md](zed-terminal-thread-agent-picker.md)
  — proposed (2026-11-15): `+ > Terminal` is one entry with one
  `terminal_init_command`, so it can't offer separate claude and omp
  terminals. Preferred: point the init command at a stowed `zagent` zsh
  function that asks claude / omp / shell. Also records the by-hand status
  quo and an unverified keymap launcher. Nothing built.
- [zed-fork-terminal-thread-notifications.md](zed-fork-terminal-thread-notifications.md)
  — idea (2026-11-15): Zed fork changes for richer Terminal Thread pop-ups
  (option to skip the Dock bounce, re-notify after dismiss, caption from
  OSC 9/777, OSC 7501 status).
- [zed-fork-palette-tasks.md](zed-fork-palette-tasks.md) — idea (2026-11-22):
  Zed fork change to list `tasks.json` tasks in the command palette.
- [zed-claude-stop-bell.md](zed-claude-stop-bell.md) — implemented
  (2026-11-15): instant Claude bell hooks for Zed Terminal Threads (captioned
  pop-ups) and Ghostty (Dock bounce), how they compare with omp's ACP
  notifications, and how they compare.
- [zed-omp-tool-call-noise.md](zed-omp-tool-call-noise.md) — open idea
  (2026-11-14): omp's `bash` calls render as full-command "Run Command" cards
  in Zed; no Zed or omp setting hides the header. Documents what each side
  sends, and the options (fewer bash calls, an ACP filter wrapper, Terminal
  Threads, upstream requests); recommends trying an execute-only filter.
- [zed-omp-plan-approval-preview.md](zed-omp-plan-approval-preview.md) —
  research, patch plan and draft issue (2026-11-16): why omp's plan approval
  in Zed shows a 12-line plain-text preview, how codex-acp and
  claude-agent-acp show the full plan and approve through
  `session/request_permission`, where to patch omp and how to test it in
  Zed, the draft issue, and the workaround (open the session's plan file).
- [zed-buffer-sync-and-formatting.md](zed-buffer-sync-and-formatting.md) —
  decision record (2026-11-14): why a Zed tab went stale, how Zed reloads
  buffers and saves omp's writes, the nvim comparison, the autosave and
  format-on-save choices, and the pending checks. Prune once verified.
- [zed-settings-churn.md](zed-settings-churn.md) — decision record
  (2026-11-14): Zed rewrites `settings.json` (`agent.default_model`, omp's
  `default_config_options`) through the stow symlink on every model or mode
  pick. Chosen: accept the drift and commit it. Records what writes the block
  and the rejected options (delete the block, git clean filter,
  `--skip-worktree`, copy instead of symlink).
- [omp-plan-mode-models.md](omp-plan-mode-models.md) — decision record
  (2026-11-16): how omp picks the plan-mode model. In the terminal it is
  `modelRoles.plan` (`--plan`/`PI_PLAN_MODEL` per launch); in Zed (ACP) plan
  mode ignores that role and the model dropdown decides. Chosen: keep the
  `plan` role on the most-used planning model and override per launch. Records
  the tested behavior, including headless `--plan-yolo` ignoring the plan
  model, a live Zed run that planned on the wrong "Terra", and the wanted
  `/planopus`-style commands.
- [omp-plan-critique.md](omp-plan-critique.md) — shipped decision record
  (2026-11-19): adds **Critique plan (subagent)** inside omp's TUI `Plan Review`
  modal (`omp/.omp/agent/extensions/plan-critique.ts`), reusing the `continue with`
  model slider to critique on that role's exact `provider/model-id[@upstream][:level]`,
  post a TL;DR via `out://`, revise `local://<slug>-plan.md`, and re-open review.
  Documents the 18.18 vs 18.22 `showPlanReview` signature shift, what the three
  stock Approve modes do to context, why `"refine"` + default `task` beat direct
  `runStructuredSubagent` or `agent: "reviewer"`, and post-upgrade upkeep.
- [omp-model-setup-2026-11.md](omp-model-setup-2026-11.md) — decision record
  (2026-11-16), a compressed digest of the whole omp model-setup session: what
  exists now and who owns it, every decision with what was rejected (per-call
  allowlist, `*-sub` naming, Fable on the subscription because of ZDR, the
  substitute-and-report rule, Zed picker without `oa-*`), the evidence, traps
  hit, review history and open items. Start here for the why; the
  `omp-models-sync` skill is the how-to.
- [omp-model-ladder.md](omp-model-ladder.md) — decision record (2026-11-18,
  revised 2026-11-19): which models the omp cycle uses, in what order, and why
  (Terra default, Sol, then Neon or Opus on coding benchmarks; Sonnet as a side
  step; Fable last; Haiku only step-down; Astra and Carbon dropped; the
  OpenRouter Auto Code router removed because it only routed measured models
  and omp hid the routed one), with the Artificial Analysis coding and general
  numbers behind it, what was not adopted, and the checklist to redo the
  ladder when new models ship.
- [zed-spell-check.md](zed-spell-check.md) — decision record (2026-11-15):
  which Zed spell-check extension to use. Chosen: Codebook (code-aware
  identifiers, comments, strings); Typos as noise fallback, Harper for prose,
  LanguageTool skipped (niche Zed extension, needs Java). Codebook installed
  via `auto_install_extensions`.
- [zed-agent-panel-fonts.md](zed-agent-panel-fonts.md) — decision record
  (2026-11-15): which settings size the agent panel (chat vs π terminal
  threads), why replies went monospace at 17 with the message box and code at
  15, Zed defaults and docs example, what other users run. Next: separate
  reading and code fonts.

## As-needed toolkit — known-good options, not scheduled work

Not active, not backlogged, not parked-with-a-trigger — these are researched,
ready-to-install answers to a need that hasn't shown up yet. No revival
condition to watch for; just reach for one when the matching need is
actually real. Detail for each lives in
[rustrover-nvim-parity.md](rustrover-nvim-parity.md) → "Bundled tooling".

- **HTTP client** — `kulala.nvim`. Write requests in a plain `.http` file,
  run one with a keybinding, see status/headers/body in a response pane —
  no separate Postman/Insomnia app. Targets 100% compatibility with
  JetBrains' own `.http` format, so the same request files work in RustRover
  too. Reach for this when there's an actual API to poke at during
  development.
- **DB client** — `vim-dadbod` + `vim-dadbod-ui`. Connection tree, saved
  queries, execute-SQL-in-a-buffer. Reach for this when a project's DB work
  gets frequent enough that a terminal `psql`/`sqlite3` session stops being
  enough.

## Parked / reference — deliberate holds and design records

- [nvim-startup-performance.md](nvim-startup-performance.md) — Phase 1 landed and
  verified; Phase 2 parked for good with a documented revival trigger.
- [keymap-tracker.md](keymap-tracker.md) — keymap-usage-tracker spec, parked
  (shrunk 2026-07-18 to the buildable two-primitive core + condensed findings;
  the internals deep-dives live in git history, and Track C2/C3's promotion
  candidates moved to nvim-backlog.md → Editing power & motions).
- [telescope-vs-snacks-picker.md](telescope-vs-snacks-picker.md) — **shipped**
  (telescope removed, snacks.picker everywhere, 2026-07; shrunk to its
  decision-record core 2026-07-18). Keeps §6 (explorer verdict + reopen
  conditions), §7 (scroll-perf kernels + the open intermittent-hang residual),
  §8 (live-mode audit), and two open design TODOs (#9 corpus-stack `<c-g>`,
  #10 re-grep surviving files).
- [large-file-protection.md](large-file-protection.md) — **shipped**
  (snacks.bigfile, 2026-07-13); kept for the filetype-rename mechanism,
  threshold rationale, and the still-open per-subsystem guards (see the TODO
  list above).
- [sidekick-multi-claude-sessions.md](sidekick-multi-claude-sessions.md) —
  **shipped**; kept as the design reference the event-pipeline plan cites. Also
  carries the **sidekick performance runbook** — start there if nvim hangs on
  switching or tearing down a CLI session.
- [go-run-debug-test.md](go-run-debug-test.md) — **shipped** (2026-07): Go
  debugging (nvim-dap-go + delve) and testing (neotest-golang + gotestsum). Kept
  as the decision record — it's where the `dap_mode = 'manual'` trap and the
  `outputMode = 'remote'` requirement are explained, and it carries the one
  outstanding verification (the `-test.run` state-leak check).
- [go-targets-picker.md](go-targets-picker.md) — **shipped** (2026-07):
  `<leader>dR`/`<leader>cR` debug/run any `main` package in the module via an
  async `go list`. Kept for the `go list -e` exit-code trap and delve's
  `program`-must-be-a-folder contract.
