#!/usr/bin/env sh
# Starts the Project Manager in the terminal.
cd "$(dirname "$0")" || exit 1
command -v claude >/dev/null 2>&1 || { echo "Claude Code is not on PATH. See START_HERE.md."; exit 1; }
exec claude "Read AGENTS.md and docs/CONTINUITY.md. If docs/STATUS.md shows the project has not started, run the first-session protocol in START_HERE.md. Otherwise recover the state from STATUS, DECISIONS, BACKLOG, the checkpoints and Git, tell me briefly where we are and continue the next authorised step. Keep partial changes and pending decisions; do not repeat completed work." --agent project-manager
