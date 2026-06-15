# Documentation Index

The complete documentation set for the **[AI Agent Toolkit](../README.md)** — 10
agents, 10 commands, templates, installers, and optional integrations for Claude
Code, Codex, Cursor, and generic AI environments.

> 🇸🇦 العربية: تحتوي صفحات الوكلاء والتثبيت والمهارات على أقسام عربية كاملة.

## Core references

| Document | What's inside |
| -------- | ------------- |
| [AGENTS.md](AGENTS.md) | All 11 agents — purpose, responsibilities, decision framework, when (not) to use, inputs/outputs, examples, related agents/skills (EN + AR) |
| [AGENTS-MATRIX.md](AGENTS-MATRIX.md) | Agent roster + ownership, delegation, and escalation matrices for all 11 agents |
| [SKILLS.md](SKILLS.md) | Companion skills reference and how they pair with the agents/commands (EN + AR) |
| [COMMANDS.md](COMMANDS.md) | The 10 commands — command table, how commands work, parameters, examples |
| [INSTALLATION.md](INSTALLATION.md) | Global & project install for Claude Code / Codex / Cursor / generic; integrations; troubleshooting (EN + AR) |
| [WORKFLOWS.md](WORKFLOWS.md) | How agents collaborate; feature, bug, architecture, security, and incident workflows; integration & combined workflows (Mermaid) |
| [PLUGINS.md](PLUGINS.md) | Optional integrations — overview, comparison, when to use, manual setup |

## Agents (one page each, EN + AR)

| Agent | Page |
| ----- | ---- |
| Product Manager | [agents/product-manager-agent.md](agents/product-manager-agent.md) |
| CTO | [agents/cto-agent.md](agents/cto-agent.md) |
| AI Architect | [agents/ai-architect-agent.md](agents/ai-architect-agent.md) |
| Database Architect | [agents/database-architect-agent.md](agents/database-architect-agent.md) |
| DevOps | [agents/devops-agent.md](agents/devops-agent.md) |
| Flutter Lead | [agents/flutter-lead-agent.md](agents/flutter-lead-agent.md) |
| Odoo Architect | [agents/odoo-architect-agent.md](agents/odoo-architect-agent.md) |
| Security Architect | [agents/security-architect-agent.md](agents/security-architect-agent.md) |
| Technical Writer | [agents/technical-writer-agent.md](agents/technical-writer-agent.md) |
| Code Reviewer | [agents/code-reviewer-agent.md](agents/code-reviewer-agent.md) |
| QA Lead | [agents/qa-lead-agent.md](agents/qa-lead-agent.md) |

## Skills (one page each, EN + AR)

| Skill | Page |
| ----- | ---- |
| clean-code-guard ⭐ | [skills/clean-code-guard.md](skills/clean-code-guard.md) |
| test-guard | [skills/test-guard.md](skills/test-guard.md) |
| docs-guard | [skills/docs-guard.md](skills/docs-guard.md) |
| tdd | [skills/tdd.md](skills/tdd.md) |
| triage | [skills/triage.md](skills/triage.md) |
| to-prd | [skills/to-prd.md](skills/to-prd.md) |
| to-issues | [skills/to-issues.md](skills/to-issues.md) |
| prototype | [skills/prototype.md](skills/prototype.md) |
| graphify | [skills/graphify.md](skills/graphify.md) |

## Commands (one page each)

| Command | Page |
| ------- | ---- |
| code-review | [commands/code-review.md](commands/code-review.md) |
| full-feature-review | [commands/full-feature-review.md](commands/full-feature-review.md) |
| architecture-review | [commands/architecture-review.md](commands/architecture-review.md) |
| project-html-report | [commands/project-html-report.md](commands/project-html-report.md) |
| documentation-generation | [commands/documentation-generation.md](commands/documentation-generation.md) |
| devops-investigation | [commands/devops-investigation.md](commands/devops-investigation.md) |
| odoo-module-review | [commands/odoo-module-review.md](commands/odoo-module-review.md) |
| flutter-feature-review | [commands/flutter-feature-review.md](commands/flutter-feature-review.md) |
| security-audit | [commands/security-audit.md](commands/security-audit.md) |
| release-readiness | [commands/release-readiness.md](commands/release-readiness.md) |

## Optional integrations

| Integration | Page |
| ----------- | ---- |
| Graphify | [plugins/graphify.md](plugins/graphify.md) |
| Obsidian Wiki | [plugins/obsidian-wiki.md](plugins/obsidian-wiki.md) |
| Compound Engineering | [plugins/compound-engineering.md](plugins/compound-engineering.md) |

## Authoring & sources

- Agent sources: [`../agents/`](../agents/) · Command sources: [`../commands/`](../commands/)
- Templates: [`../templates/command-template.md`](../templates/command-template.md) · [`../templates/agent-template.md`](../templates/agent-template.md)
- Wiki scaffold: [`../wiki/`](../wiki/) · Installers: [`../install.sh`](../install.sh) · [`../install.ps1`](../install.ps1)
- Generated reports land in [`generated/`](generated/) (e.g. from the
  [project-html-report](commands/project-html-report.md) command).

## Suggested reading order

1. **[../README.md](../README.md)** — project overview & quick start.
2. **[INSTALLATION.md](INSTALLATION.md)** — install for your tool.
3. **[AGENTS.md](AGENTS.md)** — meet the team.
4. **[COMMANDS.md](COMMANDS.md)** — run a workflow.
5. **[WORKFLOWS.md](WORKFLOWS.md)** — see how it all fits together.
6. **[PLUGINS.md](PLUGINS.md)** — add Graphify / Obsidian / Compound Engineering.

---

[← Back to project README](../README.md)
