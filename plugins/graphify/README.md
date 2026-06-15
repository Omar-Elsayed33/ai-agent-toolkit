# Graphify integration

Graphify turns a folder of code/docs into a navigable **knowledge graph** with
community detection and query/path/explain tools. In Claude Code it is also
available as the `/graphify` skill.

- **PyPI package:** `graphifyy` · **CLI command:** `graphify`
- **Install flag:** `--with-graphify`
- **Full docs:** [../../docs/plugins/graphify.md](../../docs/plugins/graphify.md)

## What the installer does (`--with-graphify`)

1. **Detect** — if `graphify` is already on `PATH`, print its version and stop.
2. **Attempt install** (no LLM API key required) using the first available of:
   - `uv tool install graphifyy`
   - `pipx install graphifyy`
   - `pip install graphifyy`
3. **Fallback** — if none succeed, print manual instructions and continue
   (non-critical; the rest of the install proceeds).

## Manual installation

```bash
uv tool install graphifyy      # recommended
# or
pipx install graphifyy
# or
pip install graphifyy
# optional Gemini backend:
pip install 'graphifyy[gemini]'
```

## API keys

Graphify needs **no API key** when run inside Claude Code — the host session is
the LLM for semantic extraction. It optionally reads `GEMINI_API_KEY` or
`GOOGLE_API_KEY` to use the Gemini backend instead. It does **not** read
`OPENAI_API_KEY` / `ANTHROPIC_API_KEY` / others for extraction.

Set keys in your **local environment**, never in this repo. Copy
[`../../.env.example`](../../.env.example) to `.env` (git-ignored) as a reminder
of the variable names. See the docs for the safe-configuration section.
