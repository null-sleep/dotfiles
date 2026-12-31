# Would a terminal multiplexer change the design?

Written 2026-12-31, for [plan.md](plan.md). November's decisions ruled external
multiplexers out. This reopens the question.

**Answer: it changes who keeps the agent process alive, and very little else.**
The panel, grouping, labels and context sending are needed either way. So the
plan builds the panel first and leaves room for a multiplexer to host
individual agents.

## Contents

- [What was tested](#what-was-tested)
- [The options](#the-options)
- [Comparison](#comparison)
- [What herdr offers](#what-herdr-offers)
- [What herdr costs](#what-herdr-costs)
- [If we add a herdr host](#if-we-add-a-herdr-host)

## What was tested

On this machine, 2026-12-30, with nvim 0.13.0 (`--clean`) and herdr 0.9.5 in a
throwaway session that has since been deleted. The "agent" was a shell script
repainting 30 coloured lines about 15 times a second. No real agent was run.

**Survival**

- herdr terminal attached in an nvim buffer, nvim quits: process kept running.
- Same, nvim killed with `kill -9`: process kept running.
- Attaching again from a new nvim: the current screen appeared in about 21 ms
  (32 ms on the first attach).
- nvim terminal job, window closed, no `:detach!`: nvim and the job both died.
- Same with `silent detach!`: nvim and the job both kept running.
- `:qa!` on that detached nvim: the job died, as expected.

**CPU**, as a share of one core, over 6 to 8 seconds:

| Setup | CPU | Memory |
|---|---|---|
| nvim, 1 agent | 1.0% | 22 MB |
| nvim, 8 agents, 1 visible | 2.9% | 88 MB |
| herdr server, 8 agents, nothing attached | 2.5% | 22 MB |
| herdr server, 8 agents, 1 attached in nvim | 4.7% | not measured |
| nvim side of that one attach | 0.3% | not measured |

These are single short runs, so read them as "small", not as a ranking.
Performance isn't a reason to choose either one.

**Status events:** nvim subscribed to herdr's socket directly, with no polling.
Reported state changes arrived 19 to 48 ms after the report command was
started. An environment variable set at creation reached the process.

## The options

### A. nvim hosts the agents (today)

Agents are nvim's child processes. Simplest, and hooks can call straight back
into nvim. They die with nvim. With resume by id you lose the running turn but
not the conversation.

### B. nvim hosts them, and nvim itself detaches

nvim 0.13's `:detach!` keeps the server running when its window goes away, and
`:connect` or `nvim --remote-ui` brings it back.

- **For:** no new tool. Same process, so hooks, buffers and layout all survive.
- **Against:** doesn't help with `:qa`, a crash, `:restart`, or an upgrade.
  Forgotten servers pile up unless it's switched on only when needed.

### C. herdr hosts them, nvim attaches

The agent runs in herdr. nvim shows it with `herdr terminal attach` in a normal
terminal buffer. This is what herdr.nvim does.

### D. nvim runs inside a herdr pane, beside the agents

No integration at all. herdr's own sidebar is the panel. It already shows
status, groups worktrees and restores sessions.

- **For:** no code. A fair test of whether the nvim panel is needed.
- **Against:** agents aren't in nvim, so there is no jump-to-attention landing
  beside your code, and sending a selection needs a small bridge.

### E. tmux hosts them

sidekick has a tmux backend, and an owned wrapper would be small. But tmux
knows nothing about agents, so status still comes from hooks. sidekick's
version also shells out on each lookup, which this config had to disable
because it made nvim stutter. herdr does the same job with status included.

### F. zmx

Persistence only, with no panes or prefix keys, which is an appealing shape. It
isn't installed, and it adds nothing for agents beyond keeping them alive. The
upstream `zmx-session-persistence.md` plan covers it for ordinary shells, which
is still its best use.

### G. Claude's own background sessions

`claude --bg`, `claude attach` and `claude agents --json` now exist. Claude can
host its own sessions with no multiplexer. It covers only Claude, though, and
`attach` uses the left arrow and Ctrl+Z as its own controls. Not tested. The
JSON listing (session id, directory, pid, status) could be useful for finding
sessions started outside nvim.

## Comparison

| Question | A: nvim | B: nvim + detach | C: herdr host | D: nvim in herdr |
|---|---|---|---|---|
| Survives closing the window | no | yes | yes | yes |
| Survives an nvim crash | no | no | yes | yes |
| Agent beside code in nvim | yes | yes | yes | no |
| Works with today's hooks | yes | yes | needs work | needs work |
| Same agent from another terminal | no | whole nvim | yes | yes |
| Terminal layers | 1 | 1 | 2 | 1 |
| Extra server | no | no | yes | yes |
| New code | none | tiny | medium | none |

**Recommendation:** A plus B now. C and D are for later, if at all.

**Decided 2026-12-31:** herdr isn't a priority now, but may be considered later.

## What herdr offers

- **Direct attach** to a single agent, without herdr's interface around it.
- **A socket API with pushed events** for status, new panes and exits.
- **Session restore** after its server restarts, using the agent's own resume.
- **Remote machines** in the same list.
- **Worktree commands** that create, open and remove checkouts. `remove` never
  deletes the branch, and refuses a dirty checkout unless forced.
- **A safe prompt command** that refuses to type into an agent waiting on a
  permission dialog. Our own send path should do this too.

## What herdr costs

- **Claude's status comes from reading the screen.** For Claude, herdr's own
  hook reports only the session id. For omp the integration reports state
  directly. Our hooks can report Claude's state to herdr: a reported state is
  used unless the screen shows a permission prompt, which wins. That is from
  reading herdr's source, not from a test with a real Claude session.
- **Two terminal emulators in a row.** Keys, paste, colours and focus events
  pass through both. herdr also takes Ctrl+B for itself inside an attach.
- **One writer at a time.** A second attach has to take over from the first.
- **Another server and config** to keep running and up to date.
- **It hides exits.** If nvim's attach ends, the agent may still be running, so
  "terminal closed" stops meaning "agent finished".

## If we add a herdr host

What Phase 4 of the plan would need:

1. **Start:** create a herdr workspace with the row's directory and
   environment, start the agent in it, and save herdr's terminal id on the row.
2. **Show:** run `herdr terminal attach <id>` in a terminal buffer. Hiding the
   window keeps the attach. Quitting nvim drops it.
3. **Reconnect:** when nvim starts, ask herdr for a snapshot and match rows by
   terminal id. A match is live. No match is dormant, and resume by id applies.
4. **Status after a restart:** this is the hard part. Hooks find nvim through
   `$NVIM`, which is fixed when the agent starts, so after a restart they call
   a server that no longer exists. Two fixes:
   - Look up the current nvim address from a small file named after the row id,
     which nvim rewrites when it reconnects.
   - If no nvim answers, append the event to a file that the next nvim replays.

   Subscribing to herdr's events instead is simpler but gives less detail. Use
   it as the backstop.
5. **Missed events:** herdr's event history isn't durable. Subscribe first,
   then take a snapshot, and trust the snapshot.
6. **End:** closing the row must stop the agent in herdr, not just the attach.

Use herdr's default session, not a private one. Seeing the same agents from
herdr's own interface is most of the reason to do this.
