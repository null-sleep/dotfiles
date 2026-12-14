#!/bin/bash
# Idempotent setup for the npm CLIs behind the vendored Obsidian skills.
# Run after `brew bundle` (node, obsidian).
#
#   defuddle, knap, ob  -> npm global installs (skipped when already on PATH)
#
# Set OBSIDIAN_APP to override the app path. The `obsidian` CLI is not installed here: `zsh/.local/bin/obsidian` is a
# tracked symlink to the app's bundled CLI (like `rcmd` and `tabularis`), put
# on PATH by `stow zsh`. It also needs "Command line interface" turned on in
# Obsidian (Settings > General > Advanced), which is app state this script
# cannot set; it only reports when the CLI answers "not enabled".

set -euo pipefail

APP_CLI="${OBSIDIAN_APP:-/Applications/Obsidian.app}/Contents/MacOS/obsidian-cli"

if ! command -v npm >/dev/null 2>&1; then
  echo "Error: npm not found; run 'brew bundle' first." >&2
  exit 1
fi

if [ ! -x "$APP_CLI" ]; then
  echo "Obsidian app not found at $APP_CLI; run 'brew bundle' first." >&2
  exit 1
fi

# Pinned to the versions reviewed with the vendored skills. Bump deliberately.
for spec in defuddle:defuddle@0.19.13 knap:knap@0.6.0 ob:obsidian-headless@0.0.14; do
  cmd="${spec%%:*}"
  pkg="${spec#*:}"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "$cmd already installed"
  else
    npm install -g "$pkg"
  fi
done

out=$("$APP_CLI" help 2>&1 || true)
case "$out" in
  *"not enabled"*)
    echo "Next: turn on Settings > General > Advanced > Command line interface in Obsidian." ;;
  *"Usage:"*)
    echo "obsidian CLI ready" ;;
  *)
    echo "obsidian CLI not responding; open the Obsidian app and re-run." ;;
esac
