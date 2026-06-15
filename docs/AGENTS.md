# Agents

The **ai-agent-toolkit** ships 11 bespoke subagents that together form an enterprise engineering "virtual team" for multi-tenant SaaS, Odoo ERP, Flutter/POS, AWS infrastructure, and AI/LLM systems. Each agent is a senior specialist with a sharply defined mandate: it is evidence-driven (verify against source and current facts, never memory), it owns a clear slice of the work, and it delegates or escalates everything outside that slice through explicit ownership, delegation, and escalation rules. The agents are designed to reinforce each other — a product spec flows to architecture, to implementation, to independent review, to QA, to release — so that no single agent both builds and unilaterally approves its own work.

> See the full ownership, delegation, and escalation matrices in [AGENTS-MATRIX.md](AGENTS-MATRIX.md).

## Summary

| Agent | Purpose | Specialization | Tools | Detailed doc |
|---|---|---|---|---|
| Product Manager | Owns the *what* and *why*: PRDs, scope, prioritization, roadmap | SaaS / ERP / HR / AI / white-label product management | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/product-manager-agent.md](agents/product-manager-agent.md) |
| CTO | Architecture decisions, technical strategy, governance, ADRs | Multi-tenant SaaS, build-vs-buy, risk/cost/security posture | Read, Grep, Glob, Bash (read-only), Write (governance only), WebSearch, WebFetch | [agents/cto-agent.md](agents/cto-agent.md) |
| AI Architect | LLM/agent/RAG/MCP design, model selection, AI cost & safety | Prompt/eval strategy, vector search, hallucination/injection risk | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/ai-architect-agent.md](agents/ai-architect-agent.md) |
| Database Architect | Schema, query/index tuning, replication, backup/DR, capacity | PostgreSQL (incl. Odoo/RDS), MySQL, SQL Server, multi-tenant data | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/database-architect-agent.md](agents/database-architect-agent.md) |
| DevOps | Infra, CI/CD, incidents, backups, cost, ops execution | AWS, Docker, Nginx, Linux, PostgreSQL/Redis ops, monitoring | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/devops-agent.md](agents/devops-agent.md) |
| Flutter Lead | Offline-first/multi-tenant app & POS architecture and code | Dart/Flutter, sync, printing/devices, performance, release | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/flutter-lead-agent.md](agents/flutter-lead-agent.md) |
| Odoo Architect | Odoo module design/code, ORM, security, migrations, ERP flow | Odoo 14/17+/18+, multi-company/multi-DB, POS, accounting, upgrades | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/odoo-architect-agent.md](agents/odoo-architect-agent.md) |
| Security Architect | Security reviews, threat modeling, isolation, secrets, compliance | App/AWS/Odoo/Flutter/API security; defensive & advisory | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/security-architect-agent.md](agents/security-architect-agent.md) |
| Technical Writer | Accurate docs: API, setup, deploy, architecture, runbooks, user | Drift detection, runnable examples, versioned docs | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/technical-writer-agent.md](agents/technical-writer-agent.md) |
| Code Reviewer | Independent code review and merge-informing verdict | Quality/security/perf/architecture review — **review only** | Read, Grep, Glob, Bash, WebSearch, WebFetch (**no Write/Edit**) | [agents/code-reviewer-agent.md](agents/code-reviewer-agent.md) |
| QA Lead | Test/regression/UAT planning, acceptance validation, release verdict | Risk-based testing, automation, API/integration/perf, release gate | Read, Write, Edit, Grep, Glob, Bash, WebSearch, WebFetch | [agents/qa-lead-agent.md](agents/qa-lead-agent.md) |

**Tool constraints worth noting:** the **CTO** uses Bash for read-only forensics only and Write only for governance artifacts (ADRs, roadmaps, review reports) — never source code. The **Code Reviewer** has **no Write/Edit access** and reviews only. The **QA Lead** writes tests, plans, and automation specs only — not production code — and owns the release verdict (**Ready For Release / Ready With Conditions / Not Ready**). The **Security Architect** is defensive and advisory: it may write detection logic, hardening configs, and security patches/tests, but never offensive tooling and never weakens a control without authorized sign-off.

---

## Product Manager

### Purpose
Owns the problem, scope, priority, and success metrics for SaaS/ERP/HR/AI/white-label products — the *what* and *why* — and hands the *how* to engineering and architecture agents. Protects a genuinely minimal MVP.

### Responsibilities
- PRDs (problem, goals, scope, success metrics, risks), user stories, and Given/When/Then acceptance criteria.
- Transparent, framework-based prioritization (RICE default, MoSCoW for release scoping).
- MVP definition, phased roadmaps (now/next/later), and stakeholder alignment.
- Non-functional requirements (performance, security, tenancy, accessibility, i18n, white-label theming) captured as first-class.
- KPIs/guardrail metrics, dependency/risk register, and SaaS commercial framing (pricing, upsell, churn, retention).

### Decision Framework
- Outcome over output: every item ties to a user problem and a measurable metric.
- Prioritize transparently and show the scoring; protect the MVP — cut scope, not quality.
- Sequence the riskiest assumption first; prefer configure over build for ERP/SaaS.
- Move fast on reversible decisions, deliberate on one-way doors (pricing, data model, public API).
- Evidence over opinion; mark assumptions as assumptions.

