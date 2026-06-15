# Workflows

The agents in this toolkit collaborate through **explicit ownership boundaries** and
**escalation rules**, not through ad-hoc hand-offs. The principle is simple: **one agent
owns each decision and delegates the rest.** A product question is owned by the
product-manager-agent; an architecture decision by the cto-agent; a production action by
the devops-agent. Every other agent that touches the work contributes findings or plans
and then routes the decision (or the execution) back to its owner.

This document describes how those owners connect, then walks through the named multi-agent
workflows and the optional integration plugins. Every workflow below is grounded in the
agent sources in `agents/*.md` and the command files in `commands/*.md`; the named
commands chain the same agents in the same order.

## How agents collaborate

The collaboration graph is a delegation tree with two cross-cutting reviewers. The
**product-manager-agent** sits at the top and owns *what* and *why*. It delegates *how* to
the **cto-agent**, which owns architecture decisions, strategy, governance, and risk, and
in turn governs the specialist agents. The **security-architect-agent** reviews across all
work in a defensive/advisory role, the **code-reviewer-agent** is the review-only gate, and
the **technical-writer-agent** documents verified behavior received from the owning agents.

```mermaid
graph TD
    PM[product-manager-agent<br/>owns WHAT / WHY]
    CTO[cto-agent<br/>owns architecture / governance / risk]

    AI[ai-architect-agent<br/>LLM / RAG / MCP]
    DB[database-architect-agent<br/>schema / HA / capacity DESIGN]
    DEVOPS[devops-agent<br/>ONLY prod execution + incident commander]
    FLUTTER[flutter-lead-agent<br/>offline-first / sync / POS]
    ODOO[odoo-architect-agent<br/>Odoo version-first]

    SEC[security-architect-agent<br/>defensive / advisory review]
    REVIEW[code-reviewer-agent<br/>review-only gate]
    WRITER[technical-writer-agent<br/>docs + drift reports]

    PM -->|delegates HOW| CTO
    CTO --> AI
    CTO --> DB
    CTO --> DEVOPS
    CTO --> FLUTTER
    CTO --> ODOO

    DB -. prod-mutating ops executed via .-> DEVOPS
    AI -. infra .-> DEVOPS
    AI -. vector DB .-> DB
    ODOO -. prod DB ops .-> DEVOPS

    SEC -.reviews.-> AI
    SEC -.reviews.-> DB
    SEC -.reviews.-> DEVOPS
    SEC -.reviews.-> FLUTTER
    SEC -.reviews.-> ODOO
    SEC -. coordinates incident response .-> DEVOPS

    REVIEW -.gates.-> AI
    REVIEW -.gates.-> DB
    REVIEW -.gates.-> FLUTTER
    REVIEW -.gates.-> ODOO

    AI --> WRITER
    DB --> WRITER
    DEVOPS --> WRITER
    FLUTTER --> WRITER
    ODOO --> WRITER
    CTO --> WRITER
```

**Ownership.** Each box owns exactly one kind of decision:

- **product-manager-agent** — the PRD, user stories, acceptance criteria, prioritization,
  and roadmap (the *what/why*); delegates the *how* to the cto-agent and engineering agents.
- **cto-agent** — architecture decisions, technical strategy, governance, and risk. Its
  Bash is read-only and it has Write access for governance artifacts only (ADRs). It
  delegates implementation to devops-agent (infra), odoo-architect-agent, flutter-lead-agent,
  database-architect-agent, and ai-architect-agent.
- **ai-architect-agent** — LLM / RAG / MCP design and model selection.
- **database-architect-agent** — schema, index, replication, backup, HA, and capacity
  *design*.
- **devops-agent** — the **only** agent that executes production operations (with
  confirmation), and the incident commander.
- **flutter-lead-agent** — Flutter offline-first, sync, POS, and printing.
- **odoo-architect-agent** — Odoo work; **version-first** (it must establish the Odoo
  version before writing code).
- **security-architect-agent** — defensive/advisory security; threat modeling.
- **technical-writer-agent** — documentation and drift reporting.
- **code-reviewer-agent** — review only.

