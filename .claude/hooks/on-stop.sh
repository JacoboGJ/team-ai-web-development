#!/usr/bin/env bash
# Stop hook: when code changed since the last passing check, run scripts/check.sh.
# Exit 0: Claude may stop. Exit 2: the check failed; Claude reads stderr and tries again.
# Any other exit code tells Claude Code that this hook itself is broken, so the script
# avoids them. Docs-only turns (docs/, inputs/, *.md) are skipped, so conversation
# turns stay fast. State lives in the git-ignored .runtime/check/.
set -u
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || { echo "on-stop: project dir not found"; exit 0; }

check=scripts/check.sh
state=.runtime/check
max_tries=3

# Before the technology decision there is nothing to check.
if [ ! -f "$check" ]; then echo "on-stop: no $check yet, nothing to check"; exit 0; fi
if ! git rev-parse --git-dir >/dev/null 2>&1; then echo "on-stop: not a git repository, skipped"; exit 0; fi
mkdir -p "$state" 2>/dev/null || { echo "on-stop: cannot create $state, skipped"; exit 0; }

# Fingerprint of the current code (working tree, ignoring docs and git-ignored files).
rm -f "$state/index"
fp=$(GIT_INDEX_FILE="$state/index" git add -A -- . ':(exclude)docs' ':(exclude)inputs' ':(exclude)*.md' 2>/dev/null \
  && GIT_INDEX_FILE="$state/index" git write-tree 2>/dev/null)
rm -f "$state/index"
if [ -z "$fp" ]; then echo "on-stop: could not fingerprint the code, skipped"; exit 0; fi

if [ "$(cat "$state/last-pass" 2>/dev/null)" = "$fp" ]; then
  echo "on-stop: no code change since the last passing check"
  exit 0
fi

if bash "$check" >"$state/last.log" 2>&1; then
  echo "$fp" >"$state/last-pass"
  rm -f "$state/tries"
  echo "on-stop: scripts/check.sh passed"
  exit 0
fi

# Count failures per code state; give up after max_tries so Claude does not loop.
last_fp=; tries=0
[ -f "$state/tries" ] && read -r last_fp tries <"$state/tries"
[ "${last_fp:-}" = "$fp" ] || tries=0
tries=$(( ${tries:-0} + 1 ))
echo "$fp $tries" >"$state/tries"

if [ "$tries" -gt "$max_tries" ]; then
  echo "on-stop: check still failing after $max_tries tries; stopped retrying (log: $state/last.log)"
  exit 0
fi

{
  echo "scripts/check.sh failed (try $tries of $max_tries). Last lines of $state/last.log:"
  tail -n 60 "$state/last.log"
  echo
  echo "Fix the cause. If a check is wrong or something it needs is unreachable, do not work around it: stop and say what is blocking you."
  [ "$tries" -eq "$max_tries" ] && echo "This is the last automatic retry. If it still fails, report the failure and the log to the owner."
} >&2
exit 2