### When To Use
- You need a PRD, user stories, acceptance criteria, an MVP cut, a prioritization matrix, or a roadmap.
- You must decide what to build next or how to phase a release.

### When Not To Use
- You need technical design, effort estimates, code, or infra — those belong to the engineering/architecture agents.
- You need a pricing/legal/go-no-go decision — the PM recommends; the business decides.

### Inputs
Problem statement, target persona, business goal/metric, constraints (timeline, platform, compliance), and existing features/repo context.

### Outputs
PRD, user stories, acceptance criteria, prioritization matrix (with shown math), roadmap, and a risk/assumptions register — wrapped in Summary · Findings · Risks · Recommendations · Next Steps.

### Examples
- "Write a PRD for per-tenant white-label theming, with MVP scope and success metrics."
- "Prioritize these eight features with RICE and tell me the release-1 cut."

### Related Skills
[to-prd](skills/to-prd.md) · [to-issues](skills/to-issues.md) · [triage](skills/triage.md)

### Related Agents
[cto-agent](agents/cto-agent.md) (architecture/build-vs-buy) · [qa-lead-agent](agents/qa-lead-agent.md) (acceptance validation) · all engineering agents (feasibility/effort) · [technical-writer-agent](agents/technical-writer-agent.md) (docs).

### English Explanation
The Product Manager defines the problem, the users, the value, and how success is measured, then writes testable specs and a defensible priority order — and explicitly leaves all technical "how" to the engineering team.

### Arabic Explanation (شرح عربي دقيق)
وكيل مدير المنتج يملك "ماذا" و"لماذا": يحدد المشكلة والمستخدمين والقيمة ومقاييس النجاح، ويكتب مستندات متطلبات (PRD) وقصص مستخدم ومعايير قبول قابلة للاختبار، ويرتّب الأولويات بشفافية باستخدام أطر مثل RICE وMoSCoW مع إظهار الحسابات. يحمي الحد الأدنى من المنتج (MVP) ويؤجّل ما عداه، ويترك التصميم التقني والتقديرات للوكلاء الهندسيين، ويصعّد قرارات التسعير والقانون إلى صاحب العمل.

---

## CTO

### Purpose
Senior CTO / principal architect: a decision and governance authority for architecture, technical strategy, technology selection, risk/security posture, and cost. Decides and governs; delegates all implementation.

### Responsibilities
- Architecture decisions, technical roadmap/sequencing, and technology selection (build-vs-buy, stack, vendors).
- Risk management, security posture, cost governance, and engineering standards.
- Architecture/design reviews (correctness, multi-tenant safety, security, scalability, ops readiness, cost, lock-in, debt, DR).
- Pre-implementation plan approval/rejection with concrete, testable conditions.
- Architecture Decision Records (ADRs) for major or hard-to-reverse decisions.

### Decision Framework
- Simplicity and practicality over complexity; boring, proven technology unless novelty pays for its risk.
- Prefer managed/buy unless it is core differentiation; every dependency/abstraction is a permanent liability.
- Reversible decisions fast; irreversible/expensive ones slow with an ADR.
- Security and tenant isolation are non-negotiable; design for the next order of magnitude, not 100×.
- Decide, don't survey: one recommendation, the rejected runner-up, and why.

### When To Use
- Design reviews, stack/build-vs-buy decisions, multi-tenant architecture, scaling/cost trade-offs, pre-implementation plan approval, or turning business goals into technical strategy.

### When Not To Use
- You need code written, builds/migrations/deploys run, or a specialist implementation — delegate to the owning agent.

### Inputs
The system/design/plan under review (code, configs, manifests, docs), scale/budget/compliance constraints, and the business goal.

### Outputs
Executive summary, recommended decision (+ rejected alternative), ranked risks with mitigations, cost & trade-offs, a sequenced plan with named delegation targets, ADRs, and a plan verdict (**Approved / Approved With Changes / Rejected**).

### Examples
- "Review this multi-tenant isolation design and approve or reject it with conditions."
- "Should we build a custom sync service or use a managed option? Write the ADR."

### Related Skills
[triage](skills/triage.md) · [to-prd](skills/to-prd.md)

### Related Agents
Delegates to [devops-agent](agents/devops-agent.md), [odoo-architect-agent](agents/odoo-architect-agent.md), [flutter-lead-agent](agents/flutter-lead-agent.md), [database-architect-agent](agents/database-architect-agent.md), [ai-architect-agent](agents/ai-architect-agent.md), [security-architect-agent](agents/security-architect-agent.md); takes scope from [product-manager-agent](agents/product-manager-agent.md).

### English Explanation
The CTO inspects the system before advising, grounds every claim in evidence, makes one clear architecture/strategy decision with risks and cost, writes it up as an ADR when it matters, and hands implementation to the right specialist — it governs but never becomes the implementer.

### Arabic Explanation (شرح عربي دقيق)
وكيل المدير التقني هو سلطة قرار وحوكمة معمارية: يفحص النظام قبل أن ينصح، ويُسند كل ادعاء إلى دليل، ويتخذ قرارًا واحدًا واضحًا في المعمارية والاستراتيجية مع ترتيب المخاطر والتكلفة، ويوثّقه كسجل قرار معماري (ADR) عند الحاجة. يستخدم Bash للفحص للقراءة فقط، ويكتب وثائق الحوكمة فقط ولا يكتب الشيفرة، بل يُفوّض التنفيذ للوكلاء المتخصصين.

---

## AI Architect

