# Technical debt

Technical debt is a shortcut, or a decision that has aged badly, that makes future changes slower or riskier than they would otherwise be. Like financial debt it has a cost you pay every time you touch the area (interest), a cost to remove it (principal), and sometimes a due date. Examples use [Acme Reservations](example-project.md).

## When to use this document

When a developer says "this code is terrible" and you need to decide whether it matters. When the backlog is filling with "refactor X" tickets with no argument behind them. When you need to explain to a product owner why a feature takes longer than it should.

## The criterion: debt is what costs you something now or will cost you on a date

If a piece of code is ugly but nobody reads it and nobody changes it, it costs nothing. If it is elegant but sits under a deadline you will miss because of it, it is debt. The test is cost, not taste.

### What counts as debt, and what does not

**It is debt when** it has a cost you can name:

- It makes changes in that area slower, riskier or more error-prone, and people work around it.
- It carries a risk that is being accepted without being decided: a missing boundary, a missing test on a payment path, a dependency that will stop being supported.
- It has a date: a provider ends support, a certificate expires, a contract needs it.

**It is not debt when:**

- It is a **bug**. A bug is a defect in behaviour. It goes into the bug list and is prioritised against features.
- It is a **missing feature**. That is a product decision.
- It is **code you would write differently** but that is stable, tested and rarely touched.
- It is an **old dependency or old pattern that works**, with no support date or security problem attached.
- It is a **style disagreement**. Use the formatter and the [code review checklist](code-review/checklist.md).

The word "debt" is overused. If everything is debt, nothing is, and the list stops being read.

### Deliberate and accidental

**Deliberate debt** is taken on knowingly: "we will skip the retry logic to make the date, and add it in March". It is a loan. It is acceptable when it is written down, has an owner, says what the shortcut costs, and has a date or event when it must be paid.

**Accidental debt** is discovered later: the design that was fine for 100 restaurants and is painful at 400, the abstraction that turned out wrong, the pattern we learned was a mistake. Nobody was careless. The team knows more now than it did.

The two are handled differently. Deliberate debt is registered at the moment it is taken, with an expiry. Accidental debt is registered when it is noticed, and the question is how much it costs. The register below does not need a separate field for this: say which it is, and why, in the first line of "what and where".

### When taking debt on purpose is reasonable

Taking debt on purpose is a sound decision when:

