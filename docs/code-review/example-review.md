# Example review: holding a deposit

A fictional pull request for [Acme Reservations](../example-project.md) and the review it receives, with the label and the reasoning for each comment. The labels are defined in the [checklist](checklist.md#labelling-comments).

## When to use this document

When you want to see what "block on risk, not on taste" looks like in practice, or when you are calibrating a new reviewer.

## The pull request

**Title:** Hold deposit when a booking has a card guarantee
**Author:** a developer on the team. **Reviewer:** the tech lead, plus a second reviewer who knows Payments, as the [definition of done](../definition-of-done.md) requires for High-risk changes (their comments are not shown).
**Description:** "Adds `DepositService`, called from the booking flow when the restaurant requires a deposit. Calls Paylane to hold €5 per guest. Works in the sandbox."

The change is small (one class), which is exactly why it is easy to let it through.

### What already exists

```csharp
using Microsoft.Extensions.Logging;

namespace AcmeReservations.Payments;

public record Money(decimal Amount, string Currency);

public record DepositResult(bool Succeeded, string? ProviderReference);

public class Reservation
{
    public Guid Id { get; init; }
    public string GuestEmail { get; init; } = "";
    public int PartySize { get; init; }
    public string? DepositReference { get; set; }
}

public interface IPaylaneClient
{
    Task<DepositResult> HoldDepositAsync(
        string cardToken, Money amount, string idempotencyKey, CancellationToken cancellationToken);
}

public interface IReservationRepository
{
    Task<Reservation?> GetAsync(Guid id, CancellationToken cancellationToken);
    Task SaveAsync(Reservation reservation, CancellationToken cancellationToken);
}
```

### The change under review

The code as submitted:

```csharp
public class DepositService
{
    private readonly IPaylaneClient _paylane;
    private readonly IReservationRepository _repo;
    private readonly ILogger<DepositService> _logger;

    public DepositService(
        IPaylaneClient paylane, IReservationRepository repo, ILogger<DepositService> logger)
    {
        _paylane = paylane;
        _repo = repo;
        _logger = logger;
    }

    public bool HoldDeposit(Guid reservationId, string cardToken)
    {
        var reservation = _repo.GetAsync(reservationId, CancellationToken.None).Result;
        if (reservation == null)
        {
            return false;
        }

        var amount = new Money(reservation.PartySize * 5, "EUR");

        try
        {
            _logger.LogInformation(
                "Holding deposit for {Email} with card {Card}", reservation.GuestEmail, cardToken);

            var result = _paylane
                .HoldDepositAsync(cardToken, amount, Guid.NewGuid().ToString(), CancellationToken.None)
                .Result;

            if (result.Succeeded)
            {
                reservation.DepositReference = result.ProviderReference;
                _repo.SaveAsync(reservation, CancellationToken.None).Wait();
                return true;
            }

            return false;
        }
        catch (Exception)
        {
            return false;
        }
    }
}
```

The PR has no tests.

## The review

### 1. blocking: no timeout or cancellation, and it blocks threads (`.Result`, `.Wait()`)

> **blocking:** `.Result` and `.Wait()` block a thread-pool thread for the whole Paylane call, and `CancellationToken.None` means nothing ever cancels it. Paylane's sandbox is slow and production will have bad days. On a Saturday at 19:00, with ~30 booking requests per second, a slow Paylane means every worker thread is waiting on it and the whole app stops answering, including bookings that do not use deposits. Please make this `async` all the way and pass the request's `CancellationToken` down.

*Reasoning.* This is not about style. The failure mode is an outage at the worst moment, and it is the kind of thing that only appears under load, so it will not show up in the sandbox. That is why it is blocking.

### 2. blocking: random idempotency key makes retries charge twice

> **blocking:** `Guid.NewGuid()` as the idempotency key means every call is a new operation as far as Paylane is concerned. If the booking request is retried (by the user, a proxy, or a timeout where Paylane did apply the hold), we create a second hold on the guest's card. The key must be stable for the same logical operation. `deposit-{reservation.Id}` would do.

*Reasoning.* This costs a real person real money and generates support tickets that look like fraud. It is cheap to fix and expensive to explain. Blocking.

### 3. blocking: card token and email in the logs

> **blocking:** We log the guest's email and the card token at `Information`. Logs go to a store the whole team can read and which we keep for 90 days. Email is personal data under GDPR, and we should not hold payment tokens in logs at all. Log the reservation id instead: it tells us what we need and nothing we are not allowed to keep.

*Reasoning.* The cost is not a bug but a compliance problem that is hard to fix after the fact (the data is already in the log store). The lowest bar to block is here ([security and privacy](checklist.md#4-security-and-privacy)).

### 4. blocking: `catch (Exception)` returns `false`

> **blocking:** A declined card, a timeout, a Paylane outage and a `NullReferenceException` in our own code all return `false`, so the caller cannot tell them apart. The caller will show "your card was declined" for a Paylane outage, and we will have no log of the exception at all. Please return something that separates "declined" (tell the guest) from "provider unavailable" (retry or let the booking go ahead without a deposit, depending on the restaurant's rule), and let unexpected exceptions propagate to the global handler.

*Reasoning.* An outcome that hides which failure occurred forces wrong behaviour downstream. This one is a design issue as much as a bug, so I explain what I would do rather than only pointing at the line.

### 5. blocking: no tests on a payment path

> **blocking:** There is no test for the decline path, the timeout path, or the "same reservation called twice" path. For a change that touches money I would like at least those three. Happy path alone does not tell us this works. Happy to pair on the fake `IPaylaneClient`.

*Reasoning.* The standard is risk, not coverage ([definition of done](../definition-of-done.md)). The same missing tests in a settings page would be a suggestion. In Payments they block.

### 6. suggestion: name the deposit amount

> **suggestion:** `PartySize * 5` is the business rule hidden as a number. Even a `private const decimal DepositPerGuestEur = 5m;` gives it a name and a place to change. If restaurants will later configure it, that is a follow-up, not part of this PR.

### 7. suggestion: return an outcome, not a `bool`

> **suggestion:** Related to comment 4: a small enum (`Held`, `Declined`, `Unavailable`, `ReservationNotFound`) is enough and keeps the callers honest. I have sketched it below.

### 8. question: what if Paylane succeeds and `SaveAsync` fails?

> **question:** If the hold is placed and saving the reference then throws, we have a hold on the card and no record of it. Is that handled somewhere I cannot see? If not, I would accept a TODO and an issue for a reconciliation job rather than solving it here. Just tell me which.

*Reasoning.* I genuinely do not know if it is handled, and the answer decides whether this is blocking. A question is the honest label.

### 9. nit: `== null` and `_repo`

> **nit:** `reservation is null` is the convention in the rest of the module. And `_repo` could be `_reservations`. Ignore if you are short on time.

### What I did not comment on

- **The private fields' order and blank lines.** The formatter and analyser decide that.
- **Whether `DepositService` should be split into a "hold" and a "save" service.** I would not have done it that way, but it is a taste argument and the class is small.
- **A possible `IDepositService` interface.** There is one implementation and no boundary. Not yet.

## The fix

This is roughly what the author sends back. It is not the only valid answer. The revised code:

```csharp
public enum DepositOutcome
{
    Held,
    Declined,
    Unavailable,
    ReservationNotFound,
}

public class DepositService
{
    private const decimal DepositPerGuestEur = 5m;

    private readonly IPaylaneClient _paylane;
    private readonly IReservationRepository _reservations;
    private readonly ILogger<DepositService> _logger;

    public DepositService(
        IPaylaneClient paylane,
        IReservationRepository reservations,
        ILogger<DepositService> logger)
    {
        _paylane = paylane;
        _reservations = reservations;
        _logger = logger;
    }

    public async Task<DepositOutcome> HoldDepositAsync(
        Guid reservationId, string cardToken, CancellationToken cancellationToken)
    {
        var reservation = await _reservations.GetAsync(reservationId, cancellationToken);
        if (reservation is null)
        {
            return DepositOutcome.ReservationNotFound;
        }

        var amount = new Money(reservation.PartySize * DepositPerGuestEur, "EUR");
        var idempotencyKey = $"deposit-{reservation.Id}";

        DepositResult result;
        try
        {
            result = await _paylane.HoldDepositAsync(cardToken, amount, idempotencyKey, cancellationToken);
        }
        catch (HttpRequestException exception)
        {
            _logger.LogWarning(
                exception, "Paylane unavailable while holding deposit for reservation {ReservationId}", reservation.Id);
            return DepositOutcome.Unavailable;
        }

        if (!result.Succeeded)
        {
            return DepositOutcome.Declined;
        }

        reservation.DepositReference = result.ProviderReference;
        await _reservations.SaveAsync(reservation, cancellationToken);
        return DepositOutcome.Held;
    }
}
```

Note what it still does not do: it does not handle timeouts that surface as `TaskCanceledException` from the HTTP client, and it does not reconcile a hold that was placed but not saved (comment 8). Both are real, and both are follow-up issues. Merging a PR that fixes the blockers and files two honest issues is better than holding it for a perfect version.

## What I would do and why

Five blockers out of nine comments is far above the one-in-five I treat as a warning in the [checklist](checklist.md#what-i-would-do-and-why), and on most PRs it would mean the work needed a conversation before the code. Here they are justified: the change is in Payments and handles personal data, which is High risk in the [definition of done](../definition-of-done.md). Even so, the real fix is earlier: a change like this should have had a short design conversation before the first line. In the comments I would write the harm, not the rule ("every worker thread waits on Paylane" teaches more than "do not use .Result"). Once the blockers are fixed I would check only those changes, not re-review the whole PR, and approve with the nits and suggestions left open.

## Related

[Checklist](checklist.md) · [Definition of done](../definition-of-done.md) · [Principles](../principles.md) · [ADR 0001](../adr/0001-modular-monolith-vs-microservices.md) · [Example project](../example-project.md)
