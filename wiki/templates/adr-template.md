---
type: adr
id: ADR-NNNN
title: <short decision title>
status: proposed   # proposed | accepted | rejected | superseded
date: YYYY-MM-DD
deciders: [<name/role>]
tags: [architecture]
---

# ADR-NNNN — <short decision title>

## Status

Proposed — <date>. (Update to Accepted/Rejected/Superseded as it evolves. If
superseded, link the replacement: [[ADR-MMMM]].)

## Context

What is the situation and the forces at play? What problem are we solving, and
what constraints (scale, cost, team size, compliance, deadline) apply? Link the
relevant module and runbook notes: [[modules/<module>]], [[architecture/<area>]].

## Decision

The choice we are making, stated in one or two clear sentences.

## Alternatives Considered

| Option | Pros | Cons | Why not chosen |
| ------ | ---- | ---- | -------------- |
| <A> | | | |
| <B> | | | |

## Consequences

- **Positive:** <what gets easier/safer/cheaper>
- **Negative / trade-offs:** <what we accept as debt or risk>
- **Follow-ups:** <migrations, monitoring, or revisit triggers>

## Verification

How we will know this decision was right (a metric, a test, a review date).

> Related: [[decisions/index]] · drafted with the help of the `cto-agent`
> (see the [architecture-review](../../commands/architecture-review.md) command).
