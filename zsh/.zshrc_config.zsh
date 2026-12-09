if [[ -f ~/.antigen/antigen.zsh ]]; then
  # Export OMZ paths before antigen runs so they get baked correctly into
  # ~/.antigen/init.zsh (otherwise antigen can cache empty values, breaking
  # plugins like docker that write completions to /completions/_docker).
  # IMPORTANT: only export here — do NOT `mkdir` the cache dir yet. Creating
  # $ZSH before antigen clones oh-my-zsh makes antigen's directory-existence
  # check think OMZ is "already cloned" and silently skip the clone, leaving an
  # empty bundle (no theme, no plugins). The mkdir is deferred to after
  # `antigen apply` below, once OMZ actually exists on disk.
  export ZSH="$HOME/.antigen/bundles/robbyrussell/oh-my-zsh"
  export ZSH_CACHE_DIR="$ZSH/cache"

  # oh-my-zsh core (lib/termsupport.zsh) auto-titles the tab/window on every
  # precmd/preexec (job name, then "%~"), fighting our own auto/override
  # `title` below — which redefines the `title` function these hooks call.
  # Without this, every prompt or command re-triggers the (now-ours) `title`
  # with omz's args, stomping our override. The hooks stay registered but
  # no-op once this is set.
  export DISABLE_AUTO_TITLE=true

  source ~/.antigen/antigen.zsh

  antigen use oh-my-zsh

  # Prefix a command with sudo by double-tapping ESC
  # https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/sudo
  # antigen bundle sudo

  # Directory-jump (`z`/`zi`) is provided by zoxide, a binary initialized
  # below after antigen — not an antigen bundle. oh-my-zsh ships no `z` plugin.
  antigen bundle git
  antigen bundle brew
  antigen bundle macos
  antigen bundle mise
  antigen bundle docker
  antigen bundle podman
  antigen bundle kubectl
  antigen bundle command-not-found
  antigen bundle zsh-users/zsh-autosuggestions

  # Syntax highlighting must be loaded after all other plugins (especially
  # zsh-autosuggestions) so it can wrap their widgets correctly.
  antigen bundle zsh-users/zsh-syntax-highlighting

  # Prompt is defined below (see "Prompt"), self-contained and independent of
  # oh-my-zsh themes — so it renders even when OMZ/antigen state is broken.

  # Antigen configuration ends
  antigen apply

  # oh-my-zsh is cloned now — safe to create its completions cache dir (some
  # plugins, e.g. docker, write completions here). Deferred until after apply so
  # it can't pre-create $ZSH and sabotage antigen's clone (see IMPORTANT above).
  mkdir -p "$ZSH_CACHE_DIR/completions"
else
  echo "Antigen not found. Run: mkdir -p ~/.antigen && curl -L https://raw.githubusercontent.com/zsh-users/antigen/master/bin/antigen.zsh > ~/.antigen/antigen.zsh"
fi

#------------------------------------------------------------------------------
# Prompt — Starship (https://starship.rs). Config in ~/.config/starship.toml
# (stowed from zsh/.config/starship.toml). Styled with ANSI colour *names* so
# it recolours automatically when the `theme` script flips light/dark, same as
# the old hand-rolled prompt did.
#------------------------------------------------------------------------------
# Zed's integrated terminal: drop the branch/dirty segment (Zed's title bar and
# editor already show it). Needs `stow zsh` to link starship-zed.toml.
if [[ "$TERM_PROGRAM" == "zed" && -f "${XDG_CONFIG_HOME:-$HOME/.config}/starship-zed.toml" ]]; then
  export STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/starship-zed.toml"
fi
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
else
  echo "starship not found. Run: brew install starship"
fi

#------------------------------------------------------------------------------
# Window/tab title — defaults to the project name (git toplevel,
# else cwd basename), manually overridable with `title <name>`; bare `title`
# reverts to automatic. Mirrors nvim's own auto/override :Title (see
# nvim/.config/nvim/lua/titling.lua) so shell and editor titles agree — nvim
# inherits whatever title escape codes are already in the terminal on launch
# and restores them on exit, so the two never fight over the tab title.
#------------------------------------------------------------------------------
typeset -g _TITLE_OVERRIDE=

_set_term_title() {
  # \e]1;...\a sets the tab title, \e]2;...\a the window title — set both so
  # neither is left showing the old value.
  print -Pn "\e]1;$1\a\e]2;$1\a"
}