**Delegation.** Specialists design and plan but route execution and out-of-domain concerns
to the owner:

- database-architect-agent → **production-mutating DB operations are executed via the
  devops-agent with a verified backup**; ORM-owned schema → odoo-architect-agent; security
  → security-architect-agent.
- ai-architect-agent → infra → devops-agent; vector DB → database-architect-agent; AI
  security → security-architect-agent; data access → odoo-architect-agent; product →
  product-manager-agent.
- odoo-architect-agent → production DB ops → devops-agent / database-architect-agent;
  security → security-architect-agent.
- flutter-lead-agent → backend / sync contract → devops-agent / odoo-architect-agent;
  product → product-manager-agent / cto-agent.

**Escalation.** The security-architect-agent is advisory: it threat-models and **delegates
implementation to the owning agents**, and **coordinates incident response with the
devops-agent**. The code-reviewer-agent is **review-only** (no Write/Edit) — it renders a
verdict of **Approved / Approved With Changes / Rejected** and escalates to the
security-architect, database-architect, devops, cto, or product-manager agents as the
finding requires. The technical-writer-agent **receives verified behavior from the owning
agents and reports drift** rather than inventing behavior.

---

## Feature Development Workflow

> **Skills used:** [clean-code-guard](skills/clean-code-guard.md) (code-review gate — required),
> [test-guard](skills/test-guard.md) (QA — required), [docs-guard](skills/docs-guard.md)
> (docs stage), [tdd](skills/tdd.md) (optional, tests-first), [to-prd](skills/to-prd.md) /
> [to-issues](skills/to-issues.md) (optional, PM stage). Command: [full-feature-review](commands/full-feature-review.md).

The end-to-end path for a new feature runs **Product Manager → CTO → Specialist Agent →
Code Reviewer → QA → Documentation**. This is the workflow the
[full-feature-review](commands/full-feature-review.md) command chains as seven ordered
stages, where each stage receives the prior stage's output as context.

> **The QA step is owned by the [`qa-lead-agent`](agents/qa-lead-agent.md)** — it derives
> the test plan and regression scope from the acceptance criteria, validates coverage, and
> renders the release-readiness verdict (Ready For Release / Ready With Conditions / Not
> Ready). It applies the **test-guard** skill (and **tdd** when tests are written first) and
> routes any code-quality concerns to the `code-reviewer-agent`.

```mermaid
flowchart LR
    PM[product-manager-agent<br/>requirements + acceptance criteria] --> CTO[cto-agent<br/>architecture + ranked risks]
    CTO --> SPEC[ONE stack specialist<br/>odoo / flutter / devops / db / ai]
    SPEC --> SEC[security-architect-agent<br/>threat model + mitigation]
    SEC --> QA[QA: qa-lead-agent + test-guard<br/>tdd if tests-first]
    QA --> CR[code-reviewer-agent + clean-code-guard<br/>verdict]
    CR --> DOC[technical-writer-agent + docs-guard<br/>doc plan]
    DOC --> VERDICT([Consolidated verdict:<br/>Approved / Approved With Changes / Rejected])
```

1. **Product Manager** (`product-manager-agent`) — confirm the problem, target user, and
   success metric; produce/validate requirements, user stories, and testable acceptance
   criteria (Given/When/Then) covering happy, edge, failure, and offline states; set MVP
   scope and non-functional requirements.
2. **CTO** (`cto-agent`) — review the approach for correctness/fit, multi-tenant safety,
   security posture, scalability, operational readiness, cost, lock-in, and tech debt; rank
   risks (Critical/High/Medium/Low) with mitigations; approve / reject / approve-with-conditions.
3. **Stack Specialist** (exactly **one**, chosen by stack — `odoo-architect-agent`,
   `flutter-lead-agent`, `devops-agent`, `database-architect-agent`, or `ai-architect-agent`)
   — produce the technical plan (pre-implementation) or technical review (post-implementation).
