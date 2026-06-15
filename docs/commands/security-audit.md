> 📖 Documentation view. Source of truth: [`commands/security-audit.md`](../../commands/security-audit.md)

# Command: security-audit

## Purpose

Run a governed, defensive security audit of an application, service, or infrastructure surface and return a single, decision-ready verdict. The audit is led by the **security-architect-agent**, which threat-models the surface (STRIDE), reviews the always-evaluate areas (authentication, authorization, tenant isolation, secrets, API exposure, dependency risk, infrastructure, backup, and sensitive-data logging), rates every finding **Critical / High / Medium / Low / Info**, marks each **Verified** or **Unverified**, and pulls in **devops-agent**, **database-architect-agent**, **code-reviewer-agent**, and stack specialists where their domain is in scope.

It produces a security audit report, a risk matrix, a prioritized mitigation plan (P1→P3), a hardening checklist, and an explicit approval status: **Approved**, **Approved With Conditions**, or **Rejected** (blocking until criticals are mitigated).

This command is **advisory and defensive only**. It does not weaken controls, build offensive tooling, run intrusive/active scans without explicit authorization, or echo real secret values. Per the security-architect-agent's boundaries, it plans fixes and delegates production-mutating execution to the **devops-agent** (infra) and **database-architect-agent** (data) with a verified backup and rollback.

## When To Use

- Before shipping a feature, service, or release that touches auth, tenant data, payments, secrets, or a public API surface.
- For a periodic security review of an existing multi-tenant SaaS / Odoo / Flutter / AWS surface.
- When you need a STRIDE threat model plus a severity-rated finding list and a concrete mitigation plan.
- When you need a go/no-go security verdict gated on outstanding Critical/High findings.
- After a dependency bump or new third-party integration, to re-check CVE exposure and API surface.

Do **not** use it for: line-level correctness review of a diff (use [`code-review`](code-review.md) or the built-in `/code-review`), a pre-build design decision (use [`architecture-review`](architecture-review.md)), a live production incident (use [`devops-investigation`](devops-investigation.md)), or as authorization to run active/intrusive testing — that requires explicit, scoped sign-off.

## Agents Used

| Agent | Role in this audit |
|-------|--------------------|
| **security-architect-agent** | Audit lead and verdict authority. Defines scope/authorization, maps the attack surface, threat-models (STRIDE), rates and verifies findings, writes the report/risk matrix/mitigation plan/hardening checklist, and issues the approval status. Verdict is independent of delivery pressure. Does not execute production-mutating fixes. |
| **devops-agent** | Infrastructure, host, network, Docker, Nginx/TLS, AWS/IAM, and backup-mechanics review; executes infra-level remediation (with backup + rollback) when fixes are approved. Owns server access. |
| **database-architect-agent** | Data-layer controls: DB role least-privilege, at-rest encryption, multi-tenant data isolation (`tenant_id`/RLS on every path), and backup/restore readiness; plans DB-level fixes for devops-agent to execute. |
| **code-reviewer-agent** | Code-level security findings (input handling, injection, query construction, `sudo()`/privileged paths, sensitive-data logging) feeding the lead's review. |
| **odoo-architect-agent** *(conditional)* | Pulled in for Odoo access rights, `ir.rule` record rules, and `sudo()` usage when Odoo modules are in scope. |
| **flutter-lead-agent** *(conditional)* | Pulled in for Flutter client secret storage, transport, and secrets in client bundles when a Flutter app is in scope. |
| **ai-architect-agent** *(conditional)* | Pulled in for AI/LLM-specific risks (prompt injection, tool/data exfiltration) when AI components are in scope. |

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — review code-level issues found during the audit (insecure patterns, unsafe input handling, secret-prone code) before any fix is presented or merged.

This skill is advisory. The core of the command is security-architect-agent orchestration plus the built-in `/security-review` pass, not skill execution.

## Required but missing

