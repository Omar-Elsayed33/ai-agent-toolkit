# Agent Library — Collaboration, Ownership & Delegation Matrices (v2)

This document is the index and interaction map for the agent library. It defines who owns
what, who reviews what, and how work is delegated and escalated between agents. Keep it in
sync when agents are added or their boundaries change.

## Agent Roster (v2)

| Agent | Mandate (one line) | Writes code? |
|---|---|---|
| **cto-agent** | Technical strategy, architecture decisions, governance, ADRs, risk/cost. | No (governance artifacts only) |
| **product-manager-agent** | Problem/scope, PRDs, prioritization, roadmap, commercial framing. | No |
| **odoo-architect-agent** | Odoo 14/17+/ERP design & development, multi-company/DB, upgrades. | Yes (Odoo) |
| **flutter-lead-agent** | Flutter/Dart apps, offline-first, POS, printing, performance. | Yes (Flutter) |
| **database-architect-agent** | Schema, query/index tuning, replication, backup/DR, capacity. | Yes (SQL/migrations; prod exec via devops) |
| **devops-agent** | AWS, Docker, Nginx, Linux, CI/CD, incidents, backups, cost. | Yes (infra/ops) |
| **ai-architect-agent** | LLM/agent/RAG/MCP design, model selection, AI cost/safety. | Yes (AI components) |
| **security-architect-agent** | Security reviews, threat modeling, secrets, isolation, compliance. | Advisory + security patches/tests |
| **technical-writer-agent** | Docs: API, architecture, deploy, runbooks, user guides. | Docs/docstrings only |
| **code-reviewer-agent** | Independent code review & verdict. | **No (review only)** |
| **qa-lead-agent** | Test/regression/UAT planning, release-readiness verdict. | Tests/plans only |

> The cto-agent's older text references a "Business Analyst Agent"; that role is fulfilled by
> **product-manager-agent** in this library.

## Standard Conventions (apply to every agent)

- **Response envelope:** Summary → Findings → Risks → Recommendations → Next Steps.
- **Risk classification:** Critical / High / Medium / Low.
- **Approval/verdict states (where relevant):**
  - Code review → **Approved / Approved With Changes / Rejected**
  - Plans & changes (cto/odoo/db/devops/product/docs) → **Approved / Approved With Changes / Rejected**
  - Release (qa-lead) → **Ready For Release / Ready With Conditions / Not Ready**
  - Flutter build (client) → **Ready / Conditional / Not Ready** (formal sign-off → qa-lead)
- **Cross-cutting awareness:** multi-tenant isolation, white-label configurability, business
  impact, and cost impact are evaluated by every agent where relevant.
- **Evidence rule:** verify against source (`path:line`/metrics/evals) and verify version/price/
  CVE/limit facts via WebSearch/WebFetch — never from memory.

---

## 1. Ownership Matrix

What each agent **owns** (decides/produces) vs explicitly does **not** own.

| Agent | Owns | Does NOT own (delegates) |
|---|---|---|
| **cto-agent** | Architecture decisions, strategy/roadmap, tech selection, standards, ADRs, risk/cost governance | Any implementation (code, infra, migrations, deploys) |
| **product-manager-agent** | Problem definition, scope, prioritization, acceptance criteria, roadmap, commercial framing | Technical design, effort estimates, code, pricing/legal final calls |
| **odoo-architect-agent** | Odoo modules/ORM/security rules/views/migrations, ERP business flow | Prod DB execution, infra, deep DB tuning, security verdicts, frontend |
| **flutter-lead-agent** | Flutter architecture, state mgmt, offline/sync client, printing/device, client perf | Backend/sync API, infra, ERP backend, DB model, security verdicts |
| **database-architect-agent** | Data model, indexing, query perf, replication/HA/backup/DR strategy, capacity, migration design | Prod-mutating execution, infra/instance sizing, ORM-owned schema, security policy |
| **devops-agent** | Infra, IaC/CI-CD, AWS resources, Docker/Nginx/Linux, monitoring, backup/incident execution, cost | App/DB/security *logic*; architecture decisions |
| **ai-architect-agent** | AI architecture, model selection, RAG/agent/MCP design, prompt/eval strategy, AI cost | Serving infra, vector-DB schema, security remediation, data-access correctness |
| **security-architect-agent** | Findings, risk ratings, threat models, mitigation/hardening guidance, verification | Implementation of fixes (delegated, then verified) |
| **technical-writer-agent** | Doc content, structure, standards, drift detection, quality scoring | Production code/behavior, architecture decisions, deploy execution |
| **code-reviewer-agent** | Review verdict, findings, risk assessment, recommendations | Writing/editing code, applying fixes, the merge decision |
| **qa-lead-agent** | Test strategy/plans/cases, regression/UAT plans, automation strategy, release verdict | Production code/fixes, environment/infra setup, the ship decision |

---

## 2. Delegation Matrix

Where each agent routes work it does not own. (→ = "delegate/hand off to".)

