# Command Reference

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Workflows](WORKFLOWS.md) · [Installation](INSTALLATION.md)

Commands are **reusable prompt templates that orchestrate agents and skills** into
a repeatable workflow. They are vendor-neutral and ship in two places:

- [`commands/`](../commands/) — the runnable command files (installed as slash
  commands on Claude Code, pasted as prompts elsewhere).
- [`docs/commands/`](commands/) — the documentation view of each command.

Each command file follows a fixed structure: **Purpose · When To Use · Agents
Used · Skills Used · Required but missing · Required/Optional Inputs · Workflow ·
Output Format · Safety Rules · Example Usage · Platform Notes · Related Commands.**
Author new ones from [`templates/command-template.md`](../templates/command-template.md).

## How commands work

A command does not contain logic — it tells the host AI tool **which agents to
invoke, in what order, with which skills, and what the output must look like**.

- On **Claude Code**, a command file in `.claude/commands/<name>.md` becomes a
  `/<name>` slash command; the workflow's named agents are dispatched via the
  Agent/Task tool, and skills auto-trigger or run via `/<skill>`.
- On **Codex / Cursor / Generic AI**, paste the command body as a prompt. The
  named agents become role personas applied in sequence, and each step's output
  feeds the next.

Because the agent and skill names are the same everywhere, the *same* command file
produces the *same* workflow across tools — only the invocation mechanism differs.

> **Accuracy note.** Some workflows reference roles that are **not** part of this
> toolkit (e.g. `aws-cost-optimizer-agent`, `business-analyst-agent`, and skills like
> `multi-tenant-saas`, `secret-scan`, `regression-checklist`). The `qa-lead-agent` now
> **exists** and owns the QA/release-readiness role directly.
> Every command lists these under a **"Required but missing"** section with the
> real alternative used instead (usually an existing agent + the `test-guard` /
> `clean-code-guard` / `docs-guard` skills or a built-in `/code-review`,
> `/security-review` command). Nothing is invented.

## Command table

| Command | Purpose | Agents | Skills Used | Output |
| ------- | ------- | ------ | ----------- | ------ |
| [code-review](commands/code-review.md) | Strict code + comment review of a diff | `code-reviewer-agent` (+ `security-architect-agent`, `database-architect-agent`, `odoo-architect-agent`, `flutter-lead-agent`, `ai-architect-agent`) | [clean-code-guard](skills/clean-code-guard.md), [test-guard](skills/test-guard.md) | Findings by severity, comment review, approval status |
| [full-feature-review](commands/full-feature-review.md) | Multi-agent review of a feature | `product-manager-agent` → `cto-agent` → specialist → `security-architect-agent` → `qa-lead-agent` → `code-reviewer-agent` → `technical-writer-agent` | [clean-code-guard](skills/clean-code-guard.md), [test-guard](skills/test-guard.md), [docs-guard](skills/docs-guard.md) | Feature review report, risks, test & doc plans, approval |
| [architecture-review](commands/architecture-review.md) | Review system/design architecture | `cto-agent`, `security-architect-agent`, `database-architect-agent`, `devops-agent` (+ specialists) | — (agent-driven; optionally [graphify](skills/graphify.md)) | Decision, ADR draft, risk matrix, cost, recommendation |
| [project-html-report](commands/project-html-report.md) | Inspect repo → self-contained HTML report | `technical-writer-agent`, `cto-agent`, `product-manager-agent`, `security-architect-agent`, `database-architect-agent` | [docs-guard](skills/docs-guard.md), [graphify](skills/graphify.md) (optional) | `docs/generated/project-report.html` (EN + AR) |
| [documentation-generation](commands/documentation-generation.md) | Generate/update all docs | `technical-writer-agent`, `cto-agent`, `product-manager-agent` | [docs-guard](skills/docs-guard.md) | README + `docs/**` updated (EN + AR) |
| [devops-investigation](commands/devops-investigation.md) | Safe production/server investigation | `devops-agent` (+ `security-architect-agent`, `database-architect-agent`, `cto-agent`) | [graphify](skills/graphify.md) (optional) | Diagnosis, tiered commands, rollback plan |
| [odoo-module-review](commands/odoo-module-review.md) | Review an Odoo module | `odoo-architect-agent`, `database-architect-agent`, `security-architect-agent`, `code-reviewer-agent`, `qa-lead-agent` | [clean-code-guard](skills/clean-code-guard.md) | Business/technical flow, security, performance, migration, approval |
| [flutter-feature-review](commands/flutter-feature-review.md) | Review a Flutter feature/app | `flutter-lead-agent`, `code-reviewer-agent`, `security-architect-agent`, `qa-lead-agent` | [clean-code-guard](skills/clean-code-guard.md), [test-guard](skills/test-guard.md) | Flutter review report, risks, test plan, approval |
| [security-audit](commands/security-audit.md) | Full security audit | `security-architect-agent`, `devops-agent`, `database-architect-agent`, `code-reviewer-agent` (+ specialists) | [clean-code-guard](skills/clean-code-guard.md) + built-in `/security-review` | Audit report, risk matrix, mitigation plan, hardening checklist |
| [release-readiness](commands/release-readiness.md) | Go/no-go release decision | `qa-lead-agent` (leads verdict), `code-reviewer-agent`, `security-architect-agent`, `devops-agent`, `product-manager-agent`, `cto-agent` | [clean-code-guard](skills/clean-code-guard.md), [test-guard](skills/test-guard.md) + built-in `/security-review` | Readiness report, blockers, rollback; status: Ready / Ready With Conditions / Not Ready |