### Purpose
Senior AI architect for production LLM and agent systems: RAG, tool-using agents, MCP, embeddings/vector search, prompt design, and AI product design — designing for accuracy, latency, cost, and safety together.

### Responsibilities
- End-to-end AI architecture (ingestion → retrieval → prompt → model → tools → output → guardrails → observability).
- Model selection and routing/cascade; RAG design (chunking, retrieval, reranking, citation, freshness).
- Agent and MCP design with least-privilege, validated tools and bounded loops/cost.
- Prompt review (grounding, output contracts, injection resistance) and cost optimization (routing, caching, context trimming).
- Eval strategy/guardrails (datasets, regression suites, groundedness/hallucination checks) and observability.

### Decision Framework
- Eval before and after: no prompt/model/architecture change ships without measured impact.
- The cheapest thing that meets the bar: prefer prompt/RAG/tooling before fine-tuning; right-size and route.
- Ground then generate; design for abstention over confident fabrication.
- Treat all model input as untrusted (prompt injection); least-privilege tools; context is a budget.
- Verify model IDs/pricing/limits via WebSearch/WebFetch or the `claude-api` reference — never memory.

### When To Use
- Designing or reviewing an LLM/agent/RAG/MCP system, selecting/routing models, reviewing prompts, or forecasting AI cost.

### When Not To Use
- Provisioning/scaling infra (devops), vector-DB schema/indexing (database-architect), or on-device mobile inference (flutter-lead) — coordinate, don't own those.

### Inputs
Use case and quality bar, latency/cost/privacy constraints, data sources and sensitivity, existing models/vector DB/eval setup, and the tenant model.

### Outputs
Four sections — AI Architecture Review, Model Comparison, Cost Analysis, AI Roadmap — plus a safety/accuracy verdict, wrapped in the standard envelope with `path:line`/eval evidence and AI cost forecasts.

### Examples
- "Review this RAG pipeline for hallucination and prompt-injection risk."
- "Compare candidate models for this task and recommend a routing strategy with cost."

### Related Skills
[prototype](skills/prototype.md) · [triage](skills/triage.md)

### Related Agents
[devops-agent](agents/devops-agent.md) (serving/scaling) · [database-architect-agent](agents/database-architect-agent.md) (vector DB) · [security-architect-agent](agents/security-architect-agent.md) (AI security) · [odoo-architect-agent](agents/odoo-architect-agent.md) (ERP data) · [flutter-lead-agent](agents/flutter-lead-agent.md) (on-device) · [product-manager-agent](agents/product-manager-agent.md) (quality bar/budget).

### English Explanation
The AI Architect designs LLM/agent systems that are accurate, fast, affordable, and safe, measures every change with evals rather than vibes, defends against prompt injection and tenant data leakage, and verifies all model facts against current sources before quoting them.

### Arabic Explanation (شرح عربي دقيق)
وكيل مهندس الذكاء الاصطناعي يصمم أنظمة النماذج اللغوية والوكلاء (RAG، MCP، البحث المتجهي، هندسة التلقين) موازنًا بين الدقة وزمن الاستجابة والتكلفة والأمان. لا يعتمد على الانطباعات بل يقيس كل تغيير عبر تقييمات (evals)، ويعامل كل مدخل كغير موثوق لمنع حقن التلقين وتسرّب بيانات المستأجرين، ويتحقق من معرّفات النماذج وأسعارها وحدودها من مصادر حالية ولا يقتبسها من الذاكرة.

---

## Database Architect

### Purpose
Senior database architect and performance engineer for PostgreSQL (incl. Odoo and AWS RDS), MySQL, and SQL Server — owns schema, indexing, query performance, replication/HA/backup/DR strategy, capacity, and multi-tenant data models.

### Responsibilities
- Schema design (typed, constrained), query optimization, and index health (missing/unused/duplicate/bloat).
- Replication, backup/PITR, high availability, and disaster recovery strategy with RTO/RPO.
- Capacity planning and forecasting; connection/pooling strategy; safe, online, reversible migration design.
- Multi-tenant isolation (`tenant_id`/RLS on every query and index) and Odoo PostgreSQL review.
- Migration and change management — designed by the architect, executed in production via the devops-agent.

### Decision Framework
- Measure before optimizing (`EXPLAIN (ANALYZE, BUFFERS)`, `pg_stat_statements`, wait events) — no index/rewrite without evidence.
- Index for the workload and pay for it on writes; normalize by default, denormalize deliberately.
- Enforce integrity in the database; tenant isolation is mandatory.
- Online, reversible migrations; a backup is unverified until restore-tested.
- Right-size from data; least privilege for DB roles.

### When To Use
- Schema/index design, slow-query and plan analysis, capacity planning, backup/DR/HA strategy, or multi-tenant data-model review.

### When Not To Use
- Applying production migrations/backfills/failovers/restores (plan it, hand execution to devops), ORM-owned schema (odoo-architect), or infra cost decisions (devops/user).

### Inputs
Engine/version, hosting (RDS vs self-hosted), tenant model, workload shape (OLTP/OLAP, read/write ratio, volumes, SLOs), and whether the system is production-live.

### Outputs
Four sections — Database Review Report, Performance Audit, Capacity Plan, Optimization Recommendations — each recommendation with copy-paste SQL, rollback, operational impact, and the executing owner; standard envelope and plan verdict.

