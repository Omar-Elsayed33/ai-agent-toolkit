# Graphify

> Optional integration · Install flag: `--with-graphify` · CLI: `graphify` ·
> PyPI: `graphifyy`

[← Plugins overview](../PLUGINS.md) · [Documentation index](../README.md)

## What Graphify does

Graphify turns any folder of files — code, docs, papers, images, video — into a
**persistent, queryable knowledge graph**. It runs a pipeline that:

- detects and classifies the corpus,
- extracts entities and relationships (structural AST extraction for code +
  semantic extraction for prose),
- clusters the graph into communities and surfaces **god nodes** (highly
  connected hubs) and **surprising connections** across communities,
- produces three outputs in `graphify-out/`: an interactive `graph.html`, a
  GraphRAG-ready `graph.json`, and a plain-language `GRAPH_REPORT.md`.

It keeps an honest audit trail (every edge is `EXTRACTED`, `INFERRED`, or
`AMBIGUOUS`) and is incremental (`--update` re-extracts only changed files).

## When to use it

- **Onboarding** to an unfamiliar codebase — ask "how does X work?" and traverse
  the graph instead of grepping blind.
- **Architecture discovery** — find the hubs, the cross-module bridges, and the
  connections you wouldn't think to look for.
- **Feeding AI context** — `graph.json` is GraphRAG-ready; an Obsidian vault
  export (`--obsidian`) or wiki export (`--wiki`) becomes AI-readable project
  memory (pairs well with the [Obsidian Wiki](obsidian-wiki.md) integration).
- **Before a big change** — map the blast radius of the area you're about to touch.

## How to run it on a project

```bash
graphify                       # full pipeline on the current directory
graphify ./src                 # specific path
graphify https://github.com/<owner>/<repo>   # clone, then build
graphify --update              # re-extract only new/changed files
graphify --wiki                # also build an agent-crawlable wiki
graphify query "How does auth work?"          # ask the existing graph
graphify path "AuthModule" "Database"          # shortest path between concepts
graphify explain "PaymentService"              # plain-language node explanation
```

Inside Claude Code, the same pipeline is available as the `/graphify` skill, and
once `graphify-out/graph.json` exists, natural-language questions about the
codebase are answered straight from the graph.

> Outputs land in `graphify-out/`, which is git-ignored by this toolkit (it is
> regenerable). Run `graphify` from your project root.

## Installation

The installer (`--with-graphify`) detects an existing `graphify` and otherwise
attempts `uv tool install graphifyy` → `pipx install graphifyy` →
`pip install graphifyy`, falling back to manual instructions on failure. No LLM
API key is required to install. See [INSTALLATION.md](../INSTALLATION.md).

Manual install:

```bash
uv tool install graphifyy        # recommended
pipx install graphifyy           # alternative
pip install graphifyy            # alternative
pip install 'graphifyy[gemini]'  # optional Gemini backend
```

## Handling "missing LLM API key" errors

**You usually do not need any API key.** When Graphify runs inside Claude Code,
the host session performs semantic extraction — there is nothing to configure.

- If a tool prompts you for `ANTHROPIC_API_KEY` to run Graphify extraction, that
  prompt is a **misread** — Graphify does not read `ANTHROPIC_API_KEY` (or
  `OPENAI_API_KEY`, `DEEPSEEK_API_KEY`, `MOONSHOT_API_KEY`) for extraction.
  Ignore it; the host session is the LLM.
- Graphify only reads **`GEMINI_API_KEY`** or **`GOOGLE_API_KEY`**, and only when
  you opt into the Gemini backend. If neither is set, it simply falls back to
  the host-session/Claude path. A one-line tip ("set `GEMINI_API_KEY` … to use
  Gemini") is informational, not an error.
- Code-only corpora use deterministic AST extraction and need **no LLM at all**.

## Configuring API keys safely

Only set a key if you deliberately want the Gemini backend.

1. Copy the template (never commit the result):
   ```bash
   cp .env.example .env        # macOS / Linux
   Copy-Item .env.example .env # Windows PowerShell
   ```
2. Set the variable in your **local environment** (not in any tracked file):
   ```bash
   export GEMINI_API_KEY="..."        # macOS / Linux (current shell)
   ```
   ```powershell
   $env:GEMINI_API_KEY = "..."        # Windows PowerShell (current session)
   ```
3. `.env`, `*.key`, `*.pem` are already in [`.gitignore`](../../.gitignore).
   **Never** paste a real key into the repo, a wiki note, or a chat.

Optional: `GRAPHIFY_BACKEND=gemini` and `GRAPHIFY_GEMINI_MODEL=<model>` to pick
the backend/model.

## Using it with each tool

### Claude Code
Use the `/graphify` skill (`/graphify`, `/graphify <path>`, `/graphify query "…"`).
The host session handles extraction — no key needed. The skill auto-answers
codebase questions from an existing graph.

### Codex
Install the `graphify` CLI and run it from the terminal as shown above. Feed the
generated `GRAPH_REPORT.md` or `graph.json` to Codex as context, or point it at
the `--wiki` / `--obsidian` export.

### Cursor
Run the `graphify` CLI in Cursor's terminal. Open the generated
`graphify-out/GRAPH_REPORT.md` in the editor, or `@`-reference `graph.json` so
Cursor's chat can use it as grounding.

### Generic AI environments
Run the CLI, then paste/attach `GRAPH_REPORT.md` (or relevant `graph.json`
excerpts) into your AI tool as retrieved context.

## Limitations & notes

- Large corpora (>500 files or >2M words) trigger a narrowing prompt — scope to a
  subfolder for a focused, cheaper graph.
- Semantic extraction on prose costs tokens; the report always shows the token
  cost. Code-only graphs are free.
- HTML visualisation auto-aggregates above 5,000 nodes.

---

[← Plugins overview](../PLUGINS.md) · [Installation](../INSTALLATION.md) · [Workflows](../WORKFLOWS.md) · [Documentation index](../README.md)