1. **The deadline is real and the cost of missing it is larger than the cost of the debt.** Acme Reservations has this exact tension: a restaurant group with 150 venues signs on a fixed date, and missing it costs the contract ([tension 2](example-project.md#the-tensions)). A shortcut that saves two weeks before that date and costs four weeks after it is a good loan.
2. **The shortcut is contained.** It sits behind a boundary, so paying it later changes one module and not the system. This is why [P6](principles.md#p6-design-for-change-where-change-is-expensive) puts design effort at module boundaries and contracts and leaves the insides simple.
3. **It is written down,** with the owner, the cost, and when it expires.
4. **It is not in the places that hurt most when wrong:** money handling, personal data, authentication. I will borrow time almost anywhere else.

Do not take debt to avoid writing a test for the risky part, or to save one day on something that will be changed every week.

## How to register debt

Register it as an issue using the [debt form](../.github/ISSUE_TEMPLATE/debt.yml), so every item has the same fields and can be compared. The fields are the same as the columns in the register below:

| Field | What to write | Why it is there |
|---|---|---|
| What and where | The shortcut or problem, the module or file, and whether it was deliberate (with expiry) or accidental | Without a precise location nobody can estimate or find it |
| Who it hurts | Developers, QA, support, guests, restaurants. A role, not "everyone" | Pain only matters to someone. It tells you who to ask |
| How often the area changes | Weekly or more, monthly, a few times a year, almost never | Debt in a hot area charges interest every week. In a cold area, almost none |
| Cost to fix | A range in person-days, with the [same method as any estimate](estimation/guide.md) | The price of paying it. A single number looks more certain than it is |
| Risk if ignored | What could happen, how likely, how bad. Add a date if there is one | Separates "annoying" from "dangerous" |
| Proposed priority | Now, Soon, Later, or Won't fix (record only) | A recommendation the team can argue with |

Keep the register short enough to read. If it has 80 items nobody reads it. I review it once a quarter: close what is done or irrelevant, and re-rank the top.

## How to prioritise

Five questions, in this order:

1. **Risk.** What is the worst plausible outcome, and how likely is it? Money, personal data and availability on a Saturday evening come first.
2. **Cost of delay.** Is there a date? A provider's sunset, a contract, a growth step. If the cost grows sharply on a date, it has a deadline and I schedule backwards from it.
3. **Pain.** How much does it slow people down or hurt guests today? Ask the people who work there.
4. **Change frequency.** How often is the area touched? Pain in a weekly-changed area is worth ten times the same pain in a module nobody has opened for a year.
5. **Cost to fix.** The price, as a range. A cheap fix to a moderate problem beats an expensive fix to a slightly bigger one.

How I apply them: high risk or a near date goes to **Now** whatever the cost. High pain in a hot area with a moderate cost is **Soon**. Medium pain, or a high cost with no date, is **Later**. Low pain or a cold area is **Won't fix (record only)**: write it down so nobody spends an afternoon rediscovering it, and leave it.

I do not use a scoring formula. A weighted score looks objective and hides the judgement in the weights. A short table and a conversation work better with five people.

## Explaining debt to people who do not write code

The product owner does not need to hear "coupling", "boundary" or "refactoring". They need delivery time and risk, in their terms.

- **Delivery time:** "Every change to deposits currently takes about two days longer than it should, because two modules read the same tables. We change deposits in about one ticket in three. Fixing it costs about four days and gets those two days back each time."
- **Risk:** "If Paylane changes a field, the staff deposit report breaks without any test failing. We would find out from a restaurant."
- **A date:** "Paylane will switch off its old capture endpoint in fourteen months. If we start in the last month, we will be doing it under pressure."
- **A choice, not a request:** "We can do this now at four days, or plan for the extra two days on each of the next six deposit tickets. Both are fine. I want you to know which one we are choosing."

Never ask for "a refactoring sprint". Ask for a number of days against a named problem, and show what you get back. Do not call something debt when it is a bug.

## Worked example: the Acme Reservations register

Five invented debts, ranked. Costs are person-days. "Changes" is how often the area is touched.

| Rank | What and where | Who it hurts | Changes | Cost to fix | Risk if ignored | Priority and why |
|---|---|---|---|---|---|---|
| 1 | **Deliberate.** The code that suggests alternative time slots when the requested one is full loads a venue's bookings for the whole day and computes the alternatives in memory on every request. The "is this slot free?" check itself is an indexed SQL query and is fine ([P1](principles.md#p1-simplicity-over-complexity)). Taken on to hit the first release date, behind the Availability module boundary. Expires at the load test before the restaurant group goes live | Guests (slow booking widget when the evening is nearly full), developers who get paged | A few times a year (the suggestion logic), but load rises with 150 more venues | 4 to 6 | The widget slows down or times out at the Saturday 19:00 peak, exactly when slots are full and alternatives are requested, once the new venues are live. Visible to restaurants, not a data or money risk | **Now.** The loan has an expiry and a date. Fix before go-live ([tension 2](example-project.md#the-tensions) and [tension 5](example-project.md#the-tensions)) |
| 2 | **Accidental.** The staff deposit report in Bookings reads Payments tables directly, bypassing the Payments contract. The architecture test has an exception for it | Developers working on deposits | Weekly: the deposit area is the most changed | 3 to 5 | A Payments schema change breaks the report with no failing test. The exception invites copies | **Now,** and before the [refund feature](estimation/example-estimate.md) starts, because that feature touches both modules. Cheaper now than in the middle of it |
| 3 | **Accidental, with a date.** Captures still use Paylane's old v1 endpoint. Holds already use v2. Paylane has announced that v1 ends in fourteen months | Developers, and every restaurant if it breaks | Rarely (the capture path is stable) | 3 to 6 | Captures stop on a known date | **Soon,** scheduled for about nine months before the sunset. The cost is low and flat until then, and the date makes it certain |
| 4 | **Accidental.** Reminders run in a hosted service inside the web app. A deploy at the wrong moment can skip or repeat a reminder. There is no record of "reminder sent" | Guests (duplicate SMS, which costs money, or none, which means no-shows), the team | Monthly | 4 to 8 | Duplicate or missing reminders after any deploy. Low individual harm, visible to restaurants | **Soon.** Real but not dangerous, and a deploy is a weekly event. Do it when Notifications is next touched |
| 5 | **Accidental.** The booking widget has no automated UI tests. QA checks it by hand on real phones before each release, using about one of their two days | QA, who spends half the working week on re-checks, and restaurants if a regression ships | Often: the widget changes with most releases | 6 to 10 for a smoke suite of five key flows | A broken widget on a restaurant's own website on a Saturday | **Later.** Painful, but the manual check works and the effort is high. I would fix it after the go-live date and I would write the suite for the five flows only |

### What I would not fix

These are on the register or in the heads of the team, and I would leave them alone:

- **Inconsistent naming in the older Availability code** (`GetFreeSlots` next to `FindTables`). It is stable, tested and changes a few times a year. Rename when you are already in the file, never in a PR of its own.
- **Two date-picker components in the staff app.** It is cosmetic and each screen works. Replace one when its screen is next redesigned.
- **Hand-written mapping between booking entities and DTOs.** It is boring, covered by tests and fast. An automatic mapper would add a dependency to save little.
- **The prototype's single large `Startup` file in the old admin tool.** Four people use it and it is due to be replaced. Fixing it costs more than the tool has left to live.

The rule of thumb: if it is stable, in a cold area, and the cost to fix is higher than a year of the pain it causes, record it as "Won't fix" and move on.

## What I would do and why

I would keep a register of the 10 to 15 items that matter, using the six fields above, and review it each quarter. I would reserve about 10% to 15% of the team's capacity for paying debt, and I would spend most of it by including the fix in the estimate of the feature that touches the area, as with the deposit report ahead of the refund feature, rather than in separate "refactoring" tickets that lose every prioritisation fight. I would take debt on purpose only when a real date requires it, outside money, personal data and authentication, with an owner and an expiry date written in the issue. I would never ask for a debt sprint.

## When NOT to apply this

With one or two developers on a short project, a register is overhead: keep a short list in the README and fix things as you pass them. Use the full process once more than three people work in the same code, or once a decision about debt needs to be explained to someone outside the team.

## Related

[Estimation guide](estimation/guide.md) · [Example estimate](estimation/example-estimate.md) · [Principles](principles.md) · [Definition of done](definition-of-done.md) · [Example project](example-project.md) · [Code review checklist](code-review/checklist.md) · [ADR guide](adr/README.md)