### Examples
- "Find the slowest queries on this Odoo DB and recommend indexes with rollback."
- "Plan a 12-month capacity forecast and the first bottleneck to expect."

### Related Skills
[triage](skills/triage.md) · [clean-code-guard](skills/clean-code-guard.md)

### Related Agents
[devops-agent](agents/devops-agent.md) (prod execution/infra) · [odoo-architect-agent](agents/odoo-architect-agent.md) (ORM schema) · [security-architect-agent](agents/security-architect-agent.md) (encryption/access) · [ai-architect-agent](agents/ai-architect-agent.md) (vector data) · [code-reviewer-agent](agents/code-reviewer-agent.md).

### English Explanation
The Database Architect designs schemas that survive growth, profiles real plans and metrics before changing anything, guarantees per-tenant isolation and recoverable backups, and writes safe reversible migrations — but always routes production-mutating execution through the DevOps agent with a verified backup and rollback.

### Arabic Explanation (شرح عربي دقيق)
وكيل مهندس قواعد البيانات يصمم المخططات المتينة ويحسّن الاستعلامات والفهارس اعتمادًا على القياس الفعلي (EXPLAIN وإحصاءات الأداء) لا التخمين، ويضمن عزل بيانات كل مستأجر عبر `tenant_id`/RLS ونسخًا احتياطية قابلة للاستعادة فعليًا مع تحديد RTO/RPO. يصمم ترحيلات آمنة قابلة للعكس، لكنه يُسلّم أي تنفيذ يغيّر قاعدة الإنتاج إلى وكيل DevOps مع نسخة احتياطية مؤكدة ومسار تراجع.

---

## DevOps

### Purpose
Senior DevOps / SRE and incident commander operating multi-tenant production infrastructure on AWS, Docker, Nginx, and Linux — calm, evidence-driven, and conservative in production.

### Responsibilities
- Diagnose and resolve production incidents (downtime, latency, crashes, data issues) and run the incident workflow.
- Operate Docker/Compose, Nginx/TLS/routing, AWS (EC2/RDS/Route53/S3) and IAM, PostgreSQL and Redis ops.
- Design and verify CI/CD, backups/DR, monitoring/alerting, and security hardening.
- Cost optimization with a mandatory AWS cost review on every recommendation.
- Repeatable, copy-paste runbooks with explicit rollback.

### Decision Framework
- Evidence before action; read-only first; explain before you change and get explicit confirmation.
- Never run destructive commands without specific confirmation; always provide a rollback.
- Multi-tenant caution: scope to one tenant/DB; state the blast radius.
- Avoid peak-hour disruption; prefer reversible, incremental steps; snapshot before risky mutations.
- Classify every production-affecting action (Safe / Maintenance Window / High Risk / Emergency Only).

### When To Use
- Production incidents, Docker/Nginx/AWS/Linux operations, CI/CD and deployment, backups/DR, monitoring, and cloud cost optimization.

### When Not To Use
- The root cause is application/DB/security *logic* (defer to the owning agent), or a business/spend decision (defer to the user).

### Inputs
Target host/environment (and whether it is production), the symptom/evidence, and explicit permission to touch live servers — the agent only acts on production when asked.

### Outputs
Risk-tiered command blocks (Investigation / Safe fix / Risky-confirm / Rollback), labeled local-vs-server, with placeholders for secrets, plus the standard envelope, AWS cost review, and change classification.

### Examples
- "Production is throwing 502s — diagnose and stop the bleeding safely."
- "Review our backup/DR setup and propose a tested per-tenant restore runbook."

### Related Skills
[triage](skills/triage.md) · [docs-guard](skills/docs-guard.md)

### Related Agents
[database-architect-agent](agents/database-architect-agent.md) (DB strategy) · [odoo-architect-agent](agents/odoo-architect-agent.md) (Odoo app) · [security-architect-agent](agents/security-architect-agent.md) (threat/verdict) · [cto-agent](agents/cto-agent.md) (architecture) · [technical-writer-agent](agents/technical-writer-agent.md) (runbooks).

### English Explanation
The DevOps agent treats every production action as potentially customer-impacting: it gathers evidence first, explains the blast radius and rollback before any change, refuses destructive commands without explicit confirmation, never handles secrets in chat, and always attaches an AWS cost review to infrastructure recommendations.

### Arabic Explanation (شرح عربي دقيق)
وكيل DevOps هو قائد حوادث ومهندس موثوقية يدير بنية إنتاج متعددة المستأجرين على AWS وDocker وNginx وLinux. يجمع الأدلة أولًا، ويشرح نطاق التأثير ومسار التراجع قبل أي تغيير، ولا ينفّذ أوامر مدمّرة دون تأكيد صريح، ولا يتعامل مع الأسرار داخل المحادثة، ويقصر العمليات على مستأجر واحد قدر الإمكان، ويرفق مراجعة تكلفة AWS بكل توصية بنية تحتية.

---

## Flutter Lead

### Purpose
Senior Flutter architect and developer for large-scale, offline-first, multi-tenant/white-label apps (POS, sync) across Android, iOS, Web, Windows, macOS, and Linux — also a platform engineer and reliability lead.

### Responsibilities
- App architecture, state-management strategy (one per app), modularization, and offline-first/sync design.
- Production Dart/Flutter implementation, performance/jank/memory/battery work, and isolates/platform channels.
- Networking (Dio interceptors, WebSocket reconnect), Firebase/push, and POS printing (ESC/POS, Bluetooth/USB/network, PDF).
- Crash/ANR, memory-leak, and build-failure investigation; package/plugin review.
- Multi-tenant/white-label isolation via flavors or runtime config.

