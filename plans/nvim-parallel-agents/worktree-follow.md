# Should selecting an agent also move the editor to its worktree?

Written 2026-12-31, for [plan.md](plan.md). Agents may run in any worktree while
the editor stays put (confirmed 2026-12-31). This explores the alternative:
sessions are tied to worktrees, and moving to a session moves the editor too.

**Recommendation:** cycling only previews, and a separate key moves the editor.
For the move itself, try nvim's `:connect` before building anything. Do that
trial before Phase 2, because the result decides which nvim owns the agents.

## Two separate questions

1. **When** does the editor move: never, on a key, or on every cycle?
2. **How** does it move: change directory in one nvim, or flip the window to
   another nvim that already has that worktree open?

## When to move

| Choice | Good for | Problem |
|---|---|---|
| Never (peek) | answering a quick prompt | code and agent can show different worktrees |
| On a key | reviewing an agent's work | one more key |
| On every cycle | always matching code and agent | passing three agents moves the editor three times |

Moving on every cycle is the least attractive. Most visits to an agent are
short, such as approving a command, and you'd lose your place in the code each
time. Zed does move on selection, but its switcher previews first and only
commits when you confirm.

**Proposed behaviour:**

- `<M-]>` and `<M-[>` cycle agents and never move the editor.
- `<leader>ag` ("go") moves the editor to the current agent's worktree.
- The agent's window shows its worktree name whenever it differs from the
  editor's, so a mismatch is never silent.
- An option can make `<CR>` in the sidebar move the editor too. If that ends up
  always on, make it the default.

## How to move

### Option 1: one nvim, change directory

The design in [worktree-switching.md](worktree-switching.md). Swap open files
for their counterparts, clear jump lists, re-root nvim-tree, retarget Neogit,
and stop idle language servers.

- **For:** one process. Every agent is in it, so peeking always works.
- **Against:** the most code in the whole project, and each plugin that caches
  a directory is a possible bug.

### Option 2: one nvim per worktree, flip with `:connect`

Each worktree has its own nvim running in the background. Moving to a worktree
attaches your window to that one. It's the closest match to Zed, which also
keeps each worktree's workspace alive.

Tested 2026-12-31 with two clean nvim 0.13.0 servers, using `:detach!`: the
window flipped in 22 to 25 ms, three times out of three, and a terminal job in
each kept running throughout.

- **For:**
  - Files, layout, jump list, file tree and language servers stay exactly as
    you left them. None of Option 1's swapping code is needed.
  - Each nvim can start with its own worktree's environment.
  - A crash takes down one worktree, not everything.
- **Against:**
  - A full nvim per worktree: plugins and language servers each time.
  - Background nvims need managing: starting, listing and stopping them.
  - Registers and command history aren't shared live.
  - Only nvim's own terminal UI was tested, not Neovide.

Option 2 then has two versions, depending on who owns the agents:

| | 2a: each nvim owns its agents | 2b: a home nvim owns them all |
|---|---|---|
| Agent beside its code | yes | no, it's in the home nvim |
| Peek at another worktree's agent | text preview only | yes |
| Answer it without moving | no | yes |
| Hooks and status | work as today, per nvim | work as today, in one place |
| Panel | must combine several nvims | as already planned |
| Send a selection | as today | needs a call to the home nvim |

2a matches your idea most directly: going to an agent *is* going to its
worktree. Its cost is a panel that reads a small status file from each nvim.
2b keeps the plan as written and adds worktree nvims purely for editing.

## Trial before Phase 2

Do item 2 of [Phase 0](plan.md#phase-0-quick-fixes-on-todays-setup-about-60-lines)
first. `:connect` raises `UILeave` but not `FocusLost` on the nvim you leave, so
today that nvim thinks you're still looking and holds back its notifications.
Without the fix, the trial would wrongly count against `:connect`.

Nothing else needs building. Use two worktrees for a day or two:

1. Start nvim in each, and run `:silent detach!` in each.
2. Start an agent in each, as you do today.
3. Move between them with `:connect`, which lists running nvims.

Then:

- **Feels right, and you rarely answer an agent without wanting its code:** 2a.
  Phase 2 starts agents in the worktree's own nvim.
- **Feels right for editing, but you often answer agents in passing:** 2b.
- **Too heavy, or something breaks:** stay with peek. Option 1 remains the
  fallback if moving the editor is still wanted.

Watch for: memory with language servers running in each, agents redrawing
properly after a flip, notifications from the nvim you aren't looking at, and
theme changes reaching background nvims.

## What to do now either way

- Phases 0 and 1 don't change.
- Registry rows also record which nvim server owns them. It's one field, and it
  keeps both 2a and 2b possible.
