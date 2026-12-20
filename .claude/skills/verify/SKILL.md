---
name: verify
description: Start this project's app with test data and check a change the way a user would. Use before reporting any user-visible change as done.
---

# Verify a change in the running app

Not configured until the technology decision (D-003). Until then, say "verify is not configured yet" and report which checks did run.

## Commands (filled in after D-003)

They must work from a fresh clone, without a screen, and with test data only. Never use the owner's real data.

- Install: _not decided_
- Start with test data: _not decided_
- Address to open: _not decided_
- Stop: _not decided_

## Each time

1. Start the app with the commands above.
2. Exercise the changed part the way a user would: open the page, fill the form, follow the flow.
3. Try one thing that should fail, such as empty, wrong or missing input, and check that the app handles it honestly.
4. Save a screenshot or the command output in `docs/evidence/<task-id>/` and stop the app.
5. Report what you saw, including what did not work. A screenshot you did not look at is not evidence.
