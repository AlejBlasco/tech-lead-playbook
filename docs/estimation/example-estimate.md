# Example estimate: refunding a deposit when a booking is cancelled

A complete estimate for one feature of the fictional [Acme Reservations](../example-project.md), written the way I would hand it to the product owner. The method is in the [estimation guide](guide.md). The numbers are invented but consistent with the team in the example project: five developers, one part-time QA engineer (two days a week), no SRE.

## When to use this document

When you want to see what a finished estimate looks like: ranges per piece, assumptions, dependencies, risks, confidence, what would change the numbers, and the message that goes with it. Use it as a layout to copy, not as a benchmark for your own numbers.

## The feature

When a booking that has a deposit is cancelled inside the restaurant's free-cancellation window, or cancelled by the restaurant, the guest's deposit is given back automatically.

Paylane offers two operations. A deposit that is still a hold is **released**. A deposit that was already captured (the guest was marked as a no-show and staff then cancelled it as a mistake) is **refunded**. The feature handles both.

**In scope:**

- Triggering the release or refund when a booking is cancelled, from the staff app and from the guest's cancellation link.
- Tracking the outcome on the booking (`RefundPending`, `Refunded`, `RefundFailed`) and showing it in the staff view.
- Handling Paylane's asynchronous confirmation (webhook) and a reconciliation job for refunds that never confirm.
- A confirmation email to the guest.
- A feature flag, monitoring and a short runbook for support.

**Out of scope:** partial refunds, refunds for chargebacks and disputes, bulk refunds, accounting exports, currencies other than EUR.

## Breakdown

Person-days of effort, as if one developer did each piece without interruption. Weighted = (optimistic + 4 × likely + pessimistic) / 6, rounded per row.

| # | Piece | Optimistic | Likely | Pessimistic | Weighted |
|---|---|---|---|---|---|
| 1 | Payments contract: `ReleaseDepositAsync` and `RefundDepositAsync` on our own interface, our own result types (no Paylane types leaving Payments), stable idempotency keys | 1 | 1.5 | 3 | 1.7 |
| 2 | Paylane client: release and refund calls, error mapping (declined, unavailable, already released), timeouts and cancellation | 2 | 3 | 6 | 3.3 |
| 3 | Bookings: trigger on cancellation, new states, cancellation-window rule, migration | 2 | 3 | 5 | 3.2 |
| 4 | Paylane webhook for refund confirmation: signature check, idempotent handling, out-of-order and duplicate events | 2 | 4 | 8 | 4.3 |
| 5 | Reconciliation job for refunds still pending after a threshold, with an alert | 1.5 | 3 | 5 | 3.1 |
| 6 | Staff view status and the guest confirmation email | 1.5 | 2 | 4 | 2.3 |
| 7 | Automated tests: decline, timeout, same-cancellation-twice, webhook duplicates, fake Paylane client | 2 | 3 | 5 | 3.2 |
| 8 | Sandbox verification and exploratory testing, including about two QA days | 1.5 | 3 | 6 | 3.3 |
| 9 | Review, feature flag, monitoring, runbook, rollout outside the Friday and Saturday peak | 1 | 2 | 3 | 2.0 |
| | **Total** | **14.5** | **24.5** | **45** | **26.4** |

The first two days of work are a sandbox spike inside pieces 2 and 4: call release and refund in the sandbox and see exactly what Paylane sends back and when.

### Why I do not use the sum of the optimistic column

14.5 person-days needs all nine pieces to go as well as they can at the same time, including three that depend on Paylane's sandbox. I would not accept that as a plan. The sum of the pessimistic column (45) is also not the answer: it needs everything to go badly at once, and most of the risk is concentrated in pieces 2, 4 and 8, not spread evenly.

### Effort range

- **Central:** about 26 person-days.
- **Low end, about 22:** the "likely" sum (24.5) with a little luck.
- **High end, about 34:** the central figure plus about 8 days for the case where Paylane's sandbox misbehaves. Pieces 2, 4 and 8 together sit about 9 days above their weighted values. I take most of that, not all, and not the tails of the other six pieces. This is a judgement call and I say so.

## From effort to duration

- Two developers on the feature, the other three on the rest of the deadline work.
- Capacity factor 60%: reviews, meetings, support and informal on-call take the rest. Two developers give about 6 person-days of feature work per week.
- QA is available two days a week, so pieces 8 and 9 start in week 4 at the earliest. About four QA days across weeks 4 and 5 fits.

| | Effort | Duration |
|---|---|---|
| Low | 22 days | about 4 weeks |
| Central | 26 days | about 4.5 weeks |
| High | 34 days | about 6 weeks |

**Result: four to six weeks, most likely about four and a half, ready to switch on behind a feature flag.** It fits inside the five-month window before the restaurant group goes live, with room for the other deposit work, if nothing else takes the same two developers.

