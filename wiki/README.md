# Project Wiki (Obsidian Knowledge Base)

This folder is an **Obsidian-compatible project knowledge base** — a durable,
AI-readable memory for the project. It is plain Markdown, so it works with or
without the Obsidian app, and AI tools (Claude Code, Codex, Cursor) can read it
as project context.

> Scaffolded by the AI Agent Toolkit's `--with-obsidian-wiki` installer flag.
> Full guide: [docs/plugins/obsidian-wiki.md](../docs/plugins/obsidian-wiki.md).

## How to open it

- **With Obsidian:** open Obsidian → *Open folder as vault* → select this `wiki/`
  folder. `[[wiki-links]]` and the graph view light up.
- **Without Obsidian:** it is just Markdown — browse it on GitHub or in any editor.
  Installing the app is optional.

## Structure

| Folder | What lives here |
| ------ | --------------- |
| `architecture/` | System design notes and described diagrams |
| `decisions/` | Architecture Decision Records (ADRs) |
| `runbooks/` | Operational runbooks (ops, incidents, recovery) |
| `modules/` | Per-module / per-feature documentation |
| `agents/` | Notes on how this project uses the toolkit's agents |
| `skills/` | Notes on skills used in this project |
| `business/` | Business context, goals, decisions |
| `glossary/` | Shared domain vocabulary (one term per concept) |
| `troubleshooting/` | Symptom → cause → fix references |
| `templates/` | Note templates (ADR, runbook, module, incident, business) |

## Templates

Copy a template from [`templates/`](templates/) when creating a new note:

- [`adr-template.md`](templates/adr-template.md) — architecture decisions
- [`runbook-template.md`](templates/runbook-template.md) — operations/recovery
- [`module-doc-template.md`](templates/module-doc-template.md) — module docs
- [`incident-template.md`](templates/incident-template.md) — incident write-ups
- [`business-note-template.md`](templates/business-note-template.md) — business notes

## Linking

Link notes with double brackets: `[[architecture/overview]]`, `[[decisions/ADR-0001]]`.
Start at [`index.md`](index.md) — the map of contents.

## Keep private information out of public repos

This wiki may hold sensitive material (infra layout, business figures, customer
names). If your repository is public:

- Keep the wiki in a **separate private repo or vault**, or
- Add `wiki/` to `.gitignore`, or
- Redact sensitive notes and keep only structure/templates in the public repo.

**Never** put secrets, keys, passwords, or `.env` contents in wiki notes — use
placeholders and store secrets in a secret manager.
