# Compound Engineering

> Optional integration · Install flag: `--with-compound-eng` · Claude Code plugin

[← Plugins overview](../PLUGINS.md) · [Documentation index](../README.md)

## What it is

Compound Engineering is a **workflow/plugin layer** for Claude Code (with Codex
support) that adds a family of `ce-*` commands and agents for planning, review,
and knowledge compounding — "AI-powered development tools that get smarter with
every use."

- **Marketplace:** `EveryInc/compound-engineering-plugin` (maintainer: Kieran
  Klaassen, [github.com/EveryInc/compound-engineering-plugin](https://github.com/EveryInc/compound-engineering-plugin))
- **Plugin id:** `compound-engineering@compound-engineering-plugin`

## It is a layer, not a replacement

Compound Engineering does **not** replace this toolkit's custom agents (CTO,
DevOps, Odoo, Flutter, Security, …). It is an **orchestration and workflow layer**
that sits *around* them:

- Use Compound Engineering's `ce-*` commands to **structure the work** —
  brainstorm, plan, execute, review, and capture learnings.
- Use this toolkit's **specialist agents and [commands](../COMMANDS.md)** to do
  the domain-specific implementation and review.

They compose; they don't compete.

## Setup notes

Compound Engineering is a Claude Code plugin. A shell installer cannot safely
automate a Claude Code plugin install, so `--with-compound-eng`:

1. **Detects** an existing install (checks `~/.claude/plugins/`) and reports it; else
2. prints the in-app commands below and **continues** (non-critical — it never
   fails the overall install).

Install it from inside Claude Code:

```
/plugin marketplace add EveryInc/compound-engineering-plugin
/plugin install compound-engineering@compound-engineering-plugin
```

Then restart/reload Claude Code if prompted. Verify with `/plugin` (it should be
listed) — the `ce-*` skills and agents become available.

## Recommended workflow

```
/ce-brainstorm    explore requirements and approaches collaboratively
/ce-plan          turn the brief into a structured, reviewable plan
/ce-work          execute the plan while maintaining quality
/ce-code-review   multi-persona, confidence-gated code review
/ce-compound      document what was solved so the next task is easier
```

### Combined with this toolkit

1. `/ce-brainstorm` + `/ce-plan` to shape the work (optionally with the
   `product-manager-agent` for the PRD and `cto-agent` for architecture).
2. Hand implementation to the toolkit's specialist agents
   (`odoo-architect-agent`, `flutter-lead-agent`, `devops-agent`, …) via the
   relevant [command](../COMMANDS.md) (e.g. [full-feature-review](../commands/full-feature-review.md)).
3. Review with `/ce-code-review` and/or this toolkit's
   [code-review](../commands/code-review.md) + `clean-code-guard`.
4. `/ce-compound` to capture learnings — store them in the
   [Obsidian Wiki](obsidian-wiki.md) as durable project memory.

See the [combined workflow](../WORKFLOWS.md#combined-integration-workflow) in
WORKFLOWS.md.

## Using it with each tool

### Claude Code
Native: install via the marketplace as above; `ce-*` commands appear as slash
commands.

### Codex
The marketplace describes Claude Code **and Codex** extensions; consult the
plugin's own README for the current Codex setup. If unsupported in your version,
use the toolkit's vendor-neutral [commands](../COMMANDS.md) instead.

### Cursor / Generic AI
No native plugin support. Use this toolkit's commands as the vendor-neutral
equivalent of the `ce-*` workflow (plan → implement → review → document).

## Limitations & notes

- This is a **third-party** plugin with its own versioning, license, and support;
  this toolkit documents the integration but does not vendor its source.
- Plugin installation happens inside Claude Code, not from `install.sh`/`install.ps1`.
- Always confirm the current install commands against the plugin's upstream
  repository.

---

[← Plugins overview](../PLUGINS.md) · [Installation](../INSTALLATION.md) · [Workflows](../WORKFLOWS.md) · [Documentation index](../README.md)
