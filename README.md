# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Contents

**[Part 1: Essentials](#part-1-essentials)**
- [Quick start (fresh machine)](#quick-start-fresh-machine)
- [Developer Tools](#developer-tools) — faster builds/tests
- [Fonts](#fonts)
- [Setup](#setup) · [Stow](#stow)
- [Verify your setup](#verify-your-setup)
- [Languages](#languages) · [Format-on-save tools](#format-on-save-tools)

**[Part 2: Reference](#part-2-reference)**

*AI & Claude tooling*
- [Claude Code](#claude-code) — [Recommended manual settings](#recommended-manual-settings) · [LSP plugins](#lsp-plugins-code-intelligence) · [Cloudflare plugin](#cloudflare-plugin) · [rtk](#rtk-token-optimizer) · [Theme](#theme)
- [Unified theme switching](#unified-theme-switching)
- [Claude Squad](#claude-squad)
- [Herdr](#herdr)
- [Orca](#orca) — trial
- [Cursor CLI (cursor-agent)](#cursor-cli-cursor-agent)
- [Codex CLI](#codex-cli) · [desktop app](#codex-desktop-app)
- [Linear CLI & agent skill](#linear-cli-agent-skill)
- [Obsidian agent skills](#obsidian-agent-skills)
- [OpenRouter](#openrouter) — the model gateway behind omp
- [omp](#omp) — [Speech-to-text](#omp-speech-to-text) · [Theme](#omp-theme) · [Status line](#omp-status-line) · [Claude subscription](#claude-subscription) · [Terminal setup](#omp-terminal-setup)
- [AI telemetry](#ai-telemetry) — opt-outs for Claude Code, Codex/ChatGPT, Grok, and omp

*Editors*
- [Neovim](#neovim)
- [Neovide](#neovide)
- [Zed](#zed)
- [Codebook](#codebook)
- [Typora](#typora)
- [RustRover](#rustrover) — [Claude Code plugin](#claude-code-plugin)

*Terminals & multiplexing*
- [Ghostty](#ghostty) · [Zellij](#zellij)

*Shell*
- [ZSH](#zsh) — [prompt (Starship)](#prompt-starship) · [zoxide](#directory-jumping-zoxide) · [troubleshooting antigen](#troubleshooting-antigen)

*Version control*
- [Git](#git) — [SSH for GitHub](#ssh-for-github)

*Optional / utilities*
- [CMake](#cmake) · [Colima](#colima) · [macos](#macos) · [rcmd](#rcmd) · [ripgrep](#ripgrep) · [Tabularis](#tabularis) — [MCP integration](#mcp-integration) · [viu](#viu) · [Vorssaint](#vorssaint) · [yknotify](#yknotify)


# Part 1: Essentials

<a id="quick-start-fresh-machine"></a>
## Quick start (fresh machine)

Ordered path for a brand-new macOS machine. Each step links to its detailed
section below; the rest of this README is reference material for individual tools.

1. **Homebrew** — `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`
2. **Xcode Command Line Tools** (C compiler for treesitter) — `xcode-select --install`; then allow your terminal, editor, and IDE under [Developer Tools](#developer-tools) so Rust (and other compiled) builds aren't slowed by macOS security scans
3. **Clone this repo** to `~/src/dotfiles` (HTTPS for now — the [Git](#git) step later rewrites GitHub to SSH):
   ```bash
   mkdir -p ~/src && git clone https://github.com/null-sleep/dotfiles.git ~/src/dotfiles
   ```
4. **Install everything from the [`Brewfile`](Brewfile)** — `cd ~/src/dotfiles && brew bundle`. Installs every core CLI, build tool (including [CMake](#cmake)), font, runtime, and GUI app in one shot — idempotent, safe to re-run (a few situational tools are left commented in the Brewfile). The SF Mono Square tap is marked `trusted: true` so `brew bundle` installs it without a prompt. Then finish the [Fonts](#fonts) step — SF Mono Square needs a manual symlink into `~/Library/Fonts`.
5. **Rust** — not in the Brewfile; install via rustup ([Languages](#languages)).
6. **Stow the configs** — `stow nvim zsh ghostty rcmd ripgrep && stow --no-folding agents claude cursor omp herdr zed` (add `zellij` only if you enabled that optional formula), then `stow --no-folding codebook` on its own, because it aborts if `~/.config/codebook/codebook.toml` already exists as a regular file ([Setup](#setup), [Codebook](#codebook)).
7. **Per-tool setup:** antigen + zsh-direnv + `~/.zshrc` ([ZSH](#zsh)); git identity + SSH key/config ([Git](#git)); Claude Code setup scripts ([Claude Code](#claude-code)); `agents/setup-obsidian-tools.sh` ([Obsidian agent skills](#obsidian-agent-skills)); Cursor CLI statusline setup ([Cursor CLI](#cursor-cli-cursor-agent)); Codex RTK instructions + login + permissions ([Codex CLI](#codex-cli)); `setup-zshenv.sh` + `OPENROUTER_API_KEY` in `~/.zshenv` ([OpenRouter](#openrouter)); `omp/setup-settings.sh` ([omp](#omp)) and optional [speech-to-text](#omp-speech-to-text); `herdr/setup-herdr.sh` ([Herdr](#herdr)); Neovide config symlink ([Neovide](#neovide)); `nix profile install nixpkgs#nixd` for Zed's Nix extension ([Zed → Language servers](#zed)); launchd agents ([macos](#macos)); [AI telemetry](#ai-telemetry) opt-outs.
8. **Open a new shell** (`exec zsh`). First launch clones antigen bundles (~20s); first `nvim` clones plugins + Mason servers (~1 min).
9. **[Verify your setup](#verify-your-setup)** with the smoke test.

## Developer Tools

macOS scans every freshly built, unsigned binary (Gatekeeper/XProtect) on first
run, adding seconds per iteration to Rust builds (build scripts, proc macros,
`cargo nextest`) and, anecdotally, Go. Apps listed under **Developer Tools** are
exempt. Once per machine:

```bash
sudo spctl developer-mode enable-terminal   # adds Terminal.app, reveals the pane (no `status` action)
```

1. System Settings → Privacy & Security → **Developer Tools** → add every app
   you build from: **Ghostty**, **Terminal**, **Neovide**, **Zed** (its built-in
   terminal spawns from Zed, not your shell; also `Zed Dev.app` if you build it,
   see [Zed](#zed)), plus any IDE (e.g. RustRover).
2. Fully quit and restart each app; run `cargo clean` once.

Trade-off: the exemption skips checks for *every* binary the app launches, so
add only apps you develop from. Ad-hoc-signed multiplexers (herdr, zellij) may
need re-adding after an update. Apple documents none of this; it comes from:

- [Faster Rust builds on Mac](https://nnethercote.github.io/2025/09/04/faster-rust-builds-on-mac.html) — measured: build scripts 0.5-3.9s → 0.1s, rustc tests 9m42s → 3m33s
- [nextest macOS note](https://nexte.st/docs/installation/macos/) — tell-tale: trivial tests taking >0.2s
- [Zed macOS build docs](https://github.com/zed-industries/zed/blob/main/docs/src/development/macos.md#speeding-up-verification)
- [cargo#17467](https://github.com/rust-lang/cargo/issues/17467) — re-running a copied binary re-triggers the scan
- [golang/go#37885](https://golang.org/issue/37885) — `syspolicyd` load from repeated `go build` (unconfirmed)

## Fonts

Install these **first** — they are prerequisites for the terminal (Ghostty)
and editors (nvim, Neovide) configured here. Without a Nerd Font, icons
and glyphs render as tofu boxes (▯).

```bash
# Hack Nerd Font (used by Ghostty, nvim, Neovide for icons and glyphs)
brew install font-hack-nerd-font

# SF Mono Square (SF Mono patched with Nerd Font glyphs and square CJK characters)
brew tap delphinus/sfmono-square
# Newer Homebrew refuses to load formulae from untrusted third-party taps;
# trust this one before installing (otherwise the install errors out).
brew trust delphinus/sfmono-square
brew install sfmono-square
```

`font-hack-nerd-font` is a **cask** — it installs straight into `~/Library/Fonts`.
`sfmono-square` is a **formula** — it only *builds* the `.otf` files into its
Cellar and does **not** install them where apps can see them, so symlink them in:

```bash
mkdir -p ~/Library/Fonts
for f in "$(brew --prefix)"/opt/sfmono-square/share/fonts/*.otf; do
  ln -sfn "$f" ~/Library/Fonts/"$(basename "$f")"
done
```

Restart any running terminal afterwards so it picks up the newly installed fonts.

## Setup

```bash
brew install stow            # if you skipped `brew bundle`; stow itself is required
cd ~/src/dotfiles
stow nvim
stow zsh
stow --no-folding claude     # --no-folding: see the Claude Code section
stow --no-folding agents     # generic global Agent Skills
stow --no-folding cursor     # needs cursor-agent installed — see the Cursor CLI section
stow --no-folding omp        # six extensions + global AGENTS.md/RULES.md; config.yml stays machine-local — see the omp section
stow ghostty                 # needs the ghostty cask — the primary terminal
stow rcmd                    # needs the rcmd cask
stow --no-folding herdr      # needs the herdr formula — see the Herdr section
stow --no-folding zed        # needs the zed cask — see the Zed section
stow --no-folding codebook   # spell-check dictionary — run on its own, see the Codebook section
# Optional — only if you uncommented its formula in the Brewfile:
stow zellij                  # needs the zellij formula
```

> **Stowing only symlinks configs — it does not install the tools they depend
> on.** Install the [Fonts](#fonts) above first, then work through the per-tool
> dependency steps in [Languages](#languages), [ZSH](#zsh), and [Neovim](#neovim)
> — a fresh machine needs all of them, not just the stow commands above.

Stow reads `.stowrc` in this repo which sets `--target` to `~`, so you don't need to pass `-t ~` manually.

To add a new config (e.g. tmux), mirror the home-relative path:

```
dotfiles/tmux/.config/tmux/tmux.conf
```

Then run `stow tmux`.

## Stow

To exclude files or folders from being symlinked, create a `.stow-local-ignore` file in the package directory (e.g. `nvim/.stow-local-ignore`):

```
node_modules
*.zwc
```

Patterns are Perl-style regex, one per line. Note: adding this file overrides stow's default ignore list (which skips `.git`, `README.*`, etc.), so include those if needed. See `man stow` under "IGNORE LISTS" for the full defaults.

If stow already created symlinks before you added the ignore (e.g. `node_modules` was already symlinked), restow the package to pick up the change:

```bash
cd ~/src/dotfiles
stow -R nvim
```

`-R` (restow) unstows and re-stows, recreating symlinks while respecting the updated `.stow-local-ignore`.

## Verify your setup

After working through [Quick start](#quick-start-fresh-machine), smoke-test each piece:

| Check | Expected |
|---|---|
| Open a new shell | [Starship](#prompt-starship) prompt renders `<dir>(<branch>):`, not the macOS `… %` default |
| `command -v starship` | resolves (prompt falls back to a hint if missing) |
| `z foo` / `zi` | jumps by frecency / opens an fzf picker ([zoxide](#directory-jumping-zoxide)) |
| `command -v rg fd fzf zoxide direnv stow` | all resolve |
| `python3 --version` | 3.12.x (not the system 3.9) |
| `java -version`; `/usr/libexec/java_home -v 17`, `-v 21`, `-v 25` | OpenJDK 17 is the shell default; all three JDKs resolve |
| `rustc --version` && `cargo --version` | both resolve (rustup) |
| `ssh -T git@github.com` | `Hi <username>!` ([SSH for GitHub](#ssh-for-github)) |
| Terminal glyphs | file-tree / git icons render, not tofu boxes (▯) — fonts installed |
| `~/.local/bin/claude-nvim check` | prints `startup-ok` (nvim config loads clean) |
| `nvim` → `:Mason` | LSP servers/tools show installed, not failed ([Languages](#languages)) |
| `nvim` → `:checkhealth` | treesitter, snacks, lsp, blink.cmp all green |
| Claude Code | statusline renders; theme is Catppuccin Latte ([Claude Code](#claude-code)) |
| `cursor-agent` | statusline renders (model / ctx% / CH% / growth bars) ([Cursor CLI](#cursor-cli-cursor-agent)) |
| `codex exec "say ok"` | answers via the signed-in OpenAI account ([Codex CLI](#codex-cli)) |
| `printenv OPENROUTER_API_KEY` | prints a key ([OpenRouter](#openrouter)) |
| `omp -p "say ok"` | answers via OpenRouter ([omp](#omp)) |
| `command -v herdr` | resolves ([Herdr](#herdr)) |
| `herdr integration status --outdated-only` | empty output |

If the prompt shows the macOS default instead of the Starship line, either `starship` isn't installed (`brew install starship`) or antigen didn't load — see [Prompt (Starship)](#prompt-starship) and [Troubleshooting antigen](#troubleshooting-antigen). If `:Mason` shows failures, a language runtime is missing — see the callout in [Languages](#languages).

## Languages

Language runtimes required by nvim LSP servers and treesitter.

```bash
# Go
brew install go

# Node (for ts_ls)
brew install node

# Python (pyright LSP + yamllint linter). Mason needs python ≥ 3.10; macOS's
# system python3 is 3.9, too old. python@3.12 is keg-only, so .zshrc_config.zsh
# prepends its libexec/bin to PATH — that makes the unversioned `python3`/`pip3`
# resolve to 3.12 instead of /usr/bin/python3.
brew install python@3.12

# Java 17, 21, and 25. These versions are keg-only. The zsh config exports
# JAVA_HOME at the JDK root and defaults to 17; use `init-java 21` or
# `init-java 25` to switch a shell. The system symlinks also let IDEs and
# /usr/libexec/java_home discover every installed JDK.
brew install openjdk@17 openjdk@21 openjdk@25
for version in 17 21 25; do
  sudo ln -sfn "/opt/homebrew/opt/openjdk@$version/libexec/openjdk.jdk" \
    "/Library/Java/JavaVirtualMachines/openjdk-$version.jdk"
done

# Elixir (includes Erlang)
brew install elixir

# Rust (via rustup — do not use brew install rust)
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
rustup component add clippy rustfmt rust-analyzer rust-src

# Extra cargo subcommands (built from source via cargo install)
cargo install cargo-nextest --locked   # --locked is required by nextest
cargo install cargo-audit
cargo install --locked cargo-update  # `cargo install-update -a` updates all of these
```

The JDK symlinks are a one-time setup on each machine; they point to Homebrew's
stable `opt` paths, so normal upgrades do not require recreating them. Verify
discovery with `/usr/libexec/java_home -V`. Without the links, Java still works
through the shell's `JAVA_HOME` and `PATH`, but macOS Java wrappers and IDEs
using system discovery may not find it. The shell defaults to Java 17; use
`init-java 21` or `init-java 25` to switch in the current shell. There is no
need to run `brew link` or add Homebrew's suggested PATH lines to `.zshrc`.

Rust tools installed by rustup: `cargo`, `rustc`, `clippy`, `rustfmt`, `rust-analyzer`, `rust-src`. The `~/.cargo/bin` PATH entry in `.zshrc_config.zsh` makes them available in the shell.

Additional cargo subcommands installed via `cargo install`: `cargo-nextest` (faster, better test runner — `cargo nextest run`), `cargo-audit` (scans `Cargo.lock` for crates with known security advisories — `cargo audit`), and `cargo-update` (`cargo install-update -a` upgrades every `cargo install`ed tool; `-l` lists what's outdated). The zsh alias `rust-update` runs `rustup update` then `cargo install-update -a`, which updates the toolchain and every installed binary. Building `cargo-update` needs the Brewfile's `openssl@3` and `pkgconf`.

> **Install these runtimes *before* first launching nvim.** On startup, Mason
> installs the LSP servers, formatters, and linters from its `ensure_installed`
> lists by shelling out to `npm`, `go`, `pip`, etc. If a runtime isn't on
> `$PATH`, that package fails with `Failed to spawn process … ENOENT` or a
> version error (e.g. yamllint needs python ≥ 3.10) — visible in `:Mason` and
> `:MasonLog`. Prebuilt-binary packages (stylua, ruff, taplo, rust-analyzer,
> golangci-lint, lua_ls, etc.) still install fine. To recover, install the missing
> runtime and **relaunch nvim** — the `ensure_installed` lists retry on startup
> — or reinstall the package from the `:Mason` UI.
>
> **Want a newly added tool *now*? Run `:MasonToolsUpdate`, not
> `:MasonToolsInstall`.** The config sets `debounce_hours = 24`, which gates the
> whole install check — and the automatic startup run refreshes that timestamp
> on every launch, so for the next 24h `:MasonToolsInstall` **silently does
> nothing**. `:MasonToolsUpdate` forces past the debounce. Either way, packages
> built from source (`delve`, `gotestsum`) take minutes with no output — watch
> `:Mason`, not the notifications.

### Format-on-save tools

conform.nvim runs CLI formatters; install as needed per language. Files
in unconfigured languages (or with missing binaries) fall back to LSP
formatting where supported, or no-op cleanly.

```bash
brew install ruff                                           # Python
go install golang.org/x/tools/cmd/goimports@latest          # Go imports (gofmt ships with go)
npm install -g @fsouza/prettierd                            # JS, TS, JSON, YAML (daemon-mode)
# rustfmt ships with rustup
# Lua: formatted by lua_ls (LSP fallback) — no extra install
```

Run `:ConformInfo` inside Neovim to see which formatters are configured
per filetype and which binaries are detected on `$PATH`.


# Part 2: Reference

## Claude Code

The `claude` stow package manages the status line script — a custom status bar that displays model name (with a fast-mode/effort flag), context window %, cache-hit rate, message count, per-message context growth bars, and a right-aligned 5h/7d rate-limit cluster with reset countdown (set `CLAUDE_STATUSLINE_MODE=cost` for session/monthly cost instead). On narrow terminals it drops whole low-priority segments instead of clipping the rate-limit cluster; `bash ~/.claude/statusline-command.sh --status` explains payload resolution, widths, and shedding using piped input or the last reduced payload. The package also provides a custom **Catppuccin Latte** color theme.

### Install

```bash
curl -fsSL https://claude.ai/install.sh | bash
# Moving from the old Homebrew cask:
brew uninstall --cask claude-code@latest
```

The native build auto-updates itself; the stowed `autoUpdatesChannel: "latest"`
picks the channel. Its `~/.local/bin/claude` link can land inside the repo's
`zsh/.local/bin/`, so it is git-ignored.

### Setup

```bash
cd ~/src/dotfiles
# Safely stow settings.json (backs up a matching pre-existing regular file)
bash ~/src/dotfiles/claude/setup-settings.sh
# Validate the tracked statusLine block
bash ~/src/dotfiles/claude/setup-statusline.sh
# Validate custom:active and seed its machine-local palette
bash ~/src/dotfiles/claude/setup-theme.sh
# Validate the LSP plugin config and check the server binaries
bash ~/src/dotfiles/claude/setup-lsp-plugins.sh
# Link Claude Code's legacy skill paths to canonical Agent Skills
bash ~/src/dotfiles/claude/setup-skill-adapters.sh
# Activate the review-pr skill for this machine (one-time)
bash ~/src/dotfiles/claude/setup-review-pr.sh
# Seed rtk's machine-local files; its guarded hook is already tracked
rtk init -g --no-patch
```

The `--no-folding` flag keeps `~/.claude/themes/`, `~/.claude/hooks/`, and
`~/.agents/skills/` as **real directories** with only the repo's individual
files symlinked in, so machine-local files coexist untouched.
`setup-skill-adapters.sh` likewise creates `~/.claude/skills/` as a real
directory containing compatibility links. Without `--no-folding`, stow could
replace one of the managed directories with a single directory symlink (a
"fold"), which cannot hold local files alongside the synced ones.

The setup scripts are idempotent. `setup-settings.sh` is the only script that changes the deployment of `settings.json`: it validates that the live symlink belongs to the checkout running the script, safely backs up and replaces a semantically identical regular file, and refuses a divergent file unless its exact reviewed SHA-256 is supplied. The other scripts never modify tracked settings. `setup-statusline.sh` validates the canonical status line, `setup-theme.sh` validates `custom:active` and seeds `~/.claude/themes/active.json`, and `setup-lsp-plugins.sh` validates the plugin keys and reports missing server binaries. `setup-skill-adapters.sh` links Claude Code's legacy skill directory to canonical Agent Skills without overwriting local paths; `setup-review-pr.sh` selects the active generic review skill and creates its Claude Code and Codex compatibility links.

If `setup-settings.sh` reports a divergent regular file, reconcile its contents into this checkout's tracked file first. Re-run the command it prints only after reviewing that exact SHA-256; the script rechecks the hash immediately before backing up the regular file and creating the Stow link, and restores the original automatically if linking fails. It never uses `stow --adopt`, which has the opposite ownership direction and can overwrite the package copy.

<a id="whats-managed"></a>
### What's managed

| File | Method |
|---|---|
| `~/.claude/statusline-command.sh` | Symlinked via stow |
| `~/.claude/themes/*.json` (11 themes, incl. the `catppuccin-latte`/`ayu-dark` pair the `theme` switcher uses) | Symlinked via stow (`--no-folding`) |
| `~/.agents/skills/nvim-theme-to-claude/SKILL.md` | Symlinked via the `agents` stow package (`--no-folding`) |
| `~/.agents/skills/review-pr/SKILL.generic.md` | Symlinked via the `agents` stow package (`--no-folding`) |
| `~/.agents/skills/review-pr/SKILL.md` | **Not** stowed — machine-local symlink to `SKILL.generic.md`, created by `setup-review-pr.sh` |
| `~/.codex/skills/review-pr` and `~/.claude/skills/review-pr` | **Not** stowed — compatibility symlinks to the canonical skill directory, created by `setup-review-pr.sh` |
| `~/.claude/REVIEW.md` | Symlinked via stow (`--no-folding`) — the review-skill precedence rules. The `@REVIEW.md` line that loads it in `~/.claude/CLAUDE.md` is **not** stowed (that file is machine-local), so add it by hand on a new machine |
| `~/.claude/rules/rust.md` | Symlinked via stow (`--no-folding`) — Claude Code loads this user rule without an `@` line when it reads or edits a `*.rs` or `Cargo.toml` file. Look up APIs against the resolved dependency and enabled features, using exact-version rustdoc JSON or source, and add dependencies with `cargo add`. omp gets the same rule from `~/.omp/agent/AGENTS.md` |
| `~/.codex/AGENTS.md` | **Not** stowed — machine-local; carries the same rules for Codex, which has no `@`-include |
| `~/.agents/skills/{obsidian-markdown,obsidian-bases,json-canvas,obsidian-cli,obsidian-headless,defuddle,knap}/` | Symlinked via the `agents` stow package (`--no-folding`) — vendored official Obsidian skills; see [Obsidian agent skills](#obsidian-agent-skills) |
| `~/.agents/skills/keymap-audit/SKILL.md` | Symlinked via the `agents` stow package (`--no-folding`) |
| `~/.agents/skills/omp-models-sync/SKILL.md` | Symlinked via the `agents` stow package (`--no-folding`) — procedure for a round of omp model updates; the standing rule in `AGENTS.md`/`CLAUDE.md` points at it |
| `~/.agents/skills/omp-models-sync/DECISIONS.md` | Symlinked via the `agents` stow package (`--no-folding`) — the skill's standing decisions and their rationale; `SKILL.md` points at it |
| `~/.claude/skills/*` | Compatibility symlinks created by `setup-skill-adapters.sh` for every canonical global skill except the separately selected `review-pr` |
| `~/.claude/keybindings.json` | Symlinked via stow — pins `chat:undo` to its default Ctrl+_, which nvim's sidekick `u` keymap forwards (see GUIDE.md's AI section) |
| `~/.claude/settings.json` | Symlinked via stow — global preferences (statusLine, theme, LSP plugins, model/effort/tui, hooks) |
| `~/.claude/hooks/terminal-bell.sh` | Symlinked via stow (`--no-folding`) — instant bell when Claude finishes or needs you, in Zed and Ghostty (registered in `settings.json`; no-ops in other terminals) |
| `~/.claude/hooks/sidekick-notify.sh` | Symlinked via stow (`--no-folding`) — Claude-hook → nvim RPC bridge for the agent view's attention glyphs (registered in `settings.json`; no-ops outside a sidekick-managed nvim, see the nvim GUIDE's AI section) |

`~/.claude/hooks/terminal-bell.sh` runs on `Stop`, `StopFailure`, `PermissionRequest` and `Elicitation` and rings an instant bell. Claude's own `terminal_bell` channel waits about 60 s after a finish and 6 s after a prompt. What it does depends on `$TERM_PROGRAM`:

- **Zed** — sends a title change plus BEL as the hook's `terminalSequence`, which Claude writes to its terminal. Zed Terminal Threads turn the bell into the same pop-up as an ACP thread (see [`docs/zed.md`](docs/zed.md#terminal-thread-notifications) for the sound setting). The pop-up has no caption line, so the hook puts the reason in the title (e.g. `⚠ Needs permission: Bash · <session title>`). A thread renamed in Zed keeps only the leading glyph (`✓ <your name>`), and the sidebar title shows the caption until Claude rewrites it. After one pop-up the thread stays silent until you focus it. Needs `jq` (Brewfile); without it the hook sends a bare bell.
- **Ghostty** — sends a bare BEL, which Ghostty's default `bell-features` turn into a Dock bounce and 🔔 tab title. `preferredNotifChannel` stays at its default `auto`, so Claude's desktop banner follows on its usual delay.
- **Anything else** (including tmux, which overwrites `TERM_PROGRAM`) — does nothing.

Other machines: after pulling, re-run `stow --no-folding claude`; the old `zed-bell.sh` link (renamed to `terminal-bell.sh`) is left dangling and can be deleted. Comparison with omp's ACP notifications: [plans/zed-claude-stop-bell.md](plans/zed-claude-stop-bell.md).

`~/.claude/hooks/sidekick-notify.sh` depends on `jq` and coreutils' `timeout` — both no-op-guard-checked at the top of the script, so a machine missing either just gets no agent-view attention glyphs rather than a broken hook; `jq` and `coreutils` are both in the Brewfile.

`settings.json` **is stowed** (adopted 2026-08 so its preferences and guarded hook registrations sync across machines). Claude Code has no user-global `~/.claude/settings.local.json` override: `.claude/settings.local.json` is project-local. This package therefore assumes its user settings are shared by every machine using that checkout. User-scope changes made by `/config`, `/model`, or plugin commands are repository changes; afterward, verify the symlink with `setup-settings.sh --check` and review the Git diff. Put genuinely project-specific permissions in that project's `.claude/settings.local.json`.

**`review-pr`'s machine-local `SKILL.md`:** the repo tracks `SKILL.generic.md` (provider-neutral), but `SKILL.md` — the active entry point every host loads — is deliberately left untracked so stow can never overwrite a per-machine choice. `setup-review-pr.sh` creates `SKILL.md` as a symlink to `SKILL.generic.md`; re-running is idempotent. A private downstream may add another tracked variant and select it locally without changing this public generic source.

<a id="which-review-skill-wins"></a>
**Which review skill wins:** `review-pr` is the personal review flow for every
agent, and `claude/REVIEW.md` is the tracked rule that says so. Cursor
and omp read the canonical `~/.agents/skills/review-pr` directory
directly. `setup-review-pr.sh` links that directory into Claude Code's
documented `~/.claude/skills` location and Codex's `~/.codex/skills`
location. One machine-selected `SKILL.md` symlink is therefore what every host
loads; no per-project or per-memory copies are required. The precedence rules
reach Claude through `~/.claude/REVIEW.md` (`@`-included by
`~/.claude/CLAUDE.md`) and Codex through `~/.codex/AGENTS.md`.

This needs guarding because a third-party skill of the same name silently wins
otherwise. Installing one — `warpdotdev/common-skills` ships a `review-pr` that
emits a `review.json` for a CI pipeline — can replace the
`~/.claude/skills/review-pr` compatibility link with a link into a different
`~/.agents/skills/review-pr`, so Claude loads that skill instead with no error.
`setup-review-pr.sh` therefore verifies that the canonical generic variant
still resolves into this checkout before selecting it, moves any non-symlink
`review-pr` it finds in a compatibility host aside to `review-pr.disabled`
rather than overwriting it, and reports when it repoints a hijacked link. Project
checkouts keep their own tracked `review-pr` / `code-review` skills — those are
shared with a project's contributors and are left alone, so the precedence rule
in `REVIEW.md` is what keeps them from being picked.

### Recommended manual settings

Preference keys (`model`, `effortLevel`, `tui`, `statusLine`, `theme`, and
`enabledPlugins`) arrive with the stowed `settings.json`. `model` is whichever
value was last committed; `claude/tests/settings-invariants.sh` asserts only
that the key is present and a string, not which model it names. Saving a model
via `/model` writes through the stowed symlink, so expect this line to dirty
the repo routinely: commit a keeper deliberately or discard the diff — either
way the test stays green, which is why it no longer pins an exact value. A checkout that needs a
different user-wide configuration must maintain its own complete downstream
version of the file; Claude Code does not support a machine-local
user-settings overlay.

The stowed `env` block opts out of telemetry, at the cost of some features; see
[AI telemetry](#ai-telemetry).

One key stays a deliberate judgment call and is *not* in the stowed file:

- **`env.CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`** — set to `"1"` to block
  all non-essential traffic, beyond the opt-outs above. Doesn't affect core
  inference traffic. **Tradeoff:** it also disables auto-updates, Remote
  Control, and [artifact
  publishing](https://code.claude.com/docs/en/artifacts) with no override — set
  it, and Claude writes a local HTML file instead of publishing to a
  `claude.ai/code/artifact/…` URL. Leave it unset (the default) to keep
  them working.

<a id="lsp-plugins-code-intelligence"></a>
### LSP plugins (code intelligence)

Claude Code has a built-in **LSP tool** (go-to-definition, find-references, hover, call hierarchy) that works per file type only when the matching language-server plugin is enabled **and** its server binary is on `PATH`. This repo tracks four and validates them via `setup-lsp-plugins.sh`:

| Plugin (`@claude-plugins-official`) | Files | Server binary | Install |
|---|---|---|---|
| `lua-lsp` | `.lua` | `lua-language-server` | `brew install lua-language-server` (in Brewfile) |
| `pyright-lsp` | `.py` `.pyi` | `pyright-langserver` | `npm install -g pyright` |
| `rust-analyzer-lsp` | `.rs` | `rust-analyzer` | `rustup component add rust-analyzer` |
| `gopls-lsp` | `.go` | `gopls` | `go install golang.org/x/tools/gopls@latest` |

**The plugins do not ship the server** — each is a thin config wrapper that shells out to the binary by name, resolved against `PATH`. `setup-lsp-plugins.sh` validates the tracked entries and then prints which binaries are present vs. missing (with install hints), so a fresh machine gets a clear checklist. A missing binary is harmless — the LSP tool just errors for that one file type until you install it. **Restart Claude Code** after installing a missing server.

> **Lua server vs. Mason.** `lua-language-server` is installed **twice, deliberately**: the Homebrew copy (`/opt/homebrew/bin`, on `PATH`) is what Claude Code uses, and nvim uses its own **Mason** copy (`~/.local/share/nvim/mason/bin`, *not* on `PATH`, launched by absolute path). They're independent installs in separate prefixes — they don't collide, share config, or update together (`brew upgrade` vs. `:MasonUpdate`). The brew copy is required because Claude resolves the binary via `PATH` and Mason's bin dir isn't on it. The other three servers (`pyright`, `rust-analyzer`, `gopls`) are global by nature, so both tools share the single PATH copy.

<a id="cloudflare-plugin"></a>
### Cloudflare plugin

Cloudflare's official [skills + MCP plugin](https://github.com/cloudflare/skills) (setup per
<https://developers.cloudflare.com/agent-setup/prompt.md>). It bundles Cloudflare skills and the
remote MCP server `https://mcp.cloudflare.com/mcp`. The marketplace and `cloudflare@cloudflare`
entry are tracked in the stowed `settings.json` (`extraKnownMarketplaces`, `enabledPlugins`), so a
new machine picks them up on first launch; to install by hand:

```bash
claude plugin marketplace add cloudflare/skills
claude plugin install cloudflare@cloudflare
```

Then run `/reload-plugins` and authorize the MCP server with `/mcp` (OAuth in the browser).

Not installed: the optional beta `cf` CLI (`npm install -g cf`, then `cf auth login`), which the
page suggests pairing with a line in `~/.claude/CLAUDE.md`. Add both deliberately if wanted.

<a id="rtk-token-optimizer"></a>
### rtk — token optimizer

[rtk](https://www.rtk-ai.app/) ("Rust Token Killer", `brew "rtk"`) is a CLI proxy that compresses noisy command output (git, grep, ls, test runners, build tools, …) before it reaches the context window — the project claims ~60–90% reduction on common dev commands. It hooks into Claude Code transparently; you don't change how you work. omp gets the same rewriting through the tracked `omp/.omp/agent/extensions/rtk.ts` (stowed with the `omp` package; regenerate with `rtk init -g --agent omp`, then move the output back into the repo — rtk writes a regular file, which stow would otherwise leave untracked).

Enable it once per machine (after `brew bundle` installs the binary):

```bash
rtk init -g --no-patch
```

That command:

- refreshes the machine-local **`~/.claude/RTK.md`** usage instructions;
- leaves `~/.claude/settings.json` untouched because the portable, guarded `PreToolUse` hook is already tracked;
- prints a manual hook snippet that can be ignored for this setup.

`--no-patch` is important: it prevents rtk from rewriting or replacing the Stow symlink. Re-running the command is safe. Verify ownership afterward with `bash ~/src/dotfiles/claude/setup-settings.sh --check`. `rtk gain` may warn `No hook installed` because rtk recognizes only its exact unguarded command; the tracked `if command -v rtk ...` wrapper is intentional and still runs the hook. Remove the machine-local artifacts with `rtk init -g --uninstall` (then keep or remove the tracked hook deliberately in the repo).

<a id="theme"></a>
### Theme

`catppuccin-latte.json` is a custom Claude Code theme (requires Claude Code v2.1.118+) whose palette matches the Neovim `catppuccin-latte` colorscheme, including nvim's exact diff-blend values.

`settings.json` doesn't name a specific theme directly — it pins the fixed slug `"theme": "custom:active"`, which resolves to `~/.claude/themes/active.json`. The [unified `theme` switcher](#unified-theme-switching) overwrites that file with the dark or light palette, and because Claude hot-reloads theme **files** (not the `theme` setting) the change applies to running sessions with no restart. To switch by hand instead, just pick a theme in `/theme`.

**Inside Zed**, the `claude` zsh function (in `.zshrc_config.zsh`) launches Claude with `--settings '{"theme":"custom:<slug>"}'` (`ayu-dark` or `catppuccin-latte`), chosen from Zed's `theme.mode` (`system` falls back to the macOS appearance). The override is per session, so Ghostty sessions and the `theme` switcher are unaffected. It is reapplied on every launch, so `/theme` picks last only until the next `claude` start.

**Adding more synced themes/skills:** drop a theme into
`claude/.claude/themes/` or a skill into `agents/.agents/skills/`, then re-run
`stow --no-folding` for the affected package. After adding a skill, run
`claude/setup-skill-adapters.sh` so Claude Code receives its compatibility link.
Stow is non-destructive — it links the new file alongside whatever is already in
the target directory and **never overwrites** a real file; if a real file of the
same name already exists it aborts the whole operation rather than clobbering
it. Move that one local theme or skill aside, compare it with the tracked file,
and re-stow; do not use package-wide `--adopt`, because another conflict could
replace the tracked settings file. Themes you create locally via `/theme` land
as real files in `~/.claude/themes/` and stay local until you deliberately move
them into the repo and re-stow.

To build another theme matching a different Neovim colorscheme, use the
**`nvim-theme-to-claude`** skill (`agents/.agents/skills/`, synced to
`~/.agents/skills/` via stow). It reads the nvim palette, maps it to Claude Code's
color tokens, and reproduces nvim's exact diff-blend math — invoke it with
"make a Claude theme matching my tokyonight nvim theme".

### Syncing to another machine

To pull the theme and skill onto a machine that already has a `~/.claude/`
directory (and possibly an older checkout of this repo):

```bash
# 1. push from the machine where you made the changes
git -C ~/src/dotfiles push

# 2. on the other machine
cd ~/src/dotfiles
git pull
stow -R --no-folding agents claude
bash ~/src/dotfiles/claude/setup-theme.sh
bash ~/src/dotfiles/claude/setup-skill-adapters.sh
bash ~/src/dotfiles/claude/setup-review-pr.sh
```

Then **restart Claude Code** so it discovers the new skill and theme.

Use `stow -R --no-folding agents claude` (not plain `stow`):

- **`-R` (restow)** removes stale links from the older checkout first. If a
  target is an old folded directory symlink, `-R` unfolds it into a real
  directory before relinking.
- **`--no-folding`** keeps `~/.claude/themes/`, `~/.claude/hooks/`, and
  `~/.agents/skills/` as real directories, so existing folders and
  machine-local files are preserved. `setup-skill-adapters.sh` creates
  `~/.claude/skills/` as another real directory.
- **Non-destructive**: if that machine already has a real `catppuccin-latte.json`
  or its own `nvim-theme-to-claude/` skill, stow aborts without touching
  anything. To merge, move only the conflicting file aside and compare it with
  the tracked version before restowing. Never use package-wide `--adopt` here:
  it can pull an unrelated regular `settings.json` over the tracked copy.

For a skill-only update, skip `setup-theme.sh`; restow `agents`, run
`setup-skill-adapters.sh`, and restart the agent host. The canonical skill then
lives under `~/.agents/skills/`, with Claude Code loading the corresponding
compatibility link.

**`review-pr` needs one more step**, because its `SKILL.md` is machine-local
(see [What's managed](#whats-managed) above) rather than stowed. After
`stow -R --no-folding agents`, run
`bash ~/src/dotfiles/claude/setup-review-pr.sh` to recreate the canonical
`~/.agents/skills/review-pr/SKILL.md` symlink. Restow alone never creates that
untracked entry point.

The same run also repairs the Claude Code and Codex compatibility links and is
the fix if either host starts loading a different review skill — see
[Which review skill wins](#which-review-skill-wins).

<a id="linear-cli-agent-skill"></a>
## Linear CLI & agent skill

[`linear-cli`](https://github.com/schpet/linear-cli) is the local replacement for
the Linear MCP. Homebrew owns the `linear` binary; the `agents` Stow package
ships an audited copy of the upstream v2.5.0 Agent Skill to
`~/.agents/skills/linear-cli`. Cursor and omp discover that
standard path directly. `setup-skill-adapters.sh` links Claude Code to the same
copy, so every agent uses identical instructions and no Linear MCP is enabled.
The setup does not install a marketplace plugin; a machine migrated from the
former plugin setup may retain its disabled cache until it is removed.

```bash
cd ~/src/dotfiles
brew bundle
stow --no-folding agents claude
bash claude/setup-skill-adapters.sh
linear auth login

# Only on a machine previously configured with the marketplace plugin:
claude plugin uninstall linear@claude-plugins-official
```

The API key is stored in the macOS Keychain, not in this repository. Configure
each repository with `linear config`; its `.linear.toml` contains workspace and
team defaults only. The vendored skill records its upstream release, commit, and
ISC license in `~/.agents/skills/linear-cli/UPSTREAM.md`; update it by reviewing
and copying a newer upstream release, then upgrade the matching Homebrew formula.

Restart the agent host after stowing. The skill can then be invoked as
`/linear-cli` in Cursor and `/skill:linear-cli` in omp; Claude Code loads
the linked standalone skill at session start.

<a id="obsidian-agent-skills"></a>
## Obsidian agent skills

The `agents` Stow package ships an audited, unmodified copy of the official
[`obsidianmd/obsidian-skills`](https://github.com/obsidianmd/obsidian-skills)
(plugin v1.2.4, MIT) to `~/.agents/skills/`: `obsidian-markdown`, `obsidian-bases`,
`json-canvas`, `obsidian-cli`, `obsidian-headless`, `defuddle`, and `knap`. omp and
Cursor read that path directly, and `setup-skill-adapters.sh` links Claude Code to
the same copies. Zed's native agent also reads `~/.agents/skills` (its Skills
settings), and its omp agent (`agent_servers.omp`) loads them through omp. No
marketplace plugin is installed.

```bash
cd ~/src/dotfiles
stow --no-folding agents claude
bash claude/setup-skill-adapters.sh
```

The markdown, bases, and canvas skills only need the files. The other four need
CLIs, installed by `agents/setup-obsidian-tools.sh` (idempotent; it is
`.stow-local-ignore`d, and requires `node` and the Obsidian app from the
`Brewfile`):

```bash
brew install --cask --adopt obsidian         # only if Obsidian.app was installed by hand
brew bundle                                  # node + the obsidian cask
stow zsh                                     # the `obsidian` launcher
bash ~/src/dotfiles/agents/setup-obsidian-tools.sh
```

- `defuddle`, `knap`, `ob` (obsidian-headless) — `npm install -g` at the pinned
  versions in the script (bump them deliberately), skipped when already on PATH. npm's install-script warning for `better-sqlite3` is harmless;
  `ob` works without it.
- `obsidian` — `stow zsh` puts a launcher on PATH that runs the app's bundled
  `Contents/MacOS/obsidian-cli`. Set `OBSIDIAN_APP` if the app is not at
  `/Applications/Obsidian.app`.

**Manual step, once per machine:** in Obsidian, open **Settings, General,
Advanced** and switch on **Command line interface**. Until then `obsidian help`
prints "Command line interface is not enabled". This is app state the setup
script cannot set. It lives in the app's own settings, not in a vault's
`.obsidian/` folder, so one toggle covers every vault. The CLI also needs the
Obsidian app running. With several vaults it targets the vault containing the
current directory, else the most recently focused one; pass `vault=<name>` as
the first argument to pick one explicitly.

The skills themselves are global (`~/.agents/skills`). The per-vault part is the
`AGENTS.md`/`CLAUDE.md` at each vault's root, which describes that vault's
folders and conventions.

Each skill directory has an `UPSTREAM.md` recording the release and
commit; update by reviewing and copying a newer upstream release.

## Unified theme switching

One command flips **Claude Code, Neovim, and the macOS system appearance**
between a predefined dark and light theme at once. **The terminal isn't driven
by the script at all**: Ghostty follows the macOS appearance natively (see
below), so flipping the system appearance recolors every window — new *and*
existing. [omp](#omp) rides along the same way.

Claude Code and Neovim both switch **live, no restarts** (see [How each
tool switches live](#how-each-tool-switches-live)).

```bash
theme            # toggle dark/light (pins, like dark/light below)
theme dark       # PIN dark everywhere (turns macOS Auto OFF)
theme light      # PIN light everywhere (turns macOS Auto OFF)
theme dark --tool claude  # switch only Claude (also: nvim)
theme light --tool nvim   # switch only Neovim
theme auto       # hand control back to macOS Auto (sunset/sunrise); everything follows
theme follow     # match Claude+nvim to current macOS appearance (don't set macOS)
theme watch      # daemon loop used by the auto-follow LaunchAgent (see below)
theme status     # show appearance, macOS mode (auto/pinned), and follower state
```

`--tool claude|nvim` works with `dark` or `light`, before or after the mode.
It leaves macOS and the other tools unchanged; Ghostty and omp still
follow the system or terminal appearance. Claude sessions launched inside Zed
follow Zed's theme instead of this switcher. A macOS appearance change or watch
agent restart resyncs both tools; `theme follow` also resyncs them. A
targeted switch exits 1 when its tool wasn't switched (missing palette). `bash zsh/tests/theme.sh` tests the switcher against isolated
state with stubbed macOS commands.

**Three modes — `dark` · `light` · `auto`:**

- **`dark` / `light`** *pin* that appearance everywhere at once: macOS Auto is
  switched **off**, the macOS appearance is set to the fixed value, and
  Claude + nvim are swapped to match. It stays put until you change it
  again — exactly like choosing Light or Dark in **System Settings → Appearance**.
- **`auto`** hands the wheel back to macOS: it re-enables native **Auto**
  (sunset/sunrise), and Claude + nvim follow via the [watch
  LaunchAgent](#auto-follow-on-macos-appearance-changes). One caveat — the macOS
  Auto flag governs *future* evaluations, so macOS applies the schedule at the
  next sunrise/sunset (or when you next click **Auto** in System Settings); it
  doesn't retroactively repaint the current desktop. `theme auto` syncs
  Claude + nvim to the present appearance immediately so nothing is out of
  step meanwhile.

The predefined pair (edit the `LIGHT`/`DARK` arrays at the top of
`zsh/.local/bin/theme` to change it):

| Mode  | Claude theme       | nvim variant       | macOS appearance |
|-------|--------------------|--------------------|------------------|
| light | `catppuccin-latte` | `catppuccin-latte` | light (pinned)   |
| dark  | `ayu-dark`         | `ayu-dark`         | dark (pinned)    |
| auto  | follows macOS      | follows macOS      | Auto (schedule)  |

After changing either array, restart the loaded follower so its running shell
uses the new values: `launchctl kickstart -k "gui/$(id -u)/com.dhruv.theme-follow"`.
The restarted follower immediately reapplies the current macOS appearance.

Run `theme dark` once on any machine that should stay dark. Ghostty then
uses Ayu by default and still switches to Latte if macOS is set to light.
Zed is pinned to Ayu Dark independently of the system appearance.

Ghostty, omp, and Herdr aren't in the table because the script never
touches them — each follows the macOS/host-terminal appearance directly
instead. Herdr's own `auto_switch` config does the following: `terminal` in dark
(Ghostty's `Ayu` colors, since Herdr has no built-in Ayu) and `catppuccin-latte`
in light (see [Herdr](#herdr)).

### Ayu Dark across tools

[Zed's built-in Ayu Dark](https://github.com/zed-industries/zed/blob/v1.32.0/assets/themes/ayu/ayu.json)
is the reference for Rust syntax highlighting. Neovim's
[Shatur/neovim-ayu](https://github.com/Shatur/neovim-ayu) `ayu-dark` is close,
but its palette and syntax rules are separate:

| Role | Zed Ayu Dark | Neovim Ayu Dark |
|---|---|---|
| Editor background | `#0D1016` | `#0B0E14` |
| Editor foreground | `#BFBDB6` | `#BFBDB6` |
| Comments | `#5C6773` | `#636A72`, italic |
| Functions | `#FFB353` | `#FFB454` |
| Keywords | `#FF8F3F` | `#FF8F40` |
| Strings | `#A9D94B` | `#AAD94C` |

Zed also uses lighter gray UI surfaces (e.g. panel `#1F2127`). To match a
particular Rust token, compare the syntax captures before changing the palette;
see [Matching Zed Rust highlighting](nvim/.config/nvim/GUIDE.md#matching-zed-rust-highlighting).

- **Ghostty:** built-in `Ayu` (not `Ayu Mirage`) is the dark slot in both
  dotfiles checkouts. It shares Neovim's `#0B0E14` background, but styles
  terminal ANSI colors, not editor syntax. Its ANSI magenta is purple
  (`#CDA1FA`); Zed's integrated terminal uses cyan (`#39BAE5`) for that slot.
- **Claude Code and omp:** custom `ayu-dark` palettes reuse Ayu colors for
  chat and tool UI roles, such as gold accents (`#E6B450`) and lime success
  (`#AAD94C`). The overall TUI background still comes from the host terminal.
- **Herdr:** dark mode uses `terminal`, so it inherits Ghostty's Ayu there,
  not a separate Ayu theme.


### Ghostty setup (none needed)

Ghostty's config carries the light/dark pair in one line —
`theme = light:Catppuccin Latte,dark:Ayu` — so `stow ghostty` is the entire
setup. It recolors all windows the moment macOS switches.

### How each tool switches live

- **macOS** — `osascript` sets the system appearance. This is the hinge the
  whole design turns on; everything else either follows it (Ghostty) or is
  switched alongside it (Claude, nvim).
- **Ghostty** — not driven by the script. Its `theme = light:…,dark:…` config
  line (see [Ghostty](#ghostty)) makes it track the macOS appearance natively,
  recoloring every window including ones opened after the switch.
- **Shell prompt (Starship)** — not driven by the script either. It rides on
  Ghostty's palette swap: the prompt is styled with ANSI color *names*, which
  the terminal resolves against its active 16-color scheme, so the next prompt
  after a theme flip recolors on its own. No `theme`-script change needed. (See
  [Prompt (Starship)](#prompt-starship).)
- **Claude Code** — Claude hot-reloads theme *files* but not the `theme`
  *setting*, so `settings.json` pins the fixed slug `custom:active` and the
  script overwrites `~/.claude/themes/active.json` with the chosen palette.
  Running sessions recolor instantly. (See [Claude Code → Theme](#theme).)
- **Neovim** — the script writes the variant to nvim's theme state file
  (`~/.local/share/nvim/theme.txt`); every running instance live-applies it via
  the `fs_event` watcher in `themes.lua` (`M.watch()`, armed from `plugins.lua`).
  New instances read the same file at startup. This also means confirming a theme
  in the `<leader>st` picker syncs every open Neovim. The throwaway `claude-nvim`
  headless runs skip the watcher (`CLAUDE_NVIM=1`).

The `theme` script is stowed via the `zsh` package (`~/.local/bin` → repo), so
it's on `PATH` automatically. macOS will prompt once for Automation access to
control System Events (to set the appearance) — grant it.

### Auto-follow on macOS appearance changes

`theme dark|light` *pin* a fixed appearance. `theme auto` (or **System Settings →
Appearance → Auto**) hands control back to macOS, which then flips its appearance
**on its own** — dark at sunset, light at sunrise — or via a Control Center
toggle. Ghostty follows those native flips automatically, but nothing would tell
Claude or nvim. The **theme-follow LaunchAgent** closes that gap: it keeps
`theme watch` running, which polls the macOS appearance and runs `theme follow`
on every flip — so Claude + nvim track macOS no matter *who* changed it.
This is what makes `theme auto` "follow macOS everywhere."

```bash
stow --no-folding macos             # symlink the plist into ~/Library/LaunchAgents/
bash ~/src/dotfiles/macos/setup-theme-follow.sh   # load + start the agent
# then (optional): System Settings → Appearance → Auto
```

`--no-folding` matters here for the same reason as the `claude` package: on a
fresh machine `~/Library/LaunchAgents/` may not exist yet, and a plain `stow
macos` would *fold* — symlinking the whole directory into the repo, so every
other app's plist would then land in your dotfiles. `--no-folding` makes stow
create the real directory and link only the plist file.

After this the whole chain is automatic: macOS flips (on a schedule or by hand)
→ Ghostty recolors natively, and the follower repaints Claude + nvim to
match.

- **No Automation prompt, no loop.** `watch`/`follow` read the appearance with
  `defaults read -g AppleInterfaceStyle` (not `osascript`), so the agent runs
  unattended; and `follow` only touches Claude + nvim — it never writes the
  macOS appearance back, so it can't fight Auto mode or ping-pong with the watcher.
- **Reload the agent after editing the `theme` script.** The watcher is a
  long-running `bash` process, and bash parses the whole loop into memory before
  running it — so a live agent keeps executing the copy it started with,
  however many times you edit the file underneath it. Found the hard way on
  2026-08-07: the follower had been up for 30 days and was still running a
  script that predated a later tool addition, so a sunset flip would have
  switched Claude and nvim and silently left the new one behind. After any edit:
  ```bash
  launchctl kickstart -k "gui/$(id -u)/com.dhruv.theme-follow"
  ```
  `ps -o lstart -p "$(pgrep -f 'theme watch')"` tells you how stale the running
  copy is.
- **Portable plist.** `com.dhruv.theme-follow.plist` runs
  `zsh -c 'exec "$HOME/.local/bin/theme" watch'`, so `$HOME` expands at launch —
  the same stowed file works on any machine, no path rewriting.
- **Tuning / disabling.** The poll interval is `THEME_WATCH_INTERVAL` seconds
  (default `2`), set in the plist's `EnvironmentVariables` — launchd doesn't
  inherit your shell env, so edit it *there* (then re-run `setup-theme-follow.sh`
  to reload), not in `.zshrc`. `theme status` reports whether the follower is
  loaded; logs are at `/tmp/theme-follow.{out,err}.log` (chosen over
  `~/Library/Logs` because a plist log path can't expand `$HOME` and we keep the
  plist portable). **A missing log file doesn't mean the agent is idle** —
  macOS prunes `/tmp`, and launchd goes on writing to the unlinked file, so the
  log silently stops appearing. Check the process, not the log. Disable with
  `launchctl bootout gui/$(id -u)/com.dhruv.theme-follow`.

`macos/setup-theme-follow.sh` is `.stow-local-ignore`d (like the `claude/setup-*`
scripts), so `stow macos` only links the plist, not the bootstrap script.

## Claude Squad

Terminal app for running multiple AI coding agents (Claude Code, Codex, Gemini, Aider) in parallel. Each session gets an isolated [git worktree](https://git-scm.com/docs/git-worktree) and its own [tmux](https://github.com/tmux/tmux) session — no branch conflicts, and tasks keep running in the background. See [smtg-ai/claude-squad](https://github.com/smtg-ai/claude-squad). See also [Herdr](#herdr), a persistent agent multiplexer covering similar ground with a different design center (agent lifecycle/state detection vs. worktree/session management).

### Setup

```bash
# Prerequisites
brew install tmux gh

# Install claude-squad and symlink as `cs`
brew install claude-squad
ln -s "$(brew --prefix)/bin/claude-squad" "$(brew --prefix)/bin/cs"
```

Pushing branches from sessions needs `gh auth login` — one-time per machine,
see [Git](#git) if not already done.

### Keymaps

**Sessions:**

| Key | Action |
|---|---|
| `n` | New session |
| `N` | New session with a starting prompt |
| `D` | Kill (delete) selected session |
| `↑`/`k`, `↓`/`j` | Navigate sessions |

**Actions:**

| Key | Action |
|---|---|
| `↵` / `o` | Attach to selected session (re-prompt) |
| `Ctrl+q` | Detach from session |
| `p` | Commit and push branch to GitHub |
| `c` | Checkout — commits changes and pauses the session |
| `r` | Resume a paused session |
| `?` | Help menu |

**Navigation:**

| Key | Action |
|---|---|
| `tab` | Switch between preview and diff tabs |
| `Shift+↑` / `Shift+↓` | Scroll diff view |
| `q` | Quit |

### Commands

| Command | Description |
|---|---|
| `cs debug` | Print config and data paths |
| `cs reset` | Wipe all stored sessions (use if state gets corrupted) |
| `cs version` | Print version |

### Tips

- **Background work**: detach with `Ctrl+q` and the agent keeps running. Come back later with `↵`/`o`.
- **Review before pushing**: hit `tab` to see the diff, then `s` to commit + push or `c` to checkout the branch locally.
- **Failed to start session**: if you see `timed out waiting for tmux session`, update the underlying agent (`claude`, `codex`, etc.) — the error is almost always a stale binary.

## Herdr

[Herdr](https://github.com/herdrdev/herdr) is a persistent-server terminal
multiplexer built for coding agents: panes survive lid-close, network drops,
and machine restarts, and each is classified `working`/`blocked`/`idle`/`done`
by screen detection. It runs Claude Code, omp, and others without wrapping them,
and exposes a CLI + socket API agents can drive themselves (`herdr --skill`
installs the agent-facing skill; see below).

This sits alongside [Claude Squad](#claude-squad) and (optional) [Zellij](#zellij)
as this repo's third multiplexer-shaped tool — Herdr is the one built
specifically around agent lifecycle (state detection, session restore,
cross-agent orchestration) rather than general session/window management.
It's also the **outside-nvim** counterpart to
[sidekick's in-nvim agent terminals](plans/sidekick-agent-view.md): sidekick
owns agent panes living beside your code inside Neovim; Herdr owns durable
agent sessions detached from any editor, reattachable over SSH.

```bash
brew install herdr
cd ~/src/dotfiles
stow --no-folding herdr    # --no-folding: see below
bash herdr/setup-herdr.sh  # Claude Code + omp integrations, agent skill
```

### Usage

Run `herdr` bare to launch or reattach to the persistent session — it starts a
background server on first run and every later `herdr` just attaches to it, so
closing the terminal (or losing the network) never kills what's running
inside. `herdr --remote <ssh-target>` attaches to a server running on another
machine the same way. Layout nests **workspace → tab → pane** (a workspace is
roughly tmux's session — one per project/worktree; tabs and panes work like
tmux windows/splits).

Default keymaps use a `ctrl+b` prefix (edit `[keys]` in `config.toml` to
change it; `herdr config reset-keys` restores the defaults) — like tmux, every
`prefix X` binding below is a **two-step chord, not held together**: press
and release `Ctrl+B` first (Herdr silently enters prefix mode and waits
briefly for one more key), *then* press the second key on its own:

| Key | Action |
|---|---|
| `Ctrl+B`, then `?` | Help |
| `Ctrl+B`, then `w` | Workspace picker |
| `Ctrl+B`, then `Shift+N` | New workspace |
| `Ctrl+B`, then `Shift+G` | New workspace from a git worktree |
| `Ctrl+B`, then `c` | New tab |
| `Ctrl+B`, then `n` / `Ctrl+B`, then `p` | Next / previous tab |
| `Ctrl+B`, then `v` / `Ctrl+B`, then `-` | Split pane vertically / horizontally |
| `Ctrl+B`, then `h`/`j`/`k`/`l` | Focus pane left/down/up/right |
| `Ctrl+B`, then `z` | Zoom pane |
| `Ctrl+B`, then `x` | Close pane |
| `Ctrl+B`, then `b` | Toggle sidebar — collapses to `sidebar_collapsed_mode` (`"hidden"` here, see `config.toml`) |
| `Ctrl+B`, then `q` | Detach (server keeps running) |

`next_agent`/`previous_agent` are two more `[keys]` actions, but they ship
**unbound** by default — they cycle focus across agent-running panes only
(skipping plain shell panes), the Herdr equivalent of sidekick's own
`<M-]>`/`<M-[>` "AI: Next/Previous CLI session" cycling
(`nvim/.config/nvim/lua/ai.lua`). Bound here to the same physical keys so the
muscle memory carries over — and unlike everything above, the value has no
`prefix+` in it, so these fire as **direct chords, held together, no prefix
step**:

| Key | Action |
|---|---|
| `Alt+]` | Next agent pane |
| `Alt+[` | Previous agent pane |

`herdr config check` accepts this syntax and `herdr server reload-config`
applied it with no diagnostics, but alt+punctuation chords are
terminal-dependent per `--default-config`'s own caveat — verify Alt+]/Alt+[
actually reach Herdr distinctly in Ghostty before relying on it day to day.

Panes running a supported agent (Claude Code, omp, …) show their
`working`/`blocked`/`idle`/`done` state in the sidebar without any extra
config — that's screen detection, not the integrations above. The sidebar is
fixed on the left (no left/right placement option in v0.8.0's `[ui]` config —
checked `herdr --default-config`); `Ctrl+B`, then `b` above is the only lever,
useful when nvim is running in an adjacent pane and you want the width back.

A few CLI entry points worth knowing beyond the keymaps: `herdr agent list` /
`herdr agent wait --until done` (block until a sibling agent finishes —
useful for orchestrating one agent from another), `herdr pane run <cmd>`
(run a command in a new pane without stealing focus), and
`herdr worktree create` (open a git worktree as its own workspace). Full
CLI reference: `herdr --help` and each subcommand's own `--help`.

**Agents driving Herdr themselves** (not just running inside it) is a
separate surface: `herdr --skill` prints a bundled skill teaching an agent
the CLI, installed to `~/.agents/skills/herdr/SKILL.md` by
`setup-herdr.sh`. It gates itself on `HERDR_ENV=1` (only set inside a
Herdr-managed pane), so it only activates for an agent actually running
inside Herdr, not just because a task could use a background terminal.

**Why `--no-folding`:** `~/.config/herdr/` holds both the stowed `config.toml`
*and* runtime state Herdr writes itself (`herdr.sock`, `herdr.log`,
`session.json`, `sessions/<name>/`). Folding would symlink the whole
directory into the repo, putting that state under git.

**Stow before first launch.** If `herdr` already ran once, it will have
written a real `~/.config/herdr/config.toml`, and `stow --no-folding herdr`
aborts with a conflict rather than overwriting it. Recover the same way as the
[rtk de-adoption case](#claude-code) above:

```bash
rm ~/.config/herdr/config.toml && stow --no-folding herdr
```

<a id="herdr-whats-managed"></a>
### What's managed

| File | Method |
|---|---|
| `~/.config/herdr/config.toml` | Symlinked via stow (`--no-folding`) |
| `~/.claude/hooks/herdr-agent-state.sh` | Generated by `herdr integration install claude` under an isolated temporary home; machine-local |
| `~/.omp/agent/extensions/herdr-omp-agent-state.ts` | Written by `herdr integration install omp`; machine-local |
| `~/.agents/skills/herdr/SKILL.md` | Written by `herdr --skill`; machine-local; compatibility-linked by `setup-skill-adapters.sh` |

The last three are release-matched to the installed `herdr` binary, so
`setup-herdr.sh` regenerates them unconditionally — **always re-run it after
`brew upgrade herdr`** (never `herdr update`, which is disabled for
Homebrew installs).

**The Claude Code hook is tracked, with a guard.** The portable SessionStart
entry in `claude/.claude/settings.json` uses `$HOME` and checks for the Herdr
binary, so it is safe on every machine that stows this package. The
release-matched hook script itself still has to come from the installed Herdr
version. `setup-herdr.sh` runs `herdr integration install claude` with both
`HOME` and `CLAUDE_CONFIG_DIR` pinned to an isolated temporary directory,
rejects generated output that embeds that path, and installs only the resulting
hook script into the real home. The temporary settings file is discarded, so
neither Herdr nor the setup script edits the git-tracked settings. Do not run
the Claude installer directly against the real home; always use
`setup-herdr.sh`.

**What the hook actually buys:** session-identity reporting for restore
(`claude --resume <id>` after a Herdr server restart), not pane state — Herdr
classifies Claude panes by screen detection either way, with or without the
hook installed.

**Other gotchas:**
- Herdr's Claude hook coexists with this repo's `sidekick-notify.sh` hooks;
  Claude Code runs every matching hook per event, so both fire.
- The `[experimental] pane_history` config key (off by default, left
  unset here) replays recent pane output across a server restart — the docs
  warn it can capture secrets and tokens, so leave it off unless you've
  thought about that.
- `herdr integration uninstall <agent>` removes the generated hook file, but
  the portable tracked registration remains until deliberately removed from
  the repository.

## Orca

[Orca](https://orca.dev) (Stably AI, MIT) is a desktop app that runs coding
agents (Claude Code, Codex, omp, Cursor CLI, ...) side by side. Each task gets
its own `git worktree`, agent terminal, and browser tab. It also ships an
`orca` CLI that scripts the running app. Compared with [Herdr](#herdr)
(persistent TUI sessions, reattachable over SSH), Orca is a GUI built around
worktree-per-task. **Test driving**: no stow package; settings are in-app (only
`~/.orca/keybindings.json` and per-repo `orca.yaml` / `.worktreeinclude` are
file-based).

```bash
brew install --cask stablyai/orca/orca    # or `brew bundle`; needs macOS 13.4+
brew upgrade --cask orca
```

Setup on each Mac (Orca's own settings live in a SQLite database under
`~/Library/Application Support/orca/`, so they can't be stowed):

- `brew bundle` installs the cask and links `orca` onto `PATH`
  (`command -v orca && orca status --json`).
- First launch: accept the import of `~/.claude`, `~/.codex`, and Ghostty
  settings (read-only).
- Settings → Terminal: zsh with `-l`, so the PATH setup in `.zshrc_config.zsh`
  applies inside agent terminals.
- Settings → Open in → Add app (manual): label `Neovide`, command
  `/Applications/Neovide.app/Contents/MacOS/neovide --chdir`. Orca runs
  `/bin/sh -c "<command> <worktree path>"`, so the path lands as `--chdir`'s
  value. The bundle path (not the Homebrew shim or the zsh `neovide` function,
  which `/bin/sh` can't see) keeps the window visible to
  [`rcmd`](#rcmd), and `--chdir` avoids the directory buffer nvim-tree hijacks.
- `orca agent hooks on` (status in the app, state in that database). It is
  all-or-nothing and writes into stowed files:
  - `claude/.claude/settings.json` hooks — committed. They use `${HOME}` paths
    behind a `-x` check, so they no-op where Orca isn't installed.
  - `claude/.claude/keybindings.json` — `ctrl+alt+g` runs `orca-agent-view`.
    It only works inside Orca with "Claude subagent navigation" enabled in
    its settings (Claude 2.1.300+); elsewhere the chord is bound to nothing.
- Orca rewrites those hook entries on upgrades, so expect a recurring diff in
  `claude/.claude/` to recommit. Delete the `*.bak` files it leaves beside them (git history has the originals).

Gotchas:

- Deleting a worktree in Orca also deletes its branch.
- Codex history sharing into `~/.codex` is on by default.

<a id="cursor-cli-cursor-agent"></a>
## Cursor CLI (cursor-agent)

Cursor's terminal coding agent — a peer to the Claude Code CLI. Installed here as
the second agent in the Neovim /
[sidekick.nvim](https://github.com/folke/sidekick.nvim) integration — spawn one
with `<leader>an`; keymaps in the nvim config's GUIDE.md, "AI (sidekick.nvim)",
design history in
[plans/sidekick-cursor-support.md](plans/sidekick-cursor-support.md). Also
usable standalone as `cursor-agent`.

**Install** — not on Homebrew; use Cursor's install script (canonical at
<https://cursor.com/cli>):

```bash
curl https://cursor.com/install -fsS | bash
```

This installs the agent under `~/.local/share/cursor-agent/versions/<stamped>/`
and drops `agent`, `cursor`, and `cursor-agent` shims into `~/.local/bin`. It
**self-updates** — a new versioned directory plus repointed symlinks on each
update — so those shims are **not** tracked or stowed by this repo (they're
gitignored; see `.gitignore`). The install command above is the
reproducible-on-a-new-machine record, in place of checked-in files.

**`cli-config.json` is deliberately not stowed.** `~/.cursor/cli-config.json`
mixes durable `/config` choices with caches and account identifiers, and
Cursor's own managed `~/.cursor/.gitignore` ignores it — only `rules/`,
`commands/`, and `skills/` are treated as versionable user content. The
`cursor` stow package (below) symlinks only the statusline **script**;
`cli-config.json` itself stays machine-local, with just its `statusLine`
block injected by `setup-statusline.sh`, unlike Claude's complete tracked user
settings. (Also confirmed 2026-07-22: no copy-on-select setting exists
in the config schema — but the TUI doesn't grab the mouse, so the terminal's
native select-to-copy works as-is.)

### Status line

`cursor-agent` gets a custom status line matching the Claude Code one for the
fields Cursor's payload provides — model name (with the same `Name (1M context)`
→ `Name [1M]` compaction), context %, cache-hit rate, message count, and a
per-message context-growth sparkline. Cache hit rate uses the same
`cache_read / (input + cache_read + cache_creation)` formula as Claude. It uses
Cursor's `render_width_chars` to drop whole low-priority segments on narrow
terminals (`bars → messages → cache → model`; ctx is retained). No branch
(dropped 2026-07-22, matching the Claude line) and no cost, fast/effort, or
rate-limit segments (absent from Cursor's stdin payload); the script is a
trimmed fork of `claude/.claude/statusline-command.sh`. Run `bash
~/.cursor/statusline-command.sh --status` with a piped payload, or after a
normal render to replay its reduced cached payload, for field and width
diagnostics.

```bash
stow --no-folding cursor    # --no-folding: never fold a pre-existing ~/.cursor/
bash ~/src/dotfiles/cursor/setup-statusline.sh
```

`setup-statusline.sh` is idempotent (re-running when already configured is a
no-op) and uses `jq` to merge only the `statusLine` block into
`~/.cursor/cli-config.json`, preserving every other key. If a later `/config`
change ever drops the block, re-run the script to restore it.

| File / config | How it's managed |
|---|---|
| `~/.cursor/statusline-command.sh` | Symlinked via stow |
| `~/.cursor/cli-config.json` `statusLine` block | Injected by `setup-statusline.sh` |
| `~/.cursor/cli-config.json` itself | **Not** stowed — machine-local (auth, model prefs) |

### Agent-view rings — no cursor-side config

cursor-agent merges hook registrations from `~/.claude/settings.json`,
mapping `UserPromptSubmit` → `beforeSubmitPrompt`, `Stop` → `stop`, and
`SessionEnd` → `sessionEnd` (`Notification` is deliberately not merged).
So inside an nvim sidekick terminal, cursor sessions get running (`»`) and
turn-complete (`●`) glyphs in the agent view through the already-stowed
Claude hook script, with **zero** cursor-specific files — no
`~/.cursor/hooks.json` needed. There is no urgent (`!`) tier for cursor:
no needs-input hook exists in its vocabulary. Verified 2026-08-10 against
2026.08.04-aaa8809: the merge invokes the script with `$NVIM` and
`$SIDEKICK_SESSION` intact in the hook's env.

The Cursor **IDE** (separate from this CLI) is the `cursor` cask in the
[`Brewfile`](Brewfile).

## Codex CLI

[Codex](https://github.com/openai/codex) — OpenAI's terminal coding agent, a
peer to the [Claude Code](#claude-code) and
[Cursor](#cursor-cli-cursor-agent) CLIs. Run as `codex` (TUI),
`codex exec "<prompt>"` for one-shot, or `codex review` for a
non-interactive review pass.

```bash
brew install --cask codex
```

In the [`Brewfile`](Brewfile), so `brew bundle` covers it on a fresh machine.
A cask rather than the npm package, so brew owns the binary: upgrade with
`brew upgrade --cask codex`. `codex doctor` reports the detected install
method and flags a mismatch if a second copy ever lands on `PATH`.

**Sign in** (one-time, interactive — ChatGPT sign-in or an API key):

```bash
codex login
```

**RTK instructions** (one-time, after `brew bundle` installs `rtk`):

```bash
rtk init -g --codex
```

This is RTK's [supported Codex integration](https://github.com/rtk-ai/rtk/blob/master/docs/guide/getting-started/supported-agents.md#codex-cli):
prompt-level instructions, not a programmatic hook. It creates the
machine-local `~/.codex/RTK.md` and references it from
`~/.codex/AGENTS.md`; verify it with `rtk init -g --codex --show`. Because
Codex has no RTK hook, `rtk gain` may still warn `No hook installed` even when
this setup is correct. Do not add `rtk hook claude` to
`~/.codex/hooks.json`: that hook speaks Claude's `PreToolUse` protocol, and
Codex rejects its command-rewrite response.

Unlike [omp](#omp), Codex is not
[OpenRouter](#openrouter)-backed — it authenticates against an OpenAI account
and stores the result in `~/.codex/auth.json`.

**Permissions** — use automatic approval review with the workspace sandbox.
Add or update these top-level keys in `~/.codex/config.toml`, before any
`[section]` headers, then restart Codex:

```toml
approval_policy = "on-request"
approvals_reviewer = "auto_review"
sandbox_mode = "workspace-write"
```

Run `codex` normally; no `--approve-for-me` flag is needed. These user-level
defaults apply to every project, including repos under `~/src/`, unless
project configuration, a selected profile, CLI flags, or managed policy
changes the effective settings.

Codex can edit workspace files and run routine local commands directly.
Requests to modify files outside the workspace or use command network access
are eligible for automatic approval review; the reviewer can approve or deny
them based on risk and user authorization. Command network access remains off
inside the sandbox by default. See OpenAI's
[approval and sandbox documentation](https://learn.chatgpt.com/docs/agent-approvals-security#automatic-approval-reviews).

**Analytics** — opt out in the same file; see [AI telemetry](#ai-telemetry).

**Nothing under `~/.codex/` is stowed**, so there is no `codex` stow package.
The directory mixes credentials (`auth.json`) with session history and
machine-local state. The permission policy above is documented rather than
stowed so it can be deliberately enabled per machine; the install, login,
permission, and analytics steps are the reproducible-on-a-new-machine record,
as with the [Cursor CLI](#cursor-cli-cursor-agent).

## Codex desktop app

The Codex GUI, for driving cloud and local Codex tasks outside the terminal.
**There is no standalone Codex app any more** — OpenAI merged it into the
ChatGPT desktop app in July 2026, where Codex is one mode alongside Chat and
Work. Homebrew's `codex-app` cask is deprecated and disabled from
2027-07-12; install the merged app instead:

```bash
brew install --cask chatgpt
```

In the [`Brewfile`](Brewfile), so `brew bundle` covers it on a fresh machine.
The app self-updates, so there is no `brew upgrade` step — unlike the
[Codex CLI](#codex-cli) cask. Do **not** install `chatgpt-classic`; that cask
is the old chat-only app, kept alive under a new name by the same merge.

**It shares `~/.codex/` with the CLI.** The bundle ships its own copy of the
`codex` binary (`ChatGPT.app/Contents/Resources/codex`, matching the CLI
version) and honours `CODEX_HOME`, so one `config.toml` covers both, and the
app writes its own state (sqlite DBs, `plugins/`, `skills/`) alongside the
CLI's. Auth looks separate, though: signing into the app leaves the CLI
reporting `Not logged in`, so run `codex login` too. Nothing here is stowed,
for the same reason as the [Codex CLI](#codex-cli).

## OpenRouter

[OpenRouter](https://openrouter.ai) is the model gateway behind the
non-subscription agent here, [omp](#omp). It treats OpenRouter as a
first-class built-in provider and reads the environment variable, so no custom
base URL or provider block is needed.

**Put the key in `~/.zshenv`** — a file this repo deliberately does **not**
track, because it holds a live credential. `bash ~/src/dotfiles/zsh/setup-zshenv.sh`
creates it with an empty key if it doesn't already exist (idempotent — leaves
an existing file alone), then fill in the value by hand:

```bash
bash ~/src/dotfiles/zsh/setup-zshenv.sh
```

```bash
# ~/.zshenv — not stowed, never committed
export OPENROUTER_API_KEY="sk-or-v1-…"   # key from https://openrouter.ai/keys
```

`~/.zshenv` rather than the stowed [`zsh`](#zsh) config: it's the one startup
file zsh reads for **every** invocation — scripts, `nvim` terminals, `zellij`
panes — not just interactive shells like `.zshrc_config.zsh`, so an agent
launched from anywhere sees the key. Keeping it a separate untracked file also
means the secret has no path into this repo at all.

The gap: apps launched from Finder or launchd don't inherit a shell's
environment. There, use the tool's own credential flow — `/login openrouter`
in omp — which stores the key in omp's auth file.

Verify with `printenv OPENROUTER_API_KEY` in a **new** shell. No agent
lists any models until the key resolves — that empty list is the usual symptom
of a missing or unexported key.

## omp

[omp](https://github.com/can1357/oh-my-pi) (oh-my-pi) — can1357's
batteries-included fork of [pi](https://pi.dev), run as `omp` (TUI) or
`omp -p "<prompt>"` (non-interactive). Pointed at
[OpenRouter](#openrouter). It ships plan mode, task subagents plus an Agent
Hub (`Alt+A`), LSP/debug tools, a PR status segment, usage reporting, and
`/btw` built in. omp honors most `PI_*` environment variables — which is why
the JediTerm `PI_HARDWARE_CURSOR` export works for it — so
`PI_CODING_AGENT_DIR`/`PI_CONFIG_DIR` shouldn't be exported globally.

```bash
# Covered by `brew bundle` — the Brewfile carries the tap (trusted: true) and
# the formula. By hand instead:
brew trust can1357/tap && brew install can1357/tap/omp
cd ~/src/dotfiles
# Install the focused extensions into the live OMP directory.
stow --no-folding omp
# Write the native status-line layout into machine-local config.yml and pin
# gopls's resolved executable for OMP's LSP worker.
bash ~/src/dotfiles/omp/setup-settings.sh
```

Both commands are required; cloning or pulling the repo activates neither
piece. `stow` supplies the extensions, including `openrouter-session-cost.ts`
for the `/openrouter-cost` command. `setup-settings.sh` enables `context_pct`,
places the configured segments in the status line, and writes an absolute
`gopls` command to `~/.omp/agent/lsp.json` when one is not already configured.
Start a new `omp` session afterward. Diagnose missing status behavior with:

```bash
realpath ~/.omp/agent/extensions/openrouter-session-cost.ts
# Expected prefix: /Users/<you>/src/dotfiles/
omp config get statusLine.leftSegments --json
# Expected value includes: "context_pct"
omp config get statusLine.rightSegments --json
# Expected value ends with: "cost"
```

The binary is Homebrew-managed, so `brew upgrade omp` owns updates.

<a id="omp-speech-to-text"></a>
### Speech-to-text

Optional one-time setup on each machine for voice dictation into the omp prompt.
omp 19.8.6 ships native microphone capture and local transcription.

```bash
omp setup speech
omp config set stt.enabled true
omp config set stt.submitTrigger never
```

Choose **Parakeet TDT v2 (English)** (`local/parakeet-tdt-0.6b-v2`) for local
English dictation. In [omp's dictation benchmark](https://github.com/can1357/oh-my-pi/blob/main/docs/local-models.md#dictation-benchmark-2026-11-26),
it had the lowest word error rate in clean audio and ordinary room noise.
The setup wizard also prepares the Phonon 31M text-to-speech model. Assistant
voice playback (`speech.enabled`) and speech generation (`speechgen.enabled`)
are disabled by default.

Start a new omp session and hold `Space` to dictate. Grant the terminal
microphone access if macOS prompts for it. With `stt.submitTrigger: never`,
release the key, review or edit the transcript, then press `Enter` to send.

Verify the setup with `omp setup speech --check` and
`omp config get stt.enabled`. The speech model selections and dictation
preferences are saved in machine-local `~/.omp/agent/config.yml`, and the
downloaded model weights are cached outside this repo. These commands therefore
produce no Git diff.

See the [local speech model catalog](https://github.com/can1357/oh-my-pi/blob/main/docs/local-models.md#speech-to-text)
for other models, including streaming English dictation with Nemotron.

<a id="omp-whats-managed"></a>
### What's managed

Little: one custom dark theme (see
[Theme](#omp-theme)), six focused extensions, and two user-level instruction
files.

| File | Method |
|---|---|
| `~/.omp/agent/extensions/nvim-notify.ts` | Symlinked via stow (`--no-folding`); agent-view attention bridge |
| `~/.omp/agent/themes/ayu-dark.json` | Symlinked via stow (`--no-folding`); custom Ayu Dark theme, the `theme.dark` slot set by `setup-settings.sh` |
| `~/.omp/agent/extensions/cycle-model-picker.ts` | Symlinked via stow (`--no-folding`); `Alt+O` fuzzy picker over `cycleOrder` presets |
| `~/.omp/agent/extensions/openrouter-session-cost.ts` | Symlinked via stow (`--no-folding`); reconciles exact cumulative generation cost for `/openrouter-cost` |
| `~/.omp/agent/extensions/plan-critique.ts` | Symlinked via stow (`--no-folding`); adds **Critique plan (subagent)** to the TUI `Plan Review` modal, reusing the `continue with` slider model to critique, post a TL;DR via `out://`, revise, and reopen review — see [`plans/omp-plan-critique.md`](plans/omp-plan-critique.md); tested by `omp/tests/plan-critique-smoke.ts` (rerun after `brew upgrade omp`) |
| `~/.omp/agent/extensions/zed-plan-in-chat.ts` | Symlinked via stow (`--no-folding`); Zed only (gated by `OMP_ZED_PLAN_IN_CHAT=1` in the Zed `agent_servers.omp.env`): posts the full plan to the chat before the plan-approval card — see [`plans/zed-omp-plan-approval-preview.md`](plans/zed-omp-plan-approval-preview.md); tested by `omp/tests/zed-plan-in-chat-smoke.ts` (rerun after `brew upgrade omp`) |
| `~/.omp/agent/extensions/rtk.ts` | Symlinked via stow (`--no-folding`); generated by `rtk init -g --agent omp` and tracked; rewrites bash commands through `rtk rewrite` — see [rtk](#rtk-token-optimizer) |
| `~/.omp/agent/AGENTS.md` | Symlinked via stow (`--no-folding`); global preferences for main sessions and advisors in every project (subagent model selection: naming, no-fallback judgement rule; Rust: use resolved dependencies and enabled features, mirroring `~/.claude/rules/rust.md`). Task subagents do not receive `AGENTS.md` |
| `~/.omp/agent/RULES.md` | Symlinked via stow (`--no-folding`); one-line sticky rule carried on every request and inherited by task subagents (substitute an unavailable subagent model, never ask) |
| `~/.omp/agent/config.yml` | Seeded by `setup-settings.sh` via `omp config`; machine-local |
| `~/.omp/agent/models.yml` | Seeded by `setup-model-labels.sh` (` (sub)` name suffixes); machine-local |
| `~/.omp/agent/zed-models.yml` | Regenerated by `setup-zed-models.sh` (via `setup-settings.sh`) on every run; scopes the Zed omp agent's model dropdown (see [Zed](#zed)) from `modelRoles`, skipping the `oa-*` Codex roles on purpose; machine-local; tested by `omp/tests/zed-models-config.sh` |
| `~/.omp/agent/lsp.json` | Seeded by `setup-settings.sh` with the resolved `gopls` path; preserves a user-configured command |
| `~/.omp/agent/mcp.json` | **Not** tracked — machine-local; add servers with `/mcp` (see below) |
| everything else in `~/.omp/agent/` | **Not** tracked — sessions, blobs, `agent.db`, auth |

`config.yml` isn't stowed because omp
*writes* to it (`/settings` edits, migrations), and through a stow symlink
that would land in this repo. And `--no-folding` matters because all that
runtime state lives in the same directory tree as the stowed files.

`setup-settings.sh` is **fill-in-only** for the built-in and custom
`modelRoles`/`modelTags` presets (except the repo-owned `web` role), including
OpenRouter Terra at high thinking as the default model; the model-specific
fallback chains for every cycle model (each OpenRouter model tries a
cross-vendor OpenRouter peer first, then a direct Anthropic subscription
model; direct Anthropic Sonnet/Opus 5.6 fail over to their OpenRouter twin,
then an OpenRouter OpenAI peer); and
`defaultThinkingLevel` (`medium`) plus `startup.quiet` (`true`). Assignments,
chains, or values changed later survive a re-run. Setup migrates earlier stock
chains (including the old Terra/Sol ones that named unavailable Codex targets)
to the current defaults, and only when they still match a known stock value.
The script also fills in an absolute `gopls` command in `lsp.json` when absent,
so OMP's LSP worker does not depend on the PATH of the terminal or GUI process
that launched it. The script
**forces** the repo-owned eight-preset model cycle — `default`,
`helium`, `sol`, `sonnet`, `neon`, `opus`, `astra`, `grok-sub` —
starting on `default` (Terra). Use `Ctrl+P`/`Shift+Ctrl+P`
to cycle, or `Alt+O` for the fuzzy picker. `smol` and `tiny` alias `@haiku`;
`slow` aliases `@sol`. `haiku` is out of the cycle but stays a role
(`smol`, `tiny`, `commit` and `advisor`) and stays selectable per call.
`helium` (a trial slot) and `neon` select Gemini Helium and Gemini 4 Neon on
OpenRouter; `astra` selects GPT-6.3 Astra at `high` for hard coding.
The script also forces local
project-summary memory, hidden thinking blocks (revealed with `Ctrl+T` without
omitting provider summaries), per-call subagent models (`task.perCallModel:
on`, narrowed by `task.perCallModelAllow` to the cycle, off-cycle Haiku, and
`*-sub` subscription roles, at any thinking level; see
[Subagents](docs/omp.md#subagents)), the theme pair and status line below, plus the
`web` role and fallback chain: Parallel, Exa, Firecrawl, DuckDuckGo, then
Public Web (no keys needed). Hosted search is omitted to avoid an Anthropic fallback.
OMP may prepend xAI for X-only queries; 18.20.0 also prepends Hacker News for
HN-only queries.

The role selectors, fallback chains, and cycle are **current personal defaults**,
not a compatibility promise. Update them as provider availability, quality,
pricing, and preferred reasoning levels change; keep `DEFAULT_ROLES`,
`DEFAULT_FALLBACK_CHAINS`, and `cycleOrder` coherent. In the cycle, `sonnet`
and `opus` (plus terminal `plan` via `@opus`) try `@sonnet-sub` / `@opus-sub`
(direct Anthropic 5.6; needs omp > 19.8.6) first when Anthropic is logged in,
and fall back to OpenRouter Sonnet 5.6 / Opus 5.5 when it is not. OpenRouter
Opus stays on 5.5 until Opus 5.6 has a Zero Data Retention (ZDR) endpoint on
OpenRouter.

Subscription roles are selectable per subagent call: `sonnet-sub`, `opus-sub`,
and `haiku-sub` use Anthropic and have no separate cycle slots (though
`sonnet` and `opus` resolve through `@sonnet-sub` / `@opus-sub` first when
Anthropic is available); `grok-sub` uses Grok 4.7 at `high` via xAI Grok OAuth
and follows Astra in the cycle. Select **xAI Grok OAuth** in `omp login` to use
`grok-sub`. The update procedure for a round of new models is the
`omp-models-sync` skill (`agents/.agents/skills/omp-models-sync/SKILL.md`).

There is no OpenRouter Auto Code router: it routed only among models
OpenRouter had measured (in practice Sol, Sonnet and Opus) and omp showed
`auto-code` instead of the model that ran. See
[Providers and model roles](docs/omp.md#models).

Subscription models can share names with their OpenRouter twins in Zed's ACP
model picker. After logging in, run
`bash ~/src/dotfiles/omp/setup-model-labels.sh` to add ` (sub)` to names from
`anthropic`, `openai-codex`, and `xai-oauth`, leaving hand-set names alone.
Re-run it when those providers ship new models;
`omp/tests/model-labels-config.sh` covers it.

#### Local memory

The setup script enables OMP's project-scoped local summary backend:

```yaml
memory:
  backend: local
```

This is persisted through `omp/setup-settings.sh`, so running the setup on a
new machine selects the same backend. Existing persisted sessions become
eligible for extraction after the default 12-hour idle period; later OMP
startups process eligible sessions in the background.

Inspect the injected summary and full generated memory with:

```text
/memory view
read memory://root/MEMORY.md
```

`/memory enqueue` marks consolidation work for the next startup.

Memory is heuristic context, not repository truth: verify remembered decisions
against current files before acting. The local pipeline processes persisted
primary sessions only; subagents and `--no-session` runs are excluded.

Explicit lesson capture remains disabled unless `autolearn.enabled` is set.
When enabled, the `learn` tool writes separately maintained lessons to
`memory://root/learned.md`. `/memory clear` deletes the active project's local
memory data and artifacts.

`nvim-notify.ts` is the sidekick attention bridge for omp's event set. omp is
also in nvim's sidekick agent roster, via a config-local `sk/cli/omp.lua` spec —
sidekick ships no omp preset.

**MCP servers:** terminal omp discovers machine-local server registrations.
Zed's `omp acp` instead uses `context_servers` in Zed settings; this checkout
ships only [Tabularis](#mcp-integration). See [MCP in Zed](docs/zed.md#mcp)
for OAuth and troubleshooting.

<a id="omp-theme"></a>
### Theme

omp needs no `theme`-script step and won't appear in `theme status`: it has
separate dark/light theme slots and picks one **live** from the terminal
background (an OSC 11 query), so it follows Ghostty's palette swap on its own
— like Ghostty, continuously
([Unified theme switching](#unified-theme-switching)). `setup-settings.sh`
pins the slots to the stowed custom `ayu-dark` (`omp/.omp/agent/themes/ayu-dark.json`) and the built-in `light-catppuccin`.

**Two `$HOME` quirks, related but distinct.** (1) omp refuses to *run* in
`$HOME`: launched there without `--allow-home`, it silently relocates its
working directory to a temp dir (`--help`: "auto-switching to a temp dir") —
relevant if a sidekick nvim session's cwd is `~`, where relative file mentions
won't resolve. (2) When omp *does* read config with cwd exactly `$HOME`
(`omp config get`, or a `--allow-home` session), its claude discovery provider
treats `~/.claude` as the project directory, so `~/.claude/settings.json`'s
flat `"theme": "custom:active"` (Claude Code's theme slot) enters the project
settings layer and shadows `theme.dark` (dark slot only). Thanks to (1),
normal sessions never see (2) — the pinned `ayu-dark` applies.
Deliberately **not** worked around: a `custom:active` omp theme shim would
duplicate a built-in palette and drift; the real fix (scoping that import)
belongs upstream.

<a id="omp-status-line"></a>
### Status line

`setup-settings.sh` forces the `custom` status-line preset with `separator
none`, `transparent true`, a compact thinking-level glyph before the model
name (`compactThinkingLevel true`), and a percentage context gauge without
auto-compaction divider markers — the same minimal visual grammar as
[Claude Code](#claude-code)'s footer, no powerline blocks.
Left segments: `model`, `context_pct` (context window used), `cache_hit`
(cache hit rate). Right segment: OMP's native `cost`
flush-right for all providers. Run `/openrouter-cost` for the reconciled
OpenRouter total on demand, without a second permanent indicator.

If `/openrouter-cost` is missing, check `openrouter-session-cost.ts` with the
setup diagnostics above. If `context_pct` is absent, re-run `setup-settings.sh`;
don't change status-line settings by hand first.

There is no turn counter or context-growth bar: omp 19.x has no extension API
for status-line segments, and the old hook-status fallback drew a misaligned
extra row under the prompt, so `turn-count.ts` was removed (2026-11-30).

`/openrouter-cost` reports the session-owned OpenRouter generation total:
primary responses on every branch, default/named advisors, top-level and nested
subagents, and their advisors. BYOK routes use OpenRouter's reported upstream
inference cost; ordinary routes use the account charge. Catalog estimates are
never substituted. The native `cost` segment keeps OMP's own estimate for every
provider, including `S…` for subscription price-equivalent spend.

### Claude subscription

`omp /login` supports Anthropic OAuth, so omp can run on a Claude subscription
instead of (or alongside) OpenRouter — each model role (`default` / `smol` /
`slow` / `plan`) can point at either provider.

<a id="omp-terminal-setup"></a>
### Terminal setup

omp needs the terminal to report `Shift+Enter` and `Option+Backspace` as
distinct keys. Two changes in this repo cover it:

- **Ghostty** — `alt+backspace=text:\x1b\x7f` added, and the old
  `shift+enter=text:\n` mapping removed so omp can see the chord at all. See
  the [`## Ghostty`](#ghostty) section.
- **JetBrains embedded terminal** — `.zshrc_config.zsh` exports
  `PI_HARDWARE_CURSOR=1` when `$TERMINAL_EMULATOR` is `JetBrains-JediTerm`,
  since the hardware cursor is hidden by default and JediTerm then shows no
  caret. `Shift+Enter` is unfixable there; use Ghostty for multi-line input.

Terminal.app needs no config (not over SSH), and the VS Code/Cursor case is in
[`docs/omp.md`](docs/omp.md) → *Terminal setup*.

New to omp? See [`docs/omp.md`](docs/omp.md) for the built-in features (plan
mode, subagents, Agent Hub, LSP tools), config-layer behavior, and gotchas.

## AI telemetry

Each tool opts out differently. Restart an app or start a new session after
changing its setting. None of this affects model training, which is an
account-level privacy setting in each service.

| Tool | Opt-out | New-machine step |
|---|---|---|
| Claude Code | `env` in `settings.json` | none (stowed) |
| Claude Desktop | none | none |
| Codex CLI, ChatGPT.app | `~/.codex/config.toml` | edit by hand |
| Grok Bot.app | `SAND_DISABLE_TELEMETRY` | load the agent |
| `grok` CLI | alias and `~/.grok/config.toml` | edit by hand |
| Grok Build.app | Cursor's `settings.json` | edit by hand |
| omp | `dev.autoqa`, `dev.autoqaConsent` | run `omp/setup-settings.sh` |

### Claude telemetry

The stowed `settings.json` turns off usage metrics (`DISABLE_TELEMETRY`), error
reports (`DISABLE_ERROR_REPORTING`), and session surveys
(`CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY`).

**Tradeoff:** `DISABLE_TELEMETRY` also stops feature-flag fetching, which turns
off `/ship`, `/steward`, ultrareview, `/skill-doctor`, MCP-served skills, and
[other flag-gated features](https://code.claude.com/docs/en/env-vars#features-that-need-feature-flag-fetching).
Remove that line to get them back; `0` and `false` still opt out.
`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` stays unset on purpose; see
[Recommended manual settings](#recommended-manual-settings).

Claude Desktop has no opt-out for a personal account: its
`disableEssentialTelemetry` and `disableNonessentialTelemetry` keys apply only
in third-party deployments (checked in 20.12914.0).

### Codex and ChatGPT telemetry

The CLI and the desktop app read the same setting. Add this to the
machine-local `~/.codex/config.toml`:

```toml
[analytics]
enabled = false
```

### Grok telemetry

1. **Grok Bot.app** — stow the [macos](#macos) package and load its
   `com.dhruv.grok-bot-env` agent, then quit and reopen the app. Check with
   `launchctl getenv SAND_DISABLE_TELEMETRY` (prints `1`). The app ignores
   `DISABLE_TELEMETRY`; the `SAND_` name comes from its code (1.17.1), not
   xAI's docs, so recheck it if the app changes. Also set Settings → Computer →
   Your computer to "Ask every time" or "Never allow", and check that the app
   has really stopped after you quit it: `pgrep -lf 'Grok Bot.app'`.
2. **`grok` CLI** — the `grok` alias in `.zshrc_config.zsh` sets both variables
   for it alone, since a global export would reach other tools. For launches
   that bypass the alias, add this to the machine-local `~/.grok/config.toml`:

   ```toml
   [features]
   telemetry = false

   # Don't load Claude's instructions, rules, skills, MCP servers, or hooks
   [compat.claude]
   agents = false
   rules = false
   skills = false
   mcps = false
   hooks = false

   # Turn off the commands that open other tools' chats in Grok
   [skills]
   disabled = ["resume-claude", "resume-codex", "resume-cursor"]
   ```

   The last two sections stop Grok from picking up Claude data and other tools'
   chats, which it does by default. Check with `grok inspect`: those entries show `[disabled]`. A
   project's top-level `CLAUDE.md` is still read.

3. **Grok Build.app** (the renamed Cursor editor) — reads neither variable. Run
   "Preferences: Open User Settings (JSON)" and add this to the machine-local
   `~/Library/Application Support/Cursor/User/settings.json`:

   ```json
   "telemetry.enableTelemetry": false
   ```

   Privacy Mode is a separate setting in the app.

### omp telemetry

omp's Auto QA sends tool-issue reports to its developers (`qa.omp.sh`) once you
consent. `omp/setup-settings.sh` turns it off; on a machine that is already set
up, rerun the script or run:

```bash
omp config set dev.autoqaConsent denied
omp config set dev.autoqa false
```

Other settings that can send data out (checked in 19.9.1):

- **`telemetry.otlpExportEnabled`** — on by default, but exports only to an
  endpoint you set in `OTEL_*` variables.
- **`/share`, `/collab`, `omp stream`** — send session content to Stencil-run
  servers, only when you use them. Keep `collab.autoStart` at `off`.
- **`spotlight.experiment.enabled`** — off by default; would send tool output to
  Stencil.
- **`startup.checkUpdate`, `marketplace.autoUpdate`** — update checks.
- **`secrets.enabled`** — `auto` hides only pasted and `@s:` secrets from
  models; `on` also covers env vars, `secrets.yml`, and known credential
  patterns.

Prompts, files, and command output still go to whichever model provider you
use. omp also loads `CLAUDE.md` files and `~/.claude` skills itself, so the Grok
CLI's `[compat.claude]` settings don't apply to `grok-sub`.

### Windows telemetry

The stow packages and the macOS agent don't apply to native Windows, so set
these by hand. They don't reach WSL; see the note at the end.

1. **Grok Bot** — set the variable for your user in PowerShell, then quit the
   app fully and reopen it:

   ```powershell
   [Environment]::SetEnvironmentVariable("SAND_DISABLE_TELEMETRY", "1", "User")
   ```

   The Windows app's code reads this name too, and only the value `1` (checked
   in 1.11.1). xAI doesn't document it, so recheck it if the app changes. Set
   the computer-access setting as on [macOS](#grok-telemetry).
2. **Grok CLI** — add the `config.toml` blocks from
   [Grok telemetry](#grok-telemetry) to `%USERPROFILE%\.grok\config.toml`. The
   zsh alias doesn't apply.
3. **Codex and ChatGPT** — add the `[analytics]` block from
   [Codex and ChatGPT telemetry](#codex-and-chatgpt-telemetry) to
   `%USERPROFILE%\.codex\config.toml`.
4. **Cursor / Grok Build** — add `"telemetry.enableTelemetry": false` to
   `%APPDATA%\Cursor\User\settings.json`.
5. **Claude Code**, if installed — add only the `env` block from the stowed
   `settings.json` to `%USERPROFILE%\.claude\settings.json`. Don't copy the
   whole file: its hooks and status line are set up for macOS.

**WSL:** if you set up any of these tools inside WSL, they need these settings
again there. WSL has its own home directory, so use `~/.grok/config.toml`,
`~/.codex/config.toml`, and `~/.claude/settings.json` inside the distro, and the
[omp](#omp-telemetry) commands if you install omp.

## Neovim

Requires Neovim >= 0.13 (uses `vim.pack`, `vim.lsp.config`, native treesitter API).

```bash
brew install nvim rg fzf fd tree-sitter-cli curl git
```

Then stow and launch:

```bash
cd ~/src/dotfiles
stow nvim
nvim
```

On first launch nvim will:
1. Download all plugins via `vim.pack` (native package manager)
2. Install treesitter parsers for configured languages
3. Download the `blink.cmp` fuzzy binary (pre-built, requires `curl`)
4. Install LSP servers via mason (requires internet)

> **Keymaps, plugins, and per-feature behavior live in
> [`nvim/.config/nvim/GUIDE.md`](nvim/.config/nvim/GUIDE.md)** — the canonical,
> maintained reference for the nvim config (Architecture, Design Decisions, a
> Keymap index, and per-tool sections, all in `<leader>` notation). This
> README covers only installing and first-launching Neovim.

<a id="go-debugging-delve"></a>
### Go debugging — delve first run (one-time setup)

Mason installs `delve` (`dlv`) and `gotestsum` automatically, both built from
source with `go install` — so the Go toolchain must be present first (see
[Languages](#languages)). On macOS, delve can require a one-time codesigning /
developer-mode approval the first time it attaches to a process. Get that out of
the way in a shell, where the prompt is legible, rather than inside nvim:

```bash
cd ~/src/some-go-module   # any real module — delve needs a go.mod, not a bare .go file
dlv debug                 # approve the prompt if one appears, then :q
```

Then restart nvim once after Mason's first install finishes (~30s into the first
launch): if `gotestsum` wasn't on `PATH` when a test first ran, neotest falls back
to plain `go test` for the rest of that session. Keymaps and troubleshooting are
in [GUIDE.md → Go](nvim/.config/nvim/GUIDE.md#go).

<a id="agent-desktop-notifications"></a>
### Agent-view desktop notifications

When an agent gets blocked on you while nvim doesn't have OS focus, nvim pops
a macOS notification (the behavior itself is documented in
[GUIDE.md → Agent view](nvim/.config/nvim/GUIDE.md#agent-view)). It prefers
`terminal-notifier` (already in the Brewfile) with `-ignoreDnD`, which needs
the same one-time Focus allowlisting as [yknotify](#yknotify) to break through
Do Not Disturb. Without it installed, nvim falls back to `osascript` — that
path additionally needs Script Editor enabled under System Settings →
Notifications, and is silently dropped during Focus. Install
`terminal-notifier` rather than fighting the fallback.

### Agent-view regression suite

```bash
nvim/.config/nvim/tests/agentview/run.sh   # runnable from any cwd
```

Headless assertions for the agent attention ring: the `agent_events` state
machine, the desktop-notification gate, the statusline badge, and the agent
view's sidebar. Self-contained — no notifications fire, no agents run. Run it
before and after touching `lua/agent_events.lua`, `lua/agentview.lua`, or the
statusline badge; a red suite means ring semantics changed, intended or not.

<a id="gpg-yubikey-notifications"></a>
### GPG commit signing — YubiKey touch notifications (one-time setup)

Optional. If your commits are GPG-signed on a YubiKey, nvim pops a
"Touch YubiKey ↯" / "Signed ✓" notification during `git commit` (the
notification behavior itself is documented in GUIDE.md). Point gpg-agent at
the bundled pinentry wrapper once per machine (not stowed — lives in `~/.gnupg/`):

```bash
echo 'pinentry-program ~/.config/nvim/scripts/pinentry-yubikey-notify.sh' > ~/.gnupg/gpg-agent.conf
gpgconf --kill gpg-agent && gpgconf --launch gpg-agent
```

The wrapper delegates to `/opt/homebrew/bin/pinentry-mac` after notifying nvim,
so normal pinentry behavior is preserved. To revert:

```bash
echo 'pinentry-program /opt/homebrew/bin/pinentry-mac' > ~/.gnupg/gpg-agent.conf
gpgconf --kill gpg-agent && gpgconf --launch gpg-agent
```

## Neovide

GUI frontend for Neovim. Two config files split by mechanism:

- **`nvim/.config/nvim/neovide.toml`** — startup settings Neovide reads before nvim launches: `frame = "transparent"` + `title-hidden = true` (chrome blends with the editor), font (Hack Nerd Font Mono 15pt). `maximized` is commented out so window size is restored from `neovide-settings.json`. It also sets `fork = true`, but the zsh function below passes `--fork` explicitly rather than relying on it.
- **`nvim/.config/nvim/lua/neovide.lua`** — runtime `vim.g.neovide_*` vars and keymaps. Gated by `if not vim.g.neovide then return end`, so terminal nvim skips it. Contains animation tuning (cursor/scroll/position lengths, cursor trail), `option_key_is_meta = 'both'` (so `<M-1>`..`<M-9>` keymaps work), proxy icon, hide-mouse-when-typing, floating corner radius, and the keymaps below.

```bash
brew install --cask neovide-app
```

Neovide looks for its config at `~/Library/Application Support/neovide/config.toml` on macOS, so symlink that path to the stowed file once per machine:

```bash
ln -s ~/.config/nvim/neovide.toml "$HOME/Library/Application Support/neovide/config.toml"
```

This works for both terminal and GUI launches (Spotlight, dock) — unlike the `$NEOVIDE_CONFIG` env var, which only propagates to terminal-launched processes.

### Launching from the terminal

The [`zsh`](#zsh) package wraps `neovide` in a function that runs the app bundle's real executable, resolved dynamically (`whence -p` for a `PATH`-only lookup, `:A` to follow the symlink):

```zsh
neovide() {
  local bin=$(whence -p neovide)
  command "${bin:A}" --fork "$@"
}
```

Two shorthands come with it: `neo` (same thing) and `neok`, which also closes the terminal session it was launched from.

Why the real path: Homebrew's `/opt/homebrew/bin/neovide` is a symlink *into* the bundle, and exec'ing it never registers the process with LaunchServices — so app switchers ([`rcmd`](#rcmd)) can't see or focus the window. The real path registers it while still inheriting the shell's cwd and `PATH`.

`--fork` detaches the GUI (double-forked, so it survives the terminal closing) and returns the shell immediately. Two ways to silently break it:

- **Don't redirect stdout.** Neovide only forks when stdout is a tty, so `neovide --fork >/dev/null` becomes a blocking launch.
- **Don't background it** (`nohup … &`, `&!`). That orphans it to PPID 1, which Neovide reads as a Finder launch — it then runs nvim via `/usr/bin/login`, which chdirs to `$HOME`, losing your working directory. Let `--fork` do the detaching.

`open -a Neovide` registers too, but runs under launchd and inherits neither: it lands in `~`, and non-Homebrew LSPs/formatters (rust-analyzer, goimports) fall off `PATH`. `open -a Neovide .` fixes the directory at the cost of a directory buffer, which nvim-tree hijacks — see `GUIDE.md` → "Neovide".

Keymaps and runtime behavior (Cmd+C/V/S, zoom, jumplist keys, Force Click)
are documented in the nvim config's own reference:
`nvim/.config/nvim/GUIDE.md` → "Neovide".

## Zed

Native, GPU-rendered editor with built-in vim mode, LSP, and agent panel —
being trialled as an alternative to [Neovim](#neovim). Installed by the
Brewfile (`cask "zed"`, also puts `zed` on `PATH`).

Its main job here is reviewing changes — uncommitted, branch/PR, and agent
edits; see [`docs/zed.md` → Reviewing changes](docs/zed.md#diff-review).

```bash
stow --no-folding zed
```

Stowed to `~/.config/zed/`:

- **`settings.json`** — Hack Nerd Font Mono, theme pinned to Ayu Dark (built in)
  (`"mode": "dark"`, so it ignores the macOS appearance), the agent-panel sidebar width, and
  agent permissions set to never prompt, like omp's `yolo`: Zed Agent tools
  auto-approved (only the `edit_file`/`write_file` tools are denied `.env*`/`*.pem`/`*.key` paths; shell commands can still touch them; untrusted folders open in restricted mode, so trust `~/src` once from Zed's banner), its terminal sandbox
  off, and omp run with `--approval-mode yolo` (details:
  [`docs/zed.md`](docs/zed.md#inside-thread)). Claude is available over ACP
  (`claude-acp`) on a Claude subscription, no terminal `claude` needed
  ([details](docs/zed.md#claude-acp-subscription)), and also in Terminal
  Threads: `agent.terminal_init_command` starts `claude` in
  each one, and `agent.enable_feedback` is off.
  `terminal.option_as_meta` makes Option act as Alt in Zed's terminal, so
  omp's `Alt+O` picker works there (otherwise it types `ø`). Thinking blocks,
  command cards, and edit cards start collapsed (`thinking_display`,
  `expand_terminal_card`, `expand_edit_card`), and the editor toolbar's
  Keep/Reject agent-review buttons are hidden (`toolbar.agent_review`). Vim mode is off
  by default (`vim_mode: false`; the `vim` block applies once enabled).
  `autosave` is on, 1s after the last edit, like nvim's auto-save.nvim:
  Zed never reloads a buffer with unsaved edits when the file changes on
  disk (git, an agent, `omp`), so keeping buffers clean avoids stale tabs;
  autosaves also skip `format_on_save`, but `cmd-s` still formats in
  languages where Zed turns it on by default (Go, Rust, Elixir, Kotlin, …);
  `cmd-k s` saves without formatting, and omp's writes are formatted too
  (see [`docs/zed.md` → Gotchas](docs/zed.md#gotchas)). nvim's other
  editing defaults (tab size 4, scrolloff 10) are present but commented out.
  `auto_install_extensions` is how extensions sync — Zed has no extension
  sync of its own, so the map lists every extension installed on the main
  machine (language grammars, theme and icon packs) and Zed installs them on
  first launch. Installing from the Extensions UI is machine-local until you
  add the ID there; IDs are the directory names in
  `~/Library/Application Support/Zed/extensions/installed`. Setting an entry
  to `false` stops auto-installing it; remove an already-installed one from
  the Extensions UI. The list includes the
  `dracula` theme extension (Dracula Solid, kept as an alternate) and
  [Codebook](https://github.com/blopker/codebook), the code-aware spell
  checker (it downloads its own `codebook-lsp`; its global dictionary is the
  stowed `~/.config/codebook/codebook.toml`, see [Codebook](#codebook), and a
  project `codebook.toml` is optional; see
  [`plans/zed-spell-check.md`](plans/zed-spell-check.md)). If you set
  `language_servers` for a language in `languages`, end the list with `"..."`
  or Codebook stops there (see [`docs/zed.md` → Gotchas](docs/zed.md#gotchas));
  `Nix` sets `["nixd", "!nil", "..."]` (see **Language servers** below). Go,
  Rust, TypeScript, Python are built in. The ACP agent entries
  (`agent_servers`) are registry-installed from Zed's agent panel, except
  `omp`, a `custom` entry that runs `/opt/homebrew/bin/omp acp --approval-mode yolo --config ~/.omp/agent/zed-models.yml` (needs omp
  installed; see [omp](#omp)). The absolute path is deliberate: an older
  `~/.local/bin/omp` can shadow Homebrew's on `PATH`. The `--config` file
  scopes the omp model dropdown to omp's role models (see
  [`docs/zed.md`](docs/zed.md#agent-panel)); `bash ~/src/dotfiles/omp/setup-settings.sh`
  generates it. Run that before the first omp thread (`omp acp` crashes if
  the file is missing) and again after changing roles; then reload the omp
  agent in Zed, since one `omp acp` process serves every thread (also after
  editing the stowed `~/.omp/agent/AGENTS.md` or `RULES.md`; see
  [`docs/omp.md`](docs/omp.md#zed-acp)). The entry's
  `"env": { "OMP_ZED_PLAN_IN_CHAT": "1" }` turns on the stowed
  `zed-plan-in-chat.ts` extension, which posts the whole plan to the chat
  before omp's plan-approval card (stock omp shows only 12 plain-text
  lines); see
  [`plans/zed-omp-plan-approval-preview.md`](plans/zed-omp-plan-approval-preview.md).
  `file_scan_exclusions` adds `**/.worktrees` and `**/.claude/worktrees`,
  hiding nested git worktrees from the main checkout's project panel,
  search, and Zed Agent's file tools
  ([`docs/zed-worktrees.md`](docs/zed-worktrees.md#exclusions)).
- **`keymap.json`** — three blocks: `alt-]` / `alt-[` for cycling agent threads
  (`multi_workspace::NextThread` / `PreviousThread`, agent panel and sidebar
  only), `cmd-k cmd-v` (`workspace::ToggleVimMode`) to toggle vim mode, and
  `cmd-k cmd-m` (`task::Spawn` → the `cheatsheet` task) to open
  [`cheatsheet.md`](cheatsheet.md). The nvim-style vim-mode leader layer (the
  *borrow* rows of [`docs/zed-vim-keymap.md`](docs/zed-vim-keymap.md)) is
  staged in the file but commented out; uncomment the entries to adopt them.
- **`tasks.json`** — the `cheatsheet` task, which runs
  `zed $HOME/src/dotfiles/cheatsheet.md` (assumes the repo lives at `~/src/dotfiles`). Zed extensions can't add UI or
  actions, so a task plus a keybinding is the way to get a shortcut cheatsheet.
  `settings.json` sets `markdown_preview.open_markdown_files_in_preview`, so it
  opens rendered, but so does every other `.md` (README included). A tab
  already open as source isn't converted; close it first. To edit a rendered
  file, press `cmd-shift-v` in the preview (`markdown::CloseAndReturnToEditor`,
  or right-click the tab → Show Source); without the setting, `cmd-shift-v`
  previews the open file. Edit the shortcuts in `cheatsheet.md`.

`--no-folding` because `~/.config/zed/` also holds runtime state (`prompts/`,
`themes/`) that must stay out of the repo. Zed rewrites `settings.json` when
you change a setting in its UI — it writes through the symlink, so check
`git diff zed/` afterwards. `agent.default_model` in particular changes
every time you pick a model in the agent panel, so expect it to dirty the
repo routinely — same as Claude Code's `/model` (see
[Claude Code](#claude-code)): commit a keeper deliberately or discard the
diff. Extensions themselves live in
`~/Library/Application Support/Zed/` and are not tracked.

**First stow:** Zed creates a regular `~/.config/zed/settings.json` on first
launch, which makes stow refuse. Move it aside first:
`mv ~/.config/zed/settings.json ~/.config/zed/settings.json.bak`.

**Language servers:** some extensions only look for their server on `PATH`
(the `nix` extension), and others download it from GitHub's API without
logging in when it's missing (`dockerfile`). Without the binaries, Zed shows
`nil must be installed manually`, `nixd is not available in your
environment (PATH)`, and `docker-language-server … status error 403 … API
rate limit exceeded`. Install them once per machine:

```bash
brew install docker-language-server lua-language-server   # both in the Brewfile
nix profile install nixpkgs#nixd                          # no brew formula; needs Nix
```

`settings.json` disables `nil` for Nix (`"!nil"`) because it duplicates
`nixd` and has no brew formula. Zed reads `PATH` from a login shell once per
project, so reopen the project (or restart Zed) after installing.

**Local dev build:** with Zed checked out at `~/src/zed` (override with
`ZED_SRC`) and built via `cargo build -p zed` (macOS needs Xcode's Metal
Toolchain, `xcodebuild -downloadComponent MetalToolchain`, plus `brew install
cmake`), two scripts from the [zsh](#zsh) package cover it:

- `zed-dev [args]` runs `target/debug/zed` detached from the terminal
  (`zed-dev .`). The name avoids shadowing the brew `zed` CLI.
- `zed-dev-app` generates `~/Applications/Zed Dev.app` for the Dock, with
  Zed's own `app-icon-dev` icon and bundle id `dev.zed.Zed-Dev`. The bundle
  only symlinks to the debug binary, so each rebuild is picked up without
  rerunning it; rerun after moving the checkout. Debug builds read the same
  `~/.config/zed`, so the stowed settings apply.

**Upgrading.** Zed updates itself (the cask is `auto_updates`), so plain
`brew upgrade` skips it and brew's recorded version lags the app:
`brew upgrade --cask zed` (or `--greedy`) syncs the two. It quits and
reopens Zed, which ends running agent processes (`omp acp`, Terminal
Thread CLIs). Then, for the docs below: `gh release view vX.Y.Z -R
zed-industries/zed` for the changelog, and since `~/src/zed`'s `origin`
is a fork, fetch the tag from upstream (`git -C ~/src/zed fetch
https://github.com/zed-industries/zed.git tag vX.Y.Z --no-tags`) to diff
`assets/keymaps/` and `assets/settings/default.json` against the previous
tag.

Zed docs, all checked against Zed 1.29.2 (each says so at the top; after an
upgrade, re-verify against the new tag and bump that line):

- [`docs/zed.md`](docs/zed.md) — **reviewing changes** (uncommitted,
  branch/PR, agent edits), default macOS bindings by area, bookmarks and
  the bookmark picker, the agent-panel / threads-sidebar workflows, how to
  add bindings to
  `keymap.json`, and what happens to Terminal Threads after a restart
  (resume by hand, patch options, Zed's plans).
- [`docs/zed-vim.md`](docs/zed-vim.md) — vim mode: in-file and cross-file
  navigation, tabs/panes/panels, the Zed-specific `g`/`]`/`ctrl-w` maps,
  and `:` commands.
- [`docs/zed-vim-keymap.md`](docs/zed-vim-keymap.md) — which nvim bindings
  to carry over, and the block staged (commented out) in `keymap.json`.
- [`docs/zed-worktrees.md`](docs/zed-worktrees.md) — git worktrees:
  creating, switching, and deleting from the picker, `create_worktree`
  setup hooks, and repos whose own script manages worktrees (per-worktree
  ports, Docker stacks).

## Codebook

The [Codebook](https://github.com/blopker/codebook) spell checker (installed by Zed's `auto_install_extensions`, see [Zed](#zed)) reads its global dictionary from `~/.config/codebook/codebook.toml`. The `codebook` stow package tracks that one file so the dictionary travels between machines.

```bash
cd ~/src/dotfiles
stow --no-folding codebook
```

- **Adding a word** — in Zed, open code actions on a flagged word (`cmd-.`) and pick **Add '…' to global dictionary**, or run `codebook-lsp add --global <word>` (the binary must be on `$PATH`; Zed's copy is not). Codebook writes the file in place, so the write goes through the stow symlink and lands in this repo as a `git diff`. Commit it. The plain **Add '…' to dictionary** action writes the nearest project `codebook.toml` (or `.codebook.toml`) found walking up from the workspace root, creating `codebook.toml` in the root if there is none; it is project-scoped and not part of this package.
- **File format** — one word per line, sorted bytewise (uppercase first), duplicates detected case-insensitively. Codebook preserves that layout when it adds words, so adds on different branches merge cleanly unless they land on adjacent lines; those conflict, and the fix is to keep both words. Keep the array multi-line.
- **Why `--no-folding`** — links only the file, so anything else that ever appears in `~/.config/codebook/` stays out of the repo. Codebook's own cache is in `~/.local/share/codebook/cache`, not there.
- **Fresh machine** — if Codebook already created `~/.config/codebook/codebook.toml` as a regular file, stow refuses to replace it and aborts **every** package in that command, hence the separate command. Merge any words you want to keep into the tracked file, `rm` the local one, then stow. Never `--adopt`: it copies the machine's file over the repo's.
- **After a `git pull` that changes the file** — a running language server holds its own copy of the word list and re-reads the file only during a spell check, at most every few seconds. From reading the source (untested end to end), an add before that re-read can drop the pulled words. Edit any buffer or restart the server first, and check `git diff` before committing.
- **New or renamed config files** — a new or changed global `codebook.toml` (including a fresh stow) is picked up on the next spell check, within about 5 seconds; this is from reading the source, not an end-to-end run. Project config is discovered at startup, so restart Zed or the language server after creating or renaming a project `codebook.toml` or `.codebook.toml`.

Verified against `codebook-lsp` v0.4.0: `codebook-lsp add --global` run against a symlinked `codebook.toml` left the symlink intact and updated the target.

## Typora

GUI markdown editor with live (WYSIWYG) rendering — handy for reading or heavy editing of `.md` files.

```bash
brew install --cask typora
```

Two ways to open a file in it:

- **Shell:** `typora notes.md` — alias for `open -a Typora` (in `.zshrc_config.zsh`).
- **Neovim:** `<leader>uo` (or `:Typora`) — documented in
  `nvim/.config/nvim/GUIDE.md` → Keymap index → Global keymaps.

## RustRover

JetBrains' Rust IDE — used for Rust work that benefits from a full IDE
(debugger, refactoring tools) beyond what nvim's LSP setup covers.

```bash
brew install --cask rustrover
```

No stow-managed config: IDE settings live in JetBrains' own config
directory, not this repo.

### Claude Code plugin

The [Claude Code plugin (beta)](https://plugins.jetbrains.com/plugin/27310-claude-code-beta-)
bridges RustRover to the `claude` CLI already installed via this repo's
Brewfile — `Cmd+Esc` quick launch, diffs shown in RustRover's own diff
viewer, current selection/open file and inspection diagnostics shared with
Claude automatically, `Cmd+Option+K` to insert `@file#L1-99` references.

```bash
rustrover installPlugins com.anthropic.code.plugin   # requires RustRover to be quit first
```

`com.anthropic.code.plugin` is the plugin's internal xmlId (not the
`27310` marketplace URL id — that one is rejected by `installPlugins`).
Restart RustRover after installing. Not stow-managed, same reasoning as
the rest of RustRover's config above.

## Ghostty

The **primary terminal** — GPU-accelerated and a native macOS app (real Cocoa
tabs and window management). Its whole config is one plain-text, stow-managed
file, so there is no binary export to import and no theme picker to run.

```bash
brew install --cask ghostty
cd ~/src/dotfiles
stow ghostty
```

Settings: **Hack Nerd Font Mono 14pt** and a steady block cursor at the shell
prompt. Option is sent as Meta on **both** left and right keys
(`macos-option-as-alt = true`), so nvim's `<M-...>` mappings work — and so do
the Option chords every agent CLI here relies on (Claude Code's `Option+P`
model switch, `Alt+B`/`Alt+F` word nav, `Option+Backspace`
everywhere). Tabs sit in the titlebar row next to the traffic
lights (`macos-titlebar-style = tabs`), and window layout is restored on every
relaunch (`window-save-state = always`) — see
[ghostty-followups.md](plans/ghostty-followups.md) §2.4/§2.8.

**The theme follows macOS on its own.** One line does it —

```ini
theme = light:Catppuccin Latte,dark:Ayu
```

— see [Unified theme switching](#unified-theme-switching): the `theme` script
only flips the macOS appearance, and Ghostty recolors every window, new and
already-open, by itself. Both themes are Ghostty built-ins; nothing is
vendored into this repo. `Ayu`'s bright row is Ayu's official palette, shared with the Claude and omp `ayu-dark` themes.

**Gotcha — stale app-support config shadows the stowed one.** If Ghostty ignores
`~/.config/ghostty/config` and shows the wrong theme, check for a legacy file at
`~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`. Delete it
and reload (`Cmd+Shift+,`).

### Keymaps

These are Ghostty's **macOS defaults**, so the config sets **no keybinds for
any of them**.

| Shortcut | Action |
|---|---|
| `Cmd+D` | Split right |
| `Cmd+Shift+D` | Split down |
| `Cmd+[` / `Cmd+]` | Focus previous / next split |
| `Cmd+Option+Arrow` | Focus the split in that direction |
| `Cmd+Ctrl+Arrow` | Resize the split in that direction |
| `Cmd+T` | New tab |
| `Cmd+W` | Close the current split/tab |
| `Cmd+1-8` | Jump to tab by number |
| `Cmd+9` | Jump to the **last** tab (not tab 9) |
| `Cmd+Shift+[` / `Cmd+Shift+]` | Previous / next tab |
| `Ctrl+Shift+Tab` / `Ctrl+Tab` | Previous / next tab (same actions, second binding) |
| `Cmd+Shift+,` | Reload the Ghostty config |

Either tab-cycling pair is safe alongside nvim. `Cmd+*` is never sent to the
TTY on macOS, so `Cmd+Shift+[`/`]` structurally can't reach nvim; `Ctrl+Tab`
and `Ctrl+Shift+Tab` are swallowed by Ghostty before the shell sees them, and
the only Tab-modifier mapping in this repo's nvim config is blink's insert-mode
`<S-Tab>` (`nvim/.config/nvim/lua/completion.lua`), a different key.

The config adds exactly **two** bindings — `Option+Backspace`, which sends the
legacy `ESC DEL` bytes so omp deletes a word backwards (under the kitty keyboard
protocol Ghostty otherwise reports the chord as a CSI u sequence omp doesn't
read), and `Cmd+Ctrl+T`, a system-wide show/hide toggle for every Ghostty
window (needs macOS Accessibility permission granted to Ghostty on first load).

There is deliberately **no** `Shift+Enter` binding. An earlier
`keybind = shift+enter=text:\n` (ported from the iTerm2 profile) swallowed the
chord and handed the app a bare linefeed, so omp and Claude Code could never see
Shift+Enter as a distinct key; both read it natively via CSI u, as does nvim's
terminal-mode `<S-CR>` map. Only re-add that mapping if you start using tmux.
Both rules come from pi's [terminal-setup
docs](https://pi.dev/docs/latest/terminal-setup), which omp inherits.

**This table is mirrored into nvim's `<leader>sk` keymap picker**, as rows
scoped `ghostty` — since nvim always runs inside Ghostty, that's the quickest
place to look a chord up. The mirror lives in
`nvim/.config/nvim/lua/builtins.lua`; this table is canonical, so edit it first
and update those rows in the same change.

### Commands

| Command | Description |
|---|---|
| `ghostty +list-themes` | Browse the built-in themes |
| `ghostty +show-config` | Print the merged config — use it to check for parse errors |
| `ghostty +show-config --default` | Print every setting's default value |

## Zellij

Terminal multiplexer — split panes, tabs, and persistent sessions. Config is
managed via stow (`stow zellij`). Theme is catppuccin-mocha to match nvim.

```bash
zellij            # start a new session
zellij attach     # reattach to the last session
zellij ls         # list running sessions
zellij kill-all-sessions  # clean up all sessions
```

The status bar at the bottom shows available keys for the current mode.
Press `Esc` or `Ctrl+g` to return to normal mode from any mode.

### Panes

| Key | Action |
|---|---|
| `Ctrl+p` | Enter Pane mode |
| `d` | Split pane down |
| `r` | Split pane right |
| `x` | Close pane |
| `z` | Toggle pane zoom (fullscreen) |
| `f` | Toggle floating pane |
| `w` | Show/hide all floating panes |
| `e` | Embed floating pane / make pane floating |
| `Alt+arrow` | Move focus between panes (without entering Pane mode) |

### Floating terminal

Zellij supports floating panes — panes that hover over the layout. Use one as
a scratch terminal you can summon and dismiss without losing your place:

1. `Ctrl+p` → `f` — open a new floating pane
2. Do your work (run a command, check a log, etc.)
3. `Ctrl+p` → `w` — hide all floating panes (they stay alive in the background)
4. `Ctrl+p` → `w` again — bring them back

The floating pane persists for the session. Unlike toggleterm in nvim, it's
not bound to a single key by default — `Ctrl+p w` is the toggle.

### Tabs

| Key | Action |
|---|---|
| `Ctrl+t` | Enter Tab mode |
| `n` | New tab |
| `x` | Close tab |
| `r` | Rename tab |
| `1`–`9` | Jump to tab by number |
| `Arrow` | Move to next/previous tab |

### Sessions

| Key | Action |
|---|---|
| `Ctrl+o` | Enter Session mode |
| `d` | Detach (session keeps running in background) |
| `w` | Open session manager (switch/kill sessions) |

Sessions are auto-saved on exit and restored on next launch (`session_serialization true`). Closing the last client **quits** the session rather than detaching — no ghost sessions left behind (`on_force_close "quit"`).

### Scrolling

| Key | Action |
|---|---|
| `Ctrl+s` | Enter Scroll mode |
| `Arrow` / `j`/`k` | Scroll line by line |
| `Ctrl+d` / `Ctrl+u` | Scroll half page |
| `Ctrl+f` / `Ctrl+b` | Scroll full page |
| `e` | Open scroll buffer in `$EDITOR` |
| `s` | Search in scroll buffer |
| `Esc` | Exit Scroll mode |

Mouse scroll also works directly without entering Scroll mode.

### Plugins

| Key | Action |
|---|---|
| `Ctrl+?` | Open zellij-forgot — floating keybinding cheatsheet |

zellij-forgot downloads its wasm binary from GitHub releases on first use.

## ZSH

```bash
# Dependencies
brew install fzf ripgrep direnv zoxide

# Install Antigen (zsh plugin manager). Antigen will clone oh-my-zsh and all
# configured plugins into ~/.antigen/bundles on first shell launch — no need
# to install oh-my-zsh separately.
mkdir -p ~/.antigen
curl -L https://raw.githubusercontent.com/zsh-users/antigen/master/bin/antigen.zsh > ~/.antigen/antigen.zsh

# Install zsh-direnv plugin
git clone https://github.com/ptavares/zsh-direnv.git ~/.zsh-direnv
```

Then stow and create your `~/.zshrc`:

```bash
cd ~/src/dotfiles
stow zsh

# Create ~/.zshrc if it doesn't exist
echo 'source ~/.zshrc_config.zsh' >> ~/.zshrc
```

Open a new shell. On the first launch antigen clones every bundle (takes ~20s) and writes a cached loader to `~/.antigen/init.zsh`. Subsequent launches just source the cache.

<a id="prompt-starship"></a>
### Prompt (Starship)

The prompt is [Starship](https://starship.rs) — a single Rust binary. Config lives in `zsh/.config/starship.toml`; `stow zsh` links it to `~/.config/starship.toml` (Starship's default path, so no `STARSHIP_CONFIG` needed outside Zed; see below). `.zshrc_config.zsh` runs `eval "$(starship init zsh)"` behind a `command -v starship` guard, so if the binary is missing the shell prints a one-line hint instead of breaking.

```bash
brew install starship        # included in the Brewfile
```

Scope is deliberately lean — **directory + git only**, rendering `❯ <folder>(<branch>)`, e.g. `❯ dotfiles(main~)`:

- **`❯`** — green after a success, red after a non-zero exit.
- **folder** (`cyan`) — the cwd basename, like the old `%c`.
- **branch** (`purple`) — in parens, no glyph; `main`/`master` shown like any branch. Detached HEAD falls back to the short SHA.
- **dirty** (`red`) — a single `~` for any staged/unstaged/untracked change, via a `custom.git_dirty` module gated on `git status --porcelain` (one mark for all dirt, not Starship's per-category markers).

No language/tool version modules — the top-level `format` lists only these, so nothing else renders. Colors are ANSI palette **names**, not hex, so the prompt recolors when Ghostty flips light/dark (see [Unified theme switching](#unified-theme-switching)). Tweak it in `zsh/.config/starship.toml`.

**In Zed's integrated terminal** (`TERM_PROGRAM=zed`) the branch and dirty marker are dropped — Zed's title bar and editor already show them. `.zshrc_config.zsh` points `STARSHIP_CONFIG` at `~/.config/starship-zed.toml` (stowed from `zsh/.config/starship-zed.toml`) there, which is `starship.toml` minus the git modules; Starship has no config includes, so keep the shared `cmd_duration`/`character`/`directory` settings in sync between the two files. Re-run `stow zsh` once to link the new file.

<a id="directory-jumping-zoxide"></a>
### Directory jumping (zoxide)

`z <partial-dir>` jumps to the most "frecent" (frequency + recency) directory matching the term; `zi <partial-dir>` opens an fzf picker. This is provided by [zoxide](https://github.com/ajeetdsouza/zoxide), a Rust binary — **not** an antigen bundle. `.zshrc_config.zsh` initializes it after the plugins load:

```zsh
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
```

So the only per-machine step is `brew install zoxide` (included in the deps above). The database lives at `~/.local/share/zoxide/` and fills in as you `cd` around. zoxide replaced the old `antigen bundle z` line — oh-my-zsh ships no `z` plugin, so that bundle was a silent no-op.

### nvim-editor

`nvim-editor` is a small script (stowed to `~/.local/bin/nvim-editor`) set as `$EDITOR`, `$GIT_EDITOR`, and `$KUBE_EDITOR` in every terminal except VS Code, Cursor, and Zed (those get their own editor; see [zed-editor](#zed-editor)). The script itself is just `exec nvim "$@"` — the routing lives in **flatten.nvim** inside the host editor:

- **Inside a toggleterm or nvim-spawned terminal** (`$NVIM` is set): flatten.nvim intercepts the child nvim and opens the buffer in the parent instance, blocking for `gitcommit`/`gitrebase` buffers so git waits for the edit (see GUIDE.md → Design Decisions → "Nested nvim routes into the parent").
- **Standalone terminal** (Ghostty, etc.): just a fresh `nvim` process.

This means `git commit`, `git rebase -i`, `kubectl edit`, and any other `$EDITOR` caller automatically use your existing nvim session when you're working inside one.

The script is included in the `zsh` stow package. On a new machine, `stow zsh` symlinks it into `~/.local/bin/` (already on `$PATH`).

### zed-editor

`zed-editor` (stowed to `~/.local/bin/zed-editor`) is `exec zed --wait "$@"`. `.zshrc_config.zsh` sets it as `$EDITOR`, `$GIT_EDITOR`, and `$KUBE_EDITOR` when `TERM_PROGRAM=zed` (Zed's integrated terminal) or `__CFBundleIdentifier` starts with `dev.zed.Zed`. The second check covers the login shell Zed runs once per project to capture the environment it hands to agents and tasks: that shell has no `TERM_PROGRAM`, but macOS sets the bundle id for everything the Zed app launches. So `git commit` without `-m`, `git rebase -i`, and `kubectl edit` open the file as a tab in the running Zed and block until you save and close it (`cmd-w`); without this they opened nvim inside the terminal pane. Terminals opened before a change keep their old environment (open a new one), and Zed caches the captured environment until the project is reopened or Zed restarts. Zed's `terminal.env` setting can't do this: zsh starts afterwards and overwrites `EDITOR`/`GIT_EDITOR`. It's a script rather than `"zed --wait"` in the variable because some tools run `$EDITOR` as one word. Commits from Zed's git panel never use an editor (see [`docs/zed.md`](docs/zed.md#git)).

### claude-nvim

`claude-nvim` (stowed to `~/.local/bin/claude-nvim`) is the **opposite** of `nvim-editor`: it runs this repo's real Neovim config in a throwaway, fully **isolated** headless instance — for *testing* config changes, not editing files.

Why it exists: when Claude Code (or any tool) runs inside an nvim-hosted terminal, its shells inherit `$NVIM` (the host's RPC socket). A bare `nvim …` from there is intercepted by `flatten.nvim` and executed against the **live** editor — including `+qa`, which quits the host and kills the session running inside it. `claude-nvim` strips `$NVIM` so the child boots as an independent process that can't touch — or crash — the host. It also runs from a temp cwd, disables persistence session-save, and uses `-n -i NONE` so it never clobbers the host's swap/shada/session state.

```sh
claude-nvim check              # load the full config headless; surface startup errors
claude-nvim theme <variant>    # apply a colorscheme variant; prints "OK <name>" or "ERROR: …"
claude-nvim lua '<code>'       # run lua against the real config; output to stdout
claude-nvim -- <raw nvim args> # escape hatch
```

Best-effort timeout via coreutils `timeout`/`gtimeout` (`brew install coreutils` on macOS); without it the trailing `+qa` still quits. The script is in the `zsh` stow package.

**Rule of thumb:** if `echo $NVIM` is non-empty, never call bare `nvim` from a script/tool — use `claude-nvim` (isolated) or `nvim-editor` (routes into the host, for `$EDITOR` use).

### Troubleshooting antigen

**Stale cache** — if you see `tee: /completions/_docker: No such file or directory` on shell startup, antigen has cached an empty `$ZSH` / `$ZSH_CACHE_DIR`. Wipe and rebuild the cache:

```bash
rm -f ~/.antigen/init.zsh ~/.antigen/init.zsh.zwc ~/.antigen/.zcompdump ~/.antigen/.zcompdump.zwc
exec zsh
```

`.zshrc_config.zsh` exports those vars explicitly before `antigen apply` so the regenerated cache captures the right paths.

**oh-my-zsh never cloned** — symptom: completions/aliases from OMZ plugins (brew, docker, kubectl, …) don't work, and `~/.antigen/bundles/robbyrussell/oh-my-zsh/` contains only a `cache/` dir (no `oh-my-zsh.sh`). Antigen decides whether to clone a bundle by a bare directory-existence check, so if anything pre-creates that dir before antigen runs, it logs "already cloned" and silently skips the clone. `.zshrc_config.zsh` guards against this by deferring its `mkdir -p "$ZSH_CACHE_DIR/completions"` until *after* `antigen apply`. To repair a machine already in this state:

```bash
rm -rf ~/.antigen/bundles/robbyrussell
rm -f ~/.antigen/init.zsh ~/.antigen/init.zsh.zwc
exec zsh   # antigen re-clones oh-my-zsh for real
```

Note: the shell **prompt** does not depend on any of this — it's [Starship](#prompt-starship), initialized in `.zshrc_config.zsh` behind a `command -v starship` guard, so it renders `<dir>(<branch>):` even if oh-my-zsh fails to load (and prints a hint if `starship` itself isn't installed). Restyle it in `~/.config/starship.toml`.

## Git

One-time global setup for a new machine:

```bash
# Identity
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

# Default branch name
git config --global init.defaultBranch main

# Pull strategy — rebase instead of merge
git config --global pull.rebase true

# Reuse recorded resolutions — automatically reapplies conflict resolutions you've made before
git config --global rerere.enabled true

# Better diff output — shows moved lines in a different color
git config --global diff.colorMoved dimmed-zebra

# Editor — fallback when $GIT_EDITOR/$EDITOR are unset (the shell sets
# GIT_EDITOR=nvim-editor, or zed-editor in Zed's terminal, which takes
# precedence; see the ZSH section)
git config --global core.editor nvim

# Always talk to GitHub over SSH, even for https:// remotes (see SSH note below)
git config --global url."git@github.com:".insteadOf "https://github.com/"

# On first push of a new branch, auto-create its upstream instead of erroring
git config --global push.autoSetupRemote true

# Default the push remote to origin
git config --global remote.pushDefault origin
```

<a id="commit-identity-in-this-repo"></a>
### Commit identity in this repo

**Commit here as `dhruvjhr@gmail.com`, unsigned.** That is the personal
identity this repo's history uses. If the machine's global `user.email` is a
different address (a work one, say), it should not end up in these commits, so
the checkout carries the identity as local config — a plain `git commit` then
does the right thing with no flags:

```bash
git config --local user.email "dhruvjhr@gmail.com"
git config --local commit.gpgsign false
```

Re-apply both lines in a fresh clone: local config is not cloned, so a new
checkout silently inherits whatever the global identity is.

**Why unsigned:** commit signing is worth leaving on globally, but a GPG key
whose only UID is a different address cannot sign a commit authored as this
one — so this repo is the deliberate exception. Don't switch the author address
here to regain a signature, and don't disable signing elsewhere to match. Add a
matching UID to the key (`gpg --edit-key`, `adduid`) if you want signed commits
here, then drop the `commit.gpgsign false` line.

`gh`, the GitHub CLI (`brew "gh"` in the [`Brewfile`](Brewfile)), also needs a
one-time auth per machine:

```bash
gh auth login
```

Used by [Claude Squad](#claude-squad) (pushing session branches) and omp's
PR status segment — no extra scopes needed
beyond the defaults `gh auth login` grants.

The shell includes short commands for common git and pull-request operations:

```bash
gnb <branch>                  # create and switch to <branch> from the current commit
gnbm <branch>                 # fetch origin's default branch, then create and switch to <branch> from it
gco <branch>                  # cd to the worktree that has it checked out, else git checkout here
gco <pr-url>                  # check out a PR (or cd to its worktree)
gpr [<pr-url>|<number>]       # check out a PR; with no argument, pick an open PR
gpv [<pr-url>|<number>]       # view a PR in the terminal; defaults to the current branch's PR
gpo [<pr-url>|<number>]       # open a PR in a browser; defaults to the current branch's PR
pr-url <pr-url>               # print the canonical GitHub PR URL for use with other commands
gst [-m msg]                  # stash everything, including untracked files
gsd                           # drop the latest stash
gsp                           # pop the latest stash
gnuke                         # discard all changes (tracked and untracked), recoverable
```

`gco` and `gpr` are worktree-aware. A plain branch checkout jumps to its existing worktree. For a PR, they only jump to an existing worktree when it is at the PR head. If a local branch has unrelated commits, use `--branch <new-name>` rather than resetting it.

Merged and closed PRs use the saved PR head, even if GitHub deleted the source branch. Both shortcuts keep a named local branch by default; `--branch` sets a different name, `--worktree` chooses another worktree, and `--detach` explicitly requests a detached checkout. `--force` permits moving an existing branch to the PR head.

`gnuke` stashes everything with `-u` and drops the stash, but only if one was
created (on a clean tree a bare `git stash drop` would delete an older stash).
`gnuke` prints the undo command (`git stash apply <hash>`) when it finishes.
If you lose it, list the unreachable commits and pick the one labelled
`On <branch>: gnuke <timestamp>` (not the `index on` / `untracked files on`
ones, which `fsck` lists too):

```bash
git fsck --no-reflog --unreachable | awk '/commit/{print $3}' |
  xargs git log --no-walk --format='%h %s' | grep gnuke
```

Recovery works until `git gc` prunes unreachable objects (two weeks by default).

`gnbm` reads `origin`'s configured default branch (`main` or `master`), fetches
it, and starts the named branch at that fetched commit without checking out the
default branch first. It requires exactly one branch-name argument.

All four PR shortcuts accept GitHub PR page URLs (including `/files`,
`/changes/…`, query strings, and comment anchors), `linear.review` links,
and Linear issue and review URLs. Quote URLs containing `?` or `&`.
Linear issue and workspace review links use `jq` and an authenticated [`linear`](#linear-cli-agent-skill) workspace. Workspace review links contain a title slug. They always require an explicit selection in `fzf`, even when one title matches. For unattended use or when no title matches, use a GitHub PR URL or a `linear.review` URL. `fzf` also selects among multiple issue-linked PRs and open PRs when `gpr` is called without arguments.

### SSH for GitHub

The `url.…insteadOf` rewrite above sends **all** GitHub traffic — including clones of `https://github.com/…` URLs — over SSH, so an SSH key registered with your GitHub account is required. If the key isn't a default name (`~/.ssh/id_ed25519`), SSH won't present it automatically: add a `~/.ssh/config` entry so `git@github.com` uses the right key.

```sshconfig
# ~/.ssh/config  (chmod 600)
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/github   # path to your private key
  IdentitiesOnly yes
  AddKeysToAgent yes
```

Verify with `ssh -T git@github.com` — a successful run prints `Hi <username>!`. `~/.gitconfig` and `~/.ssh/config` are per-machine and **not** managed by stow.

## CMake

Cross-platform build system generator. The [`Brewfile`](Brewfile) installs it;
run `brew install cmake` only if you skip the Brewfile.

## Colima

Free container runtime for macOS — a Docker Desktop alternative.

```bash
brew install colima docker

# Apple Silicon
colima start --cpu 8 --memory 8 --arch aarch64 --vm-type=vz --vz-rosetta

# Intel
colima start --cpu 2 --memory 4
```

The `docker` CLI talks to Colima's daemon automatically.

<a id="colima-default-config"></a>
### Default config (so `colima start` needs no flags)

Instead of passing flags every time, bake the defaults into a template that
Colima applies to any **newly created** profile. A plain `colima start` then
picks up the same CPU/memory/arch/vz config as the flag-laden `colima start`
commands above.

```bash
# Generate the default template at ~/.colima/_templates/default.yaml,
# pre-filled with all keys and their defaults, then open it for editing.
colima template
```

Set these keys for the Apple Silicon config:

```yaml
cpu: 8
memory: 8
arch: aarch64
vmType: vz
rosetta: true
```

The template only applies at VM *creation*. If a profile already exists, edit
its live config with `colima start --edit` (or re-create with
`colima delete && colima start`) — `arch` and `vmType` in particular cannot
change after the VM is built.

## macos

Stow package for machine-level macOS launchd agents:

- `~/Library/LaunchAgents/com.dhruv.theme-follow.plist` — runs `theme watch`
  so Claude Code and Neovim follow macOS appearance changes.
- `macos/setup-theme-follow.sh` — loads the agent (`.stow-local-ignore`d, run
  from the repo).
- `~/Library/LaunchAgents/com.dhruv.grok-bot-env.plist` — sets
  `SAND_DISABLE_TELEMETRY=1` at login for Grok Bot.app ([AI telemetry](#ai-telemetry)).

```bash
cd ~/src/dotfiles
stow --no-folding macos
bash macos/setup-theme-follow.sh
launchctl bootstrap "gui/$(id -u)" ~/Library/LaunchAgents/com.dhruv.grok-bot-env.plist
```

The mechanics (why the agent exists, how `theme watch` works) are documented
in [Unified theme switching](#unified-theme-switching) → "Auto-follow on
macOS appearance changes" — this section is just the package-level setup.

## rcmd

App/window switcher driven by the Right Command key. Config (assignments, Stages, and settings) is a plain YAML file at `~/.config/rcmd/config.yaml`, managed via stow.

```bash
brew install --cask rcmd
cd ~/src/dotfiles
stow rcmd
```

The app reads `~/.config/rcmd/config.yaml` continuously and picks up edits within a few seconds — hand-edit it, or let rcmd's own settings UI write through the symlink. Run `rcmd config help` for the full settings reference. `~/.config/rcmd/search-cache.yaml` (learned query → app selections) is intentionally not tracked — it's a disposable cache, not a setting.

The `rcmd config …` CLI is bundled with `rcmd.app` but isn't on `PATH` by
default. `stow zsh` installs a launcher at `~/.local/bin/rcmd`. Once the app is
installed, run `rcmd config help` or `rcmd config get …` from your shell.

## ripgrep

A stow-managed global ripgrep config at `~/.config/ripgrep/ripgreprc` (pointed to by `$RIPGREP_CONFIG_PATH`, exported in [`zsh`](#zsh)) that registers custom [file types](https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md#file-types). It contains **only** `--type-add` definitions — no search-behavior flags — because the same file is read by every `rg` invocation, including the ones the Neovim snacks pickers shell out to.

```bash
cd ~/src/dotfiles
stow ripgrep
```

What it defines:

- **`rs`** — an alias for the built-in `rust` type, so `-trs` works like `-tgo` / `-tlua` / `-tpy` (ripgrep names the Rust type `rust`, not `rs`).
- **Per-language test types** — `gotest`, `rusttest`, `pytest`, `jstest`, `tstest`, `extest`, `kttest`, `luatest`, each matching that language's test-file naming, plus an umbrella **`test`** type unioning them all.

Use them anywhere `rg` runs — the shell, or a picker's ripgrep-args prompt:

```bash
rg -trs 'unwrap'            # search only Rust files
rg 'handleRequest' -Ttest  # everything except test files
rg 'TODO' -ttest           # only test files, any language
```

ripgrep type globs match the file *name* only, so directory conventions (Rust's `tests/`, Go's `testdata/`) and Rust's inline `#[cfg(test)]` unit tests aren't captured — see the comments in [`ripgrep/.config/ripgrep/ripgreprc`](ripgrep/.config/ripgrep/ripgreprc). List every type (built-in + custom) with `rg --type-list`.

New to ripgrep, or want to use it well? See the example-heavy guide at [`docs/ripgrep.md`](docs/ripgrep.md) — search basics, regex, file types (and defining your own), glob anchoring, and a task cookbook.

## Tabularis

**Under testing** — evaluating as a database GUI client. No config of its own;
the only tracked piece is a `PATH` shim in the [`zsh`](#zsh) package (see
[MCP integration](#mcp-integration) below).

```bash
brew tap TabularisDB/tabularis
brew install --cask tabularis
```

[Tauri/Rust](https://tabularis.dev) desktop client. PostgreSQL,
MySQL/MariaDB, and SQLite are built in; Redis and others (ClickHouse,
DuckDB, Firestore, …) ship as bundled plugins — no separate install.
SQL editor, data grid, notebooks, visual query builder/EXPLAIN, schema/ER
diagrams, an AI SQL assistant, SSH/Kubernetes tunneling, and an MCP server
mode. Credentials live in the OS keychain, not on disk.

### MCP integration

Tabularis ships its own MCP server — an AI client launches `tabularis --mcp`
directly (stdio JSON-RPC, no network port), so there's no separate service
to run.

The cask installs no `PATH` entry, so `stow zsh` installs a launcher at
`~/.local/bin/tabularis` for the bundled binary. That keeps the bundle path
out of every client's config. After installing the app, register it with
Claude Code once per machine:

```bash
stow zsh                                            # if not already stowed
claude mcp add --scope user tabularis tabularis -- --mcp
claude mcp list                                     # expect: tabularis ✔ Connected
```

`--scope user` writes to `~/.claude.json` (machine-local state, not tracked
here), so it's a per-machine step. Other clients can be pointed at the same
shim, or use Settings → MCP → Install Config to auto-patch them:

```json
{
  "mcpServers": {
    "tabularis": { "command": "tabularis", "args": ["--mcp"] }
  }
}
```

Clients that don't inherit a login shell's `PATH` (GUI apps launched from
Finder) need the full bundle path there instead.

Zed is tracked, unlike Claude Code: `zed/.config/zed/settings.json` has a
`context_servers.tabularis` entry using the same shim. It serves Zed Agent,
and Zed forwards it to ACP agents that support it. See
[MCP in Zed](docs/zed.md#mcp). Zed Agent auto-approves tool calls in this
setup; use Tabularis's read-only mode and approval gates as needed.

Exposes read-only connection/schema resources plus `list_tables`,
`describe_table`, and `run_query` (capped at 100 rows) tools, with an audit
log, read-only mode, and approval gates as safety knobs. See
[tabularis.dev/wiki/mcp-server](https://tabularis.dev/wiki/mcp-server) for
more.

## viu

```bash
brew install viu
```

Terminal image viewer — no config, not a stow package. Renders images (PNG, JPEG, GIF, etc.) directly in terminals with graphics support, including Ghostty: `viu path/to/image.png`.

## Vorssaint

```bash
brew install --cask vorssaint
```

Free, open-source ([GPL-3.0](https://github.com/vorssaint/vorssaint-utils)) macOS menu bar toolkit that bundles a pile of small utilities — keep-awake timer, CPU/GPU/memory/temperature monitor, per-app volume mixer and output switching, clipboard history, snippets, screenshots, color picker — each of which installs and uninstalls individually from the app's settings hub. Apple Silicon, macOS 14+.

Nothing is tracked here: it has no dotfile, and its settings export to a file from within the app for machine-to-machine migration. Enable only the utilities you want — several overlap with macOS built-ins and with [`rcmd`](#rcmd)'s app switching.

## yknotify

macOS daemon that watches the system log for YubiKey touch events and fires a
notification. Configured to skip FIDO2 (browser/WebAuthn) and only notify for
OpenPGP touches (GPG signing, SSH, sudo) with a 10-second cooldown.

The stow package places two files:

- `~/.local/bin/yknotify-watch` — wrapper that reads yknotify's NDJSON output and fires notifications
- `~/Library/LaunchAgents/com.dhruv.yknotify.plist` — runs the wrapper as a
  persistent background agent. Portable on purpose: it execs
  `"$HOME/.local/bin/yknotify-watch"` via `/bin/bash -c`, so no username is
  baked into the plist (same pattern as the theme-follow agent).

**One-time setup:**

```bash
go install github.com/noperator/yknotify@latest
brew install terminal-notifier   # already in the Brewfile
cd ~/src/dotfiles
stow --no-folding yknotify
bash yknotify/setup-yknotify.sh
```

The setup script bootstraps the agent into your GUI session (bootout +
bootstrap, idempotent — re-run after editing the plist), and also boots out
the legacy `com.user.yknotify` label if a machine still has the package's old
layout loaded. Logs land in `/tmp/yknotify.{out,err}.log`; if a required
binary is missing the watcher exits with a clear message there instead of
silently respawn-looping.

**Do Not Disturb / Focus mode:** notifications are sent via `terminal-notifier
-ignoreDnD`, but on macOS 14+ this flag alone is not enough to break through
Focus. You must also allowlist `terminal-notifier` explicitly:

> System Settings → Focus → Do Not Disturb → (i) → Apps → Add `terminal-notifier`

Without this, notifications are silently queued in Notification Center and
never shown as banners while Focus is active.
