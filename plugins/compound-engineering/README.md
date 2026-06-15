# Compound Engineering integration

Compound Engineering is a **workflow/plugin layer for Claude Code** (and Codex)
that adds planning, review, and knowledge-compounding commands (`ce-*`). It is
**not a replacement** for this toolkit's custom agents — it orchestrates work
*around* them.

- **Marketplace:** `EveryInc/compound-engineering-plugin` (by Kieran Klaassen)
- **Plugin:** `compound-engineering@compound-engineering-plugin`
- **Install flag:** `--with-compound-eng`
- **Full docs:** [../../docs/plugins/compound-engineering.md](../../docs/plugins/compound-engineering.md)

## What the installer does (`--with-compound-eng`)

1. For non-Claude targets: prints a note that this is a Claude Code plugin and
   continues (non-critical).
2. For Claude Code: **detects** an existing install (checks
   `~/.claude/plugins/`). If present, reports it.
3. If absent, it **cannot safely automate** a Claude Code plugin install from a
   shell, so it prints the exact in-app commands and continues.

## Manual installation (inside Claude Code)

```
/plugin marketplace add EveryInc/compound-engineering-plugin
/plugin install compound-engineering@compound-engineering-plugin
```

## Recommended workflow

```
/ce-brainstorm   → explore requirements
/ce-plan         → structured plan
/ce-work         → execute the work
/ce-code-review  → multi-persona review
/ce-compound     → capture learnings so the next task is easier
```

Pair it with this toolkit: use `ce-plan` for planning, then hand implementation
and review to the toolkit's specialist agents and [commands](../../commands/).
