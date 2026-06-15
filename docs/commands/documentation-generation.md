> 📖 Documentation view. Source of truth: [`commands/documentation-generation.md`](../../commands/documentation-generation.md)

# Command: documentation-generation

## Purpose

Generate or update accurate, bilingual (Arabic + English) documentation for everything the
`ai-agent-toolkit` ships: agents, skills, commands, installers, plugin integrations, and
end-to-end workflows. The command is led by the **technical-writer-agent**, whose defining
discipline is **accuracy-first**: every documented agent name, skill, command flag, install
mode, file path, and code sample is verified against the actual repository files before it is
written. When prose and source disagree, the command **reports the drift** rather than papering
over it — it never invents behavior, options, or files that do not exist.

The deliverables are the toolkit's own documentation surface — primarily `README.md` and the
`docs/` tree — written so that a reader on any supported platform (Claude Code, Codex, Cursor,
or a generic AI) can understand what each agent and skill does, how to install the toolkit in
every supported mode, and how the optional plugin integrations work.

## When To Use

Use this command when you need to:

- Create the toolkit's top-level `README.md` or the `docs/` index from scratch.
- Document or refresh a per-agent page under `docs/agents/` after an agent's source changes.
- Add or update a per-skill page under `docs/skills/` (these pages do not exist yet — see
  **Required but missing**).
- Add or update a per-command page under `docs/commands/`.
- Write or refresh the installation guide covering all install targets and scopes.
- Document the plugin integrations (Graphify, Obsidian Wiki, Compound Engineering).
- Audit existing documentation for **docs-vs-code drift** and produce a correction list.

Do **not** use this command to change agent/skill/command behavior, to design architecture, or
to write marketing copy. It documents what exists; it does not decide what should exist.

## Agents Used

| Agent | Role in this command |
| --- | --- |
| `technical-writer-agent` | **Lead.** Owns all documentation content, structure, style, and drift detection. Verifies every claim against source, writes the bilingual output, and returns a drift/defect list. See [`agents/technical-writer-agent.md`](../../agents/technical-writer-agent.md). |
| `product-manager-agent` | Consulted for product intent, naming, scope, and audience of a feature when the source alone is ambiguous. Clarifies *what/why*, not *how*. See [`agents/product-manager-agent.md`](../../agents/product-manager-agent.md). |
| `cto-agent` | Consulted for technical-strategy framing, architecture summaries, and to confirm cross-cutting decisions before they are documented as fact. See [`agents/cto-agent.md`](../../agents/cto-agent.md). |
| Specialist agents (as needed) | The owning agent confirms intended behavior when the writer detects ambiguity or drift: `odoo-architect-agent`, `flutter-lead-agent`, `devops-agent`, `database-architect-agent`, `ai-architect-agent`, `security-architect-agent`, `code-reviewer-agent`. The writer requests verified behavior and documents only what is confirmed. |

The writer **owns** the docs; the other agents **supply verified facts**. The writer never
guesses behavior it cannot confirm from source or from the owning agent.

## Skills Used

| Skill | Role in this command |
| --- | --- |
| [`docs-guard`](../skills/docs-guard.md) | Quality gate. Reviews the generated or changed documentation before it ships, verifying every referenced agent, skill, command, flag, file path, and code sample against the source, and catching docs-vs-code drift. Run after the writer produces a draft and before the docs are presented or committed. |

`docs-guard` is the natural enforcement of the technical-writer-agent's accuracy-first
discipline: the agent verifies as it writes, and `docs-guard` independently re-verifies the
result.

## Required but missing

- **Per-skill documentation pages (`docs/skills/*.md`)** — the toolkit currently documents
  **agents** in depth (one page each under `docs/agents/`) and treats **skills** as a reference
  table. Individual skill pages do not exist yet. When this command is asked to "document the
  skills," it either (a) generates the skill reference table inside `docs/SKILLS.md`, or
  (b) creates the per-skill pages for the first time. State honestly in the output which of
  these was produced; do not link to `docs/skills/*.md` pages as if they already existed.
- **Skill `documentation-quality`** — not present in this toolkit. Use **`docs-guard`** for
  documentation review. Never reference `documentation-quality` as if it exists.
