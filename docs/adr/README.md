# Architecture Decision Records

An ADR is a short document that records one significant technical decision: the situation, the options that were considered, what was chosen and why. It is written for the person who joins in a year and asks "why on earth did we do it this way?", who is often you.

## When to use this document

Before writing your first ADR, and when someone asks whether a decision deserves one.

## The criterion: write one when the decision is expensive to reverse or likely to be questioned

Write an ADR when at least one of these holds:

- Reversing the decision later would take weeks, not days (system shape, database, data ownership, a public API contract, an external provider).
- It affects more than one team or module.
- The team disagreed and the disagreement was resolved by judgement rather than evidence.
- You can already hear the question "why didn't we just...?" coming from someone later.

Do **not** write one for:

- Choices you can undo in an afternoon: a logging library, a formatting rule, a NuGet package for CSV parsing.
- Decisions already covered by a convention in the team's coding guidelines.
- Things nobody will ask about. A wiki page or a good commit message is enough.
- A decision that has not been made yet. Use a design doc or a discussion; the ADR records the outcome.

A good test: if the ADR would only say "we chose X because it's the standard", the decision did not need one.

## Format

Use the [template](../../templates/adr-template.md). The sections exist for reasons, and the main one is making trade-offs and revisit triggers explicit. A complete worked example is [ADR 0001](0001-modular-monolith-vs-microservices.md), written for the fictional [Acme Reservations](../example-project.md).

Keep an ADR to one or two pages. Link to the code, the issue or the benchmark instead of pasting them.

## Numbering and naming

- Files live in `docs/adr/` and are named `NNNN-short-kebab-title.md`, with a four-digit number starting at `0001`.
- Numbers are assigned in the order the ADRs are created and are never reused or renumbered, even if an ADR is abandoned. Gaps are fine.
- The title states the decision area, not the answer: `0001-modular-monolith-vs-microservices`, not `0001-we-use-a-modular-monolith`.

## Status and changing your mind

Statuses are `Proposed`, `Accepted`, `Deprecated` and `Superseded by ADR NNNN`.

An accepted ADR is never edited to change its decision. If the decision changes, write a new ADR, and then:

1. Set the old one to `Superseded by ADR NNNN` (with a link to the new file).
2. In the new one, add a line near the top: `Supersedes ADR MMMM` and explain what changed in the context.

Fixing typos, adding a link or recording that a revisit trigger fired is fine. Rewriting the reasoning after the fact is not: the value of the record is that it shows what you knew at the time.

## Linking

- Link between ADRs with relative links (`[ADR 0001](0001-modular-monolith-vs-microservices.md)`).
- Link from code or from a pull request to the ADR when a piece of code only makes sense because of a decision. A comment such as `// See ADR 0001: modules talk only through Contracts` saves a lot of archaeology.
- Link each ADR to the [principles](../principles.md) it relies on, including the ones it deliberately sets aside.

## What I would do and why

Keep ADRs in the repository next to the code, reviewed in pull requests like anything else, so the discussion happens where the decision is made and the history is in git. Open the ADR before or together with the code, not after: an ADR written once the code is merged justifies the decision instead of testing it. On a team like Acme's I would expect a handful a year, not thirty. If ADRs start to feel like a chore, either the bar for writing them is too low or the template is too heavy.

## Index

| Number | Title | Status |
|---|---|---|
| [0001](0001-modular-monolith-vs-microservices.md) | Modular monolith vs microservices | Accepted |

## Related

[ADR template](../../templates/adr-template.md) · [Principles](../principles.md) · [Example project](../example-project.md) · [Definition of done](../definition-of-done.md) · [Technical debt](../technical-debt.md) · [Estimation guide](../estimation/guide.md)