4. **Security** (`security-architect-agent`) — security review and lightweight threat model
   (authN/Z, tenant isolation, injection, secrets, encryption, dependency/supply-chain,
   PII/residency); for a deeper pass, also run `/security-review`.
5. **QA** (`qa-lead-agent` + **test-guard**; **tdd** if writing tests first) — derive a
   test plan from the acceptance criteria, a
   regression checklist, and review existing tests for meaningful, non-brittle coverage.
6. **Code Reviewer** (`code-reviewer-agent` + **clean-code-guard**) — independent code
   review with severity-rated findings (`path:line`) and a per-stage approval status.
7. **Technical Writer** (`technical-writer-agent` + **docs-guard**) — identify docs that
   must change, verify documented behavior against source, and produce a documentation plan.

After stage 7 the stages are synthesized into a single consolidated **Feature Review
Report** with one overall approval status.

---

## Bug Investigation Workflow

> **Skills used:** [graphify](skills/graphify.md) (optional — locate the code),
> [clean-code-guard](skills/clean-code-guard.md) (review the fix — required),
> [test-guard](skills/test-guard.md) (regression test — required),
> [tdd](skills/tdd.md) (optional, reproduce-as-failing-test first). Command: [devops-investigation](commands/devops-investigation.md) when the bug is operational.

A bug is reproduced, located, root-caused, fixed by the **owning** specialist, gated by the
code-reviewer-agent's verdict, and locked in with a regression test. The fix is never
applied by the reviewer — the code-reviewer-agent is review-only and routes the fix to the
agent that owns that domain.

```mermaid
flowchart TD
    REPRO[Reproduce the bug<br/>confirm symptom + scope] --> LOC[Locate the code<br/>optionally graphify to map blast radius]
    LOC --> ROOT[Root-cause<br/>symptom vs cause]
    ROOT --> FIX[Fix via owning specialist<br/>odoo / flutter / devops / db / ai]
    FIX --> CR{code-reviewer-agent<br/>verdict}
    CR -->|Rejected / Approved With Changes| FIX
    CR -->|Approved| REG[Regression test<br/>code-reviewer-agent + test-guard]
    REG --> DONE([Fixed + guarded])
```

