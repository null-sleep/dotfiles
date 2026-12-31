# Plan: a Zed-style agent panel in nvim

Written 2026-12-31. **Status: proposed. Nothing is built.**

This is the second planning pass. It turns the November research into a build
plan, and changes some of its conclusions because of what has happened since:
nvim 0.13, newer agent CLI flags, and herdr. Supporting evidence:

- [guide.md](guide.md): the concepts explained, and the decisions to fill in.
- [multiplexers.md](multiplexers.md): herdr, tmux, `:detach!` and others, with
  test results from this machine.
- [prior-art.md](prior-art.md): what other plugins and tools do, and what Zed
  changed since November.
- [worktree-follow.md](worktree-follow.md): whether selecting an agent should
  move the editor to its worktree.
- [decisions.md](decisions.md): the full list of open decisions (D0 to D20).
  This plan proposes an answer to the ones that block building.

## Contents

- [The short version](#the-short-version)
- [What changed since November](#what-changed-since-november)
- [What it should look like](#what-it-should-look-like)
- [Design](#design)
- [Phases](#phases)
- [Decisions this plan proposes](#decisions-this-plan-proposes)
- [Still to verify](#still-to-verify)
- [Risks](#risks)
- [Not doing](#not-doing)

## The short version

1. **Extend the agent view that already exists.** `agentview.lua` and
   `agent_events.lua` already have the sidebar, the status glyphs and a better
   attention model than Zed. What's missing is underneath: stable session
   identity, resume, a working directory per agent, and grouping by worktree.
2. **Own the session list and the terminal spawn.** sidekick stays for sending
   context (`{this}`, `{selection}`, prompts) and nothing else.
3. **Agents run in any worktree. Cycling them doesn't move the editor.** Whether
   a separate key should, and how, is explored in
   [worktree-follow.md](worktree-follow.md). It needs a short trial before
   Phase 2.
4. **Get persistence in layers, cheapest first:** resume by id, then nvim's own
   `:detach!`, then herdr as an optional host for individual agents.
5. **Don't build on a multiplexer by default, but leave a clean place for
   one.** To nvim, a herdr-hosted agent is just a terminal buffer running a
   different command, so supporting it later needs one small module.

Every phase is useful alone, so stopping after any of them is fine.

## What changed since November

- **nvim can outlive its window.** nvim 0.13 (installed here) has `:detach!`.
  Tested: a terminal job kept running after its window was closed. Without
  `:detach!` it died.
- **We can choose the session id.** `claude` and `omp` both list
  `--session-id <uuid>` in their help. November planned to capture ids from a
  hook, and thought omp only had a resume picker. This makes the registry
  simpler and means omp can probably resume too.
- **The performance worry is mostly gone.** Eight fake agents repainting about
  15 times a second used about 3% of one core and 88 MB in a clean nvim. "One
  nvim holds every agent" is not ruled out by CPU.
- **herdr is a real option now.** It can attach a single agent's terminal
  inside an nvim buffer, and it pushes status events over a socket. The
  November decision to exclude multiplexers was made before looking at this.
- **No plugin does the whole job.** The closest, herdr.nvim, has a good
  attention board but supports only Claude and Codex, polls, and needs herdr.
- **sidekick is still not moving on this.** Three commits since the November
  assessment, none about cwd, resume, or session identity.
- **Zed's model has not changed shape.** Changes since November are
  refinements: native notifications, title sync, better switcher keys.

## What it should look like

The current view, plus groups, titles, and rows for agents that aren't running:

```text
 Agents                       │
                              │
 dotfiles                     │   (selected agent's real terminal)
  ! 1 ▸ fix-statusline        │
  » 2   gopls memory      omp │
                              │
 dotfiles · feature-1         │
  ● 3   worktree picker       │
  ◌     old refactor       2d │
                              │
```

- **Groups** are repo, then worktree. The main checkout comes first.
- **Glyphs** are today's (`!` needs you, `●` finished, `»` running, `○` idle)
  plus two: `✗` for a turn that ended in an error, and `◌` for a dormant
  session that can be resumed.
- **Titles** come from your label if you set one, then the terminal title the
  agent sets, then `claude 2`. The tool name shows only when it isn't Claude.
- **Digits** number live rows from top to bottom. They no longer follow name
  order, so invariant 8 in the agent-view internals doc has to be updated.

### Keys

Existing keys keep working. Additions, all currently free:

- `<leader>aw`: start an agent in a chosen worktree
- `<leader>au`: switch between recent agents, with a live preview
- `<leader>ah`: history (dormant and archived sessions)
- `<leader>ag`: move the editor to the current agent's worktree (Phase 5)
- In the sidebar: `<CR>` on a dormant row resumes it, `d` archives a row, and
  `D` opens diffview on that row's worktree

`<leader>aa` changes slightly: it opens the most recent agent of that tool *in
the current worktree*, and starts one if there is none.

## Design

### Modules

```text
 agent hooks ──RPC──> agent_events.lua ──┐
                                         ├──> agent_sessions.lua ──> agentview.lua
 terminal title / exit ──> agent_term.lua┘      (the registry)       statusline
                               │                      │              pickers
                               │                      └──> state file on disk
                          host: direct | herdr
```

- **`agent_sessions.lua` (new):** the registry. The only owner of identity,
  labels, order, and what is saved to disk. It has no UI code.
- **`agent_tools.lua` (new):** one table per CLI, giving the command for a new
  session, the command for resume, and which status signals it supports.
- **`agent_term.lua` (new):** creates terminal buffers, shows and hides them,
  sends text, and handles exit.
- **`agent_env.lua` (new):** builds the environment for a directory from
  `direnv export json`, cached per directory.
- **`agent_events.lua` (changed):** same states and rules, keyed by row id.
- **`agentview.lua` (changed):** draws registry rows.
- **`ai.lua` (shrinks):** about 600 of its 1,096 lines exist to adapt sidekick.

### A session row

```lua
{
  id         = 'uuid',        -- ours; never changes, never shown
  tool       = 'claude',
  session_id = 'uuid',        -- the agent's own id; can change
  label      = nil,           -- set by you; may repeat
  title      = nil,           -- from the terminal title
  cwd        = '/abs/path',   -- fixed at spawn
  worktree   = '/abs/path',
  repo       = '/abs/path',   -- main checkout; grouping only
  state      = 'live',        -- live | dormant | archived
  host       = 'direct',      -- direct | herdr
  server     = '/path.sock', -- the nvim that owns it
  created_at = 0, last_used = 0,
}
```

Rules that matter:

- **`id` and `session_id` are separate, even though they start equal.** We pass
  `id` as `--session-id` at first launch. `/clear`, `/resume` and forks can
  then move Claude to a different session, so the `SessionStart` hook has to
  update `session_id`.
- **`cwd` never changes, and resume always uses it.** Claude stores transcripts
  per directory. If the directory is gone, the row says so and doesn't offer
  resume.
- **Only the process exiting ends a session.** The `session-end` hook also
  fires on `/clear`, so it must not mark a row dormant.
- **Status is not saved.** A restored row is dormant, never "running".
- **`repo` is for grouping only.** Git commands always run in `worktree`. Zed
  had to separate these two after treating them as one.

### Starting an agent

`agent_term.spawn(row)` asks the host for a command, then runs `jobstart` with
`term = true`, an explicit `cwd`, and an explicit `env`, in a buffer with no
window. Showing it is a separate step. That removes the window-patching the
pre-warm needs today.

The two hosts differ only in the command:

- **direct:** `claude --session-id <id>`
- **herdr:** `herdr terminal attach <terminal>`, after creating it in herdr

Kept from today, so existing code and hooks still work: the `sidekick_terminal`
filetype, the `SIDEKICK_SESSION` variable (now carrying the row id), and the
window stamps. Renaming them can happen later, separately.

One crash to avoid, documented by herdr.nvim: deleting a terminal buffer while
a write to it is pending can make nvim spin at 100% CPU. Stop the job first,
and delete the buffer only from its exit callback.

### Environment

An agent started in another worktree must not inherit the main checkout's
ports or container names. Each spawn gets its own directory's environment. If
direnv reports that a directory isn't allowed, the spawn stops and says so,
because falling back to nvim's own environment would hit the wrong stack.
nvim's own environment never changes.

### Status

Hooks stay the main source because they're precise. Additions:

- `StopFailure` sets the new error state. Today it only rings the bell.
- The terminal title provides the row title for every tool, and a rough
  running/idle state for tools without hooks. nvim raises `TermRequest` for it.
- Process exit always wins over whatever the last hook said.
- A background agent never takes focus or moves the cursor. Zed fixed a bug of
  exactly this kind in November.

Notifications name the repo and worktree. Clicking one jumps to that agent:
`terminal-notifier` supports `-execute` for the click and `-group` to replace
an older notification for the same agent.

### Sending context to an agent elsewhere

File references are currently relative to nvim's directory. The same relative
path exists in every worktree, so an agent elsewhere would silently open the
wrong copy. Rule: relative to the *agent's* directory when the file is inside
its worktree, absolute otherwise.

### Worktrees

- nvim lists existing worktrees and starts agents in them.
- Creating one runs the repo's own setup command in a visible terminal, if one
  is configured, and plain `git worktree add` otherwise.
- **nvim never deletes a worktree it didn't create.** The first version doesn't
  delete any.

### Persistence, in layers

| Layer | Window closed | nvim quits or crashes | Reboot | Keeps a running turn |
|---|---|---|---|---|
| Resume by id | yes | yes | yes | no |
| `:detach!` | yes | no | no | yes |
| herdr host | yes | yes | no | yes |

"Reboot" for the last two still falls back to resume by id.

- **Resume by id** is the base. Rows are saved to nvim's state directory with a
  temp file and rename. After a restart they appear dormant, and nothing starts
  until you open one.
- **`:detach!`** covers the most common accident, closing the terminal window.
  The same nvim keeps running, so hooks keep working unchanged. It should be on
  only once an agent has been used, meaning it has been sent a prompt.
  "Live" isn't enough: `ai.lua` pre-warms a hidden Claude about 3 seconds after
  nvim starts in a Git project, so nearly every closed window would leave an
  invisible nvim and its language servers behind.
  An nvim whose agent was used stays until you quit it. Clean up leftovers by
  hand for now: `:connect` lists running nvims, and `:qa` ends one.
  *Optional, low priority:* quit an nvim automatically after about 8 hours
  without a window, unless an agent is mid-turn or waiting for you, or a file
  has unsaved changes. Worth building if leftovers pile up in practice. No phase
  depends on it.
- **herdr** covers an nvim crash or restart in the middle of a long turn. It
  adds a second server and a second terminal layer, so it's opt-in per agent.

## Phases

Line counts are rough guesses at new Lua, excluding tests.

### Phase 0: quick fixes on today's setup (about 60 lines)

Independent of everything else.

1. Turn on `:detach!` once an agent has been used, off when no used agent is
   left. The untouched pre-warmed Claude doesn't count. See
   [Persistence, in layers](#persistence-in-layers).
2. Track "no UI attached" as unfocused, using `UILeave` and `UIEnter`.
   `agent_events.lua` learns about focus only from `FocusGained` and
   `FocusLost`. In a test with two plain nvims, `:connect` raised only `UILeave`
   on the one left behind, so it would think you are still looking and suppress
   the desktop notification exactly when you need it. `UILeave` must also
   promote deferred rings, as `FocusLost` does. The `:connect` trial depends on
   this item.
3. Ask before `:qa` when an agent is mid-turn. `:qa` still kills agents.
4. Add the error state from `StopFailure`.

**Done when:**

- Closing the window mid-turn, then running `:connect`, shows the same agent
  with its turn finished and marked unread.
- Closing the window before Claude asks for permission brings up a desktop
  notification. Finished turns don't raise one, by design: only "needs you"
  does.
- Closing a window where no agent was used leaves no nvim running.

### Phase 1: the registry (about 300 lines)

Add `agent_sessions.lua` and give every session a row id. Move all sidekick
internals behind one adapter file. Pass `--session-id` for Claude and omp.

**Done when:** nothing looks different, `tests/agentview/run.sh` passes against
the adapter, and two agents can share a label.

### Phase 2: own terminals, agents in any worktree (about 500 lines)

**First, run the `:connect` trial** in
[worktree-follow.md](worktree-follow.md#trial-before-phase-2). It decides whether
one nvim owns every agent, as written below, or each worktree's nvim owns its
own.

Add `agent_term.lua`, `agent_tools.lua` and `agent_env.lua` behind
`vim.g.agent_backend`. Add `<leader>aw`. Fix file references. The sidekick
adapter is deleted once the new backend has been the default for two weeks.

Also in this phase, from [prior-art.md](prior-art.md#patterns-to-copy):

- Check that the agent isn't blocked just before sending to it.
- Keep a message that failed to send as a draft.
- Create worktrees with the repo's setup command, only if the answer to R3 in
  [guide.md](guide.md#part-1-requirements) includes new worktrees.

**Done when:** from the main checkout you can start an agent in another
worktree, it sees that worktree's direnv values, a selection sent to it opens
the right file, and pre-warm works without patching any window function.

### Phase 3: the panel (about 400 lines)

Grouping, titles, dormant rows, resume, history, and the recent-agent switcher.
This is where it starts to feel like Zed.

**Done when:** after `:qa` and a restart, the sidebar shows yesterday's agents
under the right worktrees, and `<CR>` on one resumes its conversation.

**Stop here and use it for a few weeks.** The next two phases need evidence
that they're wanted.

### Phase 4: herdr host (about 250 lines, optional)

**Build it if** a crash or restart has cost you a running turn more than once,
or you want to reach the same agent over SSH. Details, including how hooks find
a restarted nvim, are in
[multiplexers.md](multiplexers.md#if-we-add-a-herdr-host).

### Phase 5: move the editor between worktrees (optional)

**Build it if** reviewing with `D` and opening files by path isn't enough. The
preferred way is one nvim per worktree and `:connect`, if the trial goes well.
The fallback is changing directory in one nvim, designed in
[worktree-switching.md](worktree-switching.md).

This phase adds `<leader>ag`. If the trial picks one nvim per worktree, the key
moves to Phase 2, because going to an agent then means going to its nvim.

## Decisions this plan proposes

These are proposals until you confirm them.

- **D0, Zed or nvim:** nvim. The remaining work is smaller than November
  assumed, and phases 0 to 3 don't depend on worktree switching, which was the
  expensive part. [decisions.md](decisions.md#d0-zed-or-nvim) leans towards Zed,
  pending a one-week trial that hasn't been run, so confirming this means
  skipping that trial. Trying herdr's own sidebar first is optional and doesn't
  block anything.
- **D1, topology:** agents may run in any worktree (confirmed 2026-12-31). One
  nvim or one per worktree depends on the `:connect` trial.
- **D2, identity:** option C, opaque ids with lookup by worktree.
- **D3 and D4, sidekick:** the hybrid. Keep it for context only.
- **D7, environment:** per job, never global.
- **D10, resume:** Claude and omp, not Claude only.
- **D11, status:** hooks first, terminal title as fallback, plus an error state.
- **D12, follow or peek:** peek when cycling, follow on `<leader>ag`.
- **D13, references:** relative to the agent, absolute across worktrees.
- **D14, grouping:** by repo, then worktree.
- **D15, spawn style:** run the agent directly, not inside a shell.
- **D19, names:** keep the sidekick names for now.
- **Multiplexers (decided 2026-12-31):** not a priority now, may be considered
  later. Phase 4 stays optional, and phases 0 to 3 must not depend on herdr.

## Still to verify

Each needs a real agent session, so none was run while planning.

- **Before Phase 1:** does interactive `claude --session-id <uuid>` keep that
  id, and what does the `SessionStart` hook report after `/clear`? Same for omp.
- **Before Phase 2:** what terminal titles do Claude and omp emit inside nvim?
- **Before Phase 3:** does `--resume` fail from a different directory? The plan
  avoids needing it, but the error message depends on it.
- **Before Phase 4:** do Shift+Enter, Alt keys and paste survive nvim plus
  herdr's attach?
- **Before Phase 5:** gopls memory per worktree on a large repo.

## Risks

- **The backend swap touches daily-use code.** Mitigation: the flag, with
  sidekick as the fallback until the new one has proved itself.
- **CPU was measured with fake agents and a clean nvim.** Your full config has
  more autocmds. Measure again in Phase 2 with real agents.
- **`:detach!` is new in 0.13** and was tested only with nvim's own terminal
  UI, not Neovide.
- **CLI flags change.** Keeping every flag in `agent_tools.lua` limits a
  breakage to one table.
- **Scope creep.** The stop after Phase 3 is there for this.

## Not doing

- An ACP chat interface. agentic.nvim and CodeCompanion already do that well.
- Per-agent change tracking or checkpoints. `git diff` per worktree is enough.
- Automatic commits, merges or worktree deletion.
- Polling. Everything is driven by events, as it is today.
- Depending on herdr.nvim. Its patterns are worth copying, but it can't show
  sessions nvim hosts directly.
