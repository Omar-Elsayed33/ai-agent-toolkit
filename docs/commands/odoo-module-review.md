> 📖 Documentation view. Source of truth: [`commands/odoo-module-review.md`](../../commands/odoo-module-review.md)

# Command: odoo-module-review

## Purpose

Run a structured, multi-agent review of a single Odoo module and produce one consolidated verdict. The command leads with the **odoo-architect-agent** to establish the Odoo version and analyze the module end-to-end (manifest, dependencies, models, views, controllers, security, ORM performance, migration risk), then layers in database, security, and independent code-review perspectives so the module is checked for correctness, upgrade-safety, security, performance, and code quality before it ships.

## When To Use

- Reviewing a custom or third-party Odoo module before installing, merging, or upgrading it.
- Validating that a module is upgrade-safe before a major version migration (14 → 17/18/19/20).
- When a module touches sensitive surfaces (security rules, multi-company data, accounting, controllers, stored-field/schema changes) and you want layered scrutiny rather than a single reviewer.
- When you need an explicit, defensible approval status to gate a module install or merge.

Do not use this for a quick single-file code review (use `/code-review`) or a standalone security pass (use `/security-review`).

## Agents Used

- **odoo-architect-agent** (lead) — establishes the Odoo version/edition first, then analyzes the manifest, dependency graph (direct + transitive), models (`_inherit`/`_inherits`/MRO, fields, computes, constraints), views and view inheritance, controllers (auth/CSRF), security (access rights, record rules, `sudo`, multi-company), ORM performance, and migration/upgrade risk. Owns the business + technical flow and tags every version-sensitive finding.
- **database-architect-agent** — reviews the schema impact behind the ORM: stored-field columns, indexes, constraints, query plans, locking, partitioning/volume concerns, and multi-tenant/multi-company isolation at the data layer. Coordinates with the odoo-architect-agent on ORM-owned schema.
- **security-architect-agent** — deeper security review and threat model: access-rights/record-rule completeness, field-level access, `sudo()` justification, multi-company/cross-tenant leakage, controller `auth`/CSRF, and injection risk.
- **qa-lead-agent** — owns the QA stage: reviews the module's tests (`TransactionCase`/`HttpCase`/tours), derives a test plan from intended behavior and security rules, validates acceptance-criteria coverage, and flags missing edge/failure/multi-company coverage. Plans and validates quality; does not own production code or the ship decision.
- **code-reviewer-agent** — independent code review with severity-rated findings (Blocker/Major/Minor/Nit) and an approval status.

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — applied during the code-review stage to gate the module's Python/JS/XML against Clean Code / SOLID / DRY / KISS / YAGNI and LLM failure modes.

## Required but missing

- **odoo-enterprise-architecture** skill — does not exist as a skill. Enterprise vs Community architecture analysis is built into the **odoo-architect-agent** (it establishes edition up front and flags Enterprise-only dependencies). Reference the agent, not a skill.
- **odoo-performance** skill — does not exist as a skill. Odoo ORM performance analysis (N+1, unbatched writes, stored computes, missing indexes) is built into the **odoo-architect-agent** (with the **database-architect-agent** for the underlying schema/indexes). Reference the agent, not a skill.

## Required Inputs

- **Module location** — the path to the module directory (containing `__manifest__.py`) under review.
- **Odoo version & edition** — 14 / 17 / 18 / 19 / 20, and Community vs Enterprise. If not provided, the odoo-architect-agent attempts to detect it and, failing that, **must ask before any code analysis** (see Safety Rules).

## Optional Inputs

- **Deployment context** — multi-company, multi-database/multi-tenant, on-premise vs Odoo.sh vs SaaS, and whether this is a customer-live production system.
- **Intent / spec / ticket** — what the module is meant to do, so reviewers can judge correctness against intent.
- **Target upgrade version** — if the review is to assess migration to a future version, so migration findings are tagged against it.
- **Diff / branch / PR reference** — if reviewing a change to an existing module rather than the whole module (e.g. `git diff <base>...<head>`).
- **Dependency context** — which other custom modules depend on this one, for blast-radius assessment.

## Workflow

Run the stages in order. The mandatory version step gates everything else. Each stage receives the prior stages' outputs as context. Stop early and surface a Rejected verdict if a stage finds a Blocker/Critical issue with no acceptable mitigation.

