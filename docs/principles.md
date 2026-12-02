# Principles

Seven principles I use when a technical decision is not obvious. They are stances, not laws: each one comes with the situation where it applies and the situations where I would drop it. Examples use [Acme Reservations](example-project.md).

## When to use this document

When you are about to make a decision and need to know how to weigh it, or when you disagree with a colleague and want to find out whether you disagree about facts or about values. Most design arguments are the second kind.

## The criterion

A principle is only useful if a reasonable person could argue against it. Each one below states what it costs, so you can decide whether you are willing to pay.

---

## P1. Simplicity over complexity

**Statement.** Pick the simplest design that handles the requirements we actually know about for the next twelve months. Complexity needs a named reason, written down.

**Why it matters.** Complexity is paid for every day by everyone who touches the code, while its benefit arrives later, if it arrives. On a team of five, one person who does not understand a mechanism is a 20% bus-factor problem.

**Example.** Acme Reservations checks table availability with a SQL query over the bookings table. Someone proposes a Redis-backed availability cache "because Saturday peaks". At 30 requests per second, the indexed query takes a few milliseconds. We do not add the cache. We add a load test and a dashboard, and agree on the number at which we revisit.

**When to apply.** Any time the justification starts with "we might need", "when we scale" or "it would be cleaner".

**Exceptions.** When the cost of adding it later is much higher than adding it now. Data ownership and public API shapes are like that (see P6). A cache is not.

---

## P2. Decisions need context

**Statement.** There is no best practice without constraints. Before arguing for an option, write down the team size, the deadline, the operational capacity and the risk. If the context changes, the answer may change.

**Why it matters.** Most "we should do X" arguments are really "X worked where I last worked". The same technique is right for a 60-person platform team and wrong for 5 developers with no SRE.

**Example.** Acme Reservations is a good fit for a message broker between Bookings and Notifications on paper. With no SRE and only an informal developer rotation to handle broker incidents, a lost-message bug on Saturday night becomes a developer's evening. In a company with a platform team, the same design would be an easy yes. The ADR records the context so the answer can be revisited when it changes ([ADR 0001](adr/0001-modular-monolith-vs-microservices.md)).

**When to apply.** Always, as the first step. It is cheap: five lines at the top of the decision.

**Exceptions.** None for non-trivial decisions. For trivial ones (a variable name, a log message), the context is the surrounding code and you do not need to write it.

---

## P3. Trade-offs are explicit

**Statement.** Every decision gives something up. Say what, to whom, and how we would notice if it became a problem. A decision that lists only benefits has not been analysed.

**Why it matters.** Unstated trade-offs resurface as surprises and as blame. Stated ones become monitoring tasks and revisit triggers.

**Example.** We send reminder SMS from a background job that runs every minute instead of from a queue with per-message scheduling. The trade-off: a reminder can be up to a minute late and a crashed job delays all reminders for that minute. We accept it because reminders are sent hours before the booking, and we write down that we would reconsider if "minute-precise" ever becomes a product requirement.

**When to apply.** When writing an ADR, a PR description for a non-trivial change, or when someone says "there's no downside".

**Exceptions.** Do not write a trade-off essay for a decision you can reverse in an afternoon.

---

## P4. Quality is shared

**Statement.** Developers own the quality of what they ship. QA is a second pair of eyes with a different skill, not a gate at the end.

**Why it matters.** A QA engineer working two days a week cannot test everything, and a team that relies on them to catch what it did not test will ship late and still ship bugs.

**Example.** In Acme Reservations the developer who changes the deposit flow writes the tests for decline, timeout and retry before asking for review. The part-time QA engineer spends their time on exploratory testing of the booking widget on real phones and on the payment sandbox, where unexpected behaviour lives. They do not re-run regression scripts by hand.

**When to apply.** On any team where QA capacity is smaller than development capacity, which is most teams.

