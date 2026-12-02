# Estimation guide

An estimate is a statement about what you expect, made with incomplete information. Most estimation trouble comes from treating it as a promise, or from giving one number where the honest answer is a range. Examples use [Acme Reservations](../example-project.md).

## When to use this document

Before you answer "how long will this take?", and when you are about to give a date to a product owner, a client or a manager. Also when a team keeps missing its own estimates and nobody can say why.

## The criterion: say what you know, what you assume, and how wrong you could be

A good estimate is a range with its assumptions and a confidence level, given early enough to change a decision. It is not a precise number and it is not a date.

### Four words that get mixed up

| Word | What it is | Unit |
|---|---|---|
| **Effort** | Work needed, as if one person did it without interruption | Person-days |
| **Duration** | Calendar time until it is finished, once people, meetings, reviews, on-call and other work are included | Weeks |
| **Complexity** | How hard the problem is: many rules, many states, many parts that interact | Not a unit. It drives effort |
| **Uncertainty** | How much we do not know yet: an unfamiliar API, unclear requirements, a provider we do not control | Not a unit. It drives the width of the range |

A task can be simple and uncertain (one call to an undocumented endpoint) or complex and certain (a long, well-understood rule set). They need different responses: uncertainty is reduced by learning something (a spike, a sandbox call, a question to the provider). Complexity is reduced by splitting or simplifying. Estimating harder does neither.

Effort turns into duration through capacity. Five developers do not give five developer-days per day. On Acme Reservations I plan on roughly 60% of the nominal time for feature work, because the rest goes to review, meetings, support, informal on-call and the unplanned. That factor is a guess to be corrected with your own history.

### Estimate, target, commitment

These are three different things, and most conflicts come from confusing them.

- **Estimate:** what we think will happen, given what we know. A range.
- **Target:** what the business wants. "The restaurant group signs on 14 May."
- **Commitment:** what we promise, and accept being held to. It is made after comparing the estimate with the target and agreeing what gives way (scope, date, people, quality).

If the estimate does not fit the target, the answer is a conversation about scope or date. It is not a smaller estimate. Shrinking an estimate to match a target does not shrink the work; it removes the buffer that was absorbing the surprises.

## How to estimate

### 1. Decompose until the parts are small enough to reason about

Split the work into pieces of about one to five person-days. Smaller pieces are easier to compare with something you have done before, and an uncertainty is easier to spot in a small piece than in a feature called "refunds". Include the work that is always forgotten: tests, migrations, review, sandbox verification, monitoring, a feature flag, documentation for support.

If a piece cannot be split because you do not know what it contains, that is the finding. Mark it as a spike with a time box and estimate it after.

### 2. Give a range per piece, not a number

For each piece write three numbers:

- **Optimistic:** it goes well. Nothing surprising, nobody is ill, the API behaves as documented.
- **Likely:** what usually happens, including the normal small surprises.
- **Pessimistic:** a bad but plausible case. Not a disaster, not "the provider cancels the product".

The range is wide where the uncertainty is. A wide range on a piece is information: it tells the product owner where the risk is.

### 3. Do not add up the optimistic cases

The sum of the optimistic cases is the estimate of a project where every piece goes as well as it can, at the same time. That almost never happens. Two reasons:

- **Asymmetry.** A task cannot take less than zero, but it can take three times longer than expected. Errors are lopsided, so the average is above the "likely" and far above the "optimistic".
- **Many small risks add up.** Each piece has some chance of going badly. With nine pieces, the chance that none of them does is small, even if each one is probably fine.

The opposite error is also real: adding all the pessimistic cases assumes everything goes wrong at once, which is also unlikely. Unless the risks share one cause (for example, all pieces depend on a sandbox that is down), the total range is narrower than the sum of the ranges.

A simple way to combine is the weighted average `(optimistic + 4 × likely + pessimistic) / 6` per piece, summed for a central figure, and then a judgement call for the upper end where shared risks exist. It is not a precise method and I do not pretend it is. It is better than adding single numbers because it forces the three questions, and the shape of the answer (a central value with a tail) is the one that matches reality. [The example estimate](example-estimate.md) shows it in use.

### 4. Write down the assumptions

Every estimate stands on assumptions. Write them as a short list next to the numbers: "Paylane's sandbox supports refunds", "the existing cancellation flow does not need a redesign", "two developers, no other priority work". When an assumption turns out to be false, you can point at the line and say what changes, instead of arguing about whether the estimate was wrong.

