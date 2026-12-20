#!/usr/bin/env sh
# Continues the last conversation in this folder, with Telegram. See docs/CONTINUITY.md.
cd "$(dirname "$0")" || exit 1
command -v claude >/dev/null 2>&1 || { echo "Claude Code is not on PATH. See START_HERE.md."; exit 1; }
command -v bun >/dev/null 2>&1 || { echo "Bun is not on PATH. The official Telegram plugin needs it. See docs/TELEGRAM.md."; exit 1; }
echo "Close the previous session first. Only one session per bot."
echo "When it has started, send any message to your bot: the PM replies there."
claude --continue --agent project-manager --channels plugin:telegram@claude-plugins-official || {
  echo "It could not continue. If there is no saved conversation, use 'sh start-telegram.sh' instead."
  exit 1
}
