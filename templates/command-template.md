# Command: <command-name>

> Copy this template to `commands/<command-name>.md` to author a new reusable
> command, and to `docs/commands/<command-name>.md` for its documentation page.
> A command is a **reusable prompt template that orchestrates agents and skills** —
> not a one-off prompt. Keep it vendor-neutral; mark platform-specific behaviour
> clearly. Use only agent and skill names that actually exist in this toolkit; if
> you reference one that does not exist, list it under **Required but missing**.

## Purpose

<One or two sentences: what this command accomplishes and the value it delivers.>

## When To Use

<Concrete triggers/situations. When NOT to use it, if relevant.>

## Agents Used

| Agent | Role in this command | Source |
| ----- | -------------------- | ------ |
| `<agent-name>` | <what it does here> | `docs/agents/<agent-name>.md` |

## Skills Used

| Skill | Role in this command |
| ----- | -------------------- |
| `<skill-name>` | <what it contributes> |

## Required but missing

<List any agent/skill referenced by this workflow that does NOT exist in the
toolkit, plus the real alternative used instead. If everything exists, write:
"None — all referenced agents and skills exist in this toolkit.">

## Required Inputs

- `<input>` — <description, expected form>

## Optional Inputs

- `<input>` — <description, default behaviour if omitted>

## Workflow

1. **<Stage name>** — `<agent/skill>`: <what happens, what it produces>.
2. **<Stage name>** — `<agent/skill>`: <…>. Feed the previous stage's output forward.
3. …

## Output Format

<The exact structure of the deliverable: sections, tables, severity scales, and
the final status/verdict the command must end with.>

## Safety Rules

- <Read-only first / never print secrets / confirm destructive actions / etc.>
- <Honesty: report drift, mark unverified claims, never invent behaviour.>

## Example Usage

```
<A natural-language invocation a user would type, naming the agents/skills.>
```

## Platform Notes

### Claude Code
<Install as a slash command at `.claude/commands/<command-name>.md` (project) or
`~/.claude/commands/<command-name>.md` (global). Sub-agents are invoked by name
via the Agent/Task tool; skills auto-trigger or run via `/<skill>`.>

### Codex
<No native sub-agent system. Paste the command body as a prompt; each agent
becomes a role persona. Reference project files via `AGENTS.md`.>

### Cursor
<Paste into chat, or save under `.cursor/rules/`. Agents become role
instructions applied to the conversation.>

### Generic AI
<Copy the workflow as a structured prompt. Run each agent step sequentially,
feeding each step's output into the next.>

## Related Commands

- `<related-command>` — <one-line reason> (link to its `docs/commands/<name>.md` page)
