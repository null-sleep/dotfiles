#!/bin/bash
# Run the PR shortcuts against a tiny local Git repository and fixed PR metadata.
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
TMP=$(mktemp -d)
TMP=$(cd "$TMP" && pwd -P)
trap 'rm -rf "$TMP"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
export GIT_AUTHOR_NAME=Fixture GIT_AUTHOR_EMAIL=fixture@example.invalid
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL
export PATH="$ROOT/.local/bin:$PATH"
remote="$TMP/origin.git"
git init -q --bare --initial-branch=main "$remote"
tree=$(git -C "$remote" mktree </dev/null)
base=$(git -C "$remote" commit-tree "$tree" -m base)
head=$(git -C "$remote" commit-tree "$tree" -p "$base" -m PR)
ahead=$(git -C "$remote" commit-tree "$tree" -p "$head" -m local)
git -C "$remote" update-ref refs/heads/main "$base"
git -C "$remote" update-ref refs/pull/42/head "$head"
git -C "$remote" update-ref refs/heads/fixture-ahead "$ahead"
git clone -q "$remote" "$TMP/client"
cd "$TMP/client"
git config "url.$remote.insteadOf" https://github.com/example/project

zsh -f -s -- "$ROOT/.zshrc_config.zsh" "$TMP" "$base" "$head" "$ahead" <<'ZSH'
# Load the PR functions without starting unrelated prompt and editor plugins.
source <(sed -n '/^_is_pr_link() {/,/^alias gcaa=/{ /^alias gcaa=/d; p; }' "$1")
setopt errexit
scratch=$2 base=$3 pr_head=$4 ahead=$5
fixture_base=https://github.com/example/project
link=$fixture_base/pull/42
fixture_state=MERGED fixture_cross=false fixture_branch=dev/deleted-topic
fail() { print -ru2 -- "$*"; exit 1; }
assert_checkout() {
  [[ $(git -C "$1" branch --show-current) == "$2" && $(git -C "$1" rev-parse HEAD) == "$3" ]] ||
    fail "expected $2 at $3 in $1"
}
gh() {
  case "$1:$2" in
    pr:view)
      if [[ "$*" == *headRefOid* ]]; then
        printf '%s\t%s\t%s\t%s\t%s\n' "$fixture_branch" "$fixture_cross" "$link" "$fixture_state" "$pr_head"
      else
        print -rl -- "${@:3}"
      fi
      ;;
    repo:view) print -r -- "$fixture_base" ;;
    pr:checkout) return 0 ;; # Native gh can report success on an already-ahead branch.
    *) fail "unexpected gh call: $*" ;;
  esac
}

gco "$link/files?view=1#comment"
assert_checkout . "$fixture_branch" "$pr_head"
git switch -q main
fixture_state=CLOSED fixture_cross=true
gpr -b review "$link"
assert_checkout . review "$pr_head"
gpr --worktree "$scratch/second" --branch=review-wt "$link"
assert_checkout "$scratch/second" review-wt "$pr_head"
assert_checkout . review "$pr_head"
gpr -b review-wt --worktree="$scratch/second" "$link"
assert_checkout "$scratch/second" review-wt "$pr_head"
gpr "$link" --detach=true
assert_checkout . '' "$pr_head"

fixture_cross=false
git update-ref "refs/heads/$fixture_branch" "$ahead"
git switch -q main
if gco "$link" 2>"$scratch/error"; then fail 'accepted a local branch ahead of the PR'; fi
assert_checkout . main "$base"
[[ $(git rev-parse "refs/heads/$fixture_branch") == "$ahead" ]] || fail 'modified the ahead branch'
git worktree add -q "$scratch/original" "$fixture_branch"
if gco "$link" 2>"$scratch/error"; then fail 'reused a worktree at the wrong revision'; fi
assert_checkout . main "$base"
assert_checkout "$scratch/original" "$fixture_branch" "$ahead"
git -C "$scratch/original" reset --hard "$pr_head" >/dev/null
gco "$link"
[[ "$PWD" == "$scratch/original" ]] || fail 'did not reuse a worktree at the PR head'

fixture_state=OPEN
git switch -q -c local-ahead "$ahead"
if gpr "$link" 2>"$scratch/error"; then fail 'accepted a native checkout at the wrong revision'; fi
assert_checkout . local-ahead "$ahead"

template="$link/files"
expected=$(printf '%s\n' --json url --template "$template" "$link")
[[ $(gpv --json url --template "$template" "$link/changes") == "$expected" ]] || fail 'view rewrote a flag value or missed the selector'
expected=$(printf '%s\n' --web "--template=$template" "$link")
[[ $(gpo "--template=$template" "$link/files") == "$expected" ]] || fail 'browser view changed an option value'
[[ $(pr-url 'https://linear.review/example/project/pull/42#comment') == "$link" ]] || fail 'ID-bearing link should not need confirmation'
if pr-url 'https://linear.app/example/review/test-title-abcdef012345' 2>"$scratch/error"; then
  fail 'headless title-only review was accepted'
fi
grep -Fq 'needs terminal confirmation' "$scratch/error"
print 'PR command tests: ok'
ZSH
