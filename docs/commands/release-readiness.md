> 📖 Documentation view. Source of truth: [`commands/release-readiness.md`](../../commands/release-readiness.md)

# Command: release-readiness

## Purpose

Decide whether a release is ready to ship. This command runs a structured, multi-agent go/no-go assessment across the dimensions that actually block a release — requirements completion, code quality, test coverage, security, deployment and rollback readiness, documentation, and known risks — and produces a single, defensible **FINAL STATUS**: Ready For Release, Ready With Conditions, or Not Ready.

It is a gate, not a build step. Every agent reviews and advises; none modifies production code, runs migrations, or deploys.

## When To Use

- Before cutting a release, tagging a version, or promoting a build to production — when you need an explicit, evidence-backed go/no-go decision.
- At the end of a sprint or release train, to confirm the candidate is shippable rather than assuming it is.
- When a release touches sensitive surfaces (auth, multi-tenant data, money/accounting, migrations, external APIs, infrastructure) and a single reviewer is not enough.
- When you need a documented blocker list, required-fix list, and rollback plan to support a release sign-off.

Do not use this for a single-file code review (use `/code-review`), a standalone security pass (use `/security-review`), or a pre-merge review of one feature (use `full-feature-review`). This command judges a whole release candidate.

## Agents Used

- **product-manager-agent** — verify requirements completion: are the committed user stories and acceptance criteria for this release actually met, is scope complete (or explicitly descoped), and are success/guardrail metrics instrumented.
- **code-reviewer-agent** — independent code review of the release diff for correctness, edge cases, security surface, performance, architecture fit, maintainability, dependencies, and tenancy/data-safety; severity-rated findings (Blocker/Major/Minor/Nit) with `path:line`, plus an approval status.
- **qa-lead-agent** — owns the QA/test-quality review and the **release-readiness verdict** (Ready For Release / Ready With Conditions / Not Ready): validates acceptance-criteria coverage, confirms tests meaningfully cover edge/failure paths, produces the regression checklist, and synthesizes coverage, open defects, and risk into the readiness verdict. Plans and validates quality and renders the readiness verdict; does not own production code or the ship decision.
- **security-architect-agent** — security review and lightweight threat model: authN/authZ, tenant isolation and cross-tenant leakage, secrets exposure, input validation/injection, encryption in transit/at rest, dependency/supply-chain CVEs, PII/data residency. Produces findings, risk ratings, and a mitigation plan.
- **devops-agent** — deployment readiness: CI/CD pipeline and deploy runbook, backup/snapshot taken before release, monitoring/alerting coverage, and an explicit, tested **rollback plan** with blast-radius and tenant-impact assessment.
- **cto-agent** — consolidate and rank known risks (Critical/High/Medium/Low) by severity × likelihood with mitigations, and make the governance call on whether residual risk is acceptable for release.

## Skills Used

- [`clean-code-guard`](../skills/clean-code-guard.md) — applied during the code-review stage to gate the release diff's production code against Clean Code / SOLID / DRY / KISS / YAGNI and LLM failure modes.
- [`test-guard`](../skills/test-guard.md) — applied during the QA/test stage to gate test code and confirm tests meaningfully cover edge and failure paths (not just the happy path), with no weak assertions or brittle, implementation-coupled tests.
- **/security-review** (built-in command) — the deeper, diff-focused security pass that complements the security-architect-agent's review.

## Required but missing

- **security-review** skill — does not exist as a skill. Use the built-in **/security-review** command and/or the **security-architect-agent**.
- **regression-checklist** skill — does not exist. The regression checklist is an **output** produced by the QA step (code-reviewer-agent + test-guard), not a skill. Do not reference it as a skill.
- **documentation** review — there is no dedicated documentation agent in this command's roster; documentation completeness is checked with the **docs-guard** skill, and the **technical-writer-agent** can be brought in if drafting or deep verification is required.

## Required Inputs

- **Release identifier** — the tag, version, branch, or build under assessment (e.g. `v2.4.0`, `release/2.4`).
- **Release diff / scope** — what changed in this release: `git diff <last-release-tag>...<release-candidate>` (or the merged PRs/commits), so reviewers judge a concrete change set rather than the whole codebase.
- **Committed scope** — the requirements, stories, or tickets this release is supposed to deliver, so requirements completion can be verified.

## Optional Inputs

- **PRD / spec / release notes** — feeds the requirements-completion check and gives reviewers intent.
- **Target environment & deploy method** — prod vs staging, deploy mechanism (CI/CD, manual runbook), and timing/maintenance window.
- **Existing rollback plan** — to validate rather than re-derive.
- **Affected tenants/brands** — for multi-tenant or white-label releases (blast radius).
- **Constraints** — hard deadline, compliance/data-residency, budget, team capacity.
- **Known open issues / waivers** — already-accepted risks the team has explicitly signed off on.

