# Obsidian Wiki

> Optional integration · Install flag: `--with-obsidian-wiki` · Scaffold: [`wiki/`](../../wiki/)

[← Plugins overview](../PLUGINS.md) · [Documentation index](../README.md)

## What the Obsidian Wiki is

A **project knowledge base** written as plain Markdown and organised as an
[Obsidian](https://obsidian.md) vault. It is the project's durable, human- and
AI-readable memory: architecture notes, decisions (ADRs), runbooks, module docs,
incidents, business context, and a glossary.

Because it is plain Markdown, it works **with or without** the Obsidian app, lives
in version control, and can be read by Claude Code, Codex, and Cursor as project
context.

> The installer only **creates the folder structure**. It does not install the
> Obsidian app — that is optional.

## How to use it as a project knowledge base

1. Install the scaffold: `./install.sh <target> --project --with-obsidian-wiki`
   (or `.\install.ps1 <target> -Project -WithObsidianWiki`). This creates
   [`wiki/`](../../wiki/) with folders and templates.
2. (Optional) Open Obsidian → **Open folder as vault** → select `wiki/`.
3. Start at [`wiki/index.md`](../../wiki/index.md) — the map of contents.
4. Create notes from the templates and link them together.

### Structure

| Folder | Purpose |
| ------ | ------- |
| `architecture/` | System design notes, described diagrams |
| `decisions/` | Architecture Decision Records (ADRs) |
| `runbooks/` | Operational/recovery runbooks |
| `modules/` | Per-module / per-feature documentation |
| `agents/` · `skills/` | How this project uses the toolkit |
| `business/` | Goals, metrics, business decisions |
| `glossary/` | One term per concept |
| `troubleshooting/` | Symptom → cause → fix |
| `templates/` | ADR, runbook, module, incident, business templates |

## Linking with `[[wiki-links]]`

Obsidian links notes with double brackets:

```markdown
See [[architecture/overview]] and the decision in [[decisions/ADR-0001]].
This module depends on [[modules/auth]].
```

- A `[[link]]` to a note that doesn't exist yet is fine — it marks something
  worth writing, and Obsidian creates it on click.
- Linking liberally builds the **graph view**, which reveals how knowledge
  connects (similar in spirit to [Graphify](graphify.md), which can auto-generate
  a graph from the same vault).

## Documenting architecture decisions (ADRs)

Copy [`wiki/templates/adr-template.md`](../../wiki/templates/adr-template.md) into
`decisions/ADR-NNNN-title.md`. Capture: **Context → Decision → Alternatives →
Consequences → Verification**, and set `status` (proposed/accepted/superseded).
The [`architecture-review`](../commands/architecture-review.md) command and the
`cto-agent` can draft ADRs for you.

## Documenting modules

Copy [`module-doc-template.md`](../../wiki/templates/module-doc-template.md) into
`modules/<module>.md`: business purpose, technical overview, data flow,
configuration table, operational notes, known issues. Link to its ADRs and
runbooks.

## Documenting incidents

Copy [`incident-template.md`](../../wiki/templates/incident-template.md) into
`runbooks/INC-YYYYMMDD-NN.md`: impact, timeline, root cause, resolution,
detection, follow-ups. The [`devops-investigation`](../commands/devops-investigation.md)
command produces exactly this shape.

## Using it with each tool

### Claude Code
Claude Code reads files in the working tree, so the wiki is available as context.
Reference notes by path; run [`/graphify --wiki`](graphify.md) to auto-build an
agent-crawlable wiki from the codebase.

### Codex
Codex reads project files and `AGENTS.md`. Point it at `wiki/` notes for grounding,
or reference specific paths in your prompt.

### Cursor
`@`-reference wiki notes in chat (e.g. `@wiki/architecture/overview.md`) so Cursor
uses them as context. You can also keep project rules in `.cursor/rules/` that
point to the wiki.

### Generic AI
Attach or paste the relevant note(s) as context. The Markdown is portable.

## Keeping private information out of public repos

If your repository is public, the wiki can leak sensitive details (infra layout,
customer names, business figures). Choose one:

- Keep the wiki in a **separate private repo/vault**, or
- Add `wiki/` to [`.gitignore`](../../.gitignore), or
- Commit only the **structure + templates**, redacting real notes.

**Never** store secrets, keys, passwords, or `.env` contents in wiki notes — use
placeholders and a secret manager. See [`.env.example`](../../.env.example).

## Limitations & notes

- The integration creates structure only; populating it is your team's job.
- Obsidian-specific features (graph view, backlinks) need the app, but all
  content remains readable as plain Markdown without it.

---

[← Plugins overview](../PLUGINS.md) · [Installation](../INSTALLATION.md) · [Workflows](../WORKFLOWS.md) · [Documentation index](../README.md)