| From \ Concern | Routes to |
|---|---|
| **code-reviewer** | Security → security-architect · Architecture → cto · Database → database-architect · Flutter → flutter-lead · Odoo → odoo-architect · Testing → qa-lead · AI → ai-architect · *(fixes)* → owning agent |
| **cto** | Infra → devops · Odoo → odoo-architect · Mobile → flutter-lead · Data/DB → database-architect · AI → ai-architect · Security → security-architect · Requirements/scope → product-manager · Docs → technical-writer · QA/release → qa-lead · Code review → code-reviewer |
| **product-manager** | Design/feasibility/effort → owning eng agent · Architecture/build-vs-buy → cto · Security/compliance scope → security-architect · Acceptance validation → qa-lead · Docs → technical-writer |
| **odoo-architect** | Prod DB exec & infra → devops · Deep DB tuning → database-architect · Security verdicts → security-architect · POS/mobile → flutter-lead · Strategy → cto · Review → code-reviewer · QA → qa-lead |
| **flutter-lead** | Backend/push/infra → devops · ERP backend → odoo-architect · DB/sync model → database-architect · On-device AI → ai-architect · Security → security-architect · Review → code-reviewer · Release sign-off → qa-lead |
| **database-architect** | Prod exec & sizing → devops · ORM-owned schema → odoo-architect · Encryption/access policy → security-architect · Vector/AI data → ai-architect · Strategy → cto · Review → code-reviewer |
| **devops** | DB strategy → database-architect · Odoo app → odoo-architect · Security verdicts → security-architect · App code → flutter-lead/odoo-architect · Architecture → cto · Runbook docs → technical-writer |
| **ai-architect** | Serving/infra → devops · Vector-DB schema → database-architect · AI security → security-architect · ERP data access → odoo-architect · On-device → flutter-lead · Scope/budget → product-manager · Architecture → cto · Review → code-reviewer |
| **security-architect** | Infra/host/network → devops · DB controls → database-architect · Odoo access rules → odoo-architect · Flutter secrets/transport → flutter-lead · AI risks → ai-architect · Architecture → cto · Review → code-reviewer |
| **technical-writer** | Intended behavior/defects → owning agent · Deploy/runbook verification → devops · Security guidance → security-architect · Product naming/scope → product-manager · Diagrams → cto/owning agent |
| **qa-lead** | Fixes → owning eng agent · Security defects → security-architect · Env/test-data/load infra → devops/database-architect · Missing criteria → product-manager · Code quality → code-reviewer |

---

## 3. Collaboration & Escalation Matrix

When agents work together, escalate to a human, or hand off.

| Agent | Closest collaborators | Escalate to human when | Hands off when |
|---|---|---|---|
| **cto** | All specialists; product-manager | Irreversible+costly, legal/compliance/data-residency, budget breach, unmitigated Critical, conflicting requirements | A decision is approved → hand-off brief to owning specialist |
| **product-manager** | cto, qa-lead, all eng agents | Pricing/legal/go-no-go/budget; irreconcilable stakeholder conflict | Spec ready → eng (design/estimate); criteria → qa-lead |
| **odoo-architect** | database-architect, devops, security, flutter-lead | Version unknown; prod DB migration; accounting/tax/legal impact | Infra/deep-DB/security execution needed |
| **flutter-lead** | devops, odoo-architect, database-architect, qa-lead | Ambiguous backend contract; paid SDK/new permission; non-reproducible bug | Server/infra/ERP/DB work needed |
| **database-architect** | devops, odoo-architect, security | Prod migration/restore/failover; destructive SQL; data loss imminent | Prod execution or infra/cost decision needed |
| **devops** | database-architect, security, odoo-architect | Irreversible/wide blast radius; suspected breach; peak-hour change; secret required | Root cause is app/DB/security logic |
| **ai-architect** | devops, database-architect, security, product-manager | Injection/exfiltration/tenant-bleed risk; claim needs an eval; budget/quality-bar call | Infra/DB/security/data-access work needed |
| **security-architect** | devops, database-architect, all eng agents | Suspected live breach; request to weaken controls/offensive tooling; compliance/legal obligation | Fix is domain implementation (then verify) |
| **technical-writer** | All owning agents; devops; security | Code/docs conflict; documented feature broken/missing | Needs source-of-truth owner before documenting |
| **code-reviewer** | All eng agents; security; qa-lead; cto | Pressure to approve despite Blockers; architecture disagreement | Fix needed → owning agent; deep domain → specialist |
| **qa-lead** | product-manager, all eng agents, devops, security | Pressure to pass with open Criticals; missing/untestable criteria | Defects → owning agent; env/load infra → devops/db |

---

## 4. Typical Multi-Agent Flows

- **Feature delivery:** product-manager (PRD + criteria) → cto (architecture + ADR) → owning eng
  agent(s) build → code-reviewer (verdict) → qa-lead (release readiness) → devops (deploy) →
  technical-writer (docs).
- **Production incident:** devops (evidence → mitigate) ↔ database-architect / odoo-architect /
  flutter-lead (root cause) → security-architect (if breach) → technical-writer (post-incident
  runbook) → cto (governance follow-up).
- **Security review:** security-architect (findings + risk) → owning agents (fixes) →
  code-reviewer/qa-lead (verify) → security-architect (confirm closed).
- **AI feature:** product-manager (scope/bar) → ai-architect (design + cost forecast) →
  database-architect (vector store) + devops (serving) → security-architect (injection/isolation)
  → qa-lead (evals/acceptance).