**Exceptions.** Regulated or safety-critical work may require independent verification by role. That is a compliance requirement, not a quality philosophy.

---

## P5. Automate repetitive work, after it has hurt twice

**Statement.** Automate a manual task the second time it causes pain, not the first. Automate checks that humans are bad at (formatting, boundaries, secrets) before automating things humans are good at (judging a design).

**Why it matters.** Automating on the first occurrence guesses at the shape of the task. Waiting until it has hurt twice means you know what you are automating and that it matters. Automating checks that need judgement produces rules people work around.

**Example.** After two PRs where a module referenced another module's internals, we add an architecture test that fails the build. After two releases where someone forgot to run a migration check, we add it to the pipeline. We do not automate release notes: they are written twice a month and writing them is how the team notices what shipped.

**When to apply.** Formatting, static analysis, dependency and boundary checks, migrations, deployment.

**Exceptions.** Automate on the first occurrence when the mistake is expensive or irreversible: leaking secrets, deleting data, publishing to production.

---

## P6. Design for change where change is expensive

**Statement.** Spend design effort on the things that are hard to change later: data ownership, public contracts and external integrations. Leave everything else simple and rewritable.

**Why it matters.** "Design for change" is usually read as "abstract everything". That produces interfaces with one implementation and indirection nobody asked for. Change is not equally expensive everywhere.

**Example.** Paylane is behind an interface owned by the Payments module, with our own domain types (`Money`, `DepositResult`) instead of Paylane's DTOs, because switching providers would otherwise touch every module. We do not hide Entity Framework behind a repository to "allow switching databases". We will not switch databases, and the abstraction would hide the queries we most need to read.

**When to apply.** At module boundaries, in public APIs, in database schema ownership, around third-party services.

**Exceptions.** Inside a module, prefer deleting and rewriting to pre-emptive flexibility.

---

## P7. Prefer consistency

**Statement.** A decent solution used everywhere beats a better solution used in one place, unless the difference is large and the team agrees to migrate.

**Why it matters.** Each new pattern is a cost every future reader pays. A codebase with three ways to handle errors is harder to work in than one with one mediocre way.

**Example.** The Payments module returns result types for expected failures (declined, unavailable) and the rest of the codebase uses exceptions. A new developer in Bookings copies the Payments style because it looks more modern. We stop and choose: either both modules use result types for expected failures, with a migration plan, or Payments goes back to the common style. We do not leave both.

**When to apply.** Error handling, naming, project structure, logging, API shape, test style.

**Exceptions.** A genuinely better approach can be introduced in a bounded area as an explicit experiment, with a date to decide whether it spreads or goes back.

---

## What I would do and why

Start with P2 and P3 and nothing else, except P5's exception for irreversible mistakes (secrets, data loss, production). They cost five lines at the top of a decision and force the conversations the others depend on. Add the rest when the team hits the problem each one fixes: P6 when you argue about a module boundary or a public API, P4 when bugs reach QA without tests, P5 when the same manual task hurts a second time. When two reasonable options are left, choose the simpler (P1). If they are equally simple, choose the one that matches what the codebase already does (P7). I would not try to apply all seven to every decision.

## When NOT to apply this

For a small project (one or two developers, a short-lived tool, a prototype), most of this is overhead. The lighter version I would keep:

- A pull request template with three questions: what changed, why, how was it tested.
- A bug report template: steps, expected, actual, version.
- An ADR only for a real decision: something expensive to reverse, or something someone will ask about in six months. Not for library choices you can swap in an hour.

Everything else in this repository can wait until the project or the team grows.

## Related

[Example project](example-project.md) · [ADR 0001](adr/0001-modular-monolith-vs-microservices.md) · [ADR template](../templates/adr-template.md) · [Code review checklist](code-review/checklist.md) · [Definition of done](definition-of-done.md) · [Estimation guide](estimation/guide.md) · [Technical debt](technical-debt.md)
