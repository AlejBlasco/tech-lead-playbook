# ADR 0001: Modular monolith vs microservices

- **Status:** Accepted
- **Date:** 2026-12-02
- **Deciders:** Tech lead, the four other developers, product owner (informed)

This is a worked example for the fictional [Acme Reservations](../example-project.md). It uses the [ADR template](../../templates/adr-template.md).

## Context

Acme Reservations is starting its first production-grade version. Today there is a prototype: one ASP.NET Core project, one database, no internal structure beyond folders. It works, but Availability rules, booking logic and payment code already reference each other freely.

We must decide the system shape before the team grows the code base by an order of magnitude in the next five months. A restaurant group with 150 venues signs on a fixed date, and deposits (via Paylane) are the feature it cares about.

If we do nothing, we keep the prototype structure. That is a real option and we treat it as one below.

## Constraints

- **Team:** 5 developers, 1 part-time QA, no SRE. Everyone is on call informally.
- **Deadline:** hard, five months. Missing it loses the contract.
- **Load:** ~30 requests per second at Friday and Saturday peak, 10x weekday. Not a scale problem for a single well-written .NET service.
- **Data:** personal data under GDPR. Erasure and export requests must work across everything we store about a diner.
- **Ops:** Azure App Service and a managed PostgreSQL. No Kubernetes experience on the team.
- **Soft constraint:** the business plan assumes 4x growth in two years. The plan is not a forecast.

## Options considered

### Option A: Modular monolith

One deployable and one database, divided into six modules (Bookings, Availability, Restaurants, Guests, Payments, Notifications). Each module has a public contract project and an internal implementation project. Modules own their tables (a schema per module) and talk to each other only through contracts. Boundaries are enforced by project references and an architecture test.

- **Pros:**
  - One deployment, one place to look at logs, one thing to run locally. A team of five can operate it.
  - In-process calls and one database transaction where we need it, notably Bookings plus Availability when a table is taken.
  - Boundaries are explicit, so extracting a module later is a mechanical job, not an archaeological one.
  - Fastest path to the deadline of the options that are not a mess.
- **Cons:**
  - Boundaries are only as strong as the discipline and the tests that guard them. Under deadline pressure, someone will reach into another module's tables.
  - Everything scales and deploys together. A bug in Notifications can take the whole app down.
  - One shared runtime means one shared set of dependency versions.

### Option B: Microservices

Six services (or fewer) with their own databases, communicating through HTTP and a message broker (Azure Service Bus).

- **Pros:**
  - Independent deployment and scaling. Notifications can fail without taking Bookings with it.
  - Strong, enforced boundaries: you cannot reach into another service's database.
  - Aligns with the growth plan if the team and traffic grow 4x.
- **Cons:**
  - Booking a table now spans Bookings, Availability and Payments. We need sagas or compensation instead of a transaction, and we must get idempotency and retries right in every hop.
  - Operations: service discovery, tracing, per-service pipelines, secrets, alerting for six services. With no SRE and no platform experience, that is a second job for developers.
  - Local development and end-to-end testing become much slower. The part-time QA engineer cannot cover integration testing across six services.
  - Realistically costs weeks of the five-month budget before the first feature is built. It is the option most likely to miss the deadline.
  - GDPR erasure now spans six databases and a broker.

### Option C: Plain monolith without enforced boundaries

Keep the prototype shape and add features. Structure by convention only.

- **Pros:**
  - Zero up-front cost. Fastest first month.
  - No ceremony: any code can call any other code.
- **Cons:**
  - The prototype already shows the coupling. In five months with five developers, it will be a ball of mud with a database to match.
  - Extracting anything later means untangling it first. Changes in Payments will break Bookings tests.
  - GDPR erasure needs a map of where personal data lives. In an unstructured monolith, that map is in people's heads.

## Decision

We will build Acme Reservations as a **modular monolith** with six modules, one deployable, one PostgreSQL database with a schema per module, and boundaries enforced by tests.

## Rationale

The decisive constraints are the team and the deadline. Microservices solve problems we do not have (independent scaling at traffic far above ours, many teams stepping on each other) and create problems we cannot afford (distributed transactions, operational surface, slower testing) with nobody to operate them. The plain monolith is cheapest for a month and most expensive by month four.

