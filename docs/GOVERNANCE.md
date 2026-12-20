# Governance and owner decisions

> Status: AUTHORITATIVE. The owner discusses and approves every major decision. Amend only with the owner's explicit authorisation.

## Decision boundary

| The PM prepares and discusses with the owner before dependent work | The team may execute within an approved scope |
| --- | --- |
| MVP and material scope changes | Detailed implementation and local bug fixes |
| Design direction and visible changes to pages | Wording or layout fixes the owner already asked for |
| Stack, consequential architecture and data ownership | Routine libraries and configuration consistent with the approved stack and budget |
| First implementation plan, new increments and material replans | Task assignment and reordering that do not change approved scope, cost or dependencies |
| Hosting, paid services and budget changes | Local checks and use of already authorised resources |
| Publication, pushes, repository visibility and external sharing | Local commits and private drafts |
| New automation, recipients or access to the owner's accounts | Preparing proposals, research and test cases |

## Decision record

Use a stable ID (D-001…) for product and plan decisions and U-001… for short owner directives. Each has a version and a status: `not prepared` (version 0, a placeholder), `proposed`, `approved`, `rejected` or `superseded`. Every proposal states the question, options, recommendation, consequences, scope and dependent tasks, in `docs/decisions/D-NNN.md` from [the template](templates/DECISION.md), with a summary row in DECISIONS. Before marking one approved, record:

- the exact version and options approved, with any conditions;
- the owner's words, the date and time with zone, and the channel;
- the message reference (Telegram message ID) or a faithful excerpt of the local conversation; never invent identifiers;
- what the approval authorises and what remains open.

One clear answer can approve several identified decisions. Natural language is valid if the scope is unambiguous; no special command is required. If a reply is ambiguous, clarify only that point. A new material version needs a new approval for the changed part. An old approval is not an unlimited mandate. When the owner says "you decide" on a technical point, record the delegation and the choice made.

## Work gates

- Discovery, requirements drafts, comparisons and read-only checks may proceed immediately.
- Implementation requires the approved MVP, the relevant design and technology decisions, and an approved task plan. Each task records the decision IDs it depends on.
- A `blocked` task names its concrete dependency. A pending answer never becomes approval through a timeout.
- Review and testing are separate from the owner's product acceptance. Neither replaces the other.
- Deployment and publication need their own authorised scope. Permission to develop is not permission to publish.

## Process deviations

When the team breaks its own process (for example, an agent edits a file it did not own), the PM records it in the "Process deviations" table of DECISIONS with its impact and the corrective rule, and tells the owner. Deviations are not hidden and are not owner decisions.

## Lightweight enforcement

This template provides instructions and an auditable Markdown workflow, not an unbreakable approval engine. The read-only auditor checks decision provenance against the actual changes. An agent-editable `approved: true` file is never proof of human approval.

## Reports to the owner

Summarise the outcome, what changed for the user, the evidence, the limitations and the next decision. Report meaningful progress, completion, failure or a needed decision rather than constant updates. Keep technical choices understandable to a non-technical owner.