- **Index/reference files that may not exist yet** — at the time of writing, the repository
  contains `agents/`, `docs/agents/`, `install.sh`, `.env.example`, and `.gitignore`. Files
  such as `README.md`, `docs/README.md`, `docs/AGENTS.md`, `docs/SKILLS.md`, `docs/COMMANDS.md`,
  `docs/INSTALLATION.md`, `docs/WORKFLOWS.md`, and `docs/plugins/*.md` may need to be **created**
  by this command. Verify presence before linking; if a target is being created for the first
  time, say so rather than implying it already existed.

## Required Inputs

- **Documentation target** — which artifact(s) to produce or update. One or more of:
  `README.md`, `docs/README.md`, `docs/AGENTS.md`, `docs/SKILLS.md`, `docs/COMMANDS.md`,
  `docs/INSTALLATION.md`, `docs/WORKFLOWS.md`, `docs/plugins/*.md`, `docs/agents/*.md`,
  `docs/skills/*.md`.
- **Source of truth access** — the repository itself: the `agents/*.md` sources, the skill
  definitions, `install.sh`, and any command files under `commands/`. All claims are verified
  against these.

## Optional Inputs

- **Scope filter** — limit to a subset (e.g. "only the agent pages", "only installation").
- **Audience** — developer, operator, or end user; affects depth and tone.
- **Languages** — defaults to **Arabic AND English**; can be narrowed if explicitly requested.
- **Style anchor** — an existing page to match for structure, terminology, and tone.
- **Drift-only mode** — audit and report docs-vs-code mismatches without rewriting.
- **Integrations to cover** — which of Graphify, Obsidian Wiki, Compound Engineering to document.

## Workflow

1. **Establish context (writer).** Identify the documentation target, audience, and source of
   truth. Detect which of the target files already exist versus must be created. Confirm the
   default language requirement (Arabic + English).
2. **Inventory the actual repository (writer).** Use `Glob`/`Grep`/`Read` to enumerate the real
   artifacts: every file in `agents/`, every skill definition, `install.sh` (targets, scopes,
   integration flags), and any `commands/` files. Capture exact names, paths, flags, and
   defaults. **Do not work from memory** — read the files.
3. **Verify every claim (writer).** For each agent, record its exact `name`, `description`, and
   `tools` from its source frontmatter. For each skill, record its name and trigger/description.
   For the installer, record exact targets (`claude`, `codex`, `cursor`, `generic`), scopes
   (`--project` default, `--global`), and integration flags (`--with-graphify`,
   `--with-obsidian-wiki`, `--with-compound-eng`, `--with-all-integrations`). For plugins,
   confirm what each integration actually does from `install.sh`.
4. **Resolve ambiguity by escalation (writer → owning agent / PM / CTO).** Where source is
   unclear, ambiguous, or appears to drift, ask the owning specialist agent (or
   `product-manager-agent` for intent, `cto-agent` for strategy) for the verified behavior.
   Never document a guess; mark anything unconfirmed `TODO: verify`.
5. **Draft the documentation (writer).** Produce the target file(s) with both an **English**
   and an **Arabic** section. Explain **every** agent and **every** skill. Explain **all**
   install modes (global/project across Claude/Codex/Cursor/generic). Explain the **plugin
   integrations** (Graphify, Obsidian Wiki, Compound Engineering). **Link all referenced
   files** with relative Markdown links and verify each link target exists.
6. **Self-review against the source (writer).** Re-check every name, flag, path, and sample.
   Strip filler and unverifiable claims. Confirm the Arabic and English sections agree.
7. **Run the quality gate (`docs-guard`).** Independently verify the draft against source and
   catch any remaining drift. Address every blocking finding.
8. **Report drift and gaps (writer).** Deliver the docs plus an explicit list of any
   docs-vs-code mismatches, missing targets that had to be created, and items marked
   `TODO: verify`.

## Output Format

The command produces or updates one or more of the following, each with parallel **English**
and **Arabic** content and relative links to every referenced file:

- **`README.md`** — toolkit overview, what it ships, quick start, links into `docs/`.
- **`docs/README.md`** — documentation index linking every doc page.
- **`docs/AGENTS.md`** — agent reference: one row/section per agent with purpose and a link to
  its `docs/agents/*.md` page.
