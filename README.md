# Team AI · Web Development

A ready-to-use way of working for building a web application with an AI team in [Claude Code](https://code.claude.com/docs/en/overview).

You are the **Product Owner**. You talk to one **Project Manager** agent, in your own language, from the terminal or from your phone through Telegram. The PM turns your idea into concrete proposals, asks for your decision on everything that matters, and then coordinates a small team of specialist agents to build, test and audit the result. Every decision and every piece of evidence is kept in plain Markdown files, so the work survives restarts and you can always see why something was done.

> Part of the **Team AI** family. This is the web development team; other teams may follow with the same structure (`team-ai-…`).

## Why use it

- **You stay in control.** Nothing important is built without your explicit "yes": the MVP, the design, the technology, the costs and each task plan.
- **Simple questions, good options.** The PM always brings a recommendation with alternatives and trade-offs. You can answer in one word, or say "you decide" on purely technical points.
- **Honest evidence.** Tests that did not run are never reported as passed. Audit findings reach you unchanged.
- **Survives interruptions.** Status, decisions and checkpoints live in files. A new session recovers from them instead of starting over.
- **Phone friendly.** Optional Telegram connection: decisions, progress and screenshots in your chat.

## What you need

| Required | Optional |
| --- | --- |
| [Claude Code](https://code.claude.com/docs/en/setup), signed in with a claude.ai plan or a Claude Console API key | [Bun](https://bun.sh) + a Telegram bot, to talk to the PM from your phone ([guide](docs/TELEGRAM.md)) |
| [Git](https://git-scm.com/) | [Docker](https://www.docker.com/), if you choose to run the tooling in containers (decided in the first session) |

## Quick start

1. **Get the files onto your computer.** Either:
   - **Easiest:** on GitHub press **Code → Download ZIP**, then unzip it into a folder named after your project; or
   - **With a GitHub account:** press **Use this template** to create your own repository, then clone it (`git clone <your repository URL>`).
2. **Open the PM.**
   - Windows: double-click `START.cmd`.
   - macOS/Linux: open a terminal in the folder (in Finder: right-click the folder → *New Terminal at Folder*) and run `sh start.sh`.

   The first time, Claude Code asks you to sign in and to trust the folder: follow the prompts.
3. **Answer the first question.** The PM asks which language you want to use, then guides you through the first session.
4. **Decide.** Answer the PM's proposals: the idea, the MVP, the design, the technology and the first plan. Short answers are fine.
5. **Watch it build.** After your approval the team works, tests and reports back. You accept or ask for changes.

Next time, use the same launcher: the PM recovers where you left off. Want to talk from your phone? Follow [docs/TELEGRAM.md](docs/TELEGRAM.md) once, then use `START-TELEGRAM.cmd` / `sh start-telegram.sh`.

## What the first session looks like

The PM follows the same order a good human team would:

1. **Language**: which language you want for the conversation.
2. **The idea**: what you want to build, for whom, and what success looks like.
3. **The approach (MVP)**: two or three ways to start, with what is in and what is out.
4. **The design**: look and feel, pages, references; mockups you open in your browser and choose from.
5. **Technology, data, hosting and cost**: a recommendation you can accept or delegate.
6. **The first plan**: small tasks with owners, checks and reviews.

Details in [START_HERE.md](START_HERE.md).

## How it works

```mermaid
flowchart LR
  O([You: Product Owner]) <-->|questions, options, decisions| PM[Project Manager]
  PM -->|bounded tasks| T[Specialists]
  T -->|evidence and handoffs| PM
  PM -->|records| F[(Markdown files:<br/>status, decisions, backlog)]
  T --> Q[QA, plus audit for risky work]
  Q -->|unchanged findings| PM
```

| Role | Does |
| --- | --- |
| **project-manager** | Talks to you, prepares proposals, delegates, keeps the records |
| **product-analyst** | Turns your idea into requirements, user flows and acceptance examples |
| **tech-lead** | Architecture options, contracts, integration, deployment |
| **frontend-developer** | Mockups, user interface, accessibility |
| **backend-developer** | API, data, integrations |
| **qa-evaluator** | Independent tests against the acceptance criteria |
| **auditor** | Read-only review of the work, the evidence and the agents' conduct |

The full explanation, with what each file is for and what the permission questions mean, is in [docs/HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md).

## Folder map

```text
AGENTS.md / CLAUDE.md          Instructions every agent reads first
START_HERE.md                  How to start, and the first-session protocol
START.cmd / start.sh           Start or continue (terminal)
RESUME.cmd / resume.sh         Continue the last conversation (terminal)
START-TELEGRAM.cmd / .sh       Start or continue, with Telegram
RESUME-TELEGRAM.cmd / .sh      Continue the last conversation, with Telegram
.claude/agents/                The seven role definitions
.claude/settings.json          Default agent, safety rules and the check hook
.claude/hooks/, .claude/skills/  End-of-turn check; "verify" skill
REVIEW.md                      What reviewers treat as serious
docs/HOW_IT_WORKS.md           The way of working, explained
docs/QUALITY.md                How work is checked
docs/STATUS.md                 Where the project is now
docs/DECISIONS.md              Every owner decision, with the owner's words
docs/BACKLOG.md                Tasks and their state
docs/OWNER_MESSAGES.md         Log of the owner/PM conversation
docs/decisions/, docs/tasks/   Full decision and task records
docs/templates/                Decision, task and review templates
inputs/                        Your reference material (notes, screenshots, links)
```

## Good to know

- **Language rule:** everything technical (code, agent definitions, contracts) is in English; everything organisational (your conversation with the PM, decision questions, summaries and the project records) is in the language you choose.
- **Usage:** a team of agents uses more of your plan than a single chat. The PM works in small units, keeps at most two specialists running at a time by default, and keeps the files a new session reads short. See [docs/CONTINUITY.md](docs/CONTINUITY.md).
- **Safety:** the default settings stop Claude's file tools from reading `.env` files and `~/.ssh` and from editing Claude's own settings, hooks and agent definitions, block a few destructive commands (deleting Docker volumes, force-pushing) and make Claude Code ask you before any push or GitHub repository change. These rules match command text, so they are a safety net, not a guarantee. The rest of the "nothing without your decision" rule is enforced by the agents' instructions and the audit, not by software. See [docs/QUALITY.md](docs/QUALITY.md).
- **Checks:** after the technology decision, a fast check runs by itself whenever the PM finishes a turn that changed code, and Claude must deal with a failure before stopping (up to 3 tries in a row). The check runs without asking, so it is locked once written. See [docs/QUALITY.md](docs/QUALITY.md).
- **Privacy:** the project records keep your conversation with the PM word for word. Keep your project repository private, or review the records before making it public.
- **Not official:** this is a community template. It is not affiliated with or endorsed by Anthropic or Telegram. Claude Code channels are a research preview and may change.

## License

[MIT](LICENSE).
