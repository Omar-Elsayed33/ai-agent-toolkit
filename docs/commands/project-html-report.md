> 📖 Documentation view. Source of truth: [`commands/project-html-report.md`](../../commands/project-html-report.md)

# Command: project-html-report

## Purpose

Inspect a repository end-to-end and generate a professional, **self-contained HTML report**
that explains the project to a mixed audience (executives, engineers, new joiners, and
stakeholders). The report covers business purpose, architecture, tech stack, data and API
flow, database, security, deployment, risks, and a roadmap — grounded in what the repository
actually contains, with Mermaid diagrams and **both Arabic and English summary sections**.

The output is a single file at `docs/generated/project-report.html` that opens correctly in a
browser with no internet connection and no external CDN.

## When To Use

- You need a shareable, polished overview of a codebase for non-engineers or new team members.
- You are onboarding to an unfamiliar repository and want a structured, verified map of it.
- You want an architecture/business snapshot for a stakeholder review, audit, or handover.
- You need a bilingual (Arabic + English) executive summary of a technical project.

Do **not** use this to change production code, make architecture decisions, or ship docs to a
live docs site — this command produces a standalone report only.

## Agents Used

- **technical-writer-agent** — *lead*. Inspects the repo, verifies every claim against source,
  structures the report, writes the prose, builds the self-contained HTML, and runs the
  bilingual summaries. Owns accuracy and standardization; never invents behavior.
- **cto-agent** — architecture overview, tech-stack assessment, risks & recommendations,
  and roadmap framing (decision/governance lens; read-only inspection).
- **product-manager-agent** — business purpose, target users, and value framing for the
  overview and the executive summaries. (Also covers the business-analysis role — see
  *Required but missing*.)
- **security-architect-agent** — security summary (auth model, tenant isolation, secrets,
  exposure surface) and security-related risks.
- **database-architect-agent** — database summary (schema shape, data model, multi-tenant
  data strategy, backup/DR notes where evidence exists).
- **specialist agents as needed** — invoke the agent that matches the detected stack to
  ground the relevant section, e.g. `odoo-architect-agent` (Odoo modules), `flutter-lead-agent`
  (Flutter apps), `devops-agent` (deployment/CI/infra), `ai-architect-agent` (AI/LLM systems).
- **code-reviewer-agent** — optional, only if code quality is in scope for the risks section.

All agents operate **read-only** for this command. Implementation is never performed here.

## Skills Used

- [`docs-guard`](../skills/docs-guard.md) — review the generated report for accuracy and docs-vs-code drift before it
  is considered final; verify every referenced module, endpoint, config key, and command
  against the source.
- [`graphify`](../skills/graphify.md) *(optional)* — build a codebase knowledge graph first to map modules, file
  relationships, and god nodes, then drive the inspection from that map. Recommended for
  large or unfamiliar repositories.
- [`clean-code-guard`](../skills/clean-code-guard.md) *(optional)* — only if code quality is reviewed as part of the risks &
  recommendations section.

## Required but missing

- **business-analyst-agent** — does not exist in this toolkit. Use **product-manager-agent**
  for business analysis, business purpose, and stakeholder value framing.
- **documentation-quality** skill — does not exist. Use **docs-guard** for the documentation
  accuracy review.
- **architecture-documentation** and **business-summary** skills — do not exist. Fold this
  work into **technical-writer-agent** (architecture write-up) and the product/cto agents
  (business summary), reviewed by **docs-guard**.

If any of these names is requested, substitute as above and do not pretend the missing name
exists.

## Required Inputs

- **Repository** — the project to inspect (the current repo by default). The command reads
  source, config, manifests, and existing docs.

## Optional Inputs

- **Audience emphasis** — executive, engineering, or mixed (default: mixed).
- **Output path** — defaults to `docs/generated/project-report.html`.
- **Build a codebase map first** — yes/no (run the `graphify` skill before inspection).
- **Include code-quality review** — yes/no (engages `clean-code-guard` / `code-reviewer-agent`).
- **Languages** — default Arabic **and** English summaries; either may be requested alone.
- **Sections to emphasize or skip** — e.g. skip deployment if the repo has no infra.
- **Project name override** — if the display name should differ from the repo folder name.

## Workflow

1. **Scope & inputs** — confirm the repository, output path, audience emphasis, language(s),
   and whether to build a codebase map or include a code-quality review.
2. **(Optional) Map the codebase** — run the **graphify** skill to produce a knowledge graph
   of modules and relationships; use it to guide what to read.
3. **Inventory the repo (technical-writer-agent, read-only)** — use Glob/Grep/Read to list
   languages, frameworks, entry points, manifests, config, routes/controllers, models/schema,
   infra/CI files, and existing docs. Record a **reviewed-files** list.
4. **Detect the stack & route specialists** — based on the inventory, engage the matching
   specialist agents (Odoo / Flutter / DevOps / AI / DB) plus cto, product-manager, and
   security agents to ground their sections. Run independent agent inspections in parallel.
5. **Gather verified findings** — each agent returns evidence-cited findings (file/line,
   command output, config keys). The lead captures exact names; anything unverifiable is
   marked `TODO: verify`, never invented.