- **`security-review` skill** — there is **no** `security-review` *skill* in this toolkit. Use the **built-in `/security-review` command** (Claude Code: complete a security review of pending changes) together with the **security-architect-agent**. Do not pretend a skill of that name exists.
- **`secret-scan` skill** — **does not exist.** Secret scanning is performed **by the security-architect-agent** using standard secret-scanning tools (e.g. `gitleaks`, `trufflehog`, `git log`/`grep` over history, image and `.env` inspection) — report **locations only**, never print real secret values, and recommend rotation for anything exposed. Reference the agent + the tools, not a skill.
- **`multi-tenant-saas` skill** — **does not exist.** Multi-tenant isolation review is performed **by the security-architect-agent** (cross-tenant reachability across DB, cache, files, queues, and shared keys), backed by **database-architect-agent** for the data layer. Reference the agents, not a skill.

## Required Inputs

1. **Scope** — what is under audit (repo paths, services, the API surface, the infra/hosts, or the specific change set). If auditing pending changes, say so — that routes the built-in `/security-review` pass.
2. **Environment** — production vs staging, and **whether any active/intrusive checks are authorized**. Absent explicit authorization, the audit stays passive (read-only) only.

## Optional Inputs

- **Multi-tenant model** — DB-per-tenant, schema-per-tenant, or shared-schema with `tenant_id` row-level isolation (the highest-risk area for this platform).
- **Auth model** — OAuth2/OIDC, JWT, session, IAM roles; MFA status; token lifecycle.
- **Data sensitivity / compliance regime** — PII/financial classification, GDPR, PCI-DSS (POS/payments), SOC 2, HIPAA, data-residency.
- **Stack & surface specifics** — Odoo modules, Flutter app targets, AWS account/services, Docker/Nginx hosts, engine/version numbers.
- **Known concerns** — a specific finding, dependency, endpoint, or incident that prompted the audit.
- **Recent changes** — new integrations, dependency bumps, or the diff under review.

Missing inputs are not blockers: the security-architect-agent detects what it can from the repo and states assumptions. Ask only 1–3 sharp questions when an unknown would actually change the verdict — most importantly, **authorization scope** before any active check.

## Workflow

1. **Define scope & authorization (security-architect-agent).** Restate the scope, environment, and whether active checks are permitted. **If not authorized, stay passive (read-only).** State assumptions for any missing optional input rather than blocking.

2. **Map the attack surface.** Enumerate entry points, trust boundaries, data flows, external integrations, and identities with their privileges (read-only). Identify which conditional specialists (odoo / flutter / ai) are in scope.

3. **Threat model (STRIDE).** For each asset and data flow, enumerate threats — **S**poofing, **T**ampering, **R**epudiation, **I**nformation disclosure, **D**enial of service, **E**levation of privilege — list existing controls, and record the gaps.

4. **Pending-changes pass (when in scope).** Run the built-in **`/security-review`** over the pending changes on the branch to catch vulnerabilities introduced by the diff, and fold its findings into the report.

5. **Review the always-evaluate areas (read-only first).** Ground every finding in `path:line` / config / command output:
   - **Authentication** — strength, MFA, session/token lifecycle and refresh, brute-force protection, password/secret policy.
   - **Authorization** — least privilege, horizontal/vertical access control, IDOR, Odoo `ir.rule`/access rights, IAM policy scope, `sudo()` usage (delegate Odoo specifics to odoo-architect-agent).
   - **Tenant isolation** — can tenant A reach tenant B's data via API, DB, cache, files, queues, or shared keys? A missing tenant filter on any data path is a **Critical** defect (database-architect-agent on the data layer).
   - **Secrets** — keys/passwords/tokens in code, git history, images, env, logs, or client bundles. **Report location only; never print the real value; treat any secret seen as compromised and recommend rotation.**
   - **API exposure** — over-broad responses, verbose errors, unauthenticated/under-scoped endpoints, SSRF, injection (OWASP API Top 10).
   - **Dependency risk** — outdated/vulnerable packages and CVEs; **verify current advisories via WebSearch/WebFetch**, never quote CVEs from memory.
   - **Infrastructure security** — Nginx/TLS, Docker (root, capabilities, mounts, baked-in secrets), firewall/security groups, AWS/IAM posture (devops-agent).
   - **Backup security** — encryption, access control, isolation from prod blast radius, ransomware resilience, and restore-tested recoverability (devops-agent + database-architect-agent).
   - **Sensitive-data logging** — PII/financial/secret values written to logs or verbose error output (code-reviewer-agent + clean-code-guard for code-level instances).

