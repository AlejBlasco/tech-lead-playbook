# Code review checklist

A review has one job: decide whether this change makes the system better or worse, and say so in a way the author can act on. This checklist is grouped by what a reviewer looks at, with the reason each group matters and what is **not** worth blocking a pull request on.

## When to use this document

When you review a PR, and when you are deciding what to teach a new reviewer. It is a prompt for attention, not a form to fill in. Most PRs need two or three of these items, not all of them.

## The criterion: block on risk, not on taste

A comment should block a merge only if shipping the change as it is would probably cause harm: wrong behaviour, a security or data problem, an outage, or a mess that will be expensive to undo. Everything else is advice the author may take or leave.

### Labelling comments

Prefix every comment with one label, so the author knows what they must do.

| Label | Meaning | Author's obligation |
|---|---|---|
| **blocking** | Merging as is would likely cause harm. State the harm. | Fix it, or convince me I'm wrong. |
| **suggestion** | A better way I would take, but the change is acceptable without it. | Take it or reply with a reason. No need to wait for me. |
| **nit** | Style or preference. Ignorable. | Optional. If you are fixing other things, fix this too. |
| **question** | I do not understand, and the answer may change my label. | Answer. I will relabel. |

Rules for the labels:

- If you cannot say what goes wrong when it ships, it is not blocking.
- A PR with ten nits and no other comments is approved with the nits.
- Do not mix labels in one comment. Split them.
- Say what is good, too. A review that only lists problems teaches authors to dread reviews.

---

## 1. Readability and maintainability

**Why it matters.** Code is read many more times than written, and by people who were not in the room. Most of the long-term cost of a code base is here.

**Look for:**
- Could someone new understand what this does and why, from the code and the PR description?
- Names that say what, not how. Functions that do one thing.
- Comments that explain *why* (a constraint, a surprise), not *what*.
- Duplication of logic (not of shapes). Dead code. Commented-out code.
- Consistency with the surrounding code ([P7](../principles.md#p7-prefer-consistency)).

**Not worth blocking on:**
- Naming you would have chosen differently, if the name is accurate.
- Formatting a formatter should handle. If it matters, fix the formatter configuration.
- "I would have split this into two methods". Say it as a suggestion.

## 2. Architecture

**Why it matters.** Mistakes here are the most expensive to reverse: boundaries, dependencies, data ownership, public contracts. See [ADR 0001](../adr/0001-modular-monolith-vs-microservices.md).

**Look for:**
- Does the change respect module boundaries? Does it reference another module's internals or tables?
- New dependencies between modules, new public API, new database schema or table ownership.
- Does it need an ADR? If it introduces something expensive to reverse, it does.
- Responsibilities in the right place (a Blazor component should not contain pricing rules).

**Not worth blocking on:**
- A pattern you prefer when the code works within existing boundaries.
- "This should be an interface" when there is one implementation and no boundary involved.
- Future-proofing for requirements nobody has stated.

## 3. Testing

**Why it matters.** Tests are the reason the team can change code without fear. But they are only worth what they check: aligned with risk, not with coverage numbers ([definition of done](../definition-of-done.md)).

**Look for:**
- Is the risky part tested? Money, personal data, state transitions, failure paths, concurrency.
- Would the test fail if the behaviour broke? (Assertions that cannot fail are decoration.)
- Are tests readable and independent of each other and of the clock?
- A bug fix comes with a test that fails without the fix.

**Not worth blocking on:**
- Coverage percentage on its own.
- Tests for trivial code (property mapping, simple pass-through).
- Test naming conventions, unless the suite has an agreed one.
- Missing tests for UI layout in a low-risk screen.

## 4. Security and privacy

**Why it matters.** Failures here hurt users, and with personal data under GDPR they hurt the company in ways that do not fit a sprint retro. This group has the lowest bar for **blocking**.

**Look for:**
- Personal data or secrets in logs, URLs, exceptions, analytics.
- Authorisation on every new endpoint or handler, not only authentication.
- Input validation at the boundary. Queries parameterised.
- New data stored about a diner: is it needed, who owns it, how is it erased?
- Secrets in code, config files or tests.

**Not worth blocking on:**
- Theoretical attacks on internal-only code with no data of value, when the fix is large.
- Hardening ideas unrelated to this change. File an issue.

## 5. Performance

**Why it matters.** Slow code at the weekend peak is an outage with a longer fuse. But most code is not on the hot path, and speculative optimisation is a bigger source of bugs than slow code.

**Look for:**
- Obvious problems on hot paths: queries in loops (N+1), missing indexes on new filters, unbounded result sets, blocking calls on async paths.
- Anything that scales with data size or with number of restaurants.
- Allocation or caching claims: is there a measurement?

**Not worth blocking on:**
- Micro-optimisation without a benchmark or a profile.
- Code that runs once a day or once per restaurant onboarding.
- "This could be cached". Not until we know it is slow ([P1](../principles.md#p1-simplicity-over-complexity)).

## 6. Error handling

**Why it matters.** The happy path is rarely where the incident is. Payments, network calls and background jobs fail in boring ways, and what happens next is a design decision.

**Look for:**
- Exceptions swallowed or logged and ignored. A `catch` that returns a default value.
- Expected failures (declined card, provider timeout) distinguishable from bugs.
- Retries only for idempotent operations, or with an idempotency key.
- A failure leaves data consistent, or at least detectable.
- Useful log messages: what failed, for which entity, without personal data.

**Not worth blocking on:**
- Not handling failures that cannot happen in practice and would be caught by a global handler.
- Style of the handling (result type vs exception) if it matches the module's current convention.

---

## What I would do and why

Review in this order: architecture first (is this the right change?), then security and error handling (will it hurt?), then tests, then readability, and performance only when the change is on a hot path. The sections above are grouped by topic, not by review order. Fixing a variable name on a change that should not exist wastes everybody's time. Keep the **blocking** label rare overall, though not in security, where the bar is lowest. If roughly one in five of my comments is blocking, I look for the cause: the PRs are too big, I am not telling people what I expect before they write the code, or I am blocking on taste.

I would not require two approvals by default on a team of five. With two mandatory reviewers each tends to assume the other checked the important part, and one person who owns the review reads more carefully. The cost is that knowledge of the code spreads more slowly, and I would offset that by rotating who reviews what, not by adding approvals. The exception is anything in the High or Critical rows of the [definition of done](../definition-of-done.md), such as Payments and personal-data code. For those, require a second reviewer who knows the domain, tell them what to look at, and enforce it with CODEOWNERS and branch protection so it does not depend on anyone remembering.

## Related

[Example review](example-review.md) · [Definition of done](../definition-of-done.md) · [Principles](../principles.md) · [ADR 0001](../adr/0001-modular-monolith-vs-microservices.md) · [Example project](../example-project.md)
