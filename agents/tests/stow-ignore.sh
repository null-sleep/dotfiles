#!/bin/bash
# The agents package must stow only skills: its setup script and tests are
# ignored, and the vendored Obsidian skills are linked.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

out="$(stow -n -v --no-folding -d "$ROOT" -t "$TMP" agents 2>&1)"

for leak in setup-obsidian-tools.sh stow-ignore.sh; do
  case "$out" in *"$leak"*) fail "$leak would be stowed into the home directory" ;; esac
done
for skill in obsidian-markdown obsidian-bases json-canvas obsidian-cli obsidian-headless defuddle knap; do
  case "$out" in *".agents/skills/$skill/SKILL.md"*) ;; *) fail "$skill/SKILL.md would not be stowed" ;; esac
done

printf 'agents-stow tests: ok\n'
