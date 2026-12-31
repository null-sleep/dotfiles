# Guide: running parallel agents in nvim

Written 2026-12-31. This explains the ideas behind a Zed-style agent panel, how
Zed and other tools handle each one, and what that means for nvim. It ends with
the decisions to make, in order, with space for your answers.

You can read this on its own. For more depth: [plan.md](plan.md) (proposed
build), [worktree-follow.md](worktree-follow.md) (moving the editor),
[multiplexers.md](multiplexers.md), [prior-art.md](prior-art.md) (plugins) and
[decisions.md](decisions.md) (every open question from November).

## Contents

- [The problem in one page](#the-problem-in-one-page)
- [Words used here](#words-used-here)
- [What you have today](#what-you-have-today)
- [Concept 1: chat interface or real terminal](#concept-1-chat-interface-or-real-terminal)
- [Concept 2: a session is more than a process](#concept-2-a-session-is-more-than-a-process)
- [Concept 3: status and attention](#concept-3-status-and-attention)
- [Concept 4: isolation with worktrees](#concept-4-isolation-with-worktrees)
- [Concept 5: which nvim owns what](#concept-5-which-nvim-owns-what)
- [Concept 6: staying alive](#concept-6-staying-alive)
- [Concept 7: environment and file references](#concept-7-environment-and-file-references)
- [Concept 8: the panel itself](#concept-8-the-panel-itself)
- [How the tools compare](#how-the-tools-compare)
- [nvim facts to design around](#nvim-facts-to-design-around)
- [Decisions to make](#decisions-to-make)

## The problem in one page

Running one agent in a terminal is easy. Running five raises questions that a
terminal doesn't answer:

- Which one needs me right now?
- Which one was working on what, and in which checkout?
- Are two of them editing the same files?
- If I close the window or restart, what do I lose?

An agent panel is the answer to those four questions. The list on the left is
the visible part. Most of the work is underneath, in keeping a reliable record
of each session: what it is, where it runs, what state it's in, and how to
bring it back.

**The main lesson from Zed and the rest: get the session record right and the
panel is easy. Get it wrong and every feature fights it.**

## Words used here

- **Agent:** a CLI such as Claude Code or omp.
- **Session:** one conversation with an agent. It can exist without a running
  process.
- **Row:** our record of a session, shown as one line in the panel.
- **Live / dormant:** the process is running / it isn't, but can be resumed.
- **Turn:** the agent's work between your prompt and its reply.
- **Worktree:** an extra checkout of the same repo, with its own files and
  branch but shared history.
- **Hook:** a command the agent runs at certain moments, such as when a turn
  ends. This is how nvim learns what's happening.
- **Peek / follow:** look at an agent without moving the editor / move the
  editor to the agent's worktree.
- **ACP:** the protocol editors use to talk to an agent directly, without a
  terminal.

## What you have today

- A sidebar tab (`<leader>av`) with each session's status and its real terminal.
- Status from hooks: needs you, finished, running, idle.
- A jump to whichever agent needs you (`<leader>aj`). Zed has no equivalent.
- Selections, files and diagnostics can be sent to an agent.

What's missing:

- Sessions are identified by name, so two in different worktrees collide.
- Agents always start in nvim's current directory.
- Nothing survives nvim exiting.
- The list is flat, with no grouping, titles or history.

These share a cause. sidekick.nvim starts the terminals, and to sidekick a
session is a tool name plus a directory, which exists only while it runs.

## Concept 1: chat interface or real terminal

There are two ways to put an agent in an editor.

**Chat interface (ACP).** The editor draws the conversation itself. It knows
about every message, edit and permission request, so it can show rich status and
review changes. But you get only what the protocol and the editor support.

**Real terminal.** The editor shows the agent's own interface. You get every
CLI feature on the day it ships. But the editor sees only what any terminal
sees: text, a title and a bell. Anything more must come from hooks.

- **Zed** supports both in one list. Its chat threads are rich. Its terminal
  threads know only that "the bell rang while you weren't looking".
- **agentic.nvim** and **CodeCompanion** are chat interfaces.
- **claudecode.nvim**, **sidekick** and **herdr.nvim** use real terminals.

**For you:** already decided, real terminals. Hooks make up most of the gap,
which is why your status is already better than Zed's terminal threads.

## Concept 2: a session is more than a process

Three things look like "the session" and need to be kept apart:

1. **Our id:** permanent, never shown.
2. **The agent's session id:** used to resume. It can change, for example when
   you run `/clear`.
3. **The title:** what you read. It can change or repeat.

- **Zed** keeps all three, plus a separate field for a title you set yourself.
- **agentic.nvim** uses a number as its key, apart from the title.
- **sidekick** uses name plus directory as the identity. That's why renaming,
  duplicates and resume are awkward today.

Two related rules:

- **Save the record, not the terminal.** Zed saves only details such as title,
  directory and ids. The conversation stays in the agent's own storage. After a
  restart, rows appear without starting anything, and open when you select one.
- **Resume by id, never "the latest".** With several sessions in a repo, the
  latest is often the wrong one.

**For you:** both `claude` and `omp` list a `--session-id` option, so nvim can
choose the id when it starts them. Claude stores conversations per directory,
so a session should always resume in the directory it started in.

## Concept 3: status and attention

These sound alike but are separate:

- **Status** is what the agent is doing: running, waiting, failed, idle. It's
  true whether or not you're looking.
- **Attention** is what you haven't seen yet. It depends on you.

A permission request should stay marked until it's answered, even if you've
looked at it. "Finished" should clear once you've seen it.

**Where status can come from**, most to least reliable:

| Source | Knows | Weakness |
|---|---|---|
| Process exit | it stopped | nothing else |
| Hooks | most changes | differs per tool |
| Terminal title | title, rough activity | not standard |
| Bell | something happened | no detail |
| Reading the screen | anything visible | breaks silently |

- **Zed** works status out each time it draws, and tracks "unseen" separately.
  Its priority is waiting, then error, then finished, then running.
- **herdr** reads the screen for Claude, using rules it updates often.
- **workmux** uses hooks, and never lets a finished agent fade until you've
  looked at it.

**Notifications:** Zed now uses system notifications, and clicking one opens the
right thread. It also went back and forth on when to stay silent, so expect to
adjust this after living with it.

**For you:** the model is good. It needs an error state, the worktree name in
notifications, and correct behaviour when no window is attached.

## Concept 4: isolation with worktrees

Two agents in one checkout see each other's half-finished edits and break each
other's tests. A worktree gives each its own files.

**There are two kinds, and they need different treatment:**

- **Long-lived:** set up once with dependencies, ports and a database, then
  reused. Expensive to create.
- **Throwaway:** made for one task, then removed. Cheap, but only suits work
  that needs little setup.

How others do it:

- **Zed** doesn't isolate automatically. You choose to create a worktree. New
  ones aren't on a branch, so two can't fight over the same one. A setup command
  can run afterwards. When you archive a thread, Zed saves unfinished work in
  hidden commits before removing the worktree, and removes only ones it created.
- **workmux** makes one worktree per task, with setup commands and a list of
  files to copy or link.
- **agents-in-a-chest** commits automatically when you close an agent. That's
  convenient, but risky for real work.

**For you:** sharing a checkout is fine for light or read-only work. Start with
picking an existing worktree. Creating them can come next, and deleting them
last or never.

## Concept 5: which nvim owns what

An agent in an nvim terminal is a child of that nvim. It can't be moved to
another nvim while running. So this choice shapes everything else.

**One nvim for everything.** Every agent is in one place, so the panel is
simple and you can answer any agent from anywhere. Moving the editor to another
worktree means swapping open files, the file tree, Neogit and language servers.

**One nvim per worktree, each with its own agents.** `:connect` flips your
window between them. Everything in each worktree stays as you left it, with the
agent beside its code. But the panel has to gather information from several
nvims, and you can't answer an agent without going to it.

**A home nvim with all the agents, plus one nvim per worktree for editing.**
You can answer any agent from home, and worktrees keep their state. But the
agent isn't beside the code, and sending a selection has to cross between nvims.

**Zed** gets the best of all three because one program holds every worktree. It
keeps each worktree's files and layout alive, and selecting a thread takes you
there. One nvim per worktree is the closest equivalent.

**When should the editor move?** Moving on every cycle means passing three
agents moves you three times. Zed's switcher previews while you move through it
and commits when you confirm. The same split works here: cycling previews, and a
separate key follows.

Tested on this machine: `:connect` flipped between two plain nvims in about
25 ms, and jobs in both kept running. Not yet tried with your config, real
agents or Neovide.

## Concept 6: staying alive

Different events kill different things, so there are layers:

| | Resume by id | `:detach!` | herdr |
|---|---|---|---|
| Close the window | yes | yes | yes |
| Quit or crash nvim | yes | no | yes |
| Reboot | yes | no | no |
| Keeps a running turn | no | yes | yes |

- **Resume by id** brings back the conversation, but the turn in progress is
  lost. It's the base layer, because it works after anything.
- **`:detach!`** is new in nvim 0.13. nvim keeps running after its window
  closes, and you reattach with `:connect`. Quitting with `:qa` still ends
  everything.
- **A multiplexer** (herdr, tmux) runs the agent outside nvim. It survives an
  nvim crash, but adds another server and a second terminal layer. It also means
  hooks can lose track of nvim after a restart.

**Zed** uses only the first kind. It also unloads idle chat threads beyond the
five most recent, and never unloads one that's running, waiting, or impossible
to reload. Terminal threads are never unloaded.

**For you:** herdr isn't a priority now but may be considered later (decided).
That leaves resume by id plus `:detach!`.

## Concept 7: environment and file references

Two mistakes here cause damage without showing an error.

**Environment.** An agent in worktree B that inherits worktree A's settings may
use A's ports, database or containers. Zed works out the environment separately
for each directory, including direnv, and passes it to everything it starts
there. nvim doesn't do this, so we have to. If direnv hasn't been allowed for a
directory, starting an agent there should fail with a clear message.

**File references.** `src/main.go` exists in every worktree. If you send that
path to an agent elsewhere, it opens its own copy, not the one you're looking
at. References must be relative to the agent's directory, or absolute when the
file is in a different worktree.

## Concept 8: the panel itself

- **Grouping:** Zed groups by project, with worktrees marked on each row. It
  first used one value for both grouping and Git commands, then had to separate
  them across the whole codebase. Keep them separate from the start.
- **Order:** a fixed order lets you learn positions. Ordering by urgency brings
  problems to the top, but rows move around. herdr.nvim sorts by urgency. Your
  panel keeps a fixed order and has a jump key instead.
- **Switching:** Zed has a switcher ordered by most recent use, with a preview.
  It suits going back and forth between two agents.
- **History:** Zed separates archiving (hide it, keep it) from deleting.
- **Focus:** a background agent must never take the cursor. Zed had this bug.
- **Search:** match the title that's shown. Zed had this bug too.

## How the tools compare

| Tool | Agent runs in | Identity | Status from | Worktrees |
|---|---|---|---|---|
| Zed chat | Zed, via ACP | own id | protocol | on request |
| Zed terminal | Zed terminal | own id | bell, title | on request |
| Your setup | nvim terminal | name | hooks | none |
| agentic.nvim | nvim, via ACP | number | protocol | none seen |
| herdr.nvim | herdr | herdr id | herdr | via herdr |
| workmux | tmux and others | pane id | hooks | one per task |
| claude-squad | tmux | title | screen | one per task |

And after a restart:

- **Zed chat:** the conversation reloads.
- **Zed terminal:** a new shell in the same directory. The conversation isn't
  resumed unless your startup command does it.
- **Your setup:** nothing.
- **agentic.nvim:** sessions can be restored.
- **herdr.nvim, workmux, claude-squad:** agents keep running, because they
  aren't inside the editor.

**What to take from each:**

- **Zed:** the session record, grouping, preview then commit, safe archiving.
- **herdr.nvim:** checking an agent isn't blocked before sending, and keeping a
  failed message as a draft.
- **workmux:** per-repo setup, and careful handling of stale state.
- **claudecode.nvim:** a small, replaceable layer for starting terminals.

## nvim facts to design around

- **CPU looks fine.** Eight fake agents used about 3% of one core in a plain
  nvim. Your full config and real agents haven't been measured.
- **Tabs don't isolate files.** The buffer list is shared, so a tab per worktree
  shows duplicate file names.
- **Hooks call back through `$NVIM`**, which is fixed when the agent starts. It
  stays correct with `:detach!`, but not after nvim restarts.
- **Terminal contents can't be saved.** nvim can only start the command again.
- **Deleting a busy terminal buffer can hang nvim**, according to herdr.nvim.
  Stop the job first, and delete the buffer once it has exited.
- **Language servers are the likely memory cost** of several worktrees, not the
  agents.

## Decisions to make

### Already settled

- Real terminals, not a chat interface.
- No per-agent change tracking. `git diff` in each worktree is enough.
- Losing a running turn when nvim restarts is acceptable. Losing the
  conversation isn't.
- Agents may run in any worktree.
- herdr isn't a priority now, but may be considered later.

### Part 1: requirements

Answer these from how you work. No technical knowledge is needed, and they
settle most of Part 2.

**R1. How many agents do you run at once, and how many edit files?**
Two or three that mostly read can share a checkout. Several that edit need
worktrees, and the panel becomes much more valuable.

> Answer:

**R2. When an agent needs you, do you usually want its code in front of you?**
This is the most important question. It decides which nvim owns the agents (S1).

- *Usually yes:* one nvim per worktree.
- *Often no, just approve and move on:* one nvim for everything, or a home nvim
  plus editors.

> Answer:

**R3. Which worktrees will agents use?**

- *Existing long-lived ones only:* nvim just needs a picker. **Suggested first.**
- *New throwaway ones too:* nvim also needs creation, setup and cleanup.

> Answer:

**R4. What must survive, and when?**

- *Closing the window:* `:detach!`. **Suggested.**
- *Restarting nvim:* resume by id. **Suggested.**
- *An nvim crash without losing the running turn:* needs a multiplexer.

> Answer:

**R5. Which agents must work fully?**
Claude and omp are suggested. Others could start and show a title, with less
status and possibly no resume.

omp has a gap today: its extension reports only running and done, so the panel
can't show that omp needs you or that a turn failed. Both are Claude-only. If
omp must work fully, closing that gap is extra work that no phase covers yet.

> Answer:

**R6. What should interrupt you when you're not in nvim?**

- *Only when an agent is blocked:* today's behaviour. **Suggested.**
- *Also when one finishes or fails:* more useful with long tasks, but noisier.

> Answer:

**R7. Do you use Neovide for this, or only a terminal?**
`:connect` and `:detach!` were tested only in nvim's own terminal interface. If
Neovide matters, it has to be part of the trial.

> Answer:

**R8. What is the smallest version you'd be happy to use every day?**
Suggested: agents in any worktree, a grouped list, and resume after a restart.
Leave history, throwaway worktrees and moving the editor for later.

> Answer:

### Part 2: design

Decide these after Part 1, except S0, which comes first. The codes in brackets
match [decisions.md](decisions.md).

**S0. Zed or nvim?** (D0) Settle this first: the rest only matters if nvim stays
in the picture. [decisions.md](decisions.md#d0-zed-or-nvim) leans towards Zed,
pending a one-week trial that hasn't been run. [plan.md](plan.md) proposes nvim
without it. *Suggested:* run the trial, or skip it on purpose and write down why.

> Answer:

**S1. Which nvim owns the agents?** (D1) Blocks Phase 2.

- *One nvim for everything:* option A in decisions.md.
- *One nvim per worktree:* option C there, and 2a in
  [worktree-follow.md](worktree-follow.md#option-2-one-nvim-per-worktree-flip-with-connect).
- *A home nvim plus editors:* 2b in worktree-follow.md. It's newer than
  decisions.md, so it has no letter there.

*Suggested:* do the [two-day trial](worktree-follow.md#trial-before-phase-2),
then choose. If you'd rather not, one nvim for everything is the safe default.

> Answer:

**S2. When does the editor move?** (D12)
Never, on a key, or on every cycle. *Suggested:* on a key.

> Answer:

**S3. How are sessions identified?** (D2) Blocks Phase 1.
*Suggested:* a hidden permanent id, with names only for display. The trade-off
is that names can repeat, so typing an existing name starts a new session
instead of reopening the old one.

> Answer:

**S4. What happens to sidekick?** (D3, D4) Blocks Phase 2.
Keep it, replace it fully, or keep it only for sending context. *Suggested:*
only for sending context. Replacing the rest is most of the work in Phase 2.

> Answer:

**S5. What does `<leader>aa` open?** (D2)
The latest agent in this worktree, or the latest anywhere. *Suggested:* in this
worktree, starting one if there is none.

> Answer:

**S6. How is the panel ordered?** (D14)
Grouped by worktree in a fixed order, or by urgency. *Suggested:* grouped and
fixed, since `<leader>aj` already finds the urgent one.

> Answer:

**S7. How is each agent's environment set?** (D7)
*Suggested:* per agent, from direnv in its own directory, refusing to start if
direnv isn't allowed there. nvim's own environment stays unchanged.

> Answer:

**S8. When does `:detach!` apply?**
Always, or only once you've used an agent in that nvim. *Suggested:* only once
you've used one, so closed windows don't leave hidden nvims behind. The
pre-warmed Claude doesn't count until you send it something, because it starts
in nearly every project. Leftover nvims are cleaned up by hand for now.
Quitting them automatically after a while is an optional, low-priority extra.

> Answer:

**S9. What happens to old sessions?**
Keep them all, hide them after some time, or archive by hand. *Suggested:*
archive by hand, and never delete the conversation itself.

> Answer:

**S10. May nvim delete worktrees?** (D5)
*Suggested:* no in the first version. If it ever does, only ones it created.

> Answer:

### Order to work through them

1. Settle **S0**. Stop here if the answer is Zed.
2. Answer **R1 to R8** in one sitting.
3. Settle **S3**. Phase 1 can then start. Phase 0 needs only **S8**.
4. Do the `:connect` trial, which needs Phase 0's focus fix, then settle **S1,
   S2 and S4**. Phase 2 can start.
5. Settle the rest of **S5 to S10** as their phases come up. They're easy to
   change later.

Once Part 1 is filled in, update [plan.md](plan.md) to match before writing
code.