6. **Detect "is this ai-agent-toolkit itself?"** — if the repo contains this toolkit's
   `agents/` and `commands/` (or `skills/`), include an **Agents & Skills usage** section
   describing the bundled agents and skills; otherwise omit it.
7. **Draft the report** — technical-writer-agent assembles all sections (see Output Format),
   builds Mermaid diagrams, the glossary, and the Arabic + English summaries.
8. **Render self-contained HTML** — produce one file with inlined CSS (and any JS), a table of
   contents, generation date, repository name, and the reviewed-files summary. No external CDN
   may be required to open it.
9. **Review with docs-guard** — verify every referenced module, endpoint, config key, command,
   and sample against source; fix drift or mark it. Optionally run clean-code-guard if code
   quality was reviewed.
10. **Write the file** — save to `docs/generated/project-report.html` (create the directory if
    needed) and report the path plus the reviewed-files summary.

## Output Format

A single self-contained `docs/generated/project-report.html` containing, in order:

- **Header** — project/repository name, generation date, and a one-line description.
- **Table of contents** — anchored links to every section.
- **Project overview** — what the project is, at a glance.
- **Business purpose** — problem, target users, and value (product/PM lens).
- **Architecture overview** — components and how they fit (cto lens) + a Mermaid diagram.
- **Tech stack** — languages, frameworks, key dependencies, versions where verifiable.
- **Main modules** — the principal modules/packages and their responsibilities.
- **Data flow** — how data moves through the system + a Mermaid diagram.
- **API flow** — key endpoints/contracts and request/response flow (if applicable).
- **Database summary** — data model, schema shape, multi-tenant strategy, backup/DR notes.
- **Security summary** — auth model, tenant isolation, secrets handling, exposure surface.
- **Deployment summary** — environments, build/CI, and deploy/rollback story (if evidence).
- **Agents & skills usage** — *only if the repo is ai-agent-toolkit itself.*
- **Risks & recommendations** — ranked risks with concrete mitigations.
- **Roadmap** — now / next / later, outcome-oriented.
- **Mermaid diagrams** — embedded; live-rendered if a bundled renderer is available, otherwise
  shown as fenced ```mermaid code blocks so they survive without external CDN.
- **Glossary** — one term per concept.
- **Arabic summary** (RTL) and **English summary** — executive-level recaps.
- **Footer** — reviewed-files summary and the generation date.

HTML requirements: self-contained (inlined styles/scripts, **no required external CDN**);
clean, modern, responsive layout; Arabic section rendered RTL.

## Safety Rules

- **Read-only inspection.** No agent edits production code, runs builds/migrations/deploys, or
  mutates the repo. Only the report file is written.
- **No invented behavior.** Every module, endpoint, config key, command, and version is
  verified against source; unverifiable items are marked `TODO: verify`, not asserted.
- **Report drift, don't paper over it.** Where code and existing docs disagree, the report
  surfaces the drift.
- **No secrets.** Never embed real tokens, passwords, hostnames, or keys; use placeholders
  (`<api-token>`, `<server-ip>`). Do not surface `.env` values.
- **Self-contained output only.** The HTML must open offline; no external CDN may be required.
- **Single output path.** Write only to the agreed output file; create `docs/generated/` if
  missing. Do not commit or push.
- **Escalate, don't guess.** Ambiguous behavior goes to the owning agent; security-sensitive
  claims are confirmed by the security-architect-agent.

## Example Usage

> "Use project-html-report to inspect the full repository and generate
> `docs/generated/project-report.html` in Arabic and English."

Other examples:

- "Run project-html-report on this repo, build a codebase map with graphify first, and
  include a code-quality review."
- "Generate an executive-emphasis project report; skip the deployment section since there's
  no infra yet."

## Platform Notes

### Claude Code

Install as a slash command at `.claude/commands/project-html-report.md`. Invoke specialist and
review agents via the **Agent/Task tool** (run independent inspections in parallel in one
message), with **technical-writer-agent** as the lead orchestrator. Optionally run the
**graphify** skill first to map the codebase, then **docs-guard** at the end to verify the
report against source. Write the result to `docs/generated/project-report.html`.

### Codex

Paste the body of this command as the prompt. Codex inspects the repository directly (read
files, list structure) and produces the self-contained HTML. Emulate each agent role as a
sequential step (writer → cto → product → security → database → specialists), then a final
docs-guard-style accuracy pass before writing the file.

### Cursor

Paste the body into the chat, or save it under `.cursor/rules/` to reuse it. Let Cursor read
the workspace to ground each section, then generate the HTML file. Walk the agent roles as
sequential review passes.

### Generic AI

Run each agent step sequentially: inventory the repo, then produce each section (overview,
business, architecture, stack, modules, data/API flow, database, security, deployment, risks,
roadmap), build the Mermaid diagrams and bilingual summaries, do a final accuracy check
against the source, and save the self-contained HTML to the output path.

## Related Commands

- [documentation-generation](documentation-generation.md)
- [architecture-review](architecture-review.md)
- [full-feature-review](full-feature-review.md)

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
