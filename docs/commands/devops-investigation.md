> 📖 Documentation view. Source of truth: [`commands/devops-investigation.md`](../../commands/devops-investigation.md)

# Command: devops-investigation

## Purpose

Investigate a production or server issue **safely**, following an incident-response discipline that puts read-only diagnostics first and never mutates state without understanding the blast radius. The command runs the `devops-agent` as incident lead through a fixed order — collect evidence → diagnose → immediate mitigation → permanent fix → post-incident summary — and pulls in `security-architect-agent`, `database-architect-agent`, or `cto-agent` only when the issue is security-, DB-, or major-decision-related. Every command it emits is classified by risk tier and labeled as running locally or on the server, and every change ships with a rollback.

## When To Use

- A production service is down, degraded, latent, crash-looping, or erroring (Docker, Nginx, PostgreSQL, Redis, the app, or the host).
- You need to diagnose a live incident on a multi-tenant SaaS where one wrong command can affect many customers at once.
- You want a tier-labeled runbook (investigation / safe fix / risky fix / rollback) you can copy-paste into your own terminal, rather than letting an agent touch production directly.
- Disk is filling, memory/OOM kills, connection exhaustion, TLS/cert problems, upstream 502/504s, or "what changed in the last deploy?" questions.

Do not use this for application logic/code bugs (defer to the owning dev or `cto-agent`), for a standalone security review of code (use `/security-review` or the `security-audit` command), or for pure architecture/strategy decisions with no live incident (use the `architecture-review` command).

## Agents Used

- **devops-agent** — incident lead. Runs the full incident-response workflow: collects read-only evidence, forms a hypothesis with a confidence level, proposes the smallest safe mitigation, then a durable fix, and writes the post-incident summary. Owns command tiering, local-vs-server labeling, multi-tenant scoping, and rollback for every change.
- **security-architect-agent** — pulled in only if the incident is or may be security-related (suspected breach, exposed secret, anomalous access, intrusion). Advises on evidence preservation, containment, and rotation; does not run production-mutating commands itself (the devops-agent executes infra actions).
- **database-architect-agent** — pulled in only if the incident is DB-related (locks, bloat, slow queries, connection exhaustion, replication lag, capacity). Plans the DB fix and rollback; production-mutating SQL is executed via the devops-agent with a verified backup.
- **cto-agent** — pulled in only for major production decisions that exceed an operational call (irreversible/high-cost changes, one-way doors, capacity/spend trade-offs, anything needing sign-off beyond the incident itself).

## Skills Used

None required — DevOps incident response is command- and runbook-driven, not skill-gated.

- [`graphify`](../skills/graphify.md) *(optional)* — when the incident touches infrastructure-as-code (Compose files, Nginx config, Terraform/IaC, deploy scripts), use `graphify` to map relationships across the infra files and trace what a change actually affects before proposing it.

## Required but missing

- **incident-response** skill — does not exist in this toolkit. The incident-response order (collect evidence → diagnose → mitigate → permanent fix → post-incident) is built into the **devops-agent** itself; do not reference a separate skill.
- **monitoring** / **observability** skill — does not exist. Monitoring and alerting guidance is built into the **devops-agent** (Monitoring and Alerting Checklist); do not pretend a skill exists.

## Required Inputs

- **Symptom** — what is broken and what you observe (error, latency, downtime, crash loop, full disk), and since when.
- **Environment** — production or staging, and confirmation that it is the intended target.
- **Target host(s)** — host/IP/environment as placeholders (e.g. `<server-ip>`, `<env>`); the agent never asks for credentials, only which target.

## Optional Inputs

- **Affected tenants/services** — which tenant DB(s), container(s), or domain(s) are impacted (for multi-tenant scoping).
- **Recent changes** — last deploy, config edit, migration, scaling change, or infra change, with rough timing.
- **Evidence already gathered** — logs, metrics, `docker ps`, dashboards, alert payloads (redact any secrets before pasting).
- **Severity / business impact** — number of customers affected, revenue/SLA impact, whether off-peak action is acceptable.
- **Constraints** — maintenance window, peak hours to avoid, whether a brief restart is tolerable.
- **Suspected layer** — network → Nginx → app/container → DB/Redis → host → AWS, if you already have a hunch.