_auto_title() {
  local root
  root=$(command git rev-parse --show-toplevel 2>/dev/null)
  [[ -n "$root" ]] && print -rn -- "${root:t}" || print -rn -- "${PWD:t}"
}

_update_term_title() {
  _set_term_title "${_TITLE_OVERRIDE:-$(_auto_title)}"
}

title() {
  _TITLE_OVERRIDE="$*"
  _update_term_title
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _update_term_title
_update_term_title

# antigen bundle ptavares/zsh-direnv
[[ -f ~/.zsh-direnv/zsh-direnv.plugin.zsh ]] && source ~/.zsh-direnv/zsh-direnv.plugin.zsh

# Raise open file descriptor limit if below 10240 (some older macOS defaults
# to 256). The `unlimited` guard matters: in zsh arithmetic the bare word
# resolves as a (zero-valued) variable, so without it `unlimited < 10240`
# would be "true" and we'd LOWER the limit.
_nofile=$(ulimit -n)
[[ $_nofile != unlimited && $_nofile -lt 10240 ]] && ulimit -n 10240
unset _nofile

# Enable alias expansion in completions by pressing tab
zstyle ':completion:*' completer _expand_alias _complete _ignored

# Path Updates — last prepend wins, so ~/.local/bin stays at the END of this
# block: user-local scripts (theme, claude-nvim, nvim-editor, zed-editor) must
# shadow any same-named homebrew/cargo binary, not the other way around.
# Homebrew: Apple Silicon uses /opt/homebrew, Intel uses /usr/local (already in PATH by default)
[[ -d /opt/homebrew/bin ]] && export PATH="/opt/homebrew/bin:$PATH"
# Prefer Homebrew's python@3.12 (unversioned python3/pip3) over macOS's outdated
# system python3 (3.9). brew installs it keg-only, exposing the unversioned
# binaries here. Guarded so it's a harmless no-op where the formula isn't present.
[[ -d /opt/homebrew/opt/python@3.12/libexec/bin ]] && export PATH="/opt/homebrew/opt/python@3.12/libexec/bin:$PATH"
# OpenJDK is keg-only. JAVA_HOME must name the JDK root (not the Homebrew
# formula prefix) for build tools that resolve its lib/ and include/ directories.
# Java 17 stays the shell default; use `init-java 21` or `init-java 25` per shell.
init-java() {
  local prefix="/opt/homebrew/opt/openjdk@$1"
  local java_home="$prefix/libexec/openjdk.jdk/Contents/Home"
  [[ -d "$java_home" ]] || return 1
  export JAVA_HOME="$java_home"
  export PATH="$prefix/bin:$PATH"
}
[[ -d /opt/homebrew/opt/openjdk@17 ]] && init-java 17

# Rust
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# Open configs
alias zshrc="nvim ~/.zshrc"
alias zshconf="nvim ~/.zshrc_config.zsh"

# Editor
alias vim=nvim
alias n=nvim
alias v=nvim
alias vi=nvim

# Coding agents
alias ompf='omp --service-tier priority'

# Exec the bundle's real executable, not the Homebrew shim that symlinks into it —
# a symlinked exec never registers with LaunchServices, so rcmd can't see the window.
# (whence -p = PATH-only lookup, skipping this function; :A resolves the symlink.)
#
# Two gotchas, both of which silently break --fork:
#   - Never redirect stdout. Neovide only forks when stdout is a tty, so `>/dev/null`
#     turns --fork into a blocking launch.
#   - Never background it (nohup, `&!`). That orphans it to PPID 1, which Neovide
#     reads as a Finder launch: it then runs nvim via /usr/bin/login, landing you in
#     $HOME instead of the current directory.
neovide() {
  local bin=$(whence -p neovide)
  command "${bin:A}" --fork "$@"
}
alias neo=neovide
# Same, but close the calling terminal session afterwards.
neok() {
  neovide "$@" && exit
}
# Typora — open a markdown file in the Typora app
alias typora="open -a Typora"

# grep
alias g=grep

# Set editor based on terminal context
if [[ "$TERM_PROGRAM" == "vscode" ]]; then
    # Distinguish between Cursor and VS Code
    if [[ -n "$CURSOR_TRACE_ID" ]]; then
        export EDITOR="cursor -w"
        export GIT_EDITOR="cursor -w"
        export KUBE_EDITOR="cursor -w"
    else
        export EDITOR="code -w"
        export GIT_EDITOR="code -w"
        export KUBE_EDITOR="code -w"
    fi
elif [[ "$TERM_PROGRAM" == "zed" || "$__CFBundleIdentifier" == dev.zed.Zed* ]]; then
    # Zed: git commit / rebase -i / kubectl edit open a Zed tab and block until
    # it closes, instead of nvim inside the terminal pane. TERM_PROGRAM=zed
    # covers the integrated terminal. The bundle id covers the login shell Zed
    # runs once per project to capture the environment it hands to agents
    # (ACP, Zed Agent's terminal tool) and tasks: that shell has no
    # TERM_PROGRAM, but macOS sets __CFBundleIdentifier for everything the Zed
    # app launches (dev.zed.Zed, or dev.zed.Zed-Preview). Zed's own
    # terminal.env can't do this — this file runs after it.
    export EDITOR="zed-editor"
    export GIT_EDITOR="zed-editor"
    export KUBE_EDITOR="zed-editor"
else
    # Default to nvim for all other terminals (GoLand, Ghostty, etc.).
    # nvim-editor is a plain `exec nvim "$@"` shim — the reuse-the-parent
    # behavior lives in flatten.nvim inside the HOST nvim: when $EDITOR runs
    # in an nvim-owned terminal, flatten intercepts the child and opens the
    # buffer in the parent instead, blocking for gitcommit/gitrebase so git
    # waits for :w. Standalone shells just get a normal nvim.
    export EDITOR="nvim-editor"
    export GIT_EDITOR="nvim-editor"
    export KUBE_EDITOR="nvim-editor"
fi

# omp in JetBrains' embedded terminal (RustRover/GoLand/IDEA all set this).
# omp (a pi fork, so it reads PI_*) hides the hardware cursor by default for
# compatibility; JediTerm needs it back or the caret is invisible while typing.
# Scoped to JediTerm so Ghostty keeps the default. Shift+Enter is unfixable
# there — JediTerm can't tell it from Enter — so use Ghostty for omp when you
# need multi-line input. See docs/omp.md → Terminal setup.
[[ "$TERMINAL_EMULATOR" == "JetBrains-JediTerm" ]] && export PI_HARDWARE_CURSOR=1

# FZF
command -v fzf >/dev/null && source <(fzf --zsh)

# zoxide — smarter `cd`. Provides `z <partial>` (jump by frecency) and `zi`
# (interactive fzf pick). Must init after plugins/compinit. `brew install zoxide`.
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# ripgrep — point rg at the stow-managed global config, which registers custom
# file types (e.g. `-trs` for Rust, and per-language `-Ttest` test-file
# exclusions). Also picked up by the snacks nvim pickers, since
# they shell out to rg. Guarded on the file existing so an unstowed `ripgrep`
# package doesn't make every rg call warn about a missing config.
# See ripgrep/.config/ripgrep/ripgreprc.
[[ -f "$HOME/.config/ripgrep/ripgreprc" ]] \
  && export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/ripgreprc"


# Git

## Dynamically detect the default branch (main/master) from the remote.
## Fast path uses local ref; slow path hits the network. Run
## `git remote set-head origin --auto` once per clone to populate the local ref.
git_base_branch() {
  local branch
  branch=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's|refs/remotes/origin/||')
  if [[ -n "$branch" ]]; then
    echo "$branch"
    return
  fi
  echo "warning: refs/remotes/origin/HEAD not set — run 'git remote set-head origin --auto'" >&2
  git remote show origin 2>/dev/null | awk '/HEAD branch/ {print $NF}' \
    || echo "main"
}

