---
type: incident
id: INC-YYYYMMDD-NN
title: <short incident title>
severity: <SEV1 | SEV2 | SEV3>
status: <investigating | mitigated | resolved | postmortem>
started: YYYY-MM-DD HH:MM TZ
resolved: YYYY-MM-DD HH:MM TZ
tags: [incident, ops]
---

# Incident — <short incident title>

## Impact

Who/what was affected (which tenants, which features), for how long, and the
user-visible symptom.

## Timeline

| Time (TZ) | Event |
| --------- | ----- |
| | detection |
| | mitigation applied |
| | resolved |

## Root Cause

The actual cause (not just the symptom). Distinguish trigger from underlying
weakness. Quote evidence (logs/metrics).

## Resolution

What restored service (mitigation) and what permanently fixed it.

## Detection

How it was found. Did monitoring catch it, or a user? What was the time-to-detect?

## Follow-ups

- [ ] <action> — owner, due date (monitoring, alerts, runbook, code fix, test)

## Lessons / Prevention

What we change so this class of failure cannot recur silently.

> Related: [[runbooks/<name>]], [[troubleshooting/<symptom>]] · investigated with
> the `devops-agent` (and `security-architect-agent` if security-related).
