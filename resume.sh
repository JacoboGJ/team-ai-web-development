#!/usr/bin/env sh
# Continues the last conversation in this folder. See docs/CONTINUITY.md.
cd "$(dirname "$0")" || exit 1
command -v claude >/dev/null 2>&1 || { echo "Claude Code is not on PATH. See START_HERE.md."; exit 1; }
claude --continue --agent project-manager || {
  echo "It could not continue. If there is no saved conversation, use 'sh start.sh' instead."
  exit 1
}
