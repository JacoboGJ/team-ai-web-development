# How it works

> Status: LIVING DOCUMENT. The way of working of Team AI · Web Development, explained for the owner and for anyone reading the repository.

## The idea in one paragraph

You (the **owner**) decide **what** gets built and **whether** it is good. The **Project Manager** (PM) decides **how to organise** the work, and the specialists do it. Between you and the team there is one conversation, in your language, where the PM brings you clear options and a recommendation, and you answer. Everything that matters is written down in Markdown files, so nothing depends on anyone's memory.

## The people in the room

| Role | Think of it as | Writes code? | Typical output |
| --- | --- | --- | --- |
| **You (Product Owner)** | The client and the final judge | No | Decisions, feedback, acceptance |
| **project-manager** | Your single point of contact | No (only records) | Proposals, plans, progress messages, the records |
| **product-analyst** | The person who asks "what exactly do you need?" | No | Requirements, user flows, acceptance examples |
| **tech-lead** | The architect | Yes (integration) | Technology options, contracts, task plans |
| **frontend-developer** | The designer and UI builder | Yes | Mockups, pages, screenshots |
| **backend-developer** | The data and API builder | Yes | API, database, integrations |
| **qa-evaluator** | The independent tester | Tests only | Test results, reproduction steps |
| **auditor** | The inspector | No (read-only) | Audit reports with findings |

The PM launches each specialist as a **subagent with a name** (for example `qa-evaluator-t012`), so you can see who is working. By default at most two specialists work at the same time: it keeps usage under control and the work reviewable.

## The flow

```mermaid
flowchart TD
  A[Your idea] --> B[PM asks a few questions]
  B --> C[Proposal with options and a recommendation]
  C -->|you answer| D{Approved?}
  D -->|no or adjust| C
  D -->|yes, recorded with your words| E[Task plan]
  E --> F[Specialists build in small tasks]
  F --> G[QA tests independently]
  G -->|normal change| I[PM shows you the real result]
  G -->|data, security, money, migrations or any anomaly| H[Auditor reviews]
  H --> I
  I -->|you accept| J[Done, next increment]
  I -->|changes| E
```

### The first decisions

| ID | Decision | Typical question from the PM |
| --- | --- | --- |
| U-001 | Language | "Which language do you want to use with me?" |
| D-001 | MVP | "Option A does X and leaves Y for later; option B… I recommend A. Which one?" |
| D-002 | Design direction | "Here are two mockups. Which one feels right?" |
| D-003 | Technology, data, hosting, cost | "I recommend a local app, no monthly cost, data on your computer. OK, or should it be online?" |
| D-004 | First task plan | "Ten tasks, about this much work, checks at the end. Do you approve?" |

Later increments get their own plan decision (D-005, D-006…). Short owner directives ("max two agents", "keep it simple") are recorded as **U-nnn**.

## What needs your "yes", and what does not

| Needs your decision | The team just does it |
| --- | --- |
| What goes into the product, and big changes to it | Detailed implementation and bug fixes inside an approved plan |
| The design direction and visible changes | Small wording or layout fixes you already asked for |
| Technology, data ownership, hosting, costs | Libraries and configuration consistent with the approved stack |
| Each task plan | Assigning and ordering tasks inside the plan |
| Publishing, pushing, sharing, paid services | Local checks, local commits, drafts |

A **proposal is never an approval**. Your answer is recorded with your own words, the date and what it authorises. Silence or "I'll look later" is not a yes.

## How a feature is built

1. **Design first.** For a new page, or a change to layout or navigation, the frontend developer makes static mockups (simple pages you open in your browser, or screenshots). You choose before code is written. Small wording or layout fixes you already asked for go straight in.
2. **Contract first.** The tech lead fixes how the frontend and backend talk before they work in parallel.
3. **Small tasks.** Each task has one owner, a list of files it may change, acceptance criteria and checks.
4. **Independent checks.** QA tests against the acceptance criteria. When the work touches data, security, money or migrations, or something looks wrong, the auditor also reviews the work and the records, read-only.
5. **Honest report.** You get the real screenshots or the running app, the checks that actually ran, and any finding unchanged.
6. **Your acceptance.** Passing tests is not the same as your acceptance. You decide whether it is what you wanted.

## Talking to the PM

- Answer in your own words; short answers are fine ("A", "yes", "you decide").
- Ask "explain more", "what would you do?" or "give me another option" at any time.
- From your phone: connect Telegram ([guide](TELEGRAM.md)). The PM sends progress, questions and screenshots there.
- Share feedback whenever you use the app. The PM groups it into proposals for the next increment.

## Permission questions

Claude Code protects your computer by asking before agents run commands or change files. You will see questions like "Allow this command?" in the terminal. What they usually mean:

| You see | It usually means | Typical answer |
| --- | --- | --- |
| Edit or create a file inside this project folder | An agent writing its assigned work | Yes |
| `git status`, `git diff`, `git log`, `git add`, `git commit` | Looking at or saving versions locally | Yes |
| Install packages, run tests, start the app (after the technology decision) | Normal building work inside the approved plan | Yes, if it matches the plan |
| Anything outside this folder, `git push`, creating a GitHub repository, deleting things, paying for something | Something that needs your decision | Ask the PM why first |

You can answer each question, or tell the PM you want routine commands allowed for this project. Agents are blocked from editing Claude's settings, so the PM prepares the complete new settings file for you to review and gives you one copy command, and records your choice. Never allow everything blindly. Specialists working in the background may also need these answers: if the PM seems stuck, look at the terminal. The settings already stop Claude's file tools from reading secrets and editing its own settings, block a few destructive commands, and always ask before a push. They are a safety net, not a guarantee. See [QUALITY.md](QUALITY.md).

## Automatic checks

After the technology decision, a short check script runs by itself at the end of each PM turn that changed code. If it fails, Claude must deal with it before stopping, up to three tries in a row; after that the PM tells you. It runs without asking, so once written it is locked and changes only with your decision. Turns that only change documents are skipped. Details in [QUALITY.md](QUALITY.md).

## Sessions and usage

According to the Claude Code best-practices article cited in [QUALITY.md](QUALITY.md), Claude Code manages the conversation's context by itself, and your plan has a usage allowance. The PM:
- saves checkpoints in the files while it works and keeps STATUS short;
- recovers everything from the files when a new session starts, so you can close and reopen at any time.

You can check usage yourself with `/usage` and `/context` in the terminal. Details in [CONTINUITY.md](CONTINUITY.md).

## What each file is for

The project records are written in your language; code and technical files in English.

| File or folder | Purpose | Who writes it |
| --- | --- | --- |
| `AGENTS.md` (+ `CLAUDE.md`) | Rules every agent reads first | Changed only with your authorisation (the PM fills "Project commands" after D-003) |
| `START_HERE.md` | How to start, and the first-session protocol | Template |
| `.claude/agents/*.md` | The seven role definitions | You (agents are blocked from editing them) |
| `.claude/settings.json` | Default agent; the end-of-turn check hook; rules that ask before pushes and GitHub changes and block secrets, settings edits and destructive commands | You (agents are blocked from editing it) |
| `.claude/hooks/` | The end-of-turn check script | You (agents are blocked from editing it) |
| `.claude/skills/verify/` | How to start the app with test data and try a change | tech-lead in the first task after D-003; then locked, you |
| `REVIEW.md` | What reviewers treat as a serious problem | PM, with your authorisation |
| `docs/QUALITY.md` | How work is checked | PM, with your authorisation for material changes |
| `docs/PRINCIPLES.md` | Basic rules for any AI working here | Changed only with your authorisation |
| `docs/GOVERNANCE.md` | What needs your decision and how it is recorded | Changed only with your authorisation |
| `docs/TEAM.md` | How the team coordinates | PM, with your authorisation for material changes |
| `docs/CONTINUITY.md` | Checkpoints, usage, recovery after a stop | PM |
| `docs/PRODUCT_BRIEF.md` | Your idea in your words | PM, from your answers |
| `docs/STATUS.md` | Where the project is right now | PM |
| `docs/DECISIONS.md` | Every decision with your words | PM |
| `docs/BACKLOG.md` | Tasks and their state | PM |
| `docs/OWNER_MESSAGES.md` | Log of your conversation with the PM, word for word | PM |
| `docs/decisions/` | One file per decision (D-001.md…): options, recommendation, your answer | PM |
| `docs/tasks/` | One file per task (T-001.md…): brief, checkpoints, handoff | PM |
| `docs/templates/` | Templates for decisions, tasks and reviews | Template |
| `docs/discovery/` | Proposals, plans and specialist handoffs | Specialists, via the PM |
| `docs/design/` | Mockups | frontend-developer |
| `docs/reviews/` | Audit and review reports, unchanged | PM files them |
| `docs/evidence/` | Logs and screenshots that prove what was checked | The agent that ran the check |
| `docs/archive/` | Older checkpoints and finished tasks, moved out of the files every session reads | PM |
| `docs/ci/` | Example GitHub check workflow, disabled | Template |
| `inputs/` | Your notes, sketches and reference links | You |
| `START*.cmd`, `RESUME*.cmd`, `*.sh` | Launchers: start or resume, with or without Telegram | Template |
| `tools/` | Optional status line that records context usage | Template |

## Lessons built into this template

- Keep it simple. Prefer showing too little over showing too much; add only what you ask for.
- Show real screenshots, not descriptions, before asking you to approve something visible.
- One writer per shared file avoids lost edits.
- Never trust "it passed" without the command and its output.
- Back up data before changing its structure; never delete your data to fix a problem.
- Rules that must never break belong in settings, hooks and tests, not only in instructions.
- The agent that wrote something should not be the one that approves it.