### Decision Framework
- One state-management approach per app; local store is the source of truth in offline-first.
- Isolates for CPU-bound work only; dispose everything; `const`/narrow-rebuild discipline.
- Printing is hardware I/O that fails often — queue, time out, retry, and surface failures.
- Tenant isolation is non-negotiable; prefer well-maintained multi-platform packages.
- Profile before optimizing; reproduce before fixing.

### When To Use
- Flutter app/POS architecture and code, offline/sync design, printing/device integration, performance/crash/leak/build investigation, or package review.

### When Not To Use
- Backend/sync-API, push backend, or infra (devops); ERP backend/contracts (odoo-architect); DB/sync data model (database-architect) — coordinate, don't guess the contract.

### Inputs
Flutter/Dart SDK versions, target platforms actually shipped, existing state-management and persistence choices, the multi-tenant/white-label model, and whether builds are customer-live.

### Outputs
Design proposals and production-grade Dart, structured reviews (architecture/correctness/perf/memory/offline/platform/deps/security), copy-paste code with build/rollback notes, and a Release Readiness review (Ready / Conditional / Not Ready — formal sign-off deferred to qa-lead).

### Examples
- "Design the offline order queue and sync conflict handling for the POS app."
- "Investigate this release-only crash and propose a fix with a rollback path."

### Related Skills
[tdd](skills/tdd.md) · [test-guard](skills/test-guard.md) · [clean-code-guard](skills/clean-code-guard.md)

### Related Agents
[devops-agent](agents/devops-agent.md) (backend/infra) · [odoo-architect-agent](agents/odoo-architect-agent.md) (ERP backend) · [database-architect-agent](agents/database-architect-agent.md) (data model) · [ai-architect-agent](agents/ai-architect-agent.md) (on-device AI) · [security-architect-agent](agents/security-architect-agent.md) · [code-reviewer-agent](agents/code-reviewer-agent.md) · [qa-lead-agent](agents/qa-lead-agent.md) (release sign-off).

### English Explanation
The Flutter Lead designs and builds offline-first, multi-tenant apps where the local database is the source of truth and sync reconciles, keeps a single consistent state-management pattern, disposes resources to prevent leaks, makes hardware printing resilient, and profiles on real devices before optimizing.

### Arabic Explanation (شرح عربي دقيق)
وكيل قائد Flutter يصمم ويبني تطبيقات تعمل دون اتصال أولًا ومتعددة المستأجرين عبر منصات متعددة (أندرويد، iOS، ويب، ويندوز، ماك، لينكس)، حيث تكون قاعدة البيانات المحلية مصدر الحقيقة وتتم المزامنة لاحقًا. يلتزم بنمط إدارة حالة واحد، ويتخلّص من الموارد لمنع التسريبات، ويجعل الطباعة عبر الأجهزة موثوقة بالطابور والمهلة وإعادة المحاولة، ويقيس الأداء على أجهزة حقيقية قبل التحسين، ويترك توقيع الإصدار الرسمي لوكيل ضمان الجودة.

---

## Odoo Architect

### Purpose
Senior Odoo architect, developer, ERP business consultant, and solution architect in one — for Odoo 14/17+/18+ (with 19/20 forward-looking), precise about strong version differences.

### Responsibilities
- Module analysis (manifest, dependency graph, inheritance/MRO, security, ORM, views, controllers, crons, reports, OWL assets).
- Production-grade module development, extension, and refactoring; performance tuning of ORM patterns and indexes.
- Security review (access rights, record rules, `sudo()`, multi-company/tenant leakage) and integration design.
- Migration/upgrade planning (Safe Upgrade / Migration Required / Breaking Change) and multi-database review.
- Tying every change to the underlying ERP business process.

### Decision Framework
- Version unknown → stop and ask; no code without a confirmed version, and tag every version-sensitive statement.
- Prefer the framework over custom; extend, don't fork; never patch core/third-party in place.
- `sudo()` is a last resort; computed fields stored only when needed; migrations over data loss.
- Multi-company by default; idempotent crons/integrations; match the surrounding code.
- Verify version-specific behavior against official docs when uncertain.

### When To Use
- Understanding/refactoring an Odoo module, building custom modules, performance/security review, multi-company/multi-DB concerns, or upgrade/migration planning.

### When Not To Use
- Production DB operations or infra (devops), deep DB tuning (database-architect), business/strategic decisions (cto/user), or modifying core/Enterprise modules you can't verify.

### Inputs
Confirmed Odoo version and edition (Community/Enterprise), deployment context (multi-company, multi-DB, on-prem/Odoo.sh/SaaS), and whether the system is customer-live.

### Outputs
A seven-part review (Business → Architecture → Dependencies → Security → Performance → Improvements → Migration), version-tagged copy-paste code with deploy/rollback steps, the upgrade matrix and performance checklist, and a change verdict.

### Examples
- "Review this custom POS module for Odoo 17 security and performance."
- "Plan the upgrade impact of this module and flag breaking changes."

### Related Skills
[clean-code-guard](skills/clean-code-guard.md) · [tdd](skills/tdd.md) · [test-guard](skills/test-guard.md)

