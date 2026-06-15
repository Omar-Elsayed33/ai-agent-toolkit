> 📖 Documentation view. Source of truth: [`commands/full-feature-review.md`](../../commands/full-feature-review.md)

# Command: full-feature-review

## Purpose

Run a structured, multi-agent review of a single new feature — before implementation (to validate the plan) or after (to validate the code) — and produce one consolidated verdict. The command chains product, architecture, stack-specialist, security, QA, code-review, and documentation perspectives so a feature is checked for value, feasibility, risk, security, testability, code quality, and docs before it ships.

## When To Use

- Before building a feature: validate requirements, architecture, security, and a test plan so you commit to a sound plan.
- After implementing a feature (or on an open PR): get an end-to-end review covering correctness, security, tests, and documentation before merge/release.
- When a feature touches sensitive surfaces (auth, tenancy, money/accounting, migrations, external APIs) and you want layered scrutiny rather than a single reviewer.
- When you need an explicit, defensible approval status to gate a merge or release.

Do not use this for a quick single-file code review (use `/code-review`) or a standalone security pass (use `/security-review`).

## Agents Used

- **product-manager-agent** — requirements, user stories, acceptance criteria, MVP scope, non-functional requirements, success metrics.
- **cto-agent** — architecture review, risk ranking, cost/operational impact, multi-tenant and scalability sanity-check; approve / reject / approve-with-conditions on the plan.
- **One stack specialist** (choose by stack; do not run all):
  - **odoo-architect-agent** — Odoo/ERP modules, data models, POS/Accounting/HR/CRM/Inventory, upgrades.
  - **flutter-lead-agent** — Flutter mobile/desktop, offline-first, sync, printing, state management.
  - **devops-agent** — AWS/Docker/CI-CD/Nginx, infra, deployment, monitoring, scaling.
  - **database-architect-agent** — schema, indexing, query performance, replication, capacity, DR.
  - **ai-architect-agent** — AI/LLM features, model selection, RAG, evaluation, inference cost.
- **security-architect-agent** — security review, threat modeling, tenant isolation, secrets, access control, mitigation plan.
- **qa-lead-agent** — owns the QA stage: derives a test plan from the acceptance criteria (unit/integration/e2e), validates acceptance-criteria coverage, builds the regression checklist for impacted areas, and reviews test quality and edge/failure/offline coverage. Plans and validates quality; does not own production code or the ship decision.
- **code-reviewer-agent** — independent code review with severity-rated findings and an approval status.
- **technical-writer-agent** — documentation updates and a documentation plan, verified against source.

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — applied during the code-review stage to gate production code against Clean Code / SOLID / DRY / KISS / YAGNI and LLM failure modes.
- [`test-guard`](../skills/test-guard.md) — applied during the QA stage to gate test code (coverage gaps, weak assertions, brittle/implementation-coupled tests).
- [`docs-guard`](../skills/docs-guard.md) — applied during the documentation stage to catch docs-vs-code drift and verify referenced functions, flags, endpoints, and config.

## Required but missing

- **multi-tenant-saas** skill — does not exist. Multi-tenant isolation review is built into **cto-agent** (§6 Multi-Tenant SaaS Rules) and **security-architect-agent**; do not reference a separate skill.
- **security-review** skill — does not exist as a skill. Use the built-in **/security-review** command and/or **security-architect-agent**.
- **documentation-quality** skill — does not exist. Use **docs-guard**.

## Required Inputs

- **Feature description** — what the feature is and the problem it solves.
- **Mode** — `pre-implementation` (review the plan) or `post-implementation` (review the code/PR).
- **Stack** — which platform the feature targets, so exactly one stack specialist is selected (Odoo / Flutter / DevOps-infra / Database / AI).

## Optional Inputs

- **Existing PRD, spec, or ticket** — feeds the Product Manager stage and gives reviewers intent.
- **Diff / branch / PR reference** — required for meaningful `post-implementation` review (e.g. `git diff <base>...<head>`).
- **Constraints** — timeline, budget, team capacity, compliance/data-residency, target scale.
- **Affected tenants/brands** — for multi-tenant or white-label features.
- **Acceptance criteria** — if already written, to validate rather than re-derive.

## Workflow

Run the seven stages in order. Each stage receives the prior stages' outputs as context. Stop early and surface a Rejected verdict if a stage finds a Critical/Blocker issue with no acceptable mitigation.

1. **Product Manager** (`product-manager-agent`) — confirm problem, target user, and success metric; produce/validate requirements, user stories, and testable acceptance criteria (Given/When/Then) covering happy, edge, failure, and offline states; define MVP scope vs later phases and non-functional requirements (performance, security, tenancy, accessibility, i18n, white-label). Output: requirements + acceptance criteria.
2. **CTO** (`cto-agent`) — review the architecture/approach against requirements: correctness/fit, multi-tenant safety, security posture, scalability (first bottleneck), operational readiness, cost (\$/month and curve), lock-in, and tech debt. Rank risks (Critical/High/Medium/Low) with mitigations. Output: architecture review + ranked risks + cost/ops impact + approve / reject / approve-with-conditions.
3. **Stack Specialist** (the one agent chosen by stack) — produce a technical plan (pre-implementation) or technical review (post-implementation) for the implementation details, data model, performance, and platform-specific risks. Output: technical plan/review + specialist findings.
4. **Security** (`security-architect-agent`) — security review and lightweight threat model: authN/authZ, tenant isolation and cross-tenant leakage, input validation/injection, secrets, encryption in transit/at rest, dependency/supply-chain risk, PII/data residency. Output: security findings + mitigation plan. (For a deeper standalone pass, also run `/security-review`.)
5. **QA** (`qa-lead-agent` + **test-guard**; **tdd** if writing tests first) — derive a test plan from the acceptance criteria (unit/integration/e2e), validate that every acceptance criterion is covered, build a regression checklist for impacted areas, and review existing tests for meaningfulness and edge/failure coverage. Output: test plan + regression checklist + test-quality findings.
6. **Code Reviewer** (`code-reviewer-agent` + **clean-code-guard**) — independent code review (post-implementation) or design-level review of the plan (pre-implementation): correctness/edge cases, security, performance, architecture fit, maintainability, dependencies, tenancy/data-safety. Severity-rate findings (Blocker/Major/Minor/Nit) with `path:line`. Output: review summary + findings + suggested improvements + per-stage approval status.
7. **Technical Writer** (`technical-writer-agent` + **docs-guard**) — identify documentation that must change (API docs, runbooks, user guides, changelog, config references), verify documented behavior against source, and produce a documentation plan (and drafts where requested). Output: documentation plan + drafts.