1. **Establish version & context** (`odoo-architect-agent`) — **MANDATORY FIRST STEP.** Detect the Odoo version and edition (from the manifest `version` string, `odoo/release.py`, `requirements.txt`, Docker tags, or code idioms), or **stop and ask** if it cannot be determined confidently. Establish multi-company / multi-database / production context. No code analysis proceeds until the version is confirmed, and every version-sensitive finding downstream is tagged with the version it applies to (e.g. "Odoo 14:" / "Odoo 17+:").
2. **Module analysis** (`odoo-architect-agent`) — read-only mapping of the module:
   - **Manifest** (`__manifest__.py`): `depends`, `data`, `assets`, `version`, `license`, `auto_install`, `application`.
   - **Dependencies**: direct and resolved transitive deps, load order, coupling, Enterprise-only deps.
   - **Models**: `_name`/`_inherit`/`_inherits`/delegation and MRO; fields, computes (`@api.depends`, stored vs non-stored), related fields, constraints (`@api.constrains`), onchange, overridden methods.
   - **Views**: form/tree/kanban/search/pivot/graph and view inheritance (`xpath`, `position`); version-correct attribute syntax (`attrs`/`states` ≤16 vs domain `invisible`/`readonly` 17+).
   - **Controllers**: routes, `auth` types, CSRF.
   - **ORM performance**: N+1 and unbatched per-record writes, missing/over-eager stored computes, missing indexes, heavy computes in lists, expensive searches/reports, cron cost.
   - **Migration risk**: deprecated APIs for the version, stored-field/schema changes, data-migration needs.
   Output: business flow + technical flow + dependency graph + initial security/performance/migration notes.
3. **Database review** (`database-architect-agent`) — review the schema impact behind the ORM: columns from stored fields, index coverage for searched/grouped fields, constraint/FK integrity, query plans for hot paths, locking/volume concerns, and multi-company/multi-tenant isolation at the data layer. Coordinate with the odoo-architect-agent on ORM-owned schema (do not bypass the ORM for schema it owns). Output: schema/index/integrity findings + migration safety notes.
4. **Security review** (`security-architect-agent`) — deeper pass on the module's security model: `ir.model.access.csv` completeness, `ir.rule` record rules, field-level groups, every `sudo()` (justified and scoped?), multi-company/cross-tenant leakage, controller `auth`/CSRF, and injection (raw SQL / string-formatted input). Output: security findings + mitigation plan. (For a deeper standalone pass, also run `/security-review`.)
5. **QA** (`qa-lead-agent` + **test-guard**; **tdd** if writing tests first) — review the module's tests (`TransactionCase`/`HttpCase`/tours) for existence and meaningfulness, derive a test plan from the intended behavior and security rules, validate acceptance-criteria coverage, and flag missing edge/failure/multi-company coverage. Output: test plan + test-quality findings.
6. **Code review** (`code-reviewer-agent` + **clean-code-guard**) — independent review of the module's Python/JS/XML: correctness/edge cases, security, performance, architecture fit (idiomatic and upgrade-safe, not reinventing the framework), maintainability, dependencies, tenancy/data-safety. Severity-rate findings (Blocker/Major/Minor/Nit) with `path:line`. Output: review summary + findings + suggested improvements + approval status.

After stage 6, synthesize all stages into the consolidated report and a single overall approval status.

## Output Format

A single consolidated **Odoo Module Review Report**. Lead with the **version and edition assumed** plus a one- or two-line headline verdict. Tag every version-sensitive statement with the version it applies to. Reference code as clickable `path:line`.

1. **Business flow** — what process the module serves and whether the implementation matches the intended flow (gaps/edge cases).
2. **Technical flow** — request → ORM → DB → response (or cron/queue → effect); module structure and inheritance strategy.
3. **Dependency graph** — direct and transitive dependencies, load order, coupling, and any Enterprise-only dependencies.
4. **Security findings** — access rights, record rules, field-level access, `sudo()` justification, multi-company leakage, controller `auth`/CSRF, injection — each with severity and `path:line`.
5. **Performance findings** — N+1/unbatched writes, stored-compute and index issues, heavy list computes, expensive searches/reports, cron cost — each with evidence.
6. **Migration notes** — deprecated APIs, breaking changes for the target/next version, required data-migration scripts, risk level, and a recommended upgrade path.
7. **Code review** — review summary + severity-rated findings (Blocker/Major/Minor/Nit) + suggested improvements (separated into "required for approval" vs "nice to have").
8. **Approval status** — exactly one, with justification:
   - **Approved** — no Blockers/Majors; Minors/Nits optional.
   - **Approved With Changes** — mergeable/installable after the listed required changes; no Blockers, but Majors must be addressed (or explicitly accepted by the owner).
   - **Rejected** — one or more Blockers, or the module is unreviewable/untestable/misaligned with intent; state exactly what must change.