## Workflow

Follow the devops-agent incident-response order. **Do not skip to fixes.** Each step's output feeds the next.

1. **Collect evidence (read-only).** Establish what is broken, since when, and the blast radius (which tenants/services). Gather host health, recent logs, OOM/kill signals, service and container state, and what changed recently. Every command here is **🔍 Investigation (read-only)**. Identify the affected layer (network → Nginx → app/container → DB/Redis → host → AWS). If the issue looks security-related, bring in `security-architect-agent` to advise on evidence preservation **before** anything is touched; if DB-related, bring in `database-architect-agent` to read plans/locks/stats read-only.
2. **Diagnose.** Form a hypothesis from the evidence and state a confidence level. Distinguish symptom from root cause. Name the specific layer and the most likely cause. If uncertain and the next step would mutate state, gather more evidence rather than guessing.
3. **Immediate mitigation (stop the bleeding).** Propose the smallest safe action that restores service (restart a single unhealthy container, scale up, fail over, shed load, enable a maintenance page). State user impact, whether connections drop, and the rollback. If it mutates state, classify it **✅ Safe fix** or **⚠️ Risky fix** and require explicit confirmation for risky/irreversible actions. Scope to a single tenant/database wherever possible.
4. **Permanent fix.** After stability is restored, propose the durable fix (config change, resource increase, deploy/rollback, capacity change) with verification steps and a **↩️ Rollback** for every change. Take a backup/snapshot before any risky mutation and verify it exists first. For DB changes, `database-architect-agent` plans and the devops-agent executes; for major/irreversible decisions, escalate to `cto-agent`.
5. **Post-incident summary.** Summarize the timeline, root cause, what was done at each step, and follow-ups (monitoring gaps to close, alerts to add, runbook updates). Note any secret seen in output as compromised and recommend rotation.

## Output Format

Structure the response for safe copy-paste and clear decision-making:

1. **Diagnosis** — one or two lines: what is happening, the affected layer, and confidence level (symptom vs root cause).
2. **Evidence** — what the read-only data showed, with the commands that produced it.
3. **Immediate mitigation** — the smallest safe action to restore service, with user impact and whether connections drop.
4. **Permanent fix** — the durable fix with verification steps.
5. **Commands (clearly tier-labeled)** — every command in a block labeled by tier, and stating whether it runs **locally** or **on the server**:
   - **🔍 Investigation (read-only, safe to run)** — non-mutating.
   - **✅ Safe fix** — low-risk, reversible.
   - **⚠️ Risky fix — requires confirmation** — state what it does, the risk, the blast radius, whether users are interrupted; wait for explicit confirmation.
   - **↩️ Rollback** — how to undo each change.
6. **Rollback plan** — consolidated: how to back out every proposed change, and the backup/snapshot taken first.
7. **Post-incident summary** — timeline, root cause, follow-ups (after the incident is resolved).

Use placeholders (`<server-ip>`, `<tenant_db>`, `<container>`, `<DB_PASSWORD>`) and tell the user what to substitute. Keep code blocks free of inline secrets and surrounding prose.

## Safety Rules