An assumption you cannot check cheaply is a risk. Move it to the risk list with an owner.

### 5. Dependencies before dates

Before you give a date, list what you depend on and who controls it: a provider's sandbox access, an answer from legal, a design that is not finished, a person on holiday, another team's release. A date that ignores a dependency is a guess about someone else's calendar.

For every dependency, write the date by which you need it. If it is late, the delivery moves by the same amount, usually more. Ask for dependencies in the first week, not in the week you need them.

### 6. State your confidence

Add one sentence: how sure are you of the range? I use three levels:

- **High:** we have done something very close before, and nothing external is involved. Ranges are narrow.
- **Medium:** the work is understood, but one or two parts depend on something we do not control or have not tried.
- **Low:** we are guessing at the shape of the work. Say so, and offer a spike instead of a number.

Confidence is a statement about the range, not about the person. "Low confidence" is a useful thing to say, and a team that cannot say it will pad every number instead.

### 7. Re-estimate when something changes, not on a schedule

Re-estimate when:

- an assumption turns out to be false,
- a dependency moves,
- a spike answers a question that was open,
- scope changes, even slightly,
- a quarter of the work is done and the actuals differ from the plan by more than the range allows.

Do not re-estimate because someone is nervous or because a week has passed. And do not quietly change the number: say what changed and why, and keep the old one for comparison. The history is how you learn to estimate better.

## Communicating an estimate to a product owner

The product owner needs to decide something: whether to start, what to cut, what date to promise. Give them what they need for that decision, in this order:

1. **The range and the date it implies.** "Four to six weeks, most likely about four and a half."
2. **How sure you are.** "Medium confidence."
3. **The one or two things that move it.** "Mostly the webhook behaviour. We will know after a two-day spike."
4. **What you need from them,** with a date. "Paylane sandbox access by Friday."
5. **The options.** "If the date is firm, we can ship without the staff-view status and add it after."

Avoid giving a single number "because they asked for one". They will remember it, and the range will be forgotten. If a number is demanded, give the upper end of the range you are willing to defend, and say that it is the upper end.

Say risks as a trade-off, not as a warning: what could go wrong, how likely, what it would cost in time, and what you are doing about it. "There is a risk" with no number gives the other person nothing to decide with.

## Story points or time ranges?

Story points are a unit of relative size, and they are fine for that: a team that sizes work as small, medium or large and finds that quick and useful should keep doing it. The trouble starts when points are turned into something else. A velocity becomes a target, points get converted into days for an outsider, or the team debates whether a task is a 3 or a 5 for twenty minutes. At that point you have all the cost of estimating and none of the clarity of a time statement.

Time ranges are the ones that people outside the team understand, and they carry the uncertainty openly. The cost is that people read days as promises, which is why the range, the assumptions and the confidence always travel with them.

## Worked example

[Example estimate: refunding a deposit when a booking is cancelled](example-estimate.md) is a complete estimate for one Acme Reservations feature, with the breakdown, assumptions, dependencies, risks, confidence, what would change the numbers, and the message to the product owner.

## What I would do and why

I would estimate in person-days as ranges (optimistic, likely, pessimistic) for the pieces, convert to a duration in weeks using a capacity factor, and give the product owner a range, a confidence level and the two assumptions that move it most. I would use relative sizes (small, medium, large) inside the team to slice sprints if the team likes them, and I would not report points outside the team, track velocity as a performance number or convert points to days. If someone needs a single number, it is the top of the range I am prepared to defend. I would estimate again only when something changes and write down what. When confidence is low, I would propose a time-boxed spike of one to three days before giving any figure, because a precise number built on a guess is worse than a candid "I don't know yet, and this is how we will find out". <!-- TODO(alex): confirm or rewrite -->

## When NOT to apply this

For a task of an hour or two, or a bug you can fix before lunch, do not estimate in writing. Just do it. For a small team that ships every few days and talks every day, a three-line range on the bigger items is plenty: you do not need decomposition tables and confidence levels. Use the full version when someone outside the team will plan around your answer, when money or a contract depends on it, or when there is an unknown you do not control.

## Related

[Example estimate](example-estimate.md) · [Technical debt](../technical-debt.md) · [Example project](../example-project.md) · [Principles](../principles.md) · [Definition of done](../definition-of-done.md) · [Milestone plan template](../../templates/milestone-plan.md)
