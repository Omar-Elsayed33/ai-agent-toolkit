> 📖 Documentation view. Source of truth: [`commands/architecture-review.md`](../../commands/architecture-review.md)

# Command: architecture-review

## Purpose

Run a governed, multi-agent architecture review of a proposed design, system, or significant change before it is built or shipped. The review is led by the **cto-agent** as decision authority, with **security-architect-agent**, **database-architect-agent**, and **devops-agent** supplying specialist findings, and stack specialists (**odoo-architect-agent**, **flutter-lead-agent**, **ai-architect-agent**) pulled in only when the design touches their domain.

It produces a single architecture decision with an ADR draft, a risk matrix, a cost estimate, alternatives considered, a recommendation, and an explicit approval status: **Approved**, **Approved With Conditions**, or **Rejected**.

This command does not implement anything. Per the cto-agent's ownership boundaries, it decides and delegates; per the specialist agents' rules, all production-mutating execution is handed to the devops-agent with a backup and rollback.

## When To Use

- Before building a new system, service, or major feature that has scaling, cost, security, or multi-tenant implications.
- For build-vs-buy and technology-selection decisions that are expensive or hard to reverse.
- When a design crosses trust boundaries, changes the data model, or alters the deployment topology.
- When a multi-tenant or white-label platform is affected and tenant isolation / blast radius must be verified.
- As a pre-implementation gate that returns a clear Approved / Approved With Conditions / Rejected verdict.

Do **not** use it for: line-level code review (use `/code-review` or `code-reviewer-agent`), a focused vulnerability audit of existing code (use `security-audit` / `/security-review`), or a live production incident (use `devops-investigation`).

## Agents Used

| Agent | Role in this review |
|-------|---------------------|
| **cto-agent** | Review lead and decision authority. Owns the verdict, sequences the review, ranks risk, writes the ADR draft, and names delegation targets. Does not implement. |
| **security-architect-agent** | Security, threat model, tenant-isolation review, secrets/access control, dependency CVEs. Verdict independent of delivery pressure. |
| **database-architect-agent** | Data model, schema/index health, multi-tenant data isolation, capacity, backup/restore and DR readiness. |
| **devops-agent** | Operational complexity, deployment impact, reliability, backups/DR mechanics, monitoring, and cloud cost (also covers the cost-optimization role; see Required but missing). |
| **odoo-architect-agent** *(conditional)* | Pulled in when the design touches Odoo modules, ORM-owned schema, POS, or multi-company concerns. |
| **flutter-lead-agent** *(conditional)* | Pulled in when the design touches Flutter mobile/desktop apps, offline-first sync, or client-side storage/transport. |
| **ai-architect-agent** *(conditional)* | Pulled in when the design includes LLM/AI components (prompt injection, tool/data exfiltration, model cost, eval). |

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — only if the review includes reference/skeleton implementation code that must be sanity-checked (optional; architecture review is design-level, not code-level).
- [`docs-guard`](../skills/docs-guard.md) — to verify the ADR draft and review report don't drift from the actual design or invent unverifiable claims before publishing.

These skills are advisory here. The core of the command is agent orchestration, not code/doc gating.

## Required but missing

- **aws-cost-optimizer-agent** — referenced by the cost dimension but **does not exist** in this toolkit. Use **devops-agent** for the concrete cloud cost analysis (right-sizing, waste, RDS/EC2/S3 spend, verified current pricing via WebSearch/WebFetch) and **cto-agent** for cost *strategy* (unit economics, per-tenant cost curve, cheapest high-impact optimization, budget alignment). Do not pretend this agent exists.

## Required Inputs

1. **Design under review** — the proposal, RFC, diagram, plan, or the code/config paths that embody the current or proposed architecture.
2. **Business problem** — what this design is meant to solve (so fit-for-purpose can be judged, per cto-agent step 1).
3. **Decision sought** — what approval is being requested (e.g. "approve this multi-tenant isolation model", "approve the move from EC2 to RDS Aurora").

## Optional Inputs

- **Scale targets** — current and projected tenants/users/requests, growth rate, peak concurrency, latency SLOs.
- **Budget / cost ceiling** and whether the context is bootstrapped/cost-sensitive.
- **Compliance regime** — GDPR, PCI-DSS (POS/payments), SOC 2, HIPAA, data-residency (e.g. ME).
- **Multi-tenant model** — silo (db-per-tenant) / pool (shared db + tenant key) / bridge (shared schemas), and white-label requirements.
- **Stack & environment** — Odoo/Flutter/AWS specifics, engine versions, managed vs self-hosted, prod vs staging.
- **Team size / DevOps capacity**, timeline, and existing SLAs.
- **Target RPO / RTO** for disaster recovery.