## Assumptions

1. Paylane's sandbox supports release and refund, and sends a webhook when a refund completes. **Not yet confirmed.**
2. Refunds are asynchronous: the call returns "pending" and the webhook confirms within minutes. The documentation is ambiguous.
3. Paylane accepts an idempotency key on refund and release, as it does on hold.
4. Bookings already has a per-restaurant free-cancellation window. If it does not, see the table below.
5. The booking state machine takes three new states without redesign.
6. The staff view needs a status badge, not a new screen.
7. No new infrastructure and no message broker. The reconciliation job runs in the existing background worker.
8. Two developers, no other priority work for them, 60% capacity.

## Dependencies

| What | Who controls it | Needed by |
|---|---|---|
| Confirmation that the sandbox supports release, refund and refund webhooks | Paylane (through their support contact) | Start of week 1 |
| Production account enabled for refunds | Paylane account manager. Lead time unknown | Request in week 1, needed by week 5 |
| Decision on restaurant-initiated cancellations: always refund, or per restaurant | Product owner | End of week 1 |
| Copy for the guest confirmation email | Designer (shared with another team) | Week 3 |
| QA availability: two days a week | QA engineer | Weeks 4 and 5 |

## Risks

| Risk | Likelihood | Effect on the estimate | Mitigation or early signal |
|---|---|---|---|
| Paylane's refund webhook is late, duplicated or missing in the sandbox | Medium | +3 to +4 days (pieces 4, 8) | The week-1 spike. Reconciliation (piece 5) is in scope anyway |
| Sandbox slowness and flakiness stretch verification | High | +2 to +3 days (piece 8) | Fake client for automated tests. Sandbox sessions in batches |
| A refund fails after the booking is already cancelled, and the guest believes they were refunded | Medium | Big impact on trust. Little on dates | `RefundFailed` state, an alert, and a runbook step for support. All in scope |
| Production refunds are not enabled in time | Low to medium | Delays launch, not development | Ask in week 1 |
| Personal data in logs or in the email payload | Low | None if the review catches it | Log the booking id only ([definition of done](../definition-of-done.md)) |

## Confidence

**Medium.** The Acme side of the work is well understood and the team has built a similar integration for deposit holds. What we do not know is how Paylane behaves for refunds, and we do not control it.

My own figures: about a 50% chance that it is ready behind the flag within 4.5 weeks, and about an 80% chance within 6 weeks. These are judgements, not statistics.

## What would change the estimate

| If | Then |
|---|---|
| Paylane's refund result is synchronous and there is no webhook | Pieces 4 and 5 shrink. About 3 to 4 days less, duration closer to 4 weeks |
| Webhooks are unreliable even in production-like tests | Reconciliation becomes the main path. About 4 to 6 days more |
| There is no free-cancellation window setting in Bookings | About 2 to 3 days more |
| The product owner wants partial refunds | Not in this estimate. About 6 to 10 more days, and it needs its own estimate |
| A third developer joins the feature | Not much faster: the pieces depend on each other and review capacity does not grow. At best half a week saved |
| One of the two developers is pulled onto an incident or other work | Duration grows in proportion, not effort |

## Message to the product owner

> **Deposit refunds on cancellation: estimate**
>
> **Short version:** four to six weeks, most likely about four and a half, with two developers. Confidence is medium.
>
> **What this includes:** automatic release or refund of the deposit when a booking is cancelled in the free window or by the restaurant, a status in the staff view, a confirmation email, monitoring, and a way to catch refunds that never confirm. It does not include partial refunds.
>
> **What moves the date:** how Paylane behaves for refunds. We will know much more after two days in their sandbox in the first week, and I will send an updated estimate then. If Paylane confirms refunds without webhooks, we are closer to four weeks.
>
> **What I need from you:** a decision by the end of week 1 on whether the restaurant's own cancellations always refund the deposit, and your help to get Paylane's account manager to enable refunds on our production account. I will give you the exact request.
>
> **If the date is firm:** the cheapest thing to cut is the status badge in the staff view and the confirmation email, which would save about 2 days. I would not cut the reconciliation job: it is what stops a guest being told they were refunded when they were not.

## What I would do and why

I would not give a date before the spike. The two days with Paylane's sandbox remove the largest uncertainty, and the estimate after them is worth more than the one before. If the product owner needs a date today, I would give the high end (six weeks) and say that it is the high end. I would also keep the reconciliation job and the `RefundFailed` state in scope whatever happens to the date: they are what protects the guest's money, and they are the first thing teams cut and the last thing they regret. <!-- TODO(alex): confirm or rewrite -->

## Related

[Estimation guide](guide.md) · [Example project](../example-project.md) · [Definition of done](../definition-of-done.md) · [Technical debt](../technical-debt.md) · [Example review](../code-review/example-review.md)
