# Example project: Acme Reservations

Every worked example in this repository uses the same fictional product, so you can see how one set of constraints pulls different decisions in different directions. Acme Reservations does not exist. The numbers, names and contracts are invented.

## When to use this document

Read it once before the ADR, the code review example or the principles. When an example says "the team", "the payment provider" or "the Bookings module", this is where those come from.

## The product

Acme Reservations is a table-reservation platform for independent restaurants. A restaurant signs up, defines its tables and opening hours, and gets a booking widget for its own website plus a staff view for the day's service. Diners book a table, optionally leave a card to guarantee it, and receive confirmation and reminders.

| | |
|---|---|
| Customers | ~400 restaurants at launch, 1,500 within two years (the plan, not a forecast) |
| Load shape | Quiet on weekdays. Friday and Saturday evenings produce ~10x the weekday traffic, roughly 30 booking requests per second at peak |
| Data | Diner names, emails and phone numbers. GDPR applies: consent, access and erasure requests, retention limits |
| Money | No-show deposits. A card hold is placed through an external payment provider |

## The team

- 5 developers, one of them the tech lead
- 1 QA engineer, part-time (two days a week)
- No dedicated SRE or platform team. Developers are on call in a rotation, informally
- Product owner and a designer shared with another team

## The stack

.NET 8, Blazor (server-rendered staff app, WebAssembly booking widget), a single relational database (PostgreSQL, managed), hosted on Azure App Service with Azure Service Bus available but not yet used. CI/CD on a hosted pipeline.

## The module map

The code is organised around six business capabilities. They are the unit the examples argue about.

| Module | Owns |
|---|---|
| Bookings | The reservation lifecycle: requested, confirmed, seated, cancelled, no-show |
| Availability | Tables, opening hours, capacity rules, "is there room at 20:30 for 4?" |
| Restaurants | Onboarding, restaurant profile, staff accounts |
| Guests | Diner profiles, consent, GDPR requests |
| Payments | Deposit holds and captures through the payment provider |
| Notifications | Confirmation and reminder emails and SMS |

The payment provider is called **Paylane** in all examples. It exposes a REST API and sends webhooks, and its sandbox is slower and flakier than production.

## The tensions

These are the reasons the examples have no obviously correct answer.

1. **Small team, large ambition.** The business plan assumes 4x growth. The team cannot afford architecture that only pays off at 4x if it slows delivery today.
2. **A fixed deadline.** A restaurant group with 150 venues signs on a fixed date five months out. Missing it costs the contract, not just a sprint.
3. **An integration the team does not control.** Paylane's API, rate limits and webhook behaviour are a given. Deposits are the feature the group cares about most.
4. **Personal data on a small budget.** GDPR obligations do not scale down with the team size.
5. **Weekend peaks with nobody watching.** Saturday 19:00 is the worst moment for an incident and the one with the least staff.

## How the documents use it

- [ADR 0001](adr/0001-modular-monolith-vs-microservices.md) decides the system shape under tensions 1, 2 and 5.
- [The example review](code-review/example-review.md) reviews a change to the Payments module under tensions 3 and 4.
- [Principles](principles.md) and the [definition of done](definition-of-done.md) draw their examples from the same product.

## Related

[Principles](principles.md) · [ADR guide](adr/README.md) · [Code review checklist](code-review/checklist.md)
