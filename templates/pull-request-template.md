<!--
How to use: copy this file to .github/pull_request_template.md in your repository and GitHub will pre-fill every new PR with it.
The three questions come first because they are the minimum a reviewer needs. The checklist is the default definition of done (docs/definition-of-done.md).
Delete the comments in your copy. Delete the "High / Critical" section on PRs that do not carry that risk label.
-->

## What changed

<!-- One or two sentences. What a reviewer would see if they ran it, not a list of files. -->

## Why

<!-- The ticket, the incident or the decision behind it. Link the ticket and any ADR. -->

## How it was tested

<!-- What you ran and saw working, and which automated tests cover the risky parts. "Not tested" is a valid answer if you say why. -->

## Risk

<!-- Pick one and add the matching label to the PR. Examples are in the definition of done. -->

- [ ] Low
- [ ] Normal
- [ ] High
- [ ] Critical

## Definition of done

- [ ] It does what the ticket asked, and I have seen it work (run it, not just compile it).
- [ ] Tests cover the risky parts of the change (money, state transitions, personal data, failure paths).
- [ ] The build is green: compilation, analysers, tests, architecture test.
- [ ] A peer has reviewed it and every **blocking** comment is resolved.
- [ ] Nothing sensitive leaks: no personal data or secrets in logs, URLs, exceptions or test data.
- [ ] Failure is visible: errors are logged with enough context to diagnose, and no path fails silently.
- [ ] It can be released and, if needed, undone: migrations run forwards on a copy of production data, and there is a rollback or a feature flag for anything not trivially reversible.
- [ ] Docs follow the code: this description says what and why, an ADR exists for any hard-to-reverse decision, and user-facing or operational changes are noted for support.

## High / Critical only

<!-- Keep this section only if the PR is labelled High or Critical. Delete it otherwise. -->

- [ ] Tests for failure paths and idempotency.
- [ ] A second reviewer.
- [ ] Written rollback plan: <!-- link or a few lines -->
- [ ] Manual check in the Paylane sandbox (if Payments).
- [ ] Load check (if on the hot path).
- [ ] **Critical only:** design discussed before coding, deploy outside peak hours, someone watching monitoring for the first hours.
