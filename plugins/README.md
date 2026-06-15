# Optional Integrations (`plugins/`)

This folder holds the **optional integration helpers** for the AI Agent Toolkit.
Each integration is installed with a flag on the installer and is **non-critical**:
if one fails, the installer prints a warning and continues with everything else.

| Integration | Folder | Install flag | Full docs |
| ----------- | ------ | ------------ | --------- |
| Graphify | [`graphify/`](graphify/) | `--with-graphify` | [docs/plugins/graphify.md](../docs/plugins/graphify.md) |
| Obsidian Wiki | [`obsidian-wiki/`](obsidian-wiki/) | `--with-obsidian-wiki` | [docs/plugins/obsidian-wiki.md](../docs/plugins/obsidian-wiki.md) |
| Compound Engineering | [`compound-engineering/`](compound-engineering/) | `--with-compound-eng` | [docs/plugins/compound-engineering.md](../docs/plugins/compound-engineering.md) |

Install all three at once with `--with-all-integrations`. See
[docs/INSTALLATION.md](../docs/INSTALLATION.md) and
[docs/PLUGINS.md](../docs/PLUGINS.md).

Each subfolder's `README.md` documents detection, the automated install attempt,
and the **manual fallback** the installer prints if automation is not possible.
No integration requires you to put a secret in this repository — see
[`.env.example`](../.env.example).