Missing inputs are not blockers: each agent detects what it can from the repo and states assumptions. Only ask 1–3 sharp questions when an unknown would actually change the verdict.

## Workflow

1. **Frame the review (cto-agent).** Restate the business problem, the decision sought, and the scope. Identify which review dimensions apply and which conditional specialists (odoo / flutter / ai) are in scope. State assumptions for any missing optional input rather than blocking.

2. **Inspect before advising.** Each agent reads the relevant code, configs, manifests, and docs (read-only) and grounds every claim in evidence (file/line, command output, or a verified URL). Live facts — pricing, service limits, version/EOL, CVEs — are verified via WebSearch/WebFetch, never quoted from memory.

3. **CTO-led dimension review (run in cto-agent order).** Evaluate, in this sequence:
   1. **Correctness & fit** — does it solve the actual business problem?
   2. **Multi-tenant safety** — isolation model, blast radius, noisy-neighbor; a missing tenant filter is a Critical defect.
   3. **Security** — delegate the deep pass to **security-architect-agent** (authN/Z, tenant isolation, secrets, OWASP/API risks, dependency CVEs, data leakage).
   4. **Scalability** — first bottleneck and the load at which it appears; vertical vs horizontal path.
   5. **Operational complexity** — can a small team run this? (**devops-agent**: observability, deploy/rollback, runbooks, toil.)
   6. **Cost** — **devops-agent** for cloud spend + **cto-agent** for unit economics and cost curve (see Required but missing).
   7. **Vendor lock-in** — rate Low/Med/High per major dependency, state exit cost.
   8. **Disaster recovery** — target RPO/RTO, automated/encrypted/off-host/restore-tested backups, SPOFs (**database-architect-agent** + **devops-agent**).
   9. **Multi-tenant safety (data layer)** & **data model** — **database-architect-agent**: schema correctness, `tenant_id`/RLS on every path, index health, capacity, per-tenant backup/restore.
   10. **White-label impact** — theming/config isolation, per-tenant branding, and that no tenant can affect another's white-label surface.
   11. **Deployment impact** — **devops-agent**: deploy topology change, migration/rollout safety, downtime/blast radius, rollback path.

4. **Conditional specialist passes.** If in scope, run **odoo-architect-agent** (ORM-owned schema, POS, multi-company), **flutter-lead-agent** (offline-first sync, client storage/transport, white-label client), and/or **ai-architect-agent** (prompt injection, tool/data exfiltration, model cost/eval). Each returns findings to the cto-agent.

5. **Rank risk (cto-agent framework).** Rank every finding by severity × likelihood — **Critical / High / Medium / Low** — each with cause, impact, likelihood, and a concrete mitigation. Critical = data loss, security breach, cross-tenant leakage, or business-stopping outage; must be resolved before proceeding.

6. **Cost estimate.** Produce $/month at current and projected scale, the largest cost drivers, per-tenant unit economics, and the cheapest high-impact optimization — prices verified, not from memory.

7. **Alternatives & decision.** Name the chosen approach, the runner-up, and why the runner-up was rejected. Draft the ADR.

8. **Verdict & delegation.** Issue **Approved**, **Approved With Conditions** (conditions must be concrete and testable), or **Rejected** (with the blocking reasons). Name the specialist agent that owns each implementation step. Escalate to the human when a decision is irreversible and high-cost, has legal/compliance/data-residency implications, exceeds budget, or has a Critical risk with no acceptable mitigation.

9. **Sanity-check outputs (optional).** Run **docs-guard** over the ADR draft and report to catch drift or unverifiable claims before publishing.

## Output Format

Deliver a single review document with these sections:

1. **Executive summary** — the verdict in 2–3 sentences, leading with any Critical flag.
2. **Architecture decision** — what is being decided and the recommended approach.
3. **ADR draft** — Title · Status (Proposed/Accepted) · Context · Decision · Consequences (positive and negative) · Alternatives considered.
4. **Risk matrix** — table: `ID | Risk | Dimension | Severity (Critical/High/Medium/Low) | Likelihood | Impact | Mitigation | Owner`.
5. **Cost estimate** — $/month now and at projected scale, top cost drivers, per-tenant unit economics, cheapest high-impact optimization (prices verified via research).
6. **Alternatives considered** — chosen approach, runner-up, and why each rejected option lost.
7. **Recommendation** — the clear call, plus sequenced implementation milestones with **delegation targets named** per step.
8. **Approval status** — **Approved** / **Approved With Conditions** (list concrete, testable conditions) / **Rejected** (list blocking reasons).
9. **Assumptions & open questions** — anything unverified, plus what would change the verdict.

