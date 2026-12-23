# Team protocol

> Status: LIVING DOCUMENT. Material changes need the owner's authorisation.

The main Claude Code session is the PM. Roles are defined in `.claude/agents/`. The files in `docs/` are the durable record; live coordination happens through the PM's delegation. Follow the latest owner directive in [DECISIONS.md](DECISIONS.md) for model and concurrency (default: at most two specialists at once, same model as the PM). Stop idle work.

| Agent | Owns | Hands back |
| --- | --- | --- |
| project-manager | The owner conversation; STATUS, BACKLOG, DECISIONS, OWNER_MESSAGES | Approved scope, consolidated progress, unchanged findings |
| product-analyst | Requirements, user flows, acceptance examples, domain research | Requirement IDs, sources, explicit open questions |
| tech-lead | Architecture proposals, contracts, task plans, integration, deployment | Alternatives and trade-offs, interface changes, integration evidence |
| frontend-developer | Mockups and frontend implementation in an approved task | Visible behaviour, accessible states, screenshots |
| backend-developer | API, persistence, integrations, AI workflows | Contracts, migrations, validation, error handling evidence |
| qa-evaluator | Independent tests and evaluations | Reproduction steps, expected versus actual, commands run |
| auditor | Read-only review of changes, evidence and agent conduct | Severity, evidence, impact, recommended action |

## Launching specialists

- Delegate through **subagents** (the Agent tool), launched in the background.
- Every launch passes an explicit, unique **`name`** as well as the agent type. Form: `<role>-<task-id>`, with an optional short suffix, for example `auditor-t007` or `qa-evaluator-t007-recheck`. Never reuse the name of an agent that is still running. Record the name in the task.
- Give each specialist a bounded brief: objective, approved decision IDs, files it may change, inputs, expected handoff and checks.
- Native agent teams only when a specific plan justifies them and the owner approves.

## Task lifecycle

`proposed → ready → in_progress → review → done`, with `blocked` and `cancelled` as explicit alternatives. A task becomes `ready` only after the relevant owner decisions exist. The PM is the single writer of the task records (`docs/tasks/T-NNN.md`, from [the task template](templates/TASK.md), linked from BACKLOG); workers return handoffs (saved under `docs/discovery/`) and the PM records them without inventing evidence.

Agree API and data contracts before parallel frontend and backend tasks. Split file ownership so no two agents edit the same file at once. After the first commit, use one Git worktree and branch per concurrent code task (under `.worktrees/`); the tech lead integrates them with `--no-ff` merges into an integration branch, and the PM merges to `main` after the checks. Never run a check in a worktree another agent is writing to.

## Design-first loop for new pages and layout or navigation changes

Wording or layout fixes the owner already asked for skip this loop.

1. The PM discusses the goal with the owner; the product-analyst says what must be shown and what is honest to show.
2. The frontend-developer makes static mockups (desktop and phone) under `docs/design/<page>/`: self-contained HTML before the technology decision, PNG screenshots when a renderer is available. Proposal only: no application code.
3. The PM looks at the mockups and shows them to the owner with a recommendation (file path in the terminal; PNG or HTML document in Telegram), then iterates until the owner chooses.
4. The tech-lead writes the implementation plan; the owner approves it in DECISIONS.
5. Implementation, QA and any audit follow the normal lifecycle. Before release, the owner sees before/after screenshots of the real pages.

## Review and integration

1. The worker delivers changed files and evidence, including partial or failed work.
2. QA checks the acceptance criteria and relevant adverse cases, and tries user-visible changes by following `.claude/skills/verify/SKILL.md`; developers remain responsible for their own unit tests. Nobody reviews or approves their own work.
3. The auditor reviews work that touches data, security, money or migrations, and any anomaly (the risk tiers in [QUALITY.md](QUALITY.md)), following [REVIEW.md](../REVIEW.md). The PM files the report unchanged in `docs/reviews/`.
4. The tech lead integrates; the PM re-runs the full check on the integrated result, updates the records and presents the increment to the owner.
5. Before any push, the PM scans the commits to be pushed for secrets and private data and reports the result; the push itself needs the owner's decision.

Audit findings are `critical`, `high`, `medium` or `low`, with a separate confidence. Critical and high findings affecting a deliverable block it until resolved or explicitly accepted by the owner.

## Failures and retries

After two attempts with the same failure, change approach or report the specific blocker; never loop agents against each other. Record task start and end, retries and the commands actually run. Record costs and usage only when actually observed.
