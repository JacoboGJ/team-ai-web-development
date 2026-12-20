# Usage and session continuity

> Status: LIVING DOCUMENT. The margins below are project defaults, not guarantees about any plan or product.

## Two separate limits

- **Context:** the conversation's working space. According to the Claude Code best-practices article cited in [QUALITY.md](QUALITY.md), Claude Code now manages it automatically, so there is no need to plan refreshes or compactions. Details can still be lost when it summarises, which is why decisions and evidence live in files.
- **Plan usage:** `/usage` shows your plan's usage and reset times. Subagents use the same allowance as the main session.

The PM reports only usage it actually observed (from `/usage`, `/context`, the optional status line file or the owner), with its source and time. Otherwise it writes `unknown`. It never infers a percentage from the number of messages, tokens or agents.

### Optional: let the PM see the context figure

`tools/statusline.ps1` (Windows) and `tools/statusline.sh` (macOS/Linux, needs `jq`) show the context use in the status line and write it to the git-ignored `.runtime/context.json`. The deny rules stop agents from editing Claude's settings files, so the owner enables it by creating `.claude/settings.local.json` (personal, not committed) with:

```json
{
  "statusLine": {
    "type": "command",
    "command": "powershell -NoProfile -ExecutionPolicy Bypass -File tools/statusline.ps1"
  }
}
```

On macOS/Linux use `"command": "sh tools/statusline.sh"`. If `settings.local.json` already exists, add the `statusLine` key to it instead of replacing the file.

## Work in recoverable units

1. Before delegating, record the task's objective, approved decision IDs, file ownership, next deliverable and expected checks in the task record.
2. Split substantial work into units with a durable result: a finding, a contract, a coherent edit or a finished test batch. Save a checkpoint about every 10-15 minutes of active work and always at each unit boundary.
3. Workers save their deliverables in their assigned files and report a compact checkpoint. Read-only roles return findings for the PM to save. Partial results are reported, not withheld.
4. Keep the files a new session reads small: STATUS holds one page and only the latest checkpoint; older checkpoints go to `docs/archive/STATUS-YYYY-MM.md`, and `done` or `cancelled` backlog rows to `docs/archive/BACKLOG-done.md`. DECISIONS rows stay short and link to the full record.
5. Before pausing, exiting or a known usage reset: save the checkpoint, note active workers and running commands, and leave one concrete next action. Never mark unfinished work `done` to get a clean handoff.
6. Commit coherent changes locally. A checkpoint may describe uncommitted or failing work; never force a commit, discard changes, push or publish just to close a session.

## Usage margins

| Observed condition | Action |
| --- | --- |
| A plan window around 70% | Save a checkpoint; reduce concurrent work; choose small, finishable units. Tell the owner the observed figure and reset time. |
| A plan window around 85% | Do not start another long unit. Save progress and report what remains and the reset time. |
| Usage exhausted or process interrupted | Keep the files. When access returns, follow the recovery steps; do not retry in a loop. |
| Usage unknown | Say so. Work in small units with regular checkpoints. |

Never silently change the model, enable paid overflow or change the subscription.

## Resume after a stop

1. Make sure the old session has ended before starting another one with the same Telegram bot, and that no worker from the old session is still writing.
2. Start again with `START.cmd` / `sh start.sh` or the Telegram launcher (new session that recovers from the files), or continue the last conversation with `RESUME.cmd` / `sh resume.sh` (terminal) or `RESUME-TELEGRAM.cmd` / `sh resume-telegram.sh`.
3. The PM reads AGENTS.md, STATUS, the relevant DECISIONS, the active BACKLOG entries and their checkpoints, then `git status` and the relevant diffs. It identifies partial files, uncommitted work and commands whose outcome is unknown. If `.runtime/check/GAVE_UP` exists, the end-of-turn check failed three times in a row: it reports that to the owner with `.runtime/check/last.log`.
4. It checks whether workers or jobs are still running and whether their outputs exist. A resumed conversation does not mean the workers resumed. Only unfinished work is reassigned, with explicit file ownership.
5. It rechecks only the uncertain operation, then continues the recorded next action within the approved scope. It does not repeat completed discovery or infer success from an interrupted command.

Suggested recovery message (the START launchers send an equivalent one; the RESUME launchers continue the last conversation without a new message):

```text
Read AGENTS.md and docs/CONTINUITY.md. Recover the state from STATUS, DECISIONS, BACKLOG, the checkpoints and Git. Tell me briefly where we are and continue the next authorised step. Keep partial changes and pending decisions; do not repeat completed work.
```

## References

[Costs and context management](https://code.claude.com/docs/en/costs) · [Resuming conversations](https://code.claude.com/docs/en/common-workflows#resume-previous-conversations). Product behaviour and plan limits change; current telemetry wins over any figure written here.
