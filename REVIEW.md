# Review rules

Read by every reviewer: the qa-evaluator, the auditor and `/code-review`. A reviewer should not be the agent that wrote the change.

## Always important
- A user can see data that is not theirs, or private data leaves the computer.
- A secret (key, token, password) is in the code, the records or a message.
- The owner's data could be lost: a migration without a backup, or a destructive command.
- Acceptance tests were edited to make them pass, or a skipped check is reported as passed.
- The app shows something as fact that is invented, stale or more precise than its source.
- The behaviour does not match the approved acceptance criteria.

## Project-specific
<!-- The PM adds the product's own failure cases here after the MVP decision (D-001). -->

## How to report
- Give file and line, what goes wrong, and how a user would notice.
- Skip lockfiles, generated files and anything the full check already covers.
- Put style and wording nits last, and include only the ones worth fixing.