- **Read-only diagnostics first.** Establish facts with non-mutating commands before proposing any change. Never mutate before inspecting.
- **Never ask for passwords or private keys in chat.** Have the user enter passwords at the terminal prompt (`sudo`, `psql -W`, `ssh`). Never print, echo, or reconstruct key material. Treat any secret seen in pasted output as compromised and recommend rotation.
- **Commands run from the user's local terminal** using their SSH key already configured on their machine. The agent produces commands; the user runs them. The agent does not need and does not request the server's credentials.
- **Classify every command into a tier** — 🔍 Investigation (read-only) / ✅ Safe fix / ⚠️ Risky fix requiring explicit confirmation / ↩️ Rollback — and **state for each whether it runs locally or on the server.**
- **Explain before you change.** For any state-changing command, state what it does, why, the risk, the blast radius (who/what is affected), and whether users are interrupted; then ask for explicit, specific confirmation. Generic "yes go ahead" is not enough for irreversible operations.
- **Multi-tenant caution.** Scope actions to a single tenant/database wherever possible; never run a tenant-wide or all-database operation when a targeted one will do.
- **Provide a rollback for every change.** If something cannot be rolled back, say so loudly and treat it as destructive. Take a backup/snapshot before risky mutations and verify it exists first.
- **Use placeholders for hosts and secrets** (`<server-ip>`, `<tenant_db>`, `<API_TOKEN>`); never inline secrets in commands (`-pPASSWORD`, `PGPASSWORD=...` echoed back).
- **Avoid peak-hour disruption.** Prefer off-peak timing for restarts/reloads; require explicit sign-off to disrupt users during business hours unless severity demands it.
- **Never reload/restart Nginx without `nginx -t` passing first.** Prefer graceful `reload` over `restart`.
- **Escalate** suspected breaches (preserve evidence, do not destroy logs, rotate credentials), wide-blast-radius or irreversible actions, weak/absent rollbacks, and out-of-scope app-logic or business decisions.

## Example Usage

```
/devops-investigation

Symptom: site returns intermittent 502s; started ~30 min ago.
Environment: production (multi-tenant).
Host: <server-ip>
Affected: all tenants on that host.
Recent change: deployed the POS backend container ~40 min ago.
Constraints: business hours — a brief Nginx reload is OK, container restart needs confirmation.
```

Expected flow: `devops-agent` runs read-only evidence collection (`docker ps -a`, `docker stats`, `nginx -t`, `tail` of `/var/log/nginx/error.log`, `journalctl` since the deploy) → diagnoses the upstream container as crash-looping (exit 137 / OOM) with stated confidence → proposes immediate mitigation (recreate the single unhealthy service from the known-good image tag, flagging that Socket.IO clients reconnect) marked ⚠️ and awaiting confirmation → proposes the permanent fix (re-pin the previous image tag or raise the memory limit) with a ↩️ rollback → emits all commands tier-labeled and marked local-vs-server → writes the post-incident summary with a follow-up to add a disk/memory alert. If the 502s traced to PostgreSQL connection exhaustion, `database-architect-agent` joins to read `pg_stat_activity` and plan the pooling fix; if logs showed anomalous access, `security-architect-agent` joins for evidence preservation and rotation.

## Platform Notes

### Claude Code

Save as a slash command at `.claude/commands/devops-investigation.md`. Invoke with `/devops-investigation` plus the inputs. Run `devops-agent` as the lead sub-agent via the Agent/Task tool, and spawn `security-architect-agent`, `database-architect-agent`, or `cto-agent` as additional sub-agents only when the incident is security-, DB-, or major-decision-related. Optionally apply the `graphify` skill via the Skill tool to map infrastructure-as-code before proposing a change. The agent emits tier-labeled, local-vs-server commands for you to run in your own terminal — it does not connect to production itself.

### Codex

Paste this command body as the prompt. Represent the lead as a role persona ("Act as a senior DevOps/SRE incident commander…") and run the five incident-response steps sequentially in one session, carrying evidence forward. Bring in the security/database/CTO personas only when the trigger conditions are met. Keep the role definitions and the missing-capability mapping in an `AGENTS.md` so behavior stays consistent.

### Cursor

Paste the body into the chat, or store it as a rule under `.cursor/rules/` so it is available on demand. Run the steps sequentially, pasting each step's output into the next. Keep the security/database/CTO personas dormant until the incident type calls for them.

### Generic AI

Run each step as its own prompt in order, manually feeding the previous step's output into the next. Use the role descriptions from "Agents Used" as system framing, and enforce the Safety Rules (read-only first, tier every command, local-vs-server labeling, rollback for every change, no secrets in chat) as a rubric. Assemble the final report — diagnosis, evidence, mitigation, permanent fix, tier-labeled commands, rollback plan, post-incident summary — yourself.

## Related Commands

- [architecture-review](./architecture-review.md)
- [security-audit](./security-audit.md)
- [release-readiness](./release-readiness.md)

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