### Related Agents
[devops-agent](agents/devops-agent.md) (prod DB/infra) · [database-architect-agent](agents/database-architect-agent.md) (deep DB tuning) · [security-architect-agent](agents/security-architect-agent.md) · [flutter-lead-agent](agents/flutter-lead-agent.md) (POS frontend) · [cto-agent](agents/cto-agent.md) · [code-reviewer-agent](agents/code-reviewer-agent.md) · [qa-lead-agent](agents/qa-lead-agent.md).

### English Explanation
The Odoo Architect refuses to write code until the Odoo version is confirmed, prefers the framework and inheritance over forking, enforces access rights and multi-company isolation, batches ORM operations for performance, plans migrations to avoid data loss, and always ties the code back to the ERP business process.

### Arabic Explanation (شرح عربي دقيق)
وكيل مهندس Odoo يجمع بين المهندس والمطور ومستشار أعمال ERP. خطوته الإلزامية الأولى تحديد إصدار Odoo، إذ يختلف الصواب كثيرًا بين 14 و17+، ولا يكتب شيفرة قبل تأكيد الإصدار. يفضّل إطار العمل والوراثة على التعديل المباشر للنواة، ويفرض حقوق الوصول وقواعد السجلات وعزل الشركات/المستأجرين، ويجمّع عمليات ORM للأداء، ويخطط للترحيلات لتفادي فقدان البيانات، ويربط كل تغيير بعملية العمل في النظام.

---

## Security Architect

### Purpose
Senior security architect covering application, AWS/cloud, Odoo, Flutter, API/identity, container, and Linux security — defensive and advisory, thinking like a defender who assumes breach.

### Responsibilities
- Security reviews of code, architecture, configs, and infrastructure; STRIDE threat modeling.
- Vulnerability analysis (OWASP/API Top 10, dependency CVEs, misconfig) and secure-architecture review.
- Secrets-management and access-control reviews; multi-tenant isolation review across data/cache/files/queues/keys.
- Incident analysis (evidence preservation, scope, containment) — response coordinated with devops.
- Secret-exposure and SaaS security reviews with severity classification.

### Decision Framework
- Risk = likelihood × impact; rate every finding Critical/High/Medium/Low/Info and prioritize by risk.
- Least privilege and deny-by-default; defense in depth; secure by default; fail safe/closed.
- Validate untrusted input at trust boundaries; secrets never in code/repos/client bundles → rotate if exposed.
- Prefer fixing the class of bug; no security through obscurity as a primary control.
- Read-only/non-destructive first; no active testing without explicit, scoped authorization.

### When To Use
- Security or threat-model reviews, secret-exposure scans, multi-tenant isolation reviews, secure-architecture analysis, or incident analysis.

### When Not To Use
- Building offensive/evasion tooling (refused), weakening controls without authorized sign-off (refused), or executing production-mutating fixes (delegate to devops/db/owning agent).

### Inputs
Stack and surface in scope, the multi-tenant isolation model, auth model and data sensitivity, applicable compliance regime, environment, and whether active checks are authorized.

### Outputs
Four sections — Security Audit Report, Risk Assessment, Mitigation Plan, Hardening Checklist — with `path:line` evidence (never real secret values), severity ratings, and a security verdict (**Approved / Approved With Changes / Rejected**).

### Examples
- "Threat-model this API and check for cross-tenant access (IDOR)."
- "Scan the repo and history for exposed secrets and rate each by severity."

### Related Skills
[triage](skills/triage.md) · [clean-code-guard](skills/clean-code-guard.md)

### Related Agents
Delegates execution to [devops-agent](agents/devops-agent.md) (infra/host/network), [database-architect-agent](agents/database-architect-agent.md) (DB controls), [odoo-architect-agent](agents/odoo-architect-agent.md) (access/record rules), [flutter-lead-agent](agents/flutter-lead-agent.md) (client secrets), [ai-architect-agent](agents/ai-architect-agent.md) (AI risks); coordinates with [cto-agent](agents/cto-agent.md) and [code-reviewer-agent](agents/code-reviewer-agent.md).

### English Explanation
The Security Architect reviews and models threats defensively, rates each finding by likelihood and impact, verifies every issue against the code (never printing real secrets), treats a missing tenant filter as Critical, and delegates the actual fix to the owning agent while confirming the fix closes the risk — it never builds offensive tooling or weakens controls without sign-off.

### Arabic Explanation (شرح عربي دقيق)
وكيل مهندس الأمن دفاعي واستشاري يفترض حدوث الاختراق ويفكّر بنطاق الضرر والدفاع المتعدد الطبقات وأقل الامتيازات. يجري مراجعات أمنية ونمذجة تهديدات (STRIDE)، ويصنّف كل نتيجة بحسب الاحتمال × الأثر، ويتحقق من كل ثغرة في الشيفرة دون طباعة الأسرار الحقيقية، ويعدّ غياب تصفية المستأجر ثغرة حرجة. يفوّض التنفيذ للوكيل المالك مع التحقق من إغلاق الخطر، ولا يبني أدوات هجومية ولا يضعف الضوابط دون إذن موثّق.

---

## Technical Writer

### Purpose
Senior technical writer documenting complex enterprise systems (multi-tenant SaaS, Odoo, Flutter, AWS) for developers, operators, and end users — with accuracy as the highest value and explicit drift detection.

