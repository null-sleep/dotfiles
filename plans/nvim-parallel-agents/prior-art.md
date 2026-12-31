# Prior art: plugins, tools, and Zed since November

Written 2026-12-31, for [plan.md](plan.md). Based on reading the source or
README of each project at the commits listed. None of the plugins was run.

## Contents

- [Summary](#summary)
- [Neovim plugins](#neovim-plugins)
- [Tools outside nvim](#tools-outside-nvim)
- [What Zed changed since November](#what-zed-changed-since-november)
- [Patterns to copy](#patterns-to-copy)
- [Patterns to avoid](#patterns-to-avoid)
- [Sources](#sources)

## Summary

Nobody ships the combination this plan wants: real CLI agents in nvim
terminals, grouped by worktree, with hook-quality status and resume. Existing
projects each cover one part:

- **attention:** herdr.nvim
- **session handling:** agentic.nvim, but through ACP rather than terminals
- **worktree lifecycle:** workmux, outside nvim
- **persistence:** herdr and tmux tools

So the plan builds a small owned layer and borrows specific ideas.

## Neovim plugins

### herdr.nvim (formerly signalbox.nvim)

`590852c`, 7 stars, about 5,000 lines of plugin Lua. The closest in spirit.

herdr owns the processes, and nvim shows a floating board of agents with a
read-only preview. Enter attaches to the real terminal.

- **Good:** blocked and finished agents come first. The view shows this project
  plus anything elsewhere that needs you. Before sending a prompt it re-checks
  that the agent is still there and not blocked. A failed send becomes a draft
  instead of being lost or repeated.
- **Doesn't fit:** Claude and Codex only, so no omp. It polls (every second
  with the board open, every five in the background) although herdr can push
  events. It can't show agents nvim runs itself.

### agentic.nvim

`cbc1fc9`, 678 stars. An ACP chat interface, the nearest thing in nvim to Zed's
own agent panel.

- **Good:** sessions have a numeric key separate from their title. A session
  keeps running when its window or tab closes, and can be shown in any tab. If
  a new session fails to start, the previous one is put back.
- **Doesn't fit:** it's a chat client, not the real CLI.

### claudecode.nvim

`d9ab81b`, 3,196 stars. Implements Claude's IDE protocol, so Claude can see
selections and propose diffs in nvim.

- **Good:** terminals sit behind a small provider interface (built-in, snacks,
  external, none, custom). The working directory can be set by a function.
- **Doesn't fit:** built around one Claude session, not a list. Its diff
  protocol could be a separate addition later.

### sidekick.nvim

Upstream `1766d2d`; installed `17447a0`. Eight commits between the two, three of
them since the November assessment. None affects sessions, so
[sidekick-assessment.md](sidekick-assessment.md) still holds.

### Smaller ones

- **agents-in-a-chest.nvim** (`13b31c2`, 5 stars, last commit 2025-08): one
  worktree and tab per agent, with a commit made automatically on close. The
  automatic commit and stash are too much magic for real work.
- **claude-code.nvim by sivchari** (`4601bc6`, 23 stars, last commit 2025-07):
  one Claude per worktree. Simple, but inactive.
- **CodeCompanion** (`3e4d94b`, about 7,000 stars): a chat and ACP client.
  Cloned but not studied, because a chat interface is out of scope.
- **Two more herdr plugins** on Codeberg, `jwarykowski/herdr.nvim` and
  `shepherd.nvim`, send text to herdr panes. Codeberg returned errors, so their
  code wasn't read.

## Tools outside nvim

- **workmux** (`50102f0`, 3,144 stars): one tmux window per worktree, with a
  sidebar and dashboard. Also supports WezTerm, kitty and Zellij behind one
  interface. It has the most careful handling of the parts that go wrong:
  - One small state file per agent, recording the pane's process id so a reused
    pane number isn't mistaken for the old agent.
  - A finished agent never fades to "stale" until you've looked at it.
  - Per-repo setup: commands to run after creation, and files to copy or link.
  - To resume a Claude conversation in a different worktree, it copies the
    transcript there first, because Claude stores them per directory.
- **claude-squad** (`070eb93`, 9,035 stars, AGPL): a terminal interface over
  tmux and worktrees. It saves the base commit for each session, which makes
  "what changed since this started" cheap. Read for ideas only, given the
  licence.
- **herdr** (`fc0f99a`): see [multiplexers.md](multiplexers.md).

## What Zed changed since November

The November docs studied `596dfdcf32`. Your fork's `main` is at `07278eddc4`
(2026-11-19), 78 commits later. Upstream was at `a83ce67129` (2026-12-29),
another 427 on, so this section uses upstream. **Your fork is about six weeks
behind Zed itself:** `gu` fetched from the fork, not from `zed-industries/zed`.

The architecture is the same, and the November docs are still a fair guide.
Changes that matter here:

- **Native notifications** (`60de3892e8`): Zed replaced its own popup windows
  with system notifications. Each carries a tag, and clicking one runs the
  handler for that tag. Our version: `terminal-notifier -group` and `-execute`.
- **Background threads must not take focus** (`d39178f6c9`): a queued message
  sent in one thread pulled the cursor out of another.
- **Grouping is separate from Git identity** (`f693ad0847`): Zed had used one
  value for both, and separating them later touched every layer that stored it.
  Our rows keep both from the start.
- **The worktree picker lists closed checkouts** (`3b6227877b`): it draws what
  it already knows at once, then adds the rest.
- **Search matches the title you see** (`78edf1df97`): renamed threads were
  only findable by their old name.
- **Renames go back to the agent** (`08e8710c4f`), for ACP agents that support
  it. For Claude, `--name` at launch is the nearest equivalent.
- **Switcher keys** (`917559da35`): next, previous, first and last work while
  it's open. Moving through the list previews without confirming.
- **Forking a thread** (`f556ceff86`), still behind a flag. Claude's
  `--fork-session` and omp's `--fork` could offer the same later.

Terminal threads gained little in this period. They still save a title,
directory and worktree, and no agent session id. For CLI agents this plan would
go further than Zed does.

## Patterns to copy

| Pattern | From | Used in |
|---|---|---|
| Stable key separate from title and agent id | Zed, agentic.nvim | Phase 1 |
| Grouping key separate from Git path | Zed | Phase 1 |
| Delete a terminal buffer only after its job exits | herdr.nvim | Phase 2 |
| Small host interface | claudecode.nvim, workmux | Phase 2 |
| Re-check the agent just before sending | herdr.nvim | Phase 2 |
| Failed send becomes a draft | herdr.nvim | Phase 2 |
| Preview without confirming | Zed | Phase 3 |
| Needs-you items shown from every project | herdr.nvim | Phase 3 |
| Finished stays visible until seen | workmux, ours today | already have |
| Repo setup command after creating a worktree | workmux, Zed | Phase 2 |

## Patterns to avoid

- **Polling for status** (herdr.nvim). Events are available.
- **Committing or stashing automatically** (agents-in-a-chest).
- **Using name plus directory as identity** (sidekick).
- **"Resume the latest conversation".** With several per repo it picks the
  wrong one. Always resume by id.
- **Reading the screen for status when a hook exists** (herdr, for Claude). It
  breaks quietly when the agent's interface changes.

## Sources

- [herdr.nvim](https://github.com/nwiizo/signalbox.nvim)
- [agentic.nvim](https://github.com/carlos-algms/agentic.nvim)
- [claudecode.nvim](https://github.com/coder/claudecode.nvim)
- [sidekick.nvim](https://github.com/folke/sidekick.nvim)
- [agents-in-a-chest.nvim](https://github.com/cyphersnake/agents-in-a-chest.nvim)
- [claude-code.nvim](https://github.com/sivchari/claude-code.nvim)
- [CodeCompanion](https://github.com/olimorris/codecompanion.nvim)
- [workmux](https://github.com/raine/workmux)
- [claude-squad](https://github.com/smtg-ai/claude-squad)
- [herdr](https://github.com/herdrdev/herdr) and
  [awesome-herdr](https://github.com/yigitkonur/awesome-herdr)
- [Zed](https://github.com/zed-industries/zed)
- [Neovim 0.13 as a coding agent harness](https://wpnews.pro/news/neovim-0-13-as-a-coding-agent-harness-it-replaces-tmux-not-the-fleet-console)
  (pointed at `:detach!`; the claim was then tested here)
- [tmux, workmux and sidekick together](https://zenn.dev/sei40kr/articles/tmux-workmux-sidekick-ai-coding?locale=en)