# Delete all local branches that have been merged into the current branch.
# Safe by default: skips trunk branches, the current branch, and any branch
# checked out in another worktree (git branch -d would error on those anyway).
# Uses -d (not -D) so unmerged branches are always refused.
# Remove alias from `antigen bundle git` if it exists to allow function definition
unalias gclean 2>/dev/null
gclean() {
  # Branches checked out in any worktree — deleting these would error.
  local worktree_branches
  worktree_branches=$(git worktree list --porcelain \
    | awk '/^branch / { sub("refs/heads/", "", $2); print $2 }')

  git branch --merged \
    | grep -v '^\*' \
    | grep -vE '^\s*(master|main|hotfix)\s*$' \
    | sed 's/^[[:space:]]*//' \
    | grep -Fxv "$worktree_branches" \
    | xargs -r git branch -d
}

## Git Aliases
alias gt=git  # NOTE: shadows the Graphite CLI's `gt` — remove this line if you adopt Graphite
alias ga='git add'
alias gcmp='git checkout $(git_base_branch) && git pull'
alias gcb='git checkout $(git branch | fzf)'
unalias gbd 2>/dev/null
gbd() {
  local current_branch
  current_branch=$(git symbolic-ref --quiet --short HEAD) || return
  local -a branches
  branches=("${(@f)$(git for-each-ref --format='%(refname:short)' refs/heads \
    | grep -vE '^(main|master|hotfix)$' \
    | grep -Fxv "$current_branch" \
    | fzf -m --prompt='Delete branch> ')}")
  (( ${#branches[@]} )) || return
  local branch
  for branch in "${branches[@]}"; do
    git branch -d -- "$branch" || return
  done
}
## Show diff against the default branch, optionally limited to paths.
unalias gdm 2>/dev/null
gdm() {
  local base
  base=$(git_base_branch) || return
  if (( $# )); then
    git diff "${base}..." -- "$@"
  else
    git diff "${base}..."
  fi
}
alias gs='git status'
alias gl='git log'
alias glg='git log --oneline --graph --decorate --all'
# gp = push (with push.autoSetupRemote + remote.pushDefault=origin from
# ~/.gitconfig, plain `git push` sets upstream automatically). gu = pull.
alias gp='git push'
alias gu='git pull'
alias gpf='git push --force-with-lease'
alias gc='git commit'
alias gca='git commit --amend'
# alias gca='git commit --amend --no-edit'
alias gpo='gh pr view --web'
alias gpv='gh pr view'
# Print the path of another worktree that has <branch> checked out (exit 1 if
# none, or if it is the current worktree). Skips prunable (missing) dirs.
_git_worktree_for_branch() {
  local branch="$1" line wtpath here wt
  here=$(git rev-parse --show-toplevel 2>/dev/null) || return 1
  wt=$(git worktree list --porcelain 2>/dev/null) || return 1
  while IFS= read -r line; do
    case "$line" in
      "worktree "*) wtpath="${line#worktree }" ;;
      "branch refs/heads/$branch")
        [[ "$wtpath" != "$here" && -d "$wtpath" ]] && { print -r -- "$wtpath"; return 0; }
        ;;
    esac
  done <<< "$wt"
  return 1
}
# cd into the worktree that already has <branch> checked out, with a message.
# Returns 0 if it switched, 1 if the branch isn't checked out elsewhere.
_gco_switch_worktree() {
  local dir
  dir=$(_git_worktree_for_branch "$1") || return 1
  cd -- "$dir" || return 1
  local br="$1"
  (( ${#br} > 40 )) && br="${br[1,39]}…"
  if [[ -t 2 && -z "$NO_COLOR" ]]; then
    print -u2 -r -- $'\e[32m→\e[0m \e[1;36m'"${dir:t}"$'\e[0m  \e[2m'"$br"$'\e[0m'
  else
    print -u2 -r -- "→ ${dir:t}  $br"
  fi
}
# Check out a PR (URL or number), or cd to the worktree already holding its
# head branch. The lookup only runs for a bare PR (no extra gh flags such as
# --detach/-b/--force, which must reach gh), and only for same-repo PRs that
# belong to the current repo; everything else goes straight to gh.
_gco_pr() {
  local info repo
  local -a f
  if (( $# == 1 )); then
    info=$(gh pr view "$1" --json headRefName,isCrossRepository,url \
      --jq '[.headRefName, .isCrossRepository, .url] | @tsv' 2>/dev/null)
    f=("${(@ps:\t:)info}")
    repo=$(gh repo view --json url --jq .url 2>/dev/null)
    if [[ "${f[2]}" == false && -n "$repo" && "${(L)f[3]%/pull/*}" == "${(L)repo}" ]]; then
      _gco_switch_worktree "${f[1]}" && return 0
    fi
  fi
  gh pr checkout "$@"
}

# Remove alias from `antigen bundle git` if it exists to allow function definition
unalias gco 2>/dev/null
gco() {
  local prs label
  # Linear issue URL → resolve linked GitHub PR(s), fzf-pick if multiple.
  if [[ "$1" =~ '^https://linear\.app/[^/]+/issue/([A-Z][A-Z0-9]+-[0-9]+)([/?#].*)?$' ]]; then
    local issue_id="$match[1]"
    label="PR for $issue_id"
    prs=$(linear issue view "$issue_id" --json \
      | jq -r '.attachments[]
          | select(.sourceType == "github" and (.url | test("/pull/[0-9]+(/|$)")))
          | [.metadata.number, .metadata.status, .metadata.repoName, .metadata.title, .url]
          | @tsv')
    if (( ${pipestatus[1]} != 0 )); then
      print -u2 "gco: failed to fetch Linear issue $issue_id"
      return 1
    fi
    if [[ -z "$prs" ]]; then
      print -u2 "gco: no GitHub PRs linked to $issue_id"
      return 1
    fi
  # Linear review URL → find its exact GitHub PR from the title slug.
  elif [[ "$1" =~ '^https://linear\.app/[^/]+/review/(.+)-([0-9a-f]{12})([/?#].*)?$' ]]; then
    local review_slug="$match[1]"
    local review_terms="${review_slug#*-}"
    review_terms="${review_terms//-/ }"
    label="PR for Linear review"
    local review_response
    review_response=$(linear api --variable term="$review_terms" <<'GRAPHQL'
query($term: String!) {
  searchIssues(term: $term, first: 50) {
    nodes {
      attachments {
        nodes { sourceType url metadata }
      }
    }
  }
}
GRAPHQL
)
    if (( $? != 0 )); then
      print -u2 "gco: failed to resolve Linear review $review_slug"
      return 1
    fi
    prs=$(print -r -- "$review_response" | jq -r --arg slug "$review_slug" '
      .data.searchIssues.nodes[].attachments.nodes[]
      | select(.sourceType == "github" and (.url | test("/pull/[0-9]+(/|$)")))
      | select((.metadata.title | ascii_downcase | gsub("[^a-z0-9]+"; "")) == ($slug | gsub("-"; "")))
      | [.metadata.number, .metadata.status, .metadata.repoName, .metadata.title, .url]
      | @tsv')
    if (( ${pipestatus[1]} != 0 )); then
      print -u2 "gco: failed to resolve Linear review $review_slug"
      return 1
    fi
    if [[ -z "$prs" ]]; then
      print -u2 "gco: no GitHub PR found for Linear review $review_slug"
      return 1
    fi
  # Any PR-page URL works (…/files, /changes/<range>, #discussion_r…, ?w=1):
  # everything after the PR number is stripped before gh pr checkout.
  elif [[ "$1" =~ '^(https://github\.com/[^/]+/[^/]+/pull/[0-9]+)([/?#].*)?$' ]]; then
    _gco_pr "$match[1]" "${@:2}"
    return
  else
    # Plain `gco <branch>`: jump to the worktree that has it, else check out here.
    (( $# == 1 )) && [[ "$1" != -* ]] && _gco_switch_worktree "$1" && return 0
    git checkout "$@"
    return
  fi

  local selection
  if [[ "$(print -r -- "$prs" | wc -l | tr -d ' ')" == "1" ]]; then
    selection="$prs"
  else
    selection=$(print -r -- "$prs" | fzf --delimiter=$'\t' --with-nth=1,2,3,4 --prompt="$label> ") || return
  fi
  local pr_url="${selection##*$'\t'}"
  _gco_pr "$pr_url" "${@:2}"
}

# Select an open pull request and check out its head branch.
unalias gpr 2>/dev/null
gpr() {
  local selection
  selection=$(gh pr list --limit 100 --json number,headRefName,title \
    --jq '.[] | [.number, .headRefName, .title] | @tsv' \
    | fzf --delimiter=$'\t' --prompt='PR> ') || return

  [[ -n "$selection" ]] && _gco_pr "${selection%%$'\t'*}"
}
alias gcaa='git commit -a --amend --no-edit'
alias gaa='git add --all'
alias gau='git add -u' # Add only tracked files
alias yolo='gcaa && gpf'
alias gnb='git checkout -b'
# Fetch the default branch and create/switch directly to a new branch from it.
gnbm() {
  (( $# == 1 )) || { print -u2 'usage: gnbm <branch>'; return 2; }
  local base
  base=$(git_base_branch) || return
  git fetch origin "$base" || return
  git checkout -b "$1" FETCH_HEAD
}
alias grb='git fetch origin && git rebase origin/$(git_base_branch)'
alias grbc='git rebase --continue'
alias grba='git rebase --abort'

# Stash / discard
alias gst='git stash push -u'  # incl. untracked; gst -m "msg" to label
alias gsd='git stash drop'     # latest, or gsd stash@{2}
alias gsp='git stash pop'
# Discard everything (tracked + untracked) but stay recoverable via fsck. Drops
# only if a stash was created: on a clean tree stash is a no-op and a bare drop
# would delete an OLDER stash.
gnuke() {
  local before=$(git rev-parse -q --verify refs/stash) after
  git stash push -u -m "gnuke $(date +%F-%T)" || return
  after=$(git rev-parse -q --verify refs/stash)
  [[ $after != "$before" ]] || return 0
  git stash drop -q && print "discarded; to undo: git stash apply $after"
}

# Git Functions

# Remove alias from `antigen bundle git` if it exists to allow function definition
unalias gd 2>/dev/null
# Show git diff for last n commits, default 1; a non-numeric argument is a path
gd() {
  if [ -z "$1" ]; then
    git diff
  elif [[ "$1" =~ '^[0-9]+$' ]]; then
    git diff HEAD~$1
  else
    git diff -- "$@"
  fi
}

# Remove alias from `antigen bundle git` if it exists to allow function definition
unalias gds 2>/dev/null
# Show git diff (including staged changes) for last n commits, default 1; non-numeric arguments are paths
gds() {
  if [ -z "$1" ]; then
    git diff --staged
  elif [[ "$1" =~ '^[0-9]+$' ]]; then
    git diff --staged HEAD~$1
  else
    git diff --staged -- "$@"
  fi
}
# Show diff of only the Nth commit (default: last commit), optionally limited to paths
gdn() {
  local n=1
  if [[ "$1" =~ '^[0-9]+$' ]]; then
    n="$1"
    shift
  fi
  if (( $# )); then
    git diff "HEAD~$n" "HEAD~$(($n - 1))" -- "$@"
  else
    git diff "HEAD~$n" "HEAD~$(($n - 1))"
  fi
}

# Switch to a git worktree via fzf
gw() {
  local target
  target=$(git worktree list | fzf --prompt="worktree> " | awk '{print $1}')
  [[ -n "$target" ]] && cd "$target"
}

# Inside Zed, pin Claude's palette to Zed's theme mode (dark|light|system) for
# this session only, instead of the global macOS-driven custom:active file.
claude() {
  if [[ $TERM_PROGRAM == zed ]]; then
    local mode slug
    mode=$(python3 -c '
import re,sys
t=re.sub(r"(?m)^\s*//.*$","",open(sys.argv[1]).read())
m=re.search(r"\"theme\"\s*:\s*\{[^}]*?\"mode\"\s*:\s*\"(\w+)\"",t)
print(m.group(1) if m else "system")' ~/.config/zed/settings.json 2>/dev/null)
    [[ $mode == system || -z $mode ]] && mode=$(defaults read -g AppleInterfaceStyle >/dev/null 2>&1 && echo dark || echo light)
    [[ $mode == dark ]] && slug=ayu-dark || slug=catppuccin-latte
    command claude --settings "{\"theme\":\"custom:$slug\"}" "$@"
  else
    command claude "$@"
  fi
}

# Claude / Cursor Agent aliases
alias c=claude
alias a=agent

# Silence Claude Code's "Update available!" banner on Homebrew installs
# (anthropics/claude-code#41840). `claude update` still works.
export DISABLE_AUTOUPDATER=1

# Keep the laptop awake while plugged in (-s only applies on AC power).
# Runs in the foreground; Ctrl-C to release.
awake() {
  echo "Keeping the laptop awake (display, idle, disk, system-on-AC, user-active)."
  echo "Press Ctrl-C to stop."
  caffeinate -dimsu
}

# Make a basic function called disable_dock_bounce
fix_dock() {
  defaults write com.apple.dock no-bouncing -bool TRUE
  defaults write com.apple.systempreferences AttentionPrefBundleIDs 0
  killall Dock
}

# GO environment
# GO111MODULE=on
export GOPATH=$HOME/go
export PATH="$PATH:$GOPATH/bin"
