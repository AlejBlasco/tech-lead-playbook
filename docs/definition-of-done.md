# Definition of done

A definition of done (DoD) is the shared answer to "when can we say this is finished?". Without one, "done" means "I stopped working on it", and the missing parts show up as bugs, review arguments and weekend incidents.

## When to use this document

When the team keeps finding the same gaps after merge (no tests, no migration, no monitoring), or when starting a new team and wanting a baseline.

## The criterion: done means safe to run in production, scaled to the risk

The checklist below is the **default** for a change in Acme Reservations. It is deliberately short. Items that are not worth doing for every change are in the risk table further down, not in the default list. A long DoD is ignored.

## The default checklist

A change is done when:

- [ ] **It does what the ticket asked, and the author has seen it work.** Run it, not just compile it.
- [ ] **Tests cover the risky parts of the change.** The ones that would hurt if they broke (money, state transitions, personal data, failure paths).
- [ ] **The build is green:** compilation, analysers, tests, architecture test.
- [ ] **A peer has reviewed it** and every **blocking** comment is resolved ([checklist](code-review/checklist.md)).
- [ ] **Nothing sensitive leaks:** no personal data or secrets in logs, URLs, exceptions or test data.
- [ ] **Failure is visible:** errors are logged with enough context to diagnose, and a failing path does not fail silently.
- [ ] **It can be released and, if needed, undone:** database migrations run forwards on a copy of production data, and there is a rollback or a feature flag for anything that is not trivially reversible.
- [ ] **Docs follow the code:** the PR description says what and why. An ADR exists if a hard-to-reverse decision was made. User-facing or operational changes are noted for whoever supports them.

### Why each item is there

| Item | Why it exists |
|---|---|
| Author has seen it work | Passing tests and a working feature are different things. Most embarrassing bugs are caught in five minutes of use. |
| Tests on risky parts | Tests are a means of reducing risk, not a number to hit. Where the risk is low, the tests can be thin. |
| Build is green | Cheap, automatic and fast. The earlier a rule is enforced by a machine, the less it costs in review ([P5](principles.md#p5-automate-repetitive-work-after-it-has-hurt-twice)). |
| Peer reviewed | A second set of eyes catches design and security issues the author is blind to. It also spreads knowledge across a team of five. |
| Nothing sensitive leaks | GDPR obligations do not scale down with the team size, and leaked logs cannot be taken back. |
| Failure is visible | With no SRE, the developer who gets paged at 19:00 on Saturday needs the clues in the log. |
| Can be released and undone | The weekend peak is not the moment to find out a migration is irreversible. |
| Docs follow the code | The person who has the context is the author, today. In six months it is nobody. |

## Adapting it to risk

A DoD that asks for the same effort for every change either slows trivial work or under-protects dangerous work. I scale it by what could go wrong, not by the size of the diff.

| Risk | Examples in Acme Reservations | Add to the default |
|---|---|---|
| **Low** | Copy changes, internal admin screen, a log message | Can skip tests when behaviour does not change. Author self-review is enough. |
| **Normal** | New field on the booking form, a report, a refactor inside one module | The default list. |
| **High** | Anything in Payments, anything touching personal data (Guests), migrations on large tables, changes to the booking state machine | Tests for failure paths and idempotency. A second reviewer. A written rollback plan. Manual check in the Paylane sandbox. Load check if on the hot path. |
| **Critical** | Changing how money is captured, GDPR erasure logic, authentication | All of the above, plus a short design discussion before coding, deployment outside peak hours, and monitoring watched for the first hours. |

### Tests are aligned with risk, not with a coverage target

I do not set a coverage percentage. A target turns into tests that touch code without checking anything, and it rewards the easy lines. I do two things instead:

1. Agree on what must be tested in each risk class (see the table).
2. Look at the coverage report of high-risk modules from time to time, to find untested branches, not to compare a number with a threshold.

For example: Payments has more tests, with real failure scenarios, than Notifications, whose worst case is a late email.

## Worked example

A developer adds "send a reminder email 24 hours before the booking".

- Risk: **Normal**. A bug is annoying, but money and bookings are not affected.
- Tests: the rule that decides *when* a reminder is due (a small pure function), including time zones and a cancelled booking. Not the email-sending library.
- Review: one reviewer.
- Failure visible: a failed send is logged with the reservation id, never the diner's email address.
- Release: a feature flag, because a bug could mass-email diners and that cannot be undone.
- Docs: a line in the PR description about the flag.

The same developer changing how deposits are captured would hit the High or Critical row, and the work would look very different.

## What I would do and why

Keep the default list at eight items or fewer. It has eight today, so adding one means removing one. Review it twice a year and after any incident it should have caught. If nobody checks an item, either automate it ([P5](principles.md#p5-automate-repetitive-work-after-it-has-hurt-twice)) or delete it; do not keep a rule that only exists on paper. Write the DoD into the [pull request template](../templates/pull-request-template.md) so it is a visible checklist at the moment it is needed, not a page in a wiki, and show the extra High and Critical items only when the PR carries that risk label. I would not hold a team to a coverage number. If management insists on a metric, I would offer production bugs and rollbacks in the high-risk modules first, because they measure what the tests are for. If they still want coverage, I would report it for the high-risk modules only, say plainly that it is a signal and not a target, and not let it become one.

## Related

[Principles](principles.md) · [Pull request template](../templates/pull-request-template.md) · [Estimation guide](estimation/guide.md) · [Technical debt](technical-debt.md) · [Code review checklist](code-review/checklist.md) · [Example review](code-review/example-review.md) · [ADR guide](adr/README.md) · [Example project](example-project.md)