- **`docs/SKILLS.md`** — skill reference table (skills are documented as a reference table; see
  **Required but missing** regarding per-skill pages).
- **`docs/COMMANDS.md`** — command reference linking each `docs/commands/*.md` page.
- **`docs/INSTALLATION.md`** — install guide covering every target and scope and the integration
  flags.
- **`docs/WORKFLOWS.md`** — end-to-end workflows that chain agents, skills, and commands.
- **`docs/plugins/*.md`** — one page per integration (Graphify, Obsidian Wiki, Compound
  Engineering).
- **`docs/agents/*.md`** — per-agent deep-dive pages.
- **`docs/skills/*.md`** — per-skill pages (created only when explicitly requested; otherwise
  skills live in `docs/SKILLS.md`).

Every deliverable ends with a **drift & assumptions report**: confirmed-against-source items,
any `TODO: verify` items, files created versus updated, and any docs-vs-code mismatch with its
`path:line`.

## Safety Rules

- **Use actual repository files.** Never document an agent, skill, command, flag, path, or
  integration that you have not read in the source. No invented behavior, options, or files.
- **Report drift; do not hide it.** When code and docs disagree, document the code and surface
  the mismatch with a precise location. Do not "fix" docs to match a guess.
- **Do not pretend missing names exist.** Per-skill pages and several index files may not exist
  yet — say so. Use `docs-guard` (never `documentation-quality`). Use the exact agent and skill
  names listed in this command.
- **Bilingual parity.** Arabic and English sections must describe the same verified facts; do
  not let one drift from the other.
- **No secrets in examples.** Use placeholders (`<api-token>`, `<server-ip>`); never copy real
  secrets from `.env`-style files into docs.
- **Stay in lane.** This command edits documentation files only. It does not change agent/skill
  behavior, architecture, or installer logic.
- **Verify every link.** Each relative link must resolve to a file that exists; flag any that
  do not.

## Example Usage

```text
documentation-generation: Create README.md and the full docs/ tree for ai-agent-toolkit.
Document all 10 agents and all skills, every install mode (Claude/Codex/Cursor/generic,
global and project), and the Graphify / Obsidian Wiki / Compound Engineering integrations.
Bilingual: English and Arabic. Verify everything against the repo and report any drift.
```

Expected behavior: the technical-writer-agent inventories `agents/`, the skill definitions, and
`install.sh`; verifies each name, flag, and path; drafts the bilingual docs with relative links;
runs `docs-guard`; and returns the files plus a drift report noting that per-skill pages were
created for the first time (or that skills were documented in `docs/SKILLS.md`).

```text
documentation-generation --drift-only: Audit docs/agents/*.md against agents/*.md and list
every mismatch (wrong tool list, renamed field, stale description) with path:line. Do not rewrite.
```

## Platform Notes

### Claude Code

Install as a slash command at `.claude/commands/documentation-generation.md` (project) or the
global equivalent. Invoke it, and the lead **technical-writer-agent** runs via the Agent/Task
tool, delegating verification questions to specialist agents and `product-manager-agent` /
`cto-agent` as needed. Run the `docs-guard` skill as the quality gate before presenting output.

### Codex

Paste the body of this command file in as the prompt. Codex acts as the technical-writer-agent:
work through the **Workflow** steps in order, read the actual repo files for every claim, and
produce the bilingual output. Apply the **Safety Rules** and `docs-guard`-style review manually,
since sub-agent delegation is not automatic.

### Cursor

Paste the body into the chat, or save it under `.cursor/rules/` so it is available as reusable
project guidance. Use Cursor's file reading to verify every name, flag, and path against the
repository before writing, and produce the Arabic + English sections together.

### Generic AI

Run each **Workflow** step sequentially as a single operator: establish context, inventory the
repo, verify every claim against source, escalate ambiguity, draft bilingual docs with relative
links, self-review, then apply a `docs-guard`-style accuracy pass. Always read the real files;
never document from memory.

## Related Commands

- [`project-html-report`](./project-html-report.md) — render a project status/report view.
- [`architecture-review`](./architecture-review.md) — review system architecture.
- [`full-feature-review`](./full-feature-review.md) — end-to-end review of a feature.

---

[Command Reference](../COMMANDS.md) · [Documentation Index](../README.md)
