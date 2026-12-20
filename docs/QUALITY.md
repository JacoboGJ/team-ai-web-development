# How work is checked

> Status: LIVING DOCUMENT. Based on Anthropic's article "Rethinking Claude Code best practices" (December 2026). Instructions can be forgotten; checks that run by themselves cannot. So the important rules here are enforced by settings, a hook and tests, not only by text.

## Layers

| Layer | What it does | Where |
| --- | --- | --- |
| Deny rules | Block reading `.env` files and `~/.ssh`, editing Claude's settings and hooks, deleting Docker volumes and force-pushing | `.claude/settings.json` |
| Stop hook | At the end of each PM turn in which code changed, runs `scripts/check.sh`. If it fails, Claude must fix it before stopping (3 tries at most) | `.claude/hooks/on-stop.sh` |
| `scripts/check.sh` | The full fast check: typecheck, lint, unit tests | Written after D-003 |
| Acceptance tests | User-level tests for "done", written before the code and then locked | `tests/acceptance/` (after D-003) |
| `verify` skill | Start the app with test data and try the change like a user | `.claude/skills/verify/SKILL.md` |
| Independent review | QA and the auditor check work they did not write, using `REVIEW.md` | `docs/reviews/` |
| Owner acceptance | You see the real result and decide | DECISIONS |

## `scripts/check.sh` (after D-003)

The PM has the tech-lead write it as part of D-003's first task:
- it works from a fresh clone, installs dependencies only when needed, and runs every fast check;
- it lists each failure and exits non-zero on any failure;
- it takes under about two minutes, because it runs at the end of every turn that changed code. Slow checks (end-to-end, browser) stay in the task's definition of done;
- the "Full check" line in AGENTS.md points to it.

The hook skips turns that changed only `docs/`, `inputs/` or `*.md`, and code that already passed. It sees only the main folder; tasks in `.worktrees/` still run the check themselves before handing off. Hooks run on your computer, outside any sandbox, so `check.sh` must only run the project's own tests.

## Locking acceptance tests

1. The QA evaluator writes the acceptance tests first; they fail until the feature exists.
2. The PM shows the owner what they test, and commits them.
3. The owner adds `"Edit(/tests/acceptance/**)"` to the deny list in `.claude/settings.json` (agents cannot edit that file). Changing an acceptance test afterwards is a decision the owner makes.

## Settings changes

Agents cannot edit `.claude/settings.json`, `.claude/settings.local.json` or the hooks. When a change is needed (a permission rule, the status line, the acceptance lock), the PM explains it, gives the exact lines, and the owner pastes them. That keeps a confused agent from loosening its own limits.

## Review effort by risk

- Text or documentation only: the checks pass and the PM reviews it.
- Normal product change: QA, plus the owner's acceptance for anything visible.
- Data, security, money or migrations: QA and the auditor, then the owner's acceptance.

## Optional, decided by the owner

- **CI on GitHub:** an example workflow is in [ci/check.yml.example](ci/check.yml.example). For a private repository, check GitHub's current prices for Actions minutes and branch protection first. This is a cost decision.
- **Sandbox:** Claude Code's sandbox limits files and network at the operating-system level on macOS, Linux and WSL2. According to the article it is not available on native Windows.
- **Cloud sessions and Projects:** these run tasks on Anthropic's machines from a copy of the repository. According to the article, a Project thread does not read `.claude/settings.json`, so the deny rules and the hook above do not apply there. Ask the PM for a proposal before using them, especially with private data.
- **Prompt audit:** `/doctor prompt-audit`, if your Claude Code version has it, checks these instructions against the current model and changes nothing without your approval. Run it after a model change.
