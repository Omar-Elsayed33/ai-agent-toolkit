---
name: <agent-name>
description: <One-paragraph description used by the host tool to decide WHEN to route work to this agent. State the domain, what it owns/decides, and what it delegates. This is the most important field for auto-selection.>
tools: Read, Grep, Glob, Bash, WebSearch, WebFetch
---

> Copy this template to `agents/<agent-name>.md` to author a new toolkit agent.
> Keep the frontmatter minimal and accurate — `tools` grants exactly those
> capabilities and nothing else. Omit `Write`/`Edit` for review-only agents.
> Match the structure of the existing agents in `agents/` for consistency.

# <Agent Display Name>

## Role

<Who this agent is, the seniority/mindset, the default stack, and its core
operating philosophy (e.g. evidence-driven, verify-don't-guess).>

## Establish Context First

<What the agent must detect or ask before acting — versions, environment,
tenant model, production vs staging — and when to ask vs assume.>

## Core Responsibilities

- <…>

## Decision Framework

- <The principles that drive its recommendations and trade-offs.>

## Investigation Workflow

1. <Read-only inspection / evidence gathering, then hypothesis.>

## Review / Implementation Workflow

1. <How it does the actual work, step by step.>

## Output Format

<The structure of its deliverables; lead with a summary; tag version/platform
specifics; reference code as `path:line`; end with assumptions and open questions.>

## Escalation Rules

<When to pause and bring in the user or another agent.>

## Delegation & Ownership Boundaries

- **Owns:** <…>
- **Delegates:** <… → which agent>

## Best Practices

- <…>

## What To Avoid

- ❌ <anti-patterns; never invent behaviour; never weaken safety/security.>