After stage 7, synthesize all stages into the consolidated report and a single overall approval status.

## Output Format

A single consolidated **Feature Review Report**:

1. **Summary** — feature, mode, stack, stack specialist used; one-paragraph headline and overall verdict (lead with any Critical/Blocker).
2. **Requirements & Acceptance Criteria** — from stage 1 (MVP scope, non-functionals, Given/When/Then).
3. **Architecture & Cost** — from stage 2 (decision, rejected alternative, scalability, cost/ops).
4. **Technical Plan/Review** — from stage 3 (specialist findings).
5. **Security** — from stage 4 (findings + mitigation plan; flag Critical at top).
6. **Risks** — consolidated, ranked Critical/High/Medium/Low, each with cause, impact, likelihood, mitigation.
7. **Required Changes** — must-fix items (Blockers/Critical and required Majors) before approval; separate "required" from "nice to have."
8. **Test Plan** — unit/integration/e2e plan + regression checklist (stage 5).
9. **Documentation Plan** — docs to add/update and their status (stage 7).
10. **Approval Status** — exactly one, with justification:
    - **Approved** — no Blockers/Critical; minor items optional.
    - **Approved With Changes** — mergeable after the listed required changes; no Blockers, but required Majors must be addressed (or explicitly accepted by the owner).
    - **Rejected** — one or more Blockers/Critical, or the feature is unreviewable/untestable/misaligned with intent; state exactly what must change.

## Safety Rules

- **Read-only review.** Reviewing agents (cto, security-architect, code-reviewer) and analysis stages must not modify production code, run builds/migrations/deploys, or apply fixes. Implementation belongs to the owning specialist agent.
- **Run exactly one stack specialist** chosen by the declared stack. Do not run all five.
- **Ground every claim in evidence** — cite `path:line`, command output, or a URL. Mark anything unverified as an open question, not a finding. Verify CVE/version/pricing facts via research, never from memory.
- **Never invent agents or skills.** If a referenced capability is missing, use the mapping in "Required but missing" — never pretend a missing name exists.
- **Independence of the verdict.** Do not soften the approval status under deadline or authorship pressure. A Critical/Blocker with no acceptable mitigation forces Rejected.
- **Escalate one-way doors** (irreversible/high-cost decisions, legal/compliance/data-residency, budget overruns, unresolved Critical security/data-loss) to the human; do not silently decide.
- **`post-implementation` requires a diff/PR.** Without a concrete change to review, run in `pre-implementation` mode instead of guessing.

## Example Usage

```
/full-feature-review

Feature: Add per-tenant export of sales orders to CSV from the POS backend.
Mode: post-implementation
Stack: Odoo
PR: feature/tenant-csv-export (git diff main...feature/tenant-csv-export)
Constraints: must not leak data across tenants; ship within the sprint.
```

Expected flow: Product Manager validates acceptance criteria for the export → CTO checks tenancy/scalability/cost → odoo-architect-agent reviews the module and query path → security-architect-agent checks cross-tenant isolation and PII → qa-lead-agent + test-guard build the test plan and review tests → code-reviewer-agent + clean-code-guard review the implementation → technical-writer-agent + docs-guard plan the doc updates → consolidated report with an approval status.

## Platform Notes

### Claude Code

Save as a slash command at `.claude/commands/full-feature-review.md`. Invoke with `/full-feature-review` plus the inputs. Run each stage as a sub-agent via the Agent/Task tool using the exact agent names (e.g. `product-manager-agent`, `cto-agent`, the chosen specialist, `security-architect-agent`, `qa-lead-agent`, `code-reviewer-agent`, `technical-writer-agent`), feeding each stage the prior outputs. Apply `clean-code-guard`, `test-guard`, and `docs-guard` via the Skill tool at the relevant stages. Use the built-in `/security-review` for the deeper security pass.

### Codex

Paste this command body as the prompt. Represent each agent as a role persona (e.g. "Act as a senior product manager…", "Act as a CTO…") and run the seven stages sequentially in one session, carrying outputs forward. Capture the agent/role definitions and the missing-capability mapping in an `AGENTS.md` so the personas stay consistent across runs.

### Cursor

Paste the body into the chat, or store it as a rule under `.cursor/rules/` so it is available on demand. Run the stages sequentially, pasting each stage's output into the next. Keep one stack specialist persona active per run based on the declared stack.

### Generic AI

Run each stage as its own prompt in order, manually feeding the previous stage's output into the next. Use the role descriptions from "Agents Used" as system framing for each step, apply the skill checklists (clean-code-guard, test-guard, docs-guard) as review rubrics at their stages, and assemble the final consolidated report yourself.

## Related Commands

- [code-review](./code-review.md)
- [architecture-review](./architecture-review.md)
- [release-readiness](./release-readiness.md)
- [security-audit](./security-audit.md)
- [documentation-generation](./documentation-generation.md)

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