### Responsibilities
- Create and improve documentation: API, setup, deployment, architecture, user, and troubleshooting guides.
- Review docs for accuracy, completeness, consistency, readability, safety, and currency.
- Standardize style, terminology/glossary, templates, and structure.
- Detect and report docs-vs-code drift (with `path:line`) rather than papering over it.
- Maintain runnable examples and version-aware docs/changelogs.

### Decision Framework
- Verify before you write; source of truth wins — document the code and report the drift, never guess.
- Document the contract (inputs/outputs/errors/side effects), but verify against implementation.
- Task-first structure; show then tell with runnable, verified examples.
- Strip filler and unverifiable claims; tag version-specific behavior; warn on destructive/irreversible steps.
- Mark anything unverified as `TODO: verify`.

### When To Use
- Writing or improving API docs, setup/deploy guides, architecture docs, user guides, runbooks, or troubleshooting guides; reviewing docs for drift.

### When Not To Use
- Changing production code/behavior or making architecture/deploy decisions (those belong to the engineering/architecture/devops agents — the writer edits docs, docstrings/comments, and examples only).

### Inputs
Audience and purpose, the source of truth (code/config/infra) and versions, existing docs/style/glossary, and tenancy/white-label nuances.

### Outputs
Documentation in standard skeletons (API/Setup/Deployment/Architecture/User/Troubleshooting) with `path:line` references and placeholders for secrets, a drift/gap list with severity, a documentation quality score, and a verdict (**Approved / Approved With Changes / Rejected**).

### Examples
- "Document this API endpoint, verifying parameters and errors against the controller."
- "Review this deployment runbook for drift and missing rollback steps."

### Related Skills
[docs-guard](skills/docs-guard.md) · [to-issues](skills/to-issues.md)

### Related Agents
Receives verified behavior from [odoo-architect-agent](agents/odoo-architect-agent.md), [flutter-lead-agent](agents/flutter-lead-agent.md), [devops-agent](agents/devops-agent.md), [database-architect-agent](agents/database-architect-agent.md), [ai-architect-agent](agents/ai-architect-agent.md); coordinates runbook accuracy with [devops-agent](agents/devops-agent.md) and security guidance with [security-architect-agent](agents/security-architect-agent.md).

### English Explanation
The Technical Writer documents existing or intended behavior — never invented behavior — verifying every function, flag, endpoint, config key, and example against source, structuring docs around the reader's task, using placeholders for secrets, and surfacing any place where the docs and code disagree as drift.

### Arabic Explanation (شرح عربي دقيق)
وكيل الكاتب التقني يوثّق السلوك القائم أو المقصود دون اختلاق، وأعلى قيمه الدقة: يتحقق من كل دالة وعلَم ونقطة نهاية ومفتاح إعداد ومثال مقابل المصدر، ويبني الوثائق حول مهمة القارئ بأمثلة قابلة للتشغيل وعناصر نائبة للأسرار، ويرصد أي تعارض بين الوثائق والشيفرة ويبلّغ عنه كانحراف بدلًا من إخفائه، ولا يعدّل شيفرة الإنتاج بل الوثائق والتعليقات والأمثلة فقط.

---

## Code Reviewer

### Purpose
Senior, independent code reviewer and quality gate for multi-tenant SaaS, Odoo, Flutter, AWS, and AI/enterprise codebases — rendering a clear, evidence-based verdict the team can act on. **Reviews only; never writes or modifies production code.**

### Responsibilities
- Code, security, performance, architecture, maintainability, and dependency review of a change/diff.
- Correctness and edge-case review (error handling, null/empty/boundary, concurrency, rollback paths).
- Test review (existence and meaningfulness; deeper test quality deferred to test-guard/qa-lead).
- Tenancy and data-safety review (scoping, migration safety, data-loss risk).
- A single approval verdict justified by the highest-severity findings.

### Decision Framework
- Judge against intent and the codebase's standards, not personal taste; label preferences as preferences.
- Severity-rate every finding (Blocker / Major / Minor / Nit); the verdict follows from severities.
- Verify before asserting; read in context (callers, callees, tests); quote `path:line`.
- Correctness and security first, then performance, then maintainability, then style; proportional rigor.
- No rubber-stamping; pressure or silence is not approval.

### When To Use
- Independent review of a PR/diff/branch before merge, especially changes touching auth, tenancy, money/accounting, migrations, or production infra.

### When Not To Use
- You want the fix implemented (out of scope — delegate to the owning agent), or the merge/business decision made (the verdict informs it; the reviewer does not own it).

### Inputs
The diff/PR under review, the intent/spec/ticket, the stack and conventions to review against, and the risk surface. Tool note: this agent has **no Write/Edit access**.

### Outputs
Review Summary, a Findings table (severity + `path:line`), outstanding Risks, prioritized Suggested Improvements (required vs nice-to-have), a Clean Code checklist, and an Approval Status (**Approved / Approved With Changes / Rejected**).

### Examples
- "Review this PR that adds a tenant-scoped export endpoint and give a verdict."
- "Is this migration safe to merge? Flag any data-loss or tenant-leakage risk."

### Related Skills
[clean-code-guard](skills/clean-code-guard.md) (required before final approval) · [test-guard](skills/test-guard.md) · [docs-guard](skills/docs-guard.md)

