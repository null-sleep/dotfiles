# Brewfile — Homebrew manifest for this dotfiles setup.
#
# Install everything below in one shot:
#     cd ~/src/dotfiles && brew bundle
#
# `brew bundle` is idempotent: it skips anything already installed, so it is
# safe to re-run after editing this file. `brew bundle check` reports what is
# missing without installing. The per-section `brew install …` commands in
# README.md remain as documentation of *why* each tool is here.
#
# NOT covered here (installed by other means — see README):
#   • rustup / cargo subcommands  — curl + `cargo install` (Languages section)
#   • antigen, zsh-direnv         — curl + git clone (ZSH section)
#   • nvim LSP servers/formatters — Mason, inside nvim (Languages section)
#   • cursor-agent CLI            — cursor.com/cli install script; self-updates
#                                   (README → "Cursor CLI (cursor-agent)")

#-----------------------------------------------------------------------------
# Taps
#-----------------------------------------------------------------------------
tap "delphinus/sfmono-square", trusted: true   # SF Mono Square font. `trusted: true`
                                               # lets `brew bundle` install from this
                                               # third-party tap without a separate
                                               # `brew trust` (newer Homebrew gates these).
tap "TabularisDB/tabularis", trusted: true     # Tabularis cask (see GUI apps below)
tap "stablyai/orca", trusted: true             # Orca cask (see GUI apps below)
tap "can1357/tap", trusted: true               # omp formula (see coding agents below)
tap "schpet/tap", trusted: true            # linear-cli formula (see Agent Skills below)

#-----------------------------------------------------------------------------
# Core CLI — shell, search, dotfiles management
#-----------------------------------------------------------------------------
brew "stow"            # symlink dotfiles into $HOME
brew "git"
brew "gh"              # GitHub CLI
brew "fzf"             # fuzzy finder (zsh keybindings)
brew "ripgrep"         # rg — nvim snacks picker live-grep
brew "fd"              # fast find — nvim snacks picker file finding
brew "ast-grep"        # AST search: grug-far's optional replace engine + the <leader>sa structural-search picker (both invoke the `ast-grep` binary, not the `sg` alias)
brew "zoxide"          # z / zi directory jumping
brew "direnv"          # per-directory environment
brew "starship"        # zsh prompt; config in zsh/.config/starship.toml (stowed)
brew "coreutils"       # provides gtimeout, used by claude-nvim and
                       # claude/.claude/hooks/sidekick-notify.sh
brew "jq"              # used by claude/setup-*.sh (macOS 15+ ships one too)

#-----------------------------------------------------------------------------
# Editor and build tooling
#-----------------------------------------------------------------------------
brew "neovim"
brew "tree-sitter-cli" # builds treesitter parsers
brew "cmake"           # cross-platform build system generator
brew "openssl@3"       # headers for crates that build openssl-sys (cargo-update)
brew "pkgconf"         # lets openssl-sys and other -sys crates find those headers
# LSP servers, formatters, and linters are installed by Mason inside nvim.

#-----------------------------------------------------------------------------
# Language runtimes — needed by nvim LSP/treesitter.
# Install these BEFORE first launching nvim, or Mason's installs fail (ENOENT).
#-----------------------------------------------------------------------------
brew "go"
brew "node"
brew "python@3.12"     # keg-only; .zshrc_config.zsh prepends it to PATH
brew "openjdk@17"     # keg-only; .zshrc_config.zsh selects it as the default JDK
brew "openjdk@21"     # keg-only; select it per shell with `init-java 21`
brew "openjdk@25"     # keg-only; select it per shell with `init-java 25`

brew "elixir"          # runtime for elixirls (lsp.lua ensure_installed) — Mason's
                       # install fails on every launch without it; includes Erlang
brew "ruff"            # python format-on-save (README → "Format-on-save tools");
                       # Mason installs a separate copy for nvim — this one is for
                       # shell/pre-commit use

#-----------------------------------------------------------------------------
# Claude Code LSP servers — needed on PATH by Claude Code's LSP plugins (see
# README → "Claude Code"). These are SEPARATE from nvim's Mason copies, which
# live in ~/.local/share/nvim/mason/bin (NOT on PATH). Only lua fits the brew
# idiom; the other three install via their language toolchains:
#   pyright        npm install -g pyright                       (needs node, above)
#   gopls          go install golang.org/x/tools/gopls@latest   (needs go, above)
#   rust-analyzer  rustup component add rust-analyzer           (Languages section)
#-----------------------------------------------------------------------------
brew "lua-language-server"

#-----------------------------------------------------------------------------
# Zed LSP servers — Zed extensions look these up on PATH. Without
# docker-language-server on PATH, the dockerfile extension downloads it from
# GitHub's unauthenticated API and fails with a 403 once rate-limited.
# The nix extension downloads nothing; nixd has no brew formula:
#   nixd           nix profile install nixpkgs#nixd
#-----------------------------------------------------------------------------
brew "docker-language-server"

#-----------------------------------------------------------------------------
# Claude Code CLI. The @latest cask tracks newer builds than the stable
# `claude-code` cask (which can lag behind by several releases). `claude update`
# is a no-op on the @latest cask; run `brew upgrade --cask claude-code@latest`.
#-----------------------------------------------------------------------------
cask "claude-code@latest"

