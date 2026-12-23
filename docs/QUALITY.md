# How work is checked

> Status: LIVING DOCUMENT. Based on ["Rethinking Claude Code best practices"](https://claude.dev/blog/rethinking-claude-code-best-practices/) (Lydia Hallie, claude.dev blog, 16 December 2026). Its idea: instructions can be forgotten, so the important rules should also live in settings, hooks and tests. Statements marked "according to the article" were not checked against your Claude Code version.

## Layers

| Layer | What it does | Where |
| --- | --- | --- |
| Deny rules | Stop Claude's file tools from reading `.env` files and `~/.ssh`, and from editing Claude's settings, hooks and agent definitions. Also block deleting Docker volumes and force-pushing | `.claude/settings.json` |
| Stop hook | At the end of a PM turn in which code changed, runs `scripts/check.sh`. If it fails, Claude must deal with it before stopping, up to 3 tries in a row | `.claude/hooks/on-stop.sh` |
| `scripts/check.sh` | The full fast check: typecheck, lint, unit tests | Written in the first plan's first task |
| Acceptance tests | User-level tests for "done", written before the code and then locked | `tests/acceptance/` (after D-003) |
| `verify` skill | Start the app with test data and try the change like a user | `.claude/skills/verify/SKILL.md` |
| Independent review | QA and the auditor check work they did not write, using `REVIEW.md` | `docs/reviews/` |
| Owner acceptance | You see the real result and decide | DECISIONS |

## What these protections do not do

- Deny rules apply to Claude's own file tools and to commands that match their text. A shell command written differently (for example `cat .env`) is not matched; it still goes through the normal permission question. They are a safety net, not a guarantee.
- According to the article, Claude Code's sandbox (which limits files and network at the operating-system level) is not available on native Windows.
- The hook runs `scripts/check.sh` without asking, outside any sandbox, and `check.sh` is project code. Whoever can edit it controls what runs at the end of each turn. That is why it is locked after it is written (below). The lock covers only that file: what it calls (package scripts, test files, configuration) stays editable by agents, so treat the hook as a convenience check, not a security boundary.
- The hook sees only the main project folder, and only when it is the root of its own git repository. It does not see work in `.worktrees/` or inside a nested git repository; those tasks run the check themselves before handing off.

## `scripts/check.sh`

D-003 (the technology decision) authorises it; the tech-lead writes it in the first task of the first plan (D-004):
- it works from a fresh clone, installs dependencies only when needed, and runs every fast check;
- it lists each failure and exits non-zero on any failure;
- it takes under about two minutes, because it runs at the end of every turn that changed code. Slow checks (end-to-end, browser) stay in the task's definition of done. The hook gives up on a run after 300 seconds;
- the "Full check" line in AGENTS.md points to it.

## How the hook behaves

- No `scripts/check.sh` yet, or only `docs/`, `inputs/` or `*.md` changed, or the code already passed: it does nothing.
- The check fails: Claude gets the last 60 log lines and continues. The PM does not fix application code itself: it passes the failure to the specialist who owns the files, or reports it to you.
- A fourth failure in a row in the same turn, after Claude's three tries: the hook stops insisting and writes `.runtime/check/GAVE_UP`. That last failure is not shown to Claude, so the PM checks for that file before saying any work is done and when a session resumes, and then reports the failure and the log to you.
- The same failing code in a later turn (for example, when you just reply to a question) is not checked again until the code changes.
- A run that did not finish (timeout) counts as a failure once, with a note.
- Anything the check prints reaches Claude's context, so the check must never print secrets.

## Locking what agents should not change

Some files must change only with your decision. After they are written and committed, you add a few deny rules. The PM saves a complete new `settings.json` as `docs/settings-proposed.json` for you to review, and gives you one copy command to run in a terminal on your computer (it cannot be done from Telegram), so you never edit JSON by hand:

1. After the first task writes `scripts/check.sh` and the `verify` commands: `Edit(/scripts/check.sh)` and `Edit(/.claude/skills/**)`. (Agent definitions, `.claude/commands/` and the hooks are locked from the start.)
2. After you see and approve the acceptance tests: `Edit(/tests/acceptance/**)`.

Changing a locked file later is a decision you make: you remove the rule (again with a file the PM prepares), the change is made, and you lock it again. The deny rules stop Claude's file tools from editing the settings file, so agents do not loosen their own limits that way; a shell command that tried would still need your permission.

## Review effort by risk

- Text or documentation only: the checks pass and the PM reviews it.
- Normal product change: QA, plus the owner's acceptance for anything visible.
- Data, security, money or migrations, or any anomaly: QA and the auditor, then the owner's acceptance.

## Your smoke test (once, before relying on it)

The hook script was run with bash in temporary repositories on Windows (Git Bash); the deny rules and the hook were not tested inside a live Claude Code session. In a throwaway copy of a project that has a `scripts/check.sh`:
1. Ask Claude to read a test `.env` file at the top and one inside a subfolder, to edit `.claude/settings.json`, and to edit a file in `.claude/agents/`: all should be refused.
2. Make `scripts/check.sh` fail (for example `exit 1`) and change a code file: at the end of the turn Claude should see the failure and continue, and stop insisting after 3 tries.
3. Type `/hooks` to see that the `Stop` hook is loaded.
On Windows, this also shows whether Claude Code finds the Git `bash` that runs the hook.

## Optional, decided by the owner

- **CI on GitHub:** an example workflow is in [ci/check.yml.example](ci/check.yml.example). For a private repository, check GitHub's current prices for Actions minutes and branch protection first. This is a cost decision.
- **Cloud sessions and Projects:** these run tasks on Anthropic's machines from a copy of the repository. According to the article, a Project thread does not read `.claude/settings.json`, so the deny rules and the hook above do not apply there. Ask the PM for a proposal before using them, especially with private data.
- **Prompt audit:** `/doctor prompt-audit`, if your Claude Code version has it, checks these instructions against the current model and changes nothing without your approval. Run it after a model change.