## Parameters & expected output

Commands take **inputs in natural language** rather than CLI flags. Typical inputs
and outputs:

| Command | Required input | Optional input | Expected output |
| ------- | -------------- | -------------- | --------------- |
| code-review | a diff / branch / PR or file set | base ref, stack hints | severity-ranked findings + approval verdict |
| full-feature-review | feature description or spec | stack, existing code paths | report + risks + test/doc plans + verdict |
| architecture-review | the design/system under review | scale/cost/SLA targets | ADR draft + risk matrix + recommendation |
| project-html-report | repository path (defaults to repo root) | language scope | `docs/generated/project-report.html` |
| documentation-generation | what to (re)generate | target audience | updated docs files |
| devops-investigation | the symptom + target host/env | logs, time window | diagnosis + tiered commands + rollback |
| odoo-module-review | module path | **Odoo version** (asked if absent) | structured Odoo review + approval |
| flutter-feature-review | feature/app path | target platforms | Flutter review + test plan + approval |
| security-audit | scope (repo/service/infra) | compliance regime, authorization | audit report + hardening checklist |
| release-readiness | the release/branch | checklist scope | readiness report + final status |

See each command's page for the full input list, safety rules, and per-platform
notes.

## Example usage

```text
# Code review of the current diff
Use code-review to review the current git diff against main with
code-reviewer-agent and clean-code-guard. Include comment review and an
approval status.

# Full feature review before building
Use full-feature-review for "tenant-scoped export to CSV": run product-manager-agent,
cto-agent, the database-architect-agent specialist, security-architect-agent,
code-reviewer-agent, and technical-writer-agent.

# Self-contained project report
Use project-html-report to inspect the full repository and generate
docs/generated/project-report.html in Arabic and English.

# Safe production investigation
Use devops-investigation for "Nginx returns 502 on api.example.com": devops-agent,
read-only diagnostics first, tiered commands, rollback plan.

# Regenerate documentation
Use documentation-generation to refresh docs/AGENTS.md, docs/COMMANDS.md, and the
root README using technical-writer-agent — actual files only, EN + AR.
```

## Installing commands

The installer copies [`commands/`](../commands/) into the target tool (e.g.
`.claude/commands/` for Claude Code slash commands) and the
[`docs/commands/`](commands/) reference into `<dest>/reference/commands`. On
Codex/Cursor/generic targets it also prints a note to paste a command body as a
prompt where native slash commands aren't supported. See
[INSTALLATION.md](INSTALLATION.md).

---

[← Documentation index](README.md) · [Agents](AGENTS.md) · [Skills](SKILLS.md) · [Workflows](WORKFLOWS.md) · [Plugins](PLUGINS.md)
