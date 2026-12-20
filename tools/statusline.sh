#!/usr/bin/env sh
# Optional Claude Code status line for macOS/Linux (see docs/CONTINUITY.md).
# Needs jq. Reads the session JSON from stdin, prints a short line, and writes
# the context figures to the git-ignored .runtime/context.json so the PM can
# read them at checkpoints. Reads nothing else; never fails the line.
input=$(cat)
command -v jq >/dev/null 2>&1 || { echo "ctx n/a (install jq)"; exit 0; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
mkdir -p "$root/.runtime" 2>/dev/null
printf '%s' "$input" | jq -c --arg now "$now" '{
  source: "claude-code statusLine context_window",
  observedAtUtc: $now,
  usedPercentage: .context_window.used_percentage,
  remainingPercentage: .context_window.remaining_percentage,
  contextWindowSize: .context_window.context_window_size,
  model: .model.display_name,
  sessionId: .session_id
}' > "$root/.runtime/context.json" 2>/dev/null
used=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // empty' 2>/dev/null)
model=$(printf '%s' "$input" | jq -r '.model.display_name // ""' 2>/dev/null)
if [ -n "$used" ]; then printf 'ctx %s%% | %s\n' "$used" "$model"; else printf 'ctx n/a | %s\n' "$model"; fi
