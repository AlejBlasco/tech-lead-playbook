# Tech Lead Playbook

How I make and explain technical decisions as a .NET tech lead: opinionated, with worked examples instead of a catalogue of best practices. It is for developers stepping into a lead role and for teams that want a starting point for their own ADRs, review habits and definition of done.

Every example uses one invented product, [Acme Reservations](docs/example-project.md), a table-booking platform built by a team of five with no SRE.

## Start here

1. [ADR 0001: modular monolith vs microservices](docs/adr/0001-modular-monolith-vs-microservices.md), a complete decision with options, trade-offs and revisit triggers.
2. [Example review](docs/code-review/example-review.md), a small payments PR and the comments it deserves, with labels and reasoning.

## Index

- [Example project](docs/example-project.md): the fictional product, team and constraints behind every example.
- [Principles](docs/principles.md): seven arguable stances for weighing technical decisions.
- [ADR guide](docs/adr/README.md): what an ADR is, when to write one, how to number and link them.
- [ADR template](templates/adr-template.md): the template, with the reason behind each field.
- [Pull request template](templates/pull-request-template.md): three questions, a risk level and the default definition of done as a checklist.
- [Code review checklist](docs/code-review/checklist.md): what to look at, what not to block on, how to label comments.
- [Definition of done](docs/definition-of-done.md): a short default checklist and how to scale it by risk.

## When NOT to apply this

Small project, one or two developers, a prototype? Skip most of it. Keep a three-question PR template, a bug template, and an ADR only for a decision that is expensive to reverse.

## Adaptable criteria, not rules

These are the criteria I use, with the context I use them in. Your team size, risk and deadlines are different, so expect to change them. Where a document says "What I would do and why", that is one person's stance, and it is meant to be argued with.

Licensed under the [MIT License](LICENSE).
