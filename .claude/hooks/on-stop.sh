#!/usr/bin/env bash
# Stop hook: at the end of a turn in which code changed, run scripts/check.sh.
# Exit 0: Claude may stop. Exit 2: the check failed; Claude reads stderr and continues.
# It never uses another exit code, because Claude Code would treat the hook as broken.
# A convenience check, not a security boundary: scripts/check.sh is project code (docs/QUALITY.md).
# State lives in the git-ignored .runtime/check/: "last" = "<fingerprint> pass|fail|running",
# "fails" = failures in the current retry chain, GAVE_UP = written when the cap is reached.
set -u
input=$(cat 2>/dev/null || true)
chain=0   # 1 when Claude is already continuing because of this hook (stop_hook_active)
if printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then chain=1; fi

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || { echo "on-stop: project folder not found, skipped"; exit 0; }
check=scripts/check.sh
state=.runtime/check
max=3

if [ ! -f "$check" ]; then echo "on-stop: no $check yet, nothing to check"; exit 0; fi
prefix=$(git rev-parse --show-prefix 2>/dev/null) || { echo "on-stop: not a git repository, skipped"; exit 0; }
if [ -n "$prefix" ]; then
  echo "on-stop: the project folder is not the root of its git repository, skipped"; exit 0
fi
mkdir -p "$state" 2>/dev/null || { echo "on-stop: cannot create $state, skipped"; exit 0; }

# Fingerprint of the code: the working tree outside docs/, inputs/ and *.md, git-ignored files excluded.
rm -f "$state/index"
fp=$(GIT_INDEX_FILE="$state/index" git add -A -- . ':(exclude)docs' ':(exclude)inputs' ':(exclude)*.md' 2>/dev/null \
  && GIT_INDEX_FILE="$state/index" git write-tree 2>/dev/null)
rm -f "$state/index"
if [ -z "$fp" ]; then echo "on-stop: could not fingerprint the code (nested git repository?), skipped"; exit 0; fi

last_fp=; last_result=
[ -f "$state/last" ] && read -r last_fp last_result <"$state/last"
fails=0
[ "$chain" -eq 1 ] && [ -f "$state/fails" ] && read -r fails <"$state/fails"
case "$fails" in ''|*[!0-9]*) fails=0 ;; esac

note=
if [ "$last_fp" = "$fp" ] && [ "$last_result" = pass ]; then
  echo "on-stop: no code change since the last passing check"; exit 0
elif [ "$last_fp" = "$fp" ] && [ "$last_result" = fail ] && [ "$chain" -eq 0 ]; then
  echo "on-stop: same failing code as before, already reported; not re-run"; exit 0
elif [ "$last_fp" = "$fp" ] && [ "$last_result" = running ]; then
  note="The previous run of $check on this code did not finish, probably stopped by the hook timeout. Keep check.sh under about two minutes."
elif [ "$last_fp" = "$fp" ] && [ "$last_result" = fail ]; then
  note="The code has not changed since the last failed run."
else
  echo "$fp running" >"$state/last"
  if bash "$check" >"$state/last.log" 2>&1; then
    echo "$fp pass" >"$state/last"
    rm -f "$state/fails" "$state/GAVE_UP"
    echo "on-stop: $check passed"
    exit 0
  fi
fi
echo "$fp fail" >"$state/last"

fails=$((fails + 1))
echo "$fails" >"$state/fails"
[ "$fails" -eq 1 ] && rm -f "$state/GAVE_UP"   # a new failing chain replaces an older give-up
if [ "$fails" -gt "$max" ]; then
  echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) check still failing after $max tries; log: $state/last.log" >"$state/GAVE_UP"
  echo "on-stop: gave up after $max tries (see $state/GAVE_UP)"
  exit 0
fi

{
  echo "$check failed (try $fails of $max). ${note}"
  if [ -f "$state/last.log" ]; then echo "Last lines of $state/last.log:"; tail -n 60 "$state/last.log"; fi
  echo
  echo "Fix the cause if the failing files are yours. If they belong to a task another agent is running, do not edit them: tell that task's owner or report it. If a check is wrong or something it needs is unreachable, do not work around it: say what is blocking you."
  if [ "$fails" -eq "$max" ]; then echo "This is the last automatic retry. A further failure will not be shown to you: before saying the work is done, check that .runtime/check/GAVE_UP does not exist, and if it does, report the failure and $state/last.log to the owner."; fi
} >&2
exit 2