## Workflow

Run the seven steps in order. Each step receives the prior steps' outputs as context. Stop early and surface a **Not Ready** status if any step finds a Critical/Blocker issue with no acceptable mitigation.

1. **Requirements completion** (`product-manager-agent`) — confirm that the committed stories/acceptance criteria for this release are met (Given/When/Then satisfied across happy, edge, failure, and offline states), scope is complete or explicitly descoped, non-functional requirements (performance, security, tenancy, accessibility, i18n, white-label) are addressed, and success/guardrail metrics are instrumented. Output: requirements-completion summary + any unmet/descoped items.
2. **Code quality** (`code-reviewer-agent` + **clean-code-guard**) — independent review of the release diff: correctness/edge cases, security surface, performance, architecture fit, maintainability, dependencies, tenancy/data-safety. Severity-rate findings (Blocker/Major/Minor/Nit) with `path:line`. Output: review summary + findings + approval status.
3. **Tests & release-readiness verdict** (`qa-lead-agent` + **test-guard**; **tdd** if tests are written first) — validate acceptance-criteria coverage; confirm tests exist and are meaningful, and that they cover edge and failure paths (not only the happy path); flag weak assertions and brittle, implementation-coupled tests. Produce a **regression checklist** for areas the release impacts and render the **release-readiness verdict** (Ready For Release / Ready With Conditions / Not Ready). Output: test-quality findings + regression checklist + coverage gaps + release-readiness verdict.
4. **Security** (`security-architect-agent` + **/security-review**) — security review and lightweight threat model: authN/authZ, tenant isolation and cross-tenant leakage, secrets exposure, input validation/injection, encryption in transit/at rest, dependency/supply-chain CVEs (verified via research), PII/data residency. Run **/security-review** for the deeper diff pass. Output: security findings + risk ratings + mitigation plan (flag Critical at top).
5. **DevOps / deployment readiness** (`devops-agent`) — verify the deploy path: CI/CD pipeline / deploy runbook is sound, a backup or snapshot is taken before release, monitoring and alerting cover the change, and there is an explicit, **tested rollback plan** with blast-radius and tenant-impact assessment and a verification step. Output: deployment-readiness assessment + rollback plan + go/no-go from an ops standpoint.
6. **Documentation** (**docs-guard**; **technical-writer-agent** if drafting/deep verification is needed) — confirm release-affecting documentation is updated and accurate: API docs, runbooks, user guides, changelog/release notes, and config references. Verify documented behavior against source; catch docs-vs-code drift. Output: documentation completeness check + gaps to close.
7. **Known risks** (`cto-agent`) — consolidate findings from all prior steps and rank every residual risk Critical/High/Medium/Low by severity × likelihood, each with cause, impact, likelihood, and a concrete mitigation. Make the governance call on whether residual risk is acceptable for release. Output: ranked risk register + recommended FINAL STATUS.

After step 7, synthesize all steps into the release readiness report and a single **FINAL STATUS**.

## Output Format

A single consolidated **Release Readiness Report**:

1. **Summary** — release identifier, scope assessed, and a one-paragraph headline that leads with the FINAL STATUS and any Critical/Blocker.
2. **Requirements Completion** — from step 1 (met / unmet / descoped, non-functionals, metrics).
3. **Code Quality** — from step 2 (review summary + severity-rated findings with `path:line`).
4. **Tests** — from step 3 (test-quality findings, coverage of edge/failure paths, and the **regression checklist**).
5. **Security** — from step 4 (findings + risk ratings + mitigation plan; flag Critical at top).
6. **Deployment Readiness & Rollback Plan** — from step 5 (CI/CD, backups, monitoring, and the explicit, tested **rollback plan** with blast radius and verification).
7. **Documentation** — from step 6 (what's updated, what's missing).
8. **Blockers** — the must-resolve-before-release items (Critical/Blocker), each with location/owner and what closes it.
9. **Required Fixes** — non-blocking but required items (required Majors) before this release, separated from "nice to have."
10. **Risks** — consolidated, ranked Critical/High/Medium/Low, each with cause, impact, likelihood, and mitigation.
11. **FINAL STATUS** — exactly one, with justification:
    - **Ready For Release** — no Blockers and no unmitigated Critical/High risk; requirements met (or explicitly descoped), tests cover edge/failure paths, security clean, rollback plan in place, docs current.
    - **Ready With Conditions** — shippable only after the listed required fixes/conditions are met (or explicitly accepted by the owner); no Blockers, but specific conditions must be satisfied first. State each condition concretely and testably.
    - **Not Ready** — one or more Blockers, an unmitigated Critical/High risk, missing rollback plan, or unmet committed scope. State exactly what must change to move it forward.