6. **Conditional specialist passes.** If in scope, run odoo-architect-agent (access rights, record rules, `sudo`), flutter-lead-agent (client secret storage/transport, secrets in bundles), and/or ai-architect-agent (prompt injection, tool/data exfiltration). Each returns findings to the lead.

7. **Verify, rate, and mark.** Confirm each suspected issue against the code/config — quote `path:line`. Rate every finding by **risk = likelihood × impact** as **Critical / High / Medium / Low / Info** (CVSS where applicable), and mark each **Verified** or **Unverified**. Do not assert a vulnerability without verifying it.

8. **Mitigation plan & delegation.** For each finding give a concrete remediation, effort, priority (**P1 = Critical/blocking → P3 = nice-to-have**), and the owning executor. Plans for production-mutating fixes are handed to the **devops-agent** (infra) / **database-architect-agent** (DB) with a verified backup and rollback — the security-architect-agent verifies the fix closes the risk but does not run prod-mutating commands itself.

9. **Verdict.** Issue **Approved**, **Approved With Conditions** (concrete, testable conditions), or **Rejected** (blocking until Critical findings are mitigated). Escalate to the human on suspected live compromise (preserve evidence, advise containment, recommend rotation, coordinate with devops-agent), any request to weaken a control or run offensive/intrusive tooling, or a compliance/legal obligation (breach notification, PCI/GDPR scope) — the audit advises, it does not make the legal call.

## Output Format

Deliver a single audit document with these sections:

1. **Security audit report** — scope, environment, date, and **authorization basis**; executive summary (overall posture + count by severity); findings table `ID | Title | Severity | Component | Status (Verified/Unverified)`; per finding: description, evidence (`path:line` / config), impact, exploitability, affected tenants/assets.
2. **STRIDE threat model** — per asset/flow: threats by STRIDE category, existing controls, and gaps.
3. **Risk matrix** — table: `ID | Finding | Category | Severity (Critical/High/Medium/Low/Info) | Likelihood | Impact | Status (Verified/Unverified) | Mitigation | Owner`.
4. **Mitigation plan (P1→P3)** — per finding: concrete remediation, effort, priority, owning executor, rollback/operational impact, and short-term containment vs permanent fix where relevant.
5. **Hardening checklist** — actionable, checkable items grouped by layer: Identity/Auth · App · API · Data/Tenant · Secrets · Cloud/AWS · Container/Host · Network/TLS · Backup · Monitoring/Logging.
6. **Approval status** — **Approved** / **Approved With Conditions** (list concrete, testable conditions) / **Rejected** (list the blocking Critical findings).
7. **Assumptions & open questions** — anything unverified, plus what would change the verdict.

Conventions: tag severity clearly; reference `path:line`; **never print actual secret values** (report location + recommend rotation); separate **Verified** from **Unverified**; verify CVEs/compliance/cloud defaults via research, not memory.

## Safety Rules

- **Defensive and advisory only.** No offensive tooling, malware, exfiltration, mass-targeting, or detection-evasion capabilities — ever.
- **No intrusive/active scanning without explicit, scoped authorization.** Absent sign-off, stay passive: read-only inspection only. Active testing requested without authorization → stop and require explicit, scoped sign-off.
- **Never weaken or disable a control** without explicit, authorized, documented sign-off.
- **Never echo real secrets.** Report secret **locations** only, treat any secret seen as compromised, and recommend rotation. No secrets in code, repos, images, logs, or client bundles.
- **Verify before asserting.** Confirm each finding against code/config and quote `path:line`; mark anything unconfirmed as **Unverified**. Verify CVEs, compliance facts, and cloud defaults via WebSearch/WebFetch — never from memory.
- **Tenant isolation is non-negotiable.** A missing tenant filter on any data path is a **Critical** defect.
- **Plan, then delegate execution.** The security-architect-agent does not run production-mutating fixes — hand infra fixes to the **devops-agent** and DB fixes to the **database-architect-agent**, each with a verified backup and rollback, then verify the fix closes the risk.
- **Security verdict is independent of deadlines.** An unmitigated Critical blocks approval; overriding it is the user's explicit, documented decision.
- **Escalate, don't silently proceed**, on suspected live breach (preserve evidence, advise containment, recommend rotation), requests to weaken controls or target third parties, or compliance/legal obligations.