The modular monolith costs a little up front for module projects, contracts and a test, and buys what we need: parallel work without collisions, a clear place for personal data (Guests owns it), and a real option to extract a module later. It is the cheapest option that keeps a future microservices path open, which is the only part of the growth plan we are willing to pay for today ([P1](../principles.md#p1-simplicity-over-complexity), [P6](../principles.md#p6-design-for-change-where-change-is-expensive)).

Option B is not wrong in general. It is wrong for this team in this year ([P2](../principles.md#p2-decisions-need-context)).

## Consequences

### Positive

- One pipeline, one deployment, one on-call surface.
- Transactions where the domain needs them. Booking a table and confirming the reservation can be atomic.
- Module ownership and personal data location are visible in the structure, which helps GDPR work.
- A module can later become a service without rewriting its callers, because they already depend on a contract.

### Negative

- A deployment is all or nothing. A broken Notifications change blocks a Bookings hotfix unless we are disciplined with feature flags and small releases.
- We must maintain the boundaries: contract projects, an architecture test, and review attention. This is real, recurring work.
- A single database is a single failure domain and a single place to run out of capacity.
- We will occasionally be tempted to share a table between modules "just this once". Each time, the answer needs to be no.

## Risks

| Risk | Likelihood | Impact | Mitigation or early signal |
|---|---|---|---|
| Boundaries erode under deadline pressure | High | Medium | Architecture test fails the build. Reviewers block cross-module internal references ([checklist](../code-review/checklist.md)) |
| Shared database becomes a bottleneck at peak | Low | High | Load test at 3x expected peak before launch. Dashboard for DB CPU and connections |
| A module needs a different runtime or scaling profile sooner than expected | Low | Medium | Contracts already isolate it. Extract that module only |
| Team grows faster than the module structure | Medium | Medium | Re-check ownership at every revisit trigger below |

## Principles applied

- [P1. Simplicity over complexity](../principles.md#p1-simplicity-over-complexity): one deployable, one database.
- [P2. Decisions need context](../principles.md#p2-decisions-need-context): the answer depends on team size and operational capacity.
- [P3. Trade-offs are explicit](../principles.md#p3-trade-offs-are-explicit): the negative consequences and risks above.
- [P5. Automate repetitive work](../principles.md#p5-automate-repetitive-work-after-it-has-hurt-twice): boundaries are checked by a test, not by memory.
- [P6. Design for change where change is expensive](../principles.md#p6-design-for-change-where-change-is-expensive): contracts and data ownership are where we invest.

## How the boundaries are enforced

Each module has two projects: `AcmeReservations.<Module>.Contracts` (public interfaces and DTOs, no logic) and `AcmeReservations.<Module>` (implementation, internal by default). A module may reference another module's Contracts project but never its implementation. For example, Bookings asks Availability a question through a contract:

```csharp
namespace AcmeReservations.Availability.Contracts;

public interface IAvailabilityApi
{
    Task<bool> HasCapacityAsync(
        Guid restaurantId,
        DateTime startsAtUtc,
        int partySize,
        CancellationToken cancellationToken);
}
```

Project references already make the wrong thing hard, but they do not prevent someone adding a reference "to get it working". This test closes that gap (it uses xUnit):

```csharp
using System.Reflection;
using Xunit;

namespace AcmeReservations.ArchitectureTests;

public class ModuleBoundaryTests
{
    private static readonly string[] Modules =
    {
        "Bookings", "Availability", "Restaurants", "Guests", "Payments", "Notifications",
    };

    public static IEnumerable<object[]> ModuleNames =>
        Modules.Select(module => new object[] { module });

    [Theory]
    [MemberData(nameof(ModuleNames))]
    public void Module_does_not_reference_the_implementation_of_another_module(string module)
    {
        var assembly = Assembly.Load($"AcmeReservations.{module}");

        var otherImplementations = Modules
            .Where(other => other != module)
            .Select(other => $"AcmeReservations.{other}")
            .ToHashSet();

        var illegalReferences = assembly
            .GetReferencedAssemblies()
            .Select(reference => reference.Name)
            .Where(name => name is not null && otherImplementations.Contains(name))
            .ToList();

        Assert.Empty(illegalReferences);
    }
}
```

The test is deliberately small. It does not catch shared tables, which is why each module also gets its own database schema and its own database role in the migrations.

## Revisit triggers

Reopen this decision if any of these happens. Each is measurable.

1. **Team size:** more than 12 developers, or three or more teams regularly blocked by each other's merges or releases.
2. **Independent scaling:** one module needs 5x or more capacity than the rest at peak (for example availability queries during a marketing campaign), and DB or CPU sizing for that module alone is driving the cost.
3. **Release coupling:** more than two production releases in a quarter are delayed or rolled back because of a change in a module unrelated to the one that mattered.
4. **Boundary erosion:** the architecture test is disabled or bypassed twice in a quarter, or two modules end up sharing a table.
5. **Operations:** Acme hires an SRE or platform team, which removes constraint 'no one to operate it'.
6. **Failure isolation:** a Notifications or Payments failure takes the booking flow down more than once, and a queue plus a worker would fix it. In that case extract only that module.

If a trigger fires, the first step is to extract the one module concerned, not to start migrating the whole system.

## What I would do and why

Modular monolith. The team size and the deadline decide it before the architecture does: with no SRE and five months, the weeks microservices would cost are the weeks we would not have. I would spend part of that time on observability (structured logs with a correlation id per booking, error alerting and the DB dashboard) and on the architecture test above. The first boundary violation fails the build and the PR is blocked, but I would treat it as a conversation about why the shortcut was tempting, not as an incident. I would bring in a message broker only when the failure-isolation trigger fires, and then for one module.

## Related

[Example project](../example-project.md) · [Principles](../principles.md) · [ADR guide](README.md) · [ADR template](../../templates/adr-template.md) · [Code review checklist](../code-review/checklist.md) · [Definition of done](../definition-of-done.md)
