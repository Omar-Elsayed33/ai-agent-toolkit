---
type: runbook
title: <operation / incident name>
system: <service or component>
severity: <info | low | medium | high | critical>
owner: <team/role>
date: YYYY-MM-DD
tags: [runbook, ops]
---

# Runbook — <operation / incident name>

## Summary

One or two lines: what this runbook is for and when to reach for it.

## Preconditions

- Access required (which host/account, what role). Never paste secrets — use the
  local terminal and SSH key.
- Tools required (`docker`, `psql`, `aws`, …).

## Symptoms / Trigger

What the operator observes that means "run this" (alerts, error rates, user
reports).

## Diagnosis — 🔍 Investigation (read-only first)

```bash
# read-only commands to establish facts before any change
```

State the hypothesis and confidence before acting.

## Mitigation — ✅ Safe fix

```bash
# low-risk, reversible steps to stop the bleeding
```

## Permanent Fix — ⚠️ Risky (requires explicit confirmation)

State the blast radius, who is affected, and whether users are interrupted.

```bash
# state-changing steps — confirm the exact target first
```

## Rollback — ↩️

```bash
# how to undo every change above
```

## Verification

How to confirm the system is healthy again.

## Post-Incident Notes

Timeline, root cause, follow-ups (monitoring/alerts to add, this runbook's gaps).

> Related: [[troubleshooting/index]] · pairs with the
> [devops-investigation](../../commands/devops-investigation.md) command and the
> `devops-agent`.