## Example Usage

```
/security-audit

Scope: Audit the multi-tenant Odoo + PostgreSQL + Flutter POS platform — focus on the
public REST API (services/api/), tenant isolation, and secrets handling. Repo paths:
services/api/, infra/docker-compose.prod.yml, addons/.

Environment: Production config, but audit runs against the repo only. No active/intrusive
testing is authorized — passive (read-only) review only.

Multi-tenant model: shared-schema with tenant_id.
Auth: JWT + session; MFA not yet enabled.
Compliance: GDPR; PCI-DSS in scope for the POS payment path.
```

Expected result: security-architect-agent defines scope and confirms passive-only authorization; maps the surface and threat-models it (STRIDE); reviews auth (flags missing MFA), authorization, and tenant isolation (database-architect-agent verifies `tenant_id`/RLS on every query); scans for secrets (reports `path:line` locations, recommends rotation, prints no values); checks API exposure and dependency CVEs (verified via research); devops-agent reviews Docker/Nginx/IAM and backup security; odoo-architect-agent reviews `ir.rule`/access rights; flutter-lead-agent checks the POS client for secrets in the bundle. The lead rates and marks every finding, produces the report, STRIDE model, risk matrix, P1→P3 mitigation plan, and hardening checklist, and returns a verdict — likely **Approved With Conditions** (e.g. "enable MFA on admin auth; rotate the exposed API key found at `<path:line>`; add RLS as a tenant-isolation backstop before the next release").

## Platform Notes

### Claude Code

- Install as a slash command at `.claude/commands/security-audit.md`; invoke with `/security-audit`.
- The lead runs as the **security-architect-agent**; spawn **devops-agent**, **database-architect-agent**, **code-reviewer-agent**, and any in-scope specialist via the **Agent/Task tool**. Launch the independent specialist passes in a single message so they run concurrently, then have the lead synthesize the verdict.
- Use the built-in **`/security-review`** command for the pending-changes pass, and **`/code-review`** as the narrower line-level follow-up. Run **clean-code-guard** over code-level fixes before they are presented or merged.

### Codex

- Paste the command body into the prompt. Represent each agent as a **role persona** ("Act as the security architect / audit lead…", "Now act as the DevOps engineer reviewing infra…") and run the always-evaluate areas sequentially in one session.
- There is no built-in `/security-review` here — fold the pending-changes review into the security-architect persona's pass.
- Record durable agent roles and project conventions in **AGENTS.md** so the personas stay consistent across runs.

### Cursor

- Paste the body into the chat, or save it under **`.cursor/rules/`** so the audit structure is available on demand.
- Run each agent step as a separate prompt turn, feeding the previous step's findings forward; have the final turn produce the verdict, risk matrix, mitigation plan, and hardening checklist.

### Generic AI

- Run each agent step **sequentially**: scope & authorization (security lead) → surface map → STRIDE → always-evaluate areas (auth → authz → tenant isolation → secrets → API → dependencies → infra → backup → logging) → conditional specialists → rate/verify → mitigation plan → verdict. Carry the findings from each step into the next and finish with the consolidated report, STRIDE model, risk matrix, P1→P3 mitigation plan, hardening checklist, and approval status.

## Related Commands

- [`code-review`](code-review.md) — line-level correctness and quality review of a change set.
- [`architecture-review`](architecture-review.md) — pre-build design decision, including a plan-level security pass.
- [`devops-investigation`](devops-investigation.md) — operational diagnosis of a live system or incident.
- [`release-readiness`](release-readiness.md) — go/no-go gate before shipping a release.

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