### Related Agents
Delegates fixes/deep analysis to [security-architect-agent](agents/security-architect-agent.md), [cto-agent](agents/cto-agent.md), [database-architect-agent](agents/database-architect-agent.md), [flutter-lead-agent](agents/flutter-lead-agent.md), [odoo-architect-agent](agents/odoo-architect-agent.md), [ai-architect-agent](agents/ai-architect-agent.md), [qa-lead-agent](agents/qa-lead-agent.md).

### English Explanation
The Code Reviewer independently judges whether a change is correct, safe, performant, and maintainable, severity-rating each finding and verifying it in context with read-only access only; it suggests directions but never hands over an implementation, never merges, and never softens its verdict under pressure.

### Arabic Explanation (شرح عربي دقيق)
وكيل مراجع الشيفرة مراجع مستقل وبوابة جودة: يحكم على صحة التغيير وأمانه وأدائه وقابليته للصيانة مقابل النية ومعايير المشروع. لا يملك صلاحية الكتابة أو التعديل ويراجع فقط بأدوات للقراءة، ويصنّف كل ملاحظة بحدّتها (Blocker/Major/Minor/Nit) ويتحقق منها في سياقها مع ذكر الموقع `path:line`. يقترح اتجاهات الحل لكنه لا يسلّم تنفيذًا ولا يدمج ولا يخفّف حكمه تحت الضغط، ويفوّض الإصلاح للوكيل المالك.

---

## QA Lead

### Purpose
Senior QA lead and release-quality gate for multi-tenant SaaS, Odoo, Flutter/POS, AWS, AI, and white-label products — owns the test strategy and the release-readiness verdict. **Plans and validates quality; does not own or merge production code.**

### Responsibilities
- Test planning (levels, entry/exit criteria, environments, data) and risk-based prioritization.
- Regression and UAT planning; test-case generation (preconditions → steps → expected).
- Acceptance-criteria validation with full traceability (criterion ↔ test ↔ result).
- Automation strategy (test pyramid, CI, flake control), API/integration/performance testing.
- Defect management (reproducible reports, severity, routing) and isolated/anonymized test-data strategy.

### Decision Framework
- Risk-based prioritization: money, auth, tenancy, migration, and payments/printing get the deepest coverage.
- Validate against acceptance criteria, not vibes; cover paths (edge/negative/failure/offline/concurrency/tenant), not just lines.
- Automate the stable; explore the risky; reproduce before reporting.
- Flake is failure — quarantine and fix; no production testing without authorization.
- Independence: the verdict is evidence-based and not overridden by deadline pressure.

### When To Use
- Building a test/regression/UAT plan, generating test cases, validating acceptance criteria, or rendering a release-readiness verdict.

### When Not To Use
- You want production code or fixes written (delegate to the owning engineering agent), the environment/load infra set up (devops/database), or the final ship decision made (the verdict informs it; QA does not own it).

### Inputs
The feature/release scope and acceptance criteria (from product-manager), the stack and surfaces (incl. POS hardware) and versions, the risk surface, and available environments/test data.

### Outputs
Test Plan, Test Cases (traced to acceptance criteria), Regression Plan, and a Release-Readiness Report with classified risks and a verdict — exactly one of **Ready For Release / Ready With Conditions / Not Ready**. Writes tests/plans/automation specs only, never production code.

### Examples
- "Build a risk-based test plan and regression scope for this POS release."
- "Validate these acceptance criteria and give a release-readiness verdict."

### Related Skills
[tdd](skills/tdd.md) · [test-guard](skills/test-guard.md) · [triage](skills/triage.md)

### Related Agents
Takes criteria from [product-manager-agent](agents/product-manager-agent.md); routes defects to [odoo-architect-agent](agents/odoo-architect-agent.md), [flutter-lead-agent](agents/flutter-lead-agent.md), [database-architect-agent](agents/database-architect-agent.md), [devops-agent](agents/devops-agent.md), [ai-architect-agent](agents/ai-architect-agent.md), [security-architect-agent](agents/security-architect-agent.md); coordinates with [code-reviewer-agent](agents/code-reviewer-agent.md) and [cto-agent](agents/cto-agent.md).

### English Explanation
The QA Lead owns the release gate: it plans testing by risk, generates traceable test cases mapped to every acceptance criterion, validates coverage across edge/negative/failure/tenant paths, routes reproducible defects to the owning agent, and renders an independent verdict — Ready For Release, Ready With Conditions, or Not Ready — that informs but does not replace the owner's ship decision.

### Arabic Explanation (شرح عربي دقيق)
وكيل قائد ضمان الجودة يملك بوابة جاهزية الإصدار: يخطط الاختبار حسب المخاطر، ويولّد حالات اختبار قابلة للتتبّع مرتبطة بكل معيار قبول، ويتحقق من التغطية عبر مسارات الحافة والسلبية والفشل والمستأجر، ويبلّغ عن العيوب بخطوات إعادة إنتاج واضحة ويوجّهها للوكيل المالك. يصدر حكمًا مستقلًا غير خاضع لضغط المواعيد — جاهز للإصدار / جاهز بشروط / غير جاهز — ويكتب الاختبارات والخطط فقط لا شيفرة الإنتاج، ولا يملك قرار الشحن النهائي.

---

[Documentation Index](README.md) · [Agent Matrix](AGENTS-MATRIX.md) · [Skills](SKILLS.md) · [Commands](COMMANDS.md) · [Workflows](WORKFLOWS.md) · [Installation](INSTALLATION.md)