1. **Reproduce** — establish the symptom, the conditions, and the scope/blast radius.
2. **Locate** — find the responsible code path; optionally use **graphify** to build a
   knowledge graph and trace what the area connects to before touching it (see
   [Graphify workflow](#graphify-workflow)).
3. **Root-cause** — distinguish symptom from root cause and name the specific failure.
4. **Fix via the owning specialist** — `odoo-architect-agent`, `flutter-lead-agent`,
   `database-architect-agent`, or `ai-architect-agent`; any **production-mutating** step is
   executed by the `devops-agent` with a verified backup and rollback.
5. **Code-reviewer verdict** — `code-reviewer-agent` renders **Approved / Approved With
   Changes / Rejected**; anything short of Approved loops back to the specialist.
6. **Regression test** — `code-reviewer-agent` + the **test-guard** skill ensure a test
   covers the bug so it cannot silently return.

---

## Architecture Review Workflow

> **Skills used:** primarily agent-driven (no required skill). Optional:
> [graphify](skills/graphify.md) (map the current system before reviewing),
> [prototype](skills/prototype.md) (sanity-check a risky design),
> [to-issues](skills/to-issues.md) (turn the decision into work). Command: [architecture-review](commands/architecture-review.md).

A proposed design or significant change is reviewed before it is built. The **cto-agent
leads as decision authority**, with the **security-architect-agent**,
**database-architect-agent**, and **devops-agent** supplying specialist findings, and stack
specialists pulled in only when their domain is touched. This is the
[architecture-review](commands/architecture-review.md) command. It **decides and delegates
— it never implements**; production-mutating execution is handed to the devops-agent with a
backup and rollback.

```mermaid
sequenceDiagram
    participant CTO as cto-agent (lead)
    participant SEC as security-architect-agent
    participant DB as database-architect-agent
    participant OPS as devops-agent
    participant SPEC as conditional specialist (odoo/flutter/ai)

    CTO->>CTO: Frame the review (problem, decision sought, scope)
    CTO->>SEC: Security / threat model / tenant isolation
    CTO->>DB: Data model, capacity, backup/DR
    CTO->>OPS: Ops complexity, deploy impact, cloud cost
    CTO->>SPEC: Domain pass (only if in scope)
    SEC-->>CTO: findings
    DB-->>CTO: findings
    OPS-->>CTO: findings
    SPEC-->>CTO: findings
    CTO->>CTO: Rank risk, estimate cost, list alternatives
    CTO->>CTO: ADR draft + risk matrix
    CTO-->>CTO: Verdict: Approved / Approved With Conditions / Rejected
```

1. **Frame the review** (`cto-agent`) — restate the business problem, the decision sought,
   and the scope; identify which dimensions and conditional specialists apply.
2. **Inspect before advising** — each agent reads code/config/manifests read-only and
   grounds every claim in evidence; live facts (pricing, CVEs, version/EOL) are verified
   via WebSearch/WebFetch.
3. **CTO-led dimension review** — correctness/fit, multi-tenant safety, security
   (delegated deep pass to `security-architect-agent`), scalability, operational complexity
   (`devops-agent`), cost (`devops-agent` for cloud spend + `cto-agent` for unit economics),
   lock-in, DR, data model (`database-architect-agent`), white-label impact, and deployment
   impact.
4. **Conditional specialist passes** — `odoo-architect-agent`, `flutter-lead-agent`, and/or
   `ai-architect-agent` when in scope, returning findings to the cto-agent.
5. **Rank risk** — every finding scored Critical/High/Medium/Low with cause, impact,
   likelihood, and mitigation.
6. **Decision & delegation** — the cto-agent drafts the **ADR**, builds the **risk matrix**,
   estimates cost, lists alternatives, and issues **Approved / Approved With Conditions /
   Rejected**, naming the specialist that owns each implementation step.

**Output:** an ADR draft plus a risk matrix (`ID | Risk | Dimension | Severity |
Likelihood | Impact | Mitigation | Owner`), a verified cost estimate, alternatives
considered, and the explicit verdict.

---

## Security Review Workflow

> **Skills used:** built-in `/security-review` command (required),
> [clean-code-guard](skills/clean-code-guard.md) (code-level issues). Secret scanning and
> multi-tenant isolation are performed *by* the `security-architect-agent` (no dedicated
> skill exists for them). Command: [security-audit](commands/security-audit.md).

A defensive security audit led by the **security-architect-agent**. The agent is
**advisory and defensive only** — it threat-models, rates findings, and **delegates the
fixes to the owning agents**; it does not run production-mutating commands itself. This is
the [security-audit](commands/security-audit.md) command, run together with the built-in
`/security-review` command for a pending-changes pass.

```mermaid
flowchart TD
    SCOPE[security-architect-agent<br/>define scope + authorization] --> SURFACE[Map attack surface<br/>read-only]
    SURFACE --> STRIDE[STRIDE threat model]
    STRIDE --> REVIEW[/security-review over pending changes/]
    REVIEW --> AREAS[Always-evaluate areas:<br/>authN/Z, tenant isolation, secrets, API, deps, infra, backup, logging]
    AREAS --> COND[Conditional passes:<br/>odoo / flutter / ai]
    COND --> RATE[Verify + rate<br/>Critical..Info, Verified/Unverified]
    RATE --> PLAN[Mitigation plan P1->P3<br/>delegate to owning executor]
    PLAN --> DELEG{Fix owner}
    DELEG -->|infra| OPS[devops-agent executes<br/>backup + rollback]
    DELEG -->|data| DB[database-architect-agent plans<br/>devops-agent executes]
    PLAN --> VERDICT([Approved / Approved With Conditions / Rejected])
```

1. **Define scope & authorization** (`security-architect-agent`) — if active checks are not
   authorized, stay **passive (read-only)**.
2. **Map the attack surface** — entry points, trust boundaries, data flows, identities and
   privileges (read-only).
3. **Threat model (STRIDE)** — Spoofing, Tampering, Repudiation, Information disclosure,
   Denial of service, Elevation of privilege.
4. **Pending-changes pass** — run the built-in **`/security-review`** over the branch and
   fold its findings in.
5. **Review always-evaluate areas** — authentication, authorization, tenant isolation
   (a missing tenant filter on any path is **Critical**), secrets (**report location only,
   never the value**), API exposure, dependency CVEs (verified via research), infrastructure
   (`devops-agent`), backup (`devops-agent` + `database-architect-agent`), and sensitive-data
   logging (`code-reviewer-agent` + clean-code-guard).
6. **Conditional passes** — `odoo-architect-agent`, `flutter-lead-agent`, `ai-architect-agent`.
7. **Verify & rate** — each finding Critical/High/Medium/Low/Info and Verified/Unverified.
8. **Mitigation plan & delegation** — fixes routed to the **devops-agent** (infra) and
   **database-architect-agent** (data) with backup + rollback; the security-architect-agent
   verifies the fix closes the risk.
9. **Verdict** — **Approved / Approved With Conditions / Rejected**.

---

## Production Incident Workflow

> **Skills used:** primarily runbook/command-driven (no required skill).
> Optional [graphify](skills/graphify.md) to map infra-as-code. The post-incident write-up
> uses the [incident template](../wiki/templates/incident-template.md). Command: [devops-investigation](commands/devops-investigation.md).

A live incident is handled by the **devops-agent as incident commander**, following a fixed
order that puts read-only diagnostics first and never mutates state without understanding
the blast radius. This is the [devops-investigation](commands/devops-investigation.md)
command. Other agents are pulled in only when warranted: **security-architect-agent** if it
is or may be a breach, **database-architect-agent** if it is DB-related, **cto-agent** for
major/irreversible decisions.

```mermaid
flowchart TD
    EVID[1. Collect evidence<br/>read-only diagnostics first] --> DIAG[2. Diagnose<br/>hypothesis + confidence, symptom vs cause]
    DIAG --> MIT[3. Immediate mitigation<br/>smallest safe action, scoped to one tenant]
    MIT --> FIX[4. Permanent fix<br/>backup first + rollback for every change]
    FIX --> POST[5. Post-incident summary<br/>timeline, root cause, follow-ups]

    EVID -.security-related.-> SEC[security-architect-agent<br/>preserve evidence + rotation]
    DIAG -.DB-related.-> DB[database-architect-agent<br/>read plans/locks/stats]
    FIX -.major decision.-> CTO[cto-agent<br/>one-way doors / spend]
```

1. **Collect evidence (read-only)** — establish what broke, since when, and the blast
   radius; gather host health, logs, OOM/kill signals, and recent changes. If it looks
   security-related, bring in the `security-architect-agent` to advise on evidence
   preservation **before** anything is touched; if DB-related, bring in the
   `database-architect-agent` to read plans/locks/stats read-only.
2. **Diagnose** — form a hypothesis with a confidence level; distinguish symptom from root
   cause; if mutating is the next step and confidence is low, gather more evidence instead.
3. **Immediate mitigation** — the smallest safe action that restores service, classified
   **Safe fix** or **Risky fix** (risky requires explicit confirmation) and scoped to a
   single tenant/database wherever possible.
4. **Permanent fix** — the durable fix with verification and a **Rollback** for every
   change; take and verify a backup/snapshot before any risky mutation. DB changes are
   planned by the `database-architect-agent` and executed by the `devops-agent`; major or
   irreversible calls escalate to the `cto-agent`.
5. **Post-incident summary** — timeline, root cause, and follow-ups (monitoring gaps,
   alerts, runbook updates). Any secret seen in output is treated as compromised and flagged
   for rotation.

Every command the devops-agent emits is tier-labeled — **🔍 Investigation (read-only) / ✅
Safe fix / ⚠️ Risky fix (requires confirmation) / ↩️ Rollback** — and marked as running
locally or on the server.

---

## Integration workflows

Three optional plugins layer around the agents above. They structure and persist the work;
they do not replace the specialist agents.

### Graphify workflow

Turn a folder of code/docs into a persistent, queryable knowledge graph, explore it, and
feed it to the agents as context. Useful for onboarding, architecture discovery, and
mapping the blast radius of a change before the Bug Investigation or Architecture Review
workflows.

```mermaid
flowchart LR
    BUILD[Build graph<br/>graphify .] --> EXPLORE[Query / explore<br/>hubs, bridges, surprising links] --> FEED[Feed context<br/>graph.json / Obsidian / wiki export]
```

See [plugins/graphify.md](plugins/graphify.md).

### Obsidian Wiki workflow

Capture decisions (ADRs), runbooks, module docs, incidents, and business context as plain
Markdown in an Obsidian vault — the project's durable, human- and AI-readable memory that
lives in version control and is readable by Claude Code, Codex, and Cursor as project
context.

```mermaid
flowchart LR
    CAPTURE[Capture<br/>decisions / runbooks / modules] --> STORE[Store as Markdown<br/>wiki/ vault] --> RECALL[AI-readable memory<br/>reused as context]
```

See [plugins/obsidian-wiki.md](plugins/obsidian-wiki.md).

### Compound Engineering workflow

A workflow/plugin layer of `ce-*` commands that sits *around* the toolkit's agents to
structure work and compound learnings. It composes with — it does not replace — the
specialist agents and commands.

```mermaid
flowchart LR
    BRAIN[/ce-brainstorm/] --> PLAN[/ce-plan/] --> WORK[/ce-work/] --> REVIEW[/ce-code-review/] --> COMPOUND[/ce-compound/]
```

See [plugins/compound-engineering.md](plugins/compound-engineering.md).

---

<a id="combined-integration-workflow"></a>

## Combined integration workflow

The plugins and agents combine into one loop: understand the codebase with **Graphify**,
store what you learn in the **Obsidian Wiki**, plan with **Compound Engineering**, implement
and review with the **specialist agents**, and gate the code with **clean-code-guard**.

```mermaid
flowchart TD
    G[1. Graphify<br/>understand the codebase] --> W[2. Obsidian Wiki<br/>store project knowledge]
    W --> CE[3. Compound Engineering<br/>ce-brainstorm -> ce-plan]
    CE --> IMPL[4. Specialist agents<br/>odoo / flutter / devops / db / ai<br/>implement + review]
    IMPL --> CCG[5. clean-code-guard<br/>code review gate]
    CCG --> BACK[Compound learnings back<br/>ce-compound -> Obsidian Wiki]
    BACK -.feeds next cycle.-> G
```

1. **Graphify** — build and explore a knowledge graph to understand the codebase and map
   the area you are about to change ([plugins/graphify.md](plugins/graphify.md)).
2. **Obsidian Wiki** — store the project knowledge (decisions, runbooks, modules) as
   durable AI-readable memory ([plugins/obsidian-wiki.md](plugins/obsidian-wiki.md)).
3. **Compound Engineering** — shape the work with `ce-brainstorm` and `ce-plan` (optionally
   with the `product-manager-agent` and `cto-agent`)
   ([plugins/compound-engineering.md](plugins/compound-engineering.md)).
4. **Specialist agents** — hand implementation and review to the toolkit's owning agents
   (`odoo-architect-agent`, `flutter-lead-agent`, `devops-agent`, `database-architect-agent`,
   `ai-architect-agent`) via the relevant [command](COMMANDS.md).
5. **clean-code-guard** — gate the production code during the code-review stage
   (`code-reviewer-agent` + `clean-code-guard`), then `ce-compound` the learnings back into
   the Obsidian Wiki for the next cycle.

---

[Documentation Index](README.md) · [Agents](AGENTS.md) · [Commands](COMMANDS.md) · [Plugins](PLUGINS.md) · [Installation](INSTALLATION.md)