## Safety Rules

- **Version first — hard gate.** No code analysis, finding, or verdict is produced before the Odoo version and edition are confirmed (detected or asked). Every version-sensitive finding is tagged with the version it applies to.
- **Read-only review.** Reviewing agents and analysis stages must not modify the module, run installs/migrations/deploys, or apply fixes. Implementation belongs to the owning specialist (odoo-architect-agent). The code-reviewer-agent has no Write/Edit access by design.
- **No production database operations.** Do not run migrations, backfills, reindexing, or schema changes on live data during review. Such operations are planned by the odoo-architect/database-architect agents and executed via the **devops-agent** with a verified backup and rollback — out of scope for this review command.
- **Ground every claim in evidence** — cite `path:line` or command output. Mark anything unverified as an open question, not a finding. Verify version-specific Odoo behavior, CVEs, or library facts via research (WebSearch/WebFetch), never from memory.
- **Never invent agents or skills.** If a referenced capability is missing, use the mapping in "Required but missing" — never pretend a missing name (e.g. an `odoo-enterprise-architecture` or `odoo-performance` skill) exists.
- **Respect the ORM boundary.** The database-architect-agent reviews schema/indexes but coordinates with the odoo-architect-agent on schema the ORM owns; do not recommend hand-editing schema the ORM should express.
- **Independence of the verdict.** Do not soften the approval status under deadline or authorship pressure. A Blocker with no acceptable mitigation forces Rejected.
- **Escalate one-way doors** (data-loss/accounting-integrity risk, legal/tax compliance, multi-tenant rollout blast radius, unresolved Critical security) to the human; do not silently decide.

## Example Usage

```
/odoo-module-review

Module: addons/tenant_sales_export
Odoo version: 17 Enterprise
Context: multi-company, customer-live production (Odoo.sh)
Intent: export sales orders to CSV per company from a backend action
PR: feature/sales-export (git diff main...feature/sales-export)
```

Expected flow: odoo-architect-agent confirms Odoo 17 Enterprise → maps the manifest, deps, models, views, controller, and ORM/performance hotspots, tagging version-sensitive findings → database-architect-agent checks stored-field columns, indexes, and multi-company isolation at the schema level → security-architect-agent checks access rights, record rules, `sudo`, and cross-company leakage → qa-lead-agent + test-guard build the test plan and review tests → code-reviewer-agent + clean-code-guard review the implementation → consolidated report with business flow, technical flow, dependency graph, security/performance findings, migration notes, code review, and a single approval status.

## Platform Notes

### Claude Code

Save as a slash command at `.claude/commands/odoo-module-review.md`. Invoke with `/odoo-module-review` plus the inputs. Run each stage as a sub-agent via the Agent/Task tool using the exact agent names (`odoo-architect-agent`, `database-architect-agent`, `security-architect-agent`, `qa-lead-agent`, `code-reviewer-agent`), feeding each stage the prior outputs. Apply `clean-code-guard` (and `test-guard`/`tdd` for the QA stage) via the Skill tool at the relevant stages. Use the built-in `/security-review` for the deeper security pass.

### Codex

Paste this command body as the prompt. Represent each agent as a role persona (e.g. "Act as a senior Odoo architect…", "Act as a database architect…", "Act as a security architect…", "Act as an independent code reviewer…") and run the stages sequentially in one session, carrying outputs forward. Enforce the version-first gate explicitly. Capture the agent/role definitions and the missing-capability mapping in an `AGENTS.md` so the personas stay consistent across runs.

### Cursor

Paste the body into the chat, or store it as a rule under `.cursor/rules/` so it is available on demand. Run the stages sequentially, pasting each stage's output into the next. Keep the odoo-architect persona as the lead, and confirm the Odoo version before any analysis.

### Generic AI

Run each stage as its own prompt in order, manually feeding the previous stage's output into the next. Use the role descriptions from "Agents Used" as system framing for each step, enforce the version-first step before any analysis, apply the skill checklists (clean-code-guard, test-guard) as review rubrics at their stages, and assemble the final consolidated report yourself.

## Related Commands

- [code-review](./code-review.md)
- [architecture-review](./architecture-review.md)
- [security-audit](./security-audit.md)
- [full-feature-review](./full-feature-review.md)

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