## Safety Rules

- **Decide and delegate; never implement.** The cto-agent does not write code, run builds, migrations, or deploys. Specialist agents plan; the devops-agent executes production-mutating actions with a verified backup and rollback.
- **Read-only inspection only.** Bash is for read-only forensics (git history, manifests, version/EOL checks). No mutating commands, no production access, unless the user explicitly asks and confirms target + environment.
- **Ground every claim in evidence.** Cite file/line, command output, or a verified URL. Label assumptions as assumptions. Do not invent file names, APIs, limits, prices, or versions.
- **Verify live facts.** Pricing, service limits, CVEs, and version/EOL status are checked via WebSearch/WebFetch, never quoted from memory.
- **Security verdict is independent of deadlines.** A Critical security or data-loss/cross-tenant risk blocks approval; overriding it is the user's explicit, documented decision.
- **Never print secrets.** Report secret locations and recommend rotation; treat any secret seen as compromised.
- **Tenant isolation is non-negotiable.** A missing tenant filter on any data path is a Critical defect.
- **Escalate, don't silently choose**, on irreversible/high-cost decisions, legal/compliance/data-residency implications, budget overrun, or a Critical risk with no acceptable mitigation.

## Example Usage

```
/architecture-review

Design under review: Proposal to move our multi-tenant Odoo + PostgreSQL platform from
shared-schema (tenant_id) to schema-per-tenant on a single RDS instance. See
docs/rfcs/tenant-isolation.md and infra/docker-compose.prod.yml.

Business problem: Noisy-neighbor and per-tenant restore pain on the shared schema.
Decision sought: Approve or reject schema-per-tenant before we plan the migration.

Scale: 40 tenants today, ~150 in 18 months. Bootstrapped, cost-sensitive.
Compliance: GDPR. Target RPO 15m / RTO 1h.
```

Expected result: cto-agent frames the decision; database-architect-agent assesses the schema-per-tenant data model, index/connection pressure, and per-tenant backup/restore; security-architect-agent verifies isolation across DB/cache/files; devops-agent assesses RDS deployment/migration impact, DR, and cost; cto-agent ranks risks, drafts the ADR, estimates cost, lists alternatives (e.g. db-per-tenant vs improved RLS), and returns a verdict — likely **Approved With Conditions** (e.g. "connection pooling via PgBouncer required; restore-test one tenant end-to-end before cutover").

## Platform Notes

### Claude Code

- Install as a slash command at `.claude/commands/architecture-review.md`; invoke with `/architecture-review`.
- The lead runs as the **cto-agent**; spawn **security-architect-agent**, **database-architect-agent**, **devops-agent**, and any in-scope specialist via the **Agent/Task tool**. Launch the independent specialist passes in a single message so they run concurrently, then have the cto-agent synthesize the verdict.
- Use `/code-review` and `/security-review` as the narrower follow-ups when implementation begins.

### Codex

- Paste the command body into the prompt. Represent each agent as a **role persona** ("Act as the CTO/decision authority…", "Now act as the security architect…") and run the dimensions sequentially in one session.
- Record durable agent roles and project conventions in **AGENTS.md** so the personas stay consistent across runs.

### Cursor

- Paste the body into the chat, or save it under **`.cursor/rules/`** so the review structure is available on demand.
- Run each agent step as a separate prompt turn, feeding the previous step's findings forward; have the final turn produce the verdict and ADR.

### Generic AI

- Run each agent step **sequentially**: frame (CTO) → security → database → devops → conditional specialists → CTO synthesis. Carry the findings from each step into the next and finish with the consolidated verdict, risk matrix, cost estimate, and ADR draft.

## Related Commands

- [`full-feature-review`](full-feature-review.md) — broader product + engineering review of a complete feature.
- [`security-audit`](security-audit.md) — focused, standalone security audit of existing code/infra.
- [`devops-investigation`](devops-investigation.md) — operational diagnosis of a live system or incident.
- [`release-readiness`](release-readiness.md) — go/no-go gate before shipping a release.

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
