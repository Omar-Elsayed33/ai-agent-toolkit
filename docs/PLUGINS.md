# Plugins & Optional Integrations

[← Documentation index](README.md) · [Installation](INSTALLATION.md) · [Workflows](WORKFLOWS.md)

The AI Agent Toolkit ships with the agents and commands at its core, plus three
**optional integrations** that extend it. Each is installed with a flag and is
**non-critical**: if one fails to install, the installer prints a warning and
continues with everything else.

## Overview

| Integration | Purpose | Install flag | Docs |
| ----------- | ------- | ------------ | ---- |
| **Graphify** | Codebase knowledge graph and semantic extraction | `--with-graphify` | [plugins/graphify.md](plugins/graphify.md) |
| **Obsidian Wiki** | Project knowledge base and AI-readable wiki | `--with-obsidian-wiki` | [plugins/obsidian-wiki.md](plugins/obsidian-wiki.md) |
| **Compound Engineering** | Planning and multi-agent workflow layer | `--with-compound-eng` | [plugins/compound-engineering.md](plugins/compound-engineering.md) |

Install all three with `--with-all-integrations`.

## Comparison

| | Graphify | Obsidian Wiki | Compound Engineering |
| --- | --- | --- | --- |
| **What it is** | CLI/skill that builds a knowledge graph | Markdown knowledge-base scaffold | Claude Code plugin (`ce-*` workflows) |
| **Primary value** | *Understand* a codebase | *Store* project knowledge | *Orchestrate* the work |
| **Form** | `graphifyy` PyPI pkg + `/graphify` skill | `wiki/` folder + templates | Marketplace plugin |
| **Needs an app?** | No (CLI/skill) | Obsidian optional | Claude Code |
| **API key?** | No (Gemini optional) | No | No |
| **Auto-installable?** | Yes (best-effort) | Yes (scaffold) | No (in-app commands) |
| **Third-party source** | `safishamsi/graphify` (`graphifyy`) | Obsidian (app) | `EveryInc/compound-engineering-plugin` |

## When to use each

- **Graphify** — when you need to *understand* an unfamiliar or large codebase,
  map architecture, find hubs and surprising connections, or generate
  GraphRAG-ready context. Start here on a new project. → [details](plugins/graphify.md)
- **Obsidian Wiki** — when you need a durable place to *store* decisions (ADRs),
  runbooks, module docs, and business context that both humans and AI tools can
  read. Use it as the project's long-term memory. → [details](plugins/obsidian-wiki.md)
- **Compound Engineering** — when you want a *workflow layer* (brainstorm → plan →
  work → review → compound) on top of the toolkit's specialist agents. It
  orchestrates; it does not replace the agents. → [details](plugins/compound-engineering.md)

They compose: **Graphify** to learn the code, **Obsidian Wiki** to record what you
learn, **Compound Engineering** to drive the work, and this toolkit's
[agents](AGENTS.md) and [commands](COMMANDS.md) to implement and review. See the
[combined workflow](WORKFLOWS.md#combined-integration-workflow).

## Manual setup instructions

Each integration's automated install can fail (no network, missing package
manager, non-Claude target). The installer always prints a manual fallback and
continues. The manual steps:

### Graphify (manual)

```bash
uv tool install graphifyy        # recommended
pipx install graphifyy           # alternative
pip install graphifyy            # alternative
pip install 'graphifyy[gemini]'  # optional Gemini backend
```

No LLM API key is required when used in Claude Code. See
[plugins/graphify.md](plugins/graphify.md#configuring-api-keys-safely) for safe
key configuration if you opt into the Gemini backend.

### Obsidian Wiki (manual)

The scaffold is plain Markdown under [`wiki/`](../wiki/). To create it manually,
make the folders (`architecture/ decisions/ runbooks/ modules/ agents/ skills/
business/ glossary/ troubleshooting/ templates/`) and copy the templates from
[`wiki/templates/`](../wiki/templates/). Installing the Obsidian app is optional —
open `wiki/` as a vault to get the graph view and backlinks.

### Compound Engineering (manual)

Inside Claude Code:

```
/plugin marketplace add EveryInc/compound-engineering-plugin
/plugin install compound-engineering@compound-engineering-plugin
```

## Other plugins in the ecosystem

This toolkit's own agents are also installable as Claude Code plugin marketplaces
by third parties (e.g. VoltAgent's awesome-claude-code-subagents). Those are out
of scope here; this repository is the source of truth for the toolkit's 11 agents
and 10 commands. Always verify third-party install commands against their upstream
repositories.

---

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Commands](COMMANDS.md) · [Installation](INSTALLATION.md) · [Workflows](WORKFLOWS.md)