#-----------------------------------------------------------------------------
# Codex CLI — OpenAI's terminal coding agent, a peer to Claude Code. Cask, not
# npm, so brew owns the binary: upgrade with `brew upgrade --cask codex`.
# Auth is an OpenAI account (`codex login`), not OpenRouter — README → "Codex
# CLI".
#-----------------------------------------------------------------------------
cask "codex"

#-----------------------------------------------------------------------------
# OpenRouter-backed coding agent. omp reads OPENROUTER_API_KEY from the
# environment (README → "OpenRouter").
#-----------------------------------------------------------------------------
brew "omp"             # oh-my-pi terminal coding agent; tap in Taps above.
                       # Config in omp/ (then `stow --no-folding omp` and
                       # `bash omp/setup-settings.sh`).

# Linear issue CLI — one vendored Agent Skills copy serves Cursor, OMP,
# and Claude Code; `agents` is stowed after `brew bundle`.
brew "schpet/tap/linear"

#-----------------------------------------------------------------------------
# Claude Code token optimizer — rtk (Rust Token Killer) compresses Bash command
# output before it hits the context window via a PreToolUse hook. Enable with
# `rtk init -g --auto-patch` after install (see README → "Claude Code").
#-----------------------------------------------------------------------------
brew "rtk"

#-----------------------------------------------------------------------------
# Agent multiplexer — herdr keeps agent panes (Claude Code, omp, ...) running
# detached from the terminal, across restarts and over SSH. Config in herdr/
# (then `stow --no-folding herdr` and `bash herdr/setup-herdr.sh` — see
# README → "Herdr"). brew owns the binary: upgrade with `brew upgrade herdr`,
# not `herdr update` (disabled for brew installs), then re-run setup-herdr.sh
# to refresh the release-matched skill and integration files.
#-----------------------------------------------------------------------------
brew "herdr"

#-----------------------------------------------------------------------------
# Fonts
#-----------------------------------------------------------------------------
cask "font-hack-nerd-font"
brew "delphinus/sfmono-square/sfmono-square"  # formula: symlink its .otf into
                                              # ~/Library/Fonts (see Fonts section)

#-----------------------------------------------------------------------------
# GUI apps
#-----------------------------------------------------------------------------
cask "ghostty"         # terminal; GPU-accelerated and native to macOS.
                       # Config in ghostty/ (then `stow ghostty`).
cask "neovide-app"     # Neovim GUI
cask "zed"             # Zed editor (+ `zed` CLI). Config in zed/ (then
                       # `stow --no-folding zed`) — see README → "Zed".
cask "typora"          # markdown editor (`typora` shell alias)
cask "obsidian"        # notes app; bundles the `obsidian` CLI used by the Obsidian agent
                       # skills. If Obsidian.app was installed by hand, run
                       # `brew install --cask --adopt obsidian` before `brew bundle`.
                       # Then `stow zsh` + `bash agents/setup-obsidian-tools.sh` — see README → "Obsidian agent skills".
cask "rustrover"       # JetBrains Rust IDE
cask "cursor"          # Cursor AI code editor (the IDE). The cursor-agent CLI is
                       # separate and NOT brewable — see README → "Cursor CLI".
cask "chatgpt"         # ChatGPT desktop app — also the Codex desktop app since
                       # the two merged (the standalone `codex-app` cask is
                       # discontinued). Shares ~/.codex auth with the Codex CLI
                       # above — see README → "Codex desktop app".
cask "signal"
cask "vlc"             # media player
cask "firefox"         # web browser
cask "rcmd"            # app/window switcher; config in rcmd/  (then `stow rcmd`)
cask "tabularis"        # database GUI client (test driving); tap in Taps above
cask "orca"            # multi-agent worktree app (test driving); tap in Taps above,
                       # see README → "Orca"
cask "vorssaint"       # menu bar utility toolkit (keep-awake, system monitor,
                       # per-app volume mixer, ...). Modular: each utility is
                       # installed/removed from the app's settings hub. No config
                       # in this repo (see README → "Vorssaint").

#-----------------------------------------------------------------------------
# Utilities
#-----------------------------------------------------------------------------
brew "terminal-notifier"  # macOS notification helper; used by yknotify (YubiKey touch alerts)
brew "watch"              # repeat a command and watch output (not in macOS base);
                          # e.g. watching `ps` for the nvim claude pre-warm spawn

#-----------------------------------------------------------------------------
# Containers — Docker Desktop alternative (comment out if you don't use Docker)
#-----------------------------------------------------------------------------
brew "colima"
brew "docker"

#-----------------------------------------------------------------------------
# Optional / situational — uncomment per machine as needed. The configs for
# these live in the repo and are stowed only if you opt in (see Setup).
#-----------------------------------------------------------------------------
# brew "zellij"        # terminal multiplexer; config in zellij/     (then `stow zellij`)
# brew "tmux"          # required by claude-squad
# brew "claude-squad"  # `cs` AI session manager — plain core formula, no tap (see Claude Squad section)
# brew "gnupg"         # GPG commit signing via YubiKey (README → "GPG commit signing")
# brew "pinentry-mac"  # pinentry the YubiKey touch-notify wrapper delegates to
#                      # (nvim/.config/nvim/scripts/pinentry-yubikey-notify.sh)