## Safety Rules

- **Read-only assessment.** Every agent reviews and advises. Do not modify production code, run builds/migrations/deploys, apply fixes, or touch live servers. Implementation and execution belong to the owning specialist agents, gated by their own confirmation rules.
- **No deploy/rollback execution here.** The devops-agent produces and validates the rollback plan; it does not run it. Any production-mutating action requires the devops-agent's explicit-confirmation and backup-first protocol, separately.
- **Ground every claim in evidence** — cite `path:line`, command output, or a URL. Mark anything unverified as an open question, not a finding. Verify CVE/version/pricing/EOL facts via research, never from memory.
- **Never invent agents or skills.** If a referenced capability is missing, use the mapping in "Required but missing" — never pretend a missing name (e.g. a security-review or regression-checklist skill) exists.
- **Independence of the verdict.** Do not soften the FINAL STATUS under deadline or authorship pressure. A Blocker or an unmitigated Critical/High risk forces Not Ready; conditions that are not yet met force Ready With Conditions, not Ready For Release.
- **A rollback plan is mandatory.** No production release is Ready For Release without an explicit, tested rollback plan and a verified pre-release backup/snapshot.
- **Escalate one-way doors** (irreversible/high-cost decisions, legal/compliance/data-residency, budget overruns, unresolved Critical security/data-loss) to the human; do not silently decide.
- **Assess a concrete release.** Without a defined release identifier and diff/scope, do not guess — request them first.

## Example Usage

```
/release-readiness

Release: v2.4.0 (release/2.4)
Diff: git diff v2.3.0...release/2.4
Committed scope: tickets POS-412, POS-418, POS-431 (per-tenant CSV export + offline receipt fix)
Target: production, deploy via CI/CD, Saturday 02:00 maintenance window
Affected tenants: all POS tenants
Constraints: must not leak data across tenants; rollback must be one command
```

Expected flow: Product Manager verifies the three tickets' acceptance criteria are met → code-reviewer-agent + clean-code-guard review the release diff → qa-lead-agent + test-guard confirm edge/failure coverage, produce the regression checklist, and render the release-readiness verdict → security-architect-agent + /security-review check cross-tenant isolation, secrets, and CVEs → devops-agent validates the deploy runbook, pre-release snapshot, monitoring, and the one-command rollback plan → docs-guard confirms changelog/runbook/API docs are current → cto-agent ranks residual risks → consolidated report with blockers, required fixes, rollback plan, and a single FINAL STATUS.

## Platform Notes

### Claude Code

Save as a slash command at `.claude/commands/release-readiness.md`. Invoke with `/release-readiness` plus the inputs. Run each step as a sub-agent via the Agent/Task tool using the exact agent names (`product-manager-agent`, `code-reviewer-agent`, `qa-lead-agent`, `security-architect-agent`, `devops-agent`, `cto-agent`), feeding each step the prior outputs. Apply `clean-code-guard`, `test-guard`, and `docs-guard` via the Skill tool at the relevant steps, and run the built-in `/security-review` during the security step.

### Codex

Paste this command body as the prompt. Represent each agent as a role persona (e.g. "Act as a senior product manager…", "Act as an independent code reviewer…", "Act as a security architect…", "Act as a senior DevOps/SRE…", "Act as a CTO…") and run the seven steps sequentially in one session, carrying outputs forward. Capture the role definitions and the missing-capability mapping in an `AGENTS.md` so the personas stay consistent across runs.

### Cursor

Paste the body into the chat, or store it as a rule under `.cursor/rules/` so it is available on demand. Run the steps sequentially, pasting each step's output into the next. Use the skill checklists (clean-code-guard, test-guard, docs-guard) as review rubrics at their steps.

### Generic AI

Run each step as its own prompt in order, manually feeding the previous step's output into the next. Use the role descriptions from "Agents Used" as system framing for each step, apply the skill checklists (clean-code-guard, test-guard, docs-guard) as rubrics at their steps, and assemble the final consolidated report and FINAL STATUS yourself.

## Related Commands

- [full-feature-review](./full-feature-review.md)
- [code-review](./code-review.md)
- [security-audit](./security-audit.md)
- [devops-investigation](./devops-investigation.md)
- [architecture-review](./architecture-review.md)

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
