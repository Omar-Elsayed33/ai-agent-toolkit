# AI Agent Toolkit

> A portable, vendor-neutral toolkit of **11 senior-engineering AI agents**, **9
> bundled skills**, **10 orchestrated commands**, reusable templates, cross-platform
> installers, and optional knowledge integrations — for **Claude Code, Codex,
> Cursor, and generic AI environments**.

The agents form a complete enterprise engineering **"virtual team"** — Product,
CTO, AI, Database, DevOps, Flutter, Odoo, Security, Technical Writer, an
independent Code Reviewer, and a QA Lead — tuned for **multi-tenant SaaS, Odoo ERP,
Flutter POS, AWS infrastructure, and AI systems**. Their ownership, delegation, and
escalation boundaries are mapped in **[docs/AGENTS-MATRIX.md](docs/AGENTS-MATRIX.md)**. Every agent is evidence-driven, verifies
facts instead of guessing, and respects explicit ownership, delegation, and
escalation boundaries.

---

## Table of contents

1. [Project overview](#1-project-overview)
2. [Quick start](#2-quick-start)
3. [Agents](#3-agents)
4. [Skills Library](#4-skills-library)
5. [Command Library](#5-command-library)
6. [Workflows](#6-workflows)
7. [Optional integrations](#7-optional-integrations)
8. [Installation](#8-installation)
9. [Documentation index](#9-documentation-index)

Plus: [Features](#features) · [Repository structure](#repository-structure) ·
[How commands work](#how-commands-work) · [Security & privacy](#security--privacy)

---

## 1. Project overview

The AI Agent Toolkit packages a coherent set of **specialist AI sub-agents**, the
**skills** they apply, and the **commands** that orchestrate them, so you can run
professional engineering workflows — code review, architecture review, security
audits, DevOps investigations, release readiness, and documentation generation —
consistently across AI coding tools.

### Who should use it

- **Solo developers & small teams** running multi-tenant SaaS who want senior-level
  review and architecture guidance on demand.
- **AI engineering teams** standardising how they invoke agents, skills, and commands.
- **Odoo, Flutter, and AWS** practitioners who want stack-specific expert agents.
- Anyone using **Claude Code, Codex, Cursor**, or another AI coding environment
  who wants a portable, version-controlled agent/skill/command library.

### Supported AI platforms

| Platform | Agents | Skills | Commands |
| -------- | ------ | ------ | -------- |
| **Claude Code** | Native sub-agents (`.claude/agents/`) | Native skills (`.claude/skills/`) | Native slash commands (`.claude/commands/`) |
| **Codex** | Role personas via `AGENTS.md` | Reference rubrics | Paste command body as prompt |
| **Cursor** | Role instructions (`.cursor/rules/`) | Reference rubrics | Paste into chat / rules |
| **Generic AI** | Sequential role personas | Portable Markdown | Structured prompt, step-by-step |

### Features

- 🤝 **11 senior agents** with clear ownership and delegation boundaries (see [the matrix](docs/AGENTS-MATRIX.md)).
- 🧠 **9 bundled skills** — review guards (`clean-code-guard`, `test-guard`,
  `docs-guard`) and workflow skills (`tdd`, `triage`, `to-prd`, `to-issues`,
  `prototype`, `graphify`).
- 🧩 **10 reusable commands** that orchestrate agents + skills into repeatable workflows.
- 🌍 **Cross-platform** — Claude Code, Codex, Cursor, generic; **global or project** scope.
- 🛠️ **Fault-tolerant installers** (`install.sh`, `install.ps1`) — idempotent, with
  backups, dry-run, and an honest install summary that never hides errors.
- 🔌 **Optional integrations** — Graphify, Obsidian Wiki, Compound Engineering.
- 🔐 **Secrets-safe by design** — no secret ever written to the repo.
- 🌐 **Bilingual documentation** — English and Arabic.

## 2. Quick start

Clone the repo, then run the installer for your tool. Scope is `--project`
(default) or `--global`.

```bash
# Claude Code (native agents, skills, slash commands)
./install.sh claude --project
./install.sh claude --global

# Codex / Cursor / Generic (installed as reference; paste command bodies as prompts)
./install.sh codex  --global
./install.sh cursor --project
./install.sh generic --project        # -> .ai/   in the project
```
```powershell
# Windows
.\install.ps1 claude -Project
.\install.ps1 cursor -Project
```

Add `--with-all-integrations` to also set up Graphify, the Obsidian wiki, and
Compound Engineering. Full guide: **[docs/INSTALLATION.md](docs/INSTALLATION.md)**.

## 3. Agents

| Agent | Purpose | Specialization |
| ----- | ------- | -------------- |
| [Product Manager](docs/agents/product-manager-agent.md) | Defines the *what* & *why*: PRDs, stories, acceptance criteria, prioritization, roadmaps | SaaS / ERP / HR / AI / white-label product |
| [CTO](docs/agents/cto-agent.md) | Technical strategy, architecture decisions, risk, governance; owns decisions, delegates implementation | Multi-tenant SaaS architecture, build-vs-buy, cost |
| [AI Architect](docs/agents/ai-architect-agent.md) | LLM/agent systems, RAG, MCP, model selection, prompt & cost/latency/safety | Production AI systems |
| [Database Architect](docs/agents/database-architect-agent.md) | Schema, indexing, replication, backups, HA, capacity; designs, delegates prod execution | PostgreSQL / MySQL / SQL Server, RDS |
| [DevOps](docs/agents/devops-agent.md) | Incidents, Docker, Nginx, AWS, CI/CD, backups, scaling, cost — **executes prod ops safely** | AWS / Linux / Docker / multi-tenant ops |
| [Flutter Lead](docs/agents/flutter-lead-agent.md) | Offline-first, sync, state mgmt, POS, ESC/POS & PDF printing, performance | Flutter across mobile/web/desktop |
| [Odoo Architect](docs/agents/odoo-architect-agent.md) | Module analysis & dev, performance, security, upgrades — **version-first** | Odoo 14/17/18/19/20, ERP |
| [Security Architect](docs/agents/security-architect-agent.md) | Reviews, threat modeling, tenant isolation, audits — **defensive/advisory** | App / cloud / Odoo / Flutter / API security |
| [Technical Writer](docs/agents/technical-writer-agent.md) | Accurate docs, drift detection — verifies every claim against source | API/architecture/deploy/runbook/user docs |
| [Code Reviewer](docs/agents/code-reviewer-agent.md) | Independent quality gate; verdict Approved / Approved With Changes / Rejected — **review-only** | Cross-stack enterprise code review |
| [QA Lead](docs/agents/qa-lead-agent.md) | Test/regression/UAT planning, test cases, acceptance-criteria validation, release-readiness verdict — **plans & validates, doesn't ship** | QA across SaaS / Odoo / Flutter-POS / AWS / AI |

Full details (EN + AR): **[docs/AGENTS.md](docs/AGENTS.md)** · ownership/delegation map: **[docs/AGENTS-MATRIX.md](docs/AGENTS-MATRIX.md)**.

## 4. Skills Library

Skills are focused capabilities the agents and commands apply. The toolkit bundles
nine engineering skills under [`skills/`](skills/); each has a full doc page.

| Skill | Purpose | Related Agents | Related Commands | Documentation |
| ----- | ------- | -------------- | ---------------- | ------------- |
| `clean-code-guard` ⭐ | Review changed **production code** (Clean Code/SOLID/DRY/KISS/YAGNI + LLM failure modes) | code-reviewer + all dev agents | code-review, full-feature-review, odoo/flutter reviews, release-readiness | [docs/skills/clean-code-guard.md](docs/skills/clean-code-guard.md) |
| `test-guard` | Review changed **test code**; prevent AI test bloat | code-reviewer, flutter-lead | full-feature-review, flutter-feature-review, release-readiness | [docs/skills/test-guard.md](docs/skills/test-guard.md) |
| `docs-guard` | Review changed **docs** for accuracy & drift | technical-writer | documentation-generation, project-html-report, full-feature-review | [docs/skills/docs-guard.md](docs/skills/docs-guard.md) |
| `tdd` | Red-green-refactor, vertical tracer-bullet slices | code-reviewer, flutter-lead | full-feature-review, flutter-feature-review | [docs/skills/tdd.md](docs/skills/tdd.md) |
| `triage` | Move issues through a triage state machine | product-manager | (pairs with to-prd, to-issues) | [docs/skills/triage.md](docs/skills/triage.md) |
| `to-prd` | Synthesize context into a PRD on the issue tracker | product-manager | full-feature-review | [docs/skills/to-prd.md](docs/skills/to-prd.md) |
| `to-issues` | Break a plan/PRD into vertical-slice issues | product-manager, cto | full-feature-review | [docs/skills/to-issues.md](docs/skills/to-issues.md) |
| `prototype` | Throwaway prototype (logic app or UI variations) | flutter-lead, ai-architect, product-manager | full-feature-review, architecture-review | [docs/skills/prototype.md](docs/skills/prototype.md) |
| `graphify` | Codebase → queryable knowledge graph (also an [integration](docs/plugins/graphify.md)) | all agents; technical-writer | project-html-report, devops-investigation | [docs/skills/graphify.md](docs/skills/graphify.md) |

Built-in host commands the toolkit also uses: `/code-review`, `/security-review`.
Full reference (EN + AR): **[docs/SKILLS.md](docs/SKILLS.md)**.

## 5. Command Library

Reusable, vendor-neutral workflows that orchestrate the agents and skills:

| Command | Purpose |
| ------- | ------- |
| [code-review](commands/code-review.md) | Strict code **and comment** review of a diff, with approval status |
| [full-feature-review](commands/full-feature-review.md) | Multi-agent feature review: PM → CTO → specialist → security → review → docs |
| [architecture-review](commands/architecture-review.md) | Architecture decision, ADR draft, risk matrix, cost, recommendation |
| [project-html-report](commands/project-html-report.md) | Inspect the repo → self-contained HTML report (EN + AR) |
| [documentation-generation](commands/documentation-generation.md) | Generate/update all docs from actual repo files |
| [devops-investigation](commands/devops-investigation.md) | Safe, tiered production/server investigation with rollback |
| [odoo-module-review](commands/odoo-module-review.md) | Version-first Odoo module review (security, perf, migration) |
| [flutter-feature-review](commands/flutter-feature-review.md) | Flutter feature/architecture review with test plan |
| [security-audit](commands/security-audit.md) | Full security audit: risk matrix, mitigation, hardening checklist |
| [release-readiness](commands/release-readiness.md) | Go/no-go: Ready / Ready With Conditions / Not Ready |

Full reference: **[docs/COMMANDS.md](docs/COMMANDS.md)**.

### How commands work

Commands are **reusable prompt templates that orchestrate agents and skills** — not
one-off prompts. A command tells the host AI tool *which agents to invoke, in what
order, with which skills, and what the output must look like*.

- On **Claude Code**, a command in `.claude/commands/<name>.md` is a `/<name>`
  slash command; named agents are dispatched via the Agent/Task tool, and skills
  in `.claude/skills/` auto-trigger or run via `/<skill>`.
- On **Codex / Cursor / Generic**, paste the command body as a prompt; each named
  agent acts as a role persona, skills act as rubrics, and each step's output feeds
  the next.

Because agent/skill names are identical everywhere, the *same* command produces the
*same* workflow across tools. Author new ones from
[`templates/command-template.md`](templates/command-template.md).

> Some specs reference roles that aren't part of this toolkit (e.g.
> `qa-lead-agent`, `aws-cost-optimizer-agent`, and skills like `security-review`,
> `regression-checklist`). Each command flags these under a **"Required but
> missing"** section with the real alternative used — nothing is invented.

## 6. Workflows

Agents collaborate through explicit ownership and delegation: the
**Product Manager** defines the problem, the **CTO** owns the architecture decision
and delegates to the right **specialist** (AI / Database / DevOps / Flutter /
Odoo), the **Security Architect** reviews across all of them, the **Code Reviewer**
is the independent gate, and the **Technical Writer** documents the result.

```mermaid
flowchart TD
    PM[Product Manager<br/>what & why] --> CTO[CTO<br/>architecture & governance]
    CTO --> AI[AI Architect]
    CTO --> DB[Database Architect]
    CTO --> OPS[DevOps]
    CTO --> FL[Flutter Lead]
    CTO --> OD[Odoo Architect]
    AI & DB & OPS & FL & OD --> CR[Code Reviewer<br/>verdict gate]
    SEC[Security Architect<br/>reviews across] -.-> AI & DB & OPS & FL & OD
    CR --> TW[Technical Writer<br/>documents]
```

Each workflow names its required and optional **skills**. See the full diagrams and
the Feature, Bug, Architecture, Security, and Production Incident workflows in
**[docs/WORKFLOWS.md](docs/WORKFLOWS.md)**.

## 7. Optional integrations

Document and install **after** the core agents/skills. Each integration is optional
and **non-critical** — if one fails to install, the installer warns and continues.

| Integration | Purpose | Install flag | Docs |
| ----------- | ------- | ------------ | ---- |
| **Graphify** | Codebase knowledge graph and semantic extraction | `--with-graphify` | [docs/plugins/graphify.md](docs/plugins/graphify.md) |
| **Obsidian Wiki** | Project knowledge base and AI-readable wiki | `--with-obsidian-wiki` | [docs/plugins/obsidian-wiki.md](docs/plugins/obsidian-wiki.md) |
| **Compound Engineering** | Planning and multi-agent workflow layer | `--with-compound-eng` | [docs/plugins/compound-engineering.md](docs/plugins/compound-engineering.md) |

Use `--with-all-integrations` for all three. Overview: **[docs/PLUGINS.md](docs/PLUGINS.md)**.

## 8. Installation

Two installers at the repo root — [`install.sh`](install.sh) (macOS/Linux/Git-Bash/
WSL) and [`install.ps1`](install.ps1) (Windows). Syntax:

```bash
./install.sh <target> [--project|--global] [--with-graphify] [--with-obsidian-wiki] [--with-compound-eng] [--with-all-integrations] [--force] [--dry-run]
```

- **Targets:** `claude` · `codex` · `cursor` · `generic`
- **Idempotent** (skips unchanged files), **backs up** overwrites, supports `--dry-run`.
- **Error policy:** missing target dir or no installable core agents = **critical**
  (stops); a single file or optional integration failing = **non-critical** (warns &
  continues). Every run prints an **Installed / Skipped / Failed / Manual actions**
  summary.

Full guide incl. install locations and troubleshooting (EN + AR):
**[docs/INSTALLATION.md](docs/INSTALLATION.md)**.

### Examples

```text
# Review the current diff (code + comments) and get a verdict
Use the code-review command on the current git diff against main with
code-reviewer-agent and clean-code-guard.

# Review a feature end-to-end before building
Use full-feature-review for "tenant-scoped CSV export" across product-manager-agent,
cto-agent, database-architect-agent, security-architect-agent, code-reviewer-agent,
and technical-writer-agent.

# Generate a shareable HTML project report (EN + AR)
Use project-html-report to inspect the repo and write docs/generated/project-report.html.

# Investigate a production 502 safely
Use devops-investigation for "Nginx 502 on api.example.com" — devops-agent,
read-only diagnostics first, tiered commands, rollback plan.
```

## 9. Documentation index

- **[docs/README.md](docs/README.md)** — full documentation index
- **[docs/AGENTS.md](docs/AGENTS.md)** — all 11 agents (EN + AR)
- **[docs/AGENTS-MATRIX.md](docs/AGENTS-MATRIX.md)** — agent ownership / delegation / escalation matrices
- **[docs/SKILLS.md](docs/SKILLS.md)** — all 9 skills (EN + AR) · pages in [docs/skills/](docs/skills/)
- **[docs/COMMANDS.md](docs/COMMANDS.md)** — command reference · pages in [docs/commands/](docs/commands/)
- **[docs/INSTALLATION.md](docs/INSTALLATION.md)** — installation (EN + AR)
- **[docs/WORKFLOWS.md](docs/WORKFLOWS.md)** — multi-agent workflows (Mermaid)
- **[docs/PLUGINS.md](docs/PLUGINS.md)** — optional integrations · pages in [docs/plugins/](docs/plugins/)
- Per-agent pages: [docs/agents/](docs/agents/) · Per-skill pages: [docs/skills/](docs/skills/) · Per-command pages: [docs/commands/](docs/commands/)

## Repository structure

```text
ai-agent-toolkit/
├── README.md                  install.sh   install.ps1   .env.example   .gitignore
├── agents/                    # 11 agent definitions (core)
├── skills/                    # 9 bundled skills (clean-code-guard, test-guard, …)
├── commands/                  # 10 reusable orchestration commands
├── templates/                 # command-template, agent-template
├── plugins/                   # optional-integration helpers (graphify, obsidian-wiki, compound-engineering)
├── wiki/                      # Obsidian knowledge-base scaffold + templates
└── docs/
    ├── README.md AGENTS.md SKILLS.md COMMANDS.md INSTALLATION.md WORKFLOWS.md PLUGINS.md
    ├── agents/    # one deep page per agent (EN + AR)
    ├── skills/    # one page per skill (EN + AR)
    ├── commands/  # one page per command
    ├── plugins/   # graphify, obsidian-wiki, compound-engineering
    └── generated/ # output of the project-html-report command
```

---

### Security & privacy

No secrets are ever written to this repository. Configure API keys in your **local
environment** using [`.env.example`](.env.example) as a template; `.env`, `*.key`,
`*.pem`, and SSH keys are git-ignored. Keep sensitive project notes out of public
repos — see [docs/plugins/obsidian-wiki.md](docs/plugins/obsidian-wiki.md).

### Contributing

Add a new agent from [`templates/agent-template.md`](templates/agent-template.md) and
a new command from [`templates/command-template.md`](templates/command-template.md),
then run the [documentation-generation](commands/documentation-generation.md) command
to keep the docs in sync. Use only real agent/skill names; flag anything missing.
