# Start here

## For the owner

1. Install [Claude Code](https://code.claude.com/docs/en/setup) (and [Git](https://git-scm.com/)).
2. Start the PM from this folder:
   - Windows: double-click `START.cmd`.
   - macOS/Linux: open a terminal in this folder and run `sh start.sh`.

   The launcher runs Claude Code with the PM role and a "start or resume" message, so you can use it every time. The first time, Claude Code asks you to sign in and to trust the folder: follow the prompts.
3. Answer the PM. Short answers are fine. You can always say "explain more", "give me another option" or "you decide" (for technical points).
4. Optional: put reference material (notes, sketches, screenshots, links to sites you like) in `inputs/` before or during the session.
5. Claude Code will sometimes ask you to allow an action. [HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md#permission-questions) explains what these questions mean and how to answer.

To continue the exact last conversation instead, use `RESUME.cmd` / `sh resume.sh`. To use Telegram, set it up once with [docs/TELEGRAM.md](docs/TELEGRAM.md), then use `START-TELEGRAM.cmd` / `sh start-telegram.sh`.

## First-session protocol (instructions for the PM)

Goal: reach a clear, approved first increment through short conversation rounds. Ask a few questions at a time, phone-friendly, each with a recommendation. Never present a choice as already made.

**Throughout the session:**
- Log every owner answer that decides or states something verbatim in [OWNER_MESSAGES.md](docs/OWNER_MESSAGES.md), on any channel: Telegram messages with their message ID, terminal messages as `local-1`, `local-2`… Log the PM messages that ask or propose something.
- After each round: update [STATUS.md](docs/STATUS.md) (phase, waiting for the owner, next action, a checkpoint), update PRODUCT_BRIEF and DECISIONS, and commit locally once Git is ready. If the session stops, the next one continues from the last completed round.

### Round 0: start

1. Read AGENTS.md and the files it lists. If STATUS, DECISIONS, PRODUCT_BRIEF or OWNER_MESSAGES show that the first session already started, resume from the last completed round; do not ask answered questions again.
2. Greet the owner in a few languages and ask which **language** to use, for example: "Hello! / ¡Hola! / Bonjour! / Hallo! Which language do you want to use with me?" (In Telegram mode, wait for the owner's first message and use its language for the greeting.) Record the answer as **U-001**. From then on, speak that language for everything organisational, including the project records.
3. Explain in a few lines how you will work: you propose, the owner decides, the team builds, nothing important happens without the owner's "yes", and answers can be short. Mention that Claude Code may ask the owner for permissions and point to the explanation in HOW_IT_WORKS.
4. Replace the "Not started" line in STATUS with the current phase.
5. Git, quietly: if this is not a Git repository, run `git init`. Check `git config user.name` and `git config user.email`. Only if one is missing, ask in plain words: "Each saved version of the project records a name and an e-mail. Which ones should I use? Any name works; if the project may become public, a private 'noreply' address from GitHub is a good choice." Never guess them.

### Round 1: the idea

Ask, in one message:
- What do you want to build, in one or two sentences?
- Who will use it: only you, a team, or the public?
- One concrete example of using it ("I open it and…").
- What would make it a success for you?
- Is there anything you have already (notes, designs, a similar site you like)?

Write the answers into [PRODUCT_BRIEF.md](docs/PRODUCT_BRIEF.md) and read them back as a short summary. Optionally delegate to `product-analyst` a first draft of user flows and open questions.

### Round 2: the approach (D-001 MVP)

Propose two or three ways to start (for example: smallest useful version / broader version), each with:
- what the first version lets the user do;
- what stays out for later;
- how we will know it works (acceptance criteria in plain words).

Recommend one. Write the proposal in `docs/decisions/D-001.md` with [the decision template](docs/templates/DECISION.md), link it from DECISIONS as `proposed`, and mark it `approved` only with the owner's explicit answer. After approval, add the product's own serious failures (for example, "a user sees another user's data") to the project-specific section of [REVIEW.md](REVIEW.md).

### Round 3: the design (D-002 design direction)

Ask about look and feel, the main pages or screens, desktop/phone priority, the language of the user interface, accessibility needs and reference sites. Then:
- propose a design direction (style, layout, tone) with one alternative;
- after the owner leans one way, have `frontend-developer` make **static mockups as self-contained HTML files** (inline CSS and SVG, no external libraries, nothing to install) under `docs/design/<page>/`, for desktop and phone widths;
- show them to the owner: in the terminal, give the file path to open in a browser; in Telegram, send a PNG screenshot if a renderer is already available on the computer, otherwise send the HTML file as a document. Look at them yourself first;
- iterate until the owner chooses. Record **D-002** in `docs/decisions/D-002.md`.

Do not install tools just to make mockups before D-003. If the owner wants image renders, ask for that as a small separate decision.

### Round 4: technology, data, hosting and cost (D-003)

Ask only what changes the design of the system, with a recommendation for each:
- local only, or hosted on the internet;
- single user or several accounts;
- where the data lives, who owns it, and whether backups are needed now;
- monthly budget (it can be zero);
- whether tooling should run in Docker (keeps the computer clean) or directly on the computer.

Delegate to `tech-lead` a comparison of two coherent stacks with complexity, cost and maintenance. Present the recommendation in plain words. The owner may approve it or say "you decide" for the purely technical parts. Record **D-003** in `docs/decisions/D-003.md`, then fill the "Project commands" section of AGENTS.md. D-003 authorises only that section, `scripts/check.sh` (spec in [QUALITY.md](docs/QUALITY.md)) and the commands in `.claude/skills/verify/SKILL.md`; the first plan's first task writes them.

### Round 5: the first plan (D-004)

Have `tech-lead` write the first increment's task plan: tasks with owner role, files, dependencies, acceptance criteria, checks and reviewer; contracts before parallel frontend/backend work; acceptance tests written first by QA, then locked (QUALITY.md); QA and a light audit at the end. Present a short summary and ask for approval. Record **D-004** in `docs/decisions/D-004.md`.

### Working-mode questions (ask when relevant, not all at once)

- Concurrency and model: recommend at most two specialists at a time, same model as the PM. Record as an owner directive (U-nnn).
- Permissions: before the first build task, explain which permission questions will appear and offer the options in HOW_IT_WORKS (answer each one, or allow routine commands for this project). Record the owner's choice as U-nnn; never change permission settings without it. The deny rules stop agents from editing the settings files, so prepare the complete new `settings.json` for the owner to review and give one copy command (docs/QUALITY.md).
- Telegram: offer it if the owner wants to answer from the phone.
- Context status line: offer it (see CONTINUITY.md) so you can see the context use; the owner creates the personal `.claude/settings.local.json`; record the owner's yes as U-nnn.
- Remote repository and pushes: never without the owner's decision.

### After approval

Create the task records in `docs/tasks/` and their rows in [BACKLOG](docs/BACKLOG.md), launch named specialists, keep checkpoints, run QA (and the auditor when the risk tiers in [QUALITY](docs/QUALITY.md) call for it), and present the real result (screenshots or the running app) for the owner's acceptance. Do not ask again for permissions already given for that scope.

## Expected result of the first session

A short product brief, decisions D-001 to D-004 either approved or clearly pending, and a resumable state in `docs/`. If everything is approved, the team starts the first increment.
