#!/usr/bin/env bash
# =============================================================================
# AI Agent Toolkit — installer (macOS / Linux / Git-Bash / WSL)
# -----------------------------------------------------------------------------
# Installs the toolkit's agents (and any bundled skills/commands/templates) into
# the target AI tool's configuration directory, and optionally wires up the
# Graphify, Obsidian Wiki, and Compound Engineering integrations.
#
# Usage:
#   ./install.sh <target> [--project|--global] [flags]
#   ./install.sh install <target> [--project|--global] [flags]   # 'install' verb optional
#
# Targets:   claude | codex | cursor | generic
# Scope:     --project (default)  |  --global
#
# Integration flags:
#   --with-graphify          Install/verify the Graphify knowledge-graph tool
#   --with-obsidian-wiki     Scaffold the wiki/ Obsidian knowledge base
#   --with-compound-eng      Set up the Compound Engineering plugin (Claude Code)
#   --with-all-integrations  All of the above
#
# Behaviour flags:
#   --force      Overwrite existing files without creating a backup
#   --dry-run    Print what would happen; change nothing
#   --no-color   Disable ANSI colour
#   -h|--help    Show this help
#
# Examples:
#   ./install.sh claude --project
#   ./install.sh claude --global --with-all-integrations
#   ./install.sh cursor --project --with-obsidian-wiki
#   ./install.sh codex  --global
#
# Error policy:
#   * CRITICAL  -> cannot create the target dir, or NO core agent file installs.
#                  The script stops with exit code 1.
#   * NON-CRITICAL -> a single agent/skill/doc file fails, or an optional
#                  integration fails. The script prints a warning and CONTINUES.
#   A summary (Installed / Skipped / Failed / Manual actions) is always printed.
# =============================================================================

set -u  # NOT set -e: we handle failures ourselves and continue.

# --- Resolve repo root (directory containing this script) --------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR"

# --- Defaults ----------------------------------------------------------------
TARGET=""
SCOPE="project"
WITH_GRAPHIFY=0
WITH_OBSIDIAN=0
WITH_COMPOUND=0
FORCE=0
DRY_RUN=0
USE_COLOR=1
TS="$(date +%Y%m%d-%H%M%S)"
# Backups live under the user's home, never in the repo or the install target,
# so installer runs never litter a cloned repo.
BACKUP_DIR="$HOME/.ai-agent-toolkit/backups/$TS"

# --- Summary accumulators ----------------------------------------------------
declare -a SUM_INSTALLED=()
declare -a SUM_SKIPPED=()
declare -a SUM_FAILED=()
declare -a SUM_MANUAL=()

# --- Colour ------------------------------------------------------------------
setup_color() {
  if [ "$USE_COLOR" -eq 1 ] && [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    C_RESET=$'\033[0m'; C_RED=$'\033[31m'; C_GRN=$'\033[32m'
    C_YEL=$'\033[33m'; C_BLU=$'\033[34m'; C_BOLD=$'\033[1m'
  else
    C_RESET=""; C_RED=""; C_GRN=""; C_YEL=""; C_BLU=""; C_BOLD=""
  fi
}

log()      { printf '%s\n' "$*"; }
log_step() { printf '%s\n' "${C_BLU}${C_BOLD}==>${C_RESET} ${C_BOLD}$*${C_RESET}"; }
log_ok()   { printf '%s\n' "  ${C_GRN}✓${C_RESET} $*"; }
log_skip() { printf '%s\n' "  ${C_YEL}•${C_RESET} $*"; }
log_warn() { printf '%s\n' "  ${C_YEL}⚠ WARNING:${C_RESET} $*" >&2; }
log_err()  { printf '%s\n' "  ${C_RED}✗ ERROR:${C_RESET} $*" >&2; }

usage() { sed -n '2,60p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; }

# --- Arg parsing -------------------------------------------------------------
parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      install)                 ;;  # optional verb, ignore
      claude|codex|cursor|generic) TARGET="$1" ;;
      --project)               SCOPE="project" ;;
      --global)                SCOPE="global" ;;
      --with-graphify)         WITH_GRAPHIFY=1 ;;
      --with-obsidian-wiki)    WITH_OBSIDIAN=1 ;;
      --with-compound-eng)     WITH_COMPOUND=1 ;;
      --with-all-integrations) WITH_GRAPHIFY=1; WITH_OBSIDIAN=1; WITH_COMPOUND=1 ;;
      --force)                 FORCE=1 ;;
      --dry-run)               DRY_RUN=1 ;;
      --no-color)              USE_COLOR=0 ;;
      -h|--help)               setup_color; usage; exit 0 ;;
      *) setup_color; log_err "Unknown argument: $1"; usage; exit 2 ;;
    esac
    shift
  done
}

# --- Compute destination root ------------------------------------------------
# Echoes the base directory for component installs given target + scope.
dest_root() {
  case "$TARGET" in
    claude)
      [ "$SCOPE" = "global" ] && echo "$HOME/.claude" || echo "$REPO_ROOT_TARGET/.claude" ;;
    cursor)
      [ "$SCOPE" = "global" ] && echo "$HOME/.cursor/ai-agent-toolkit" || echo "$REPO_ROOT_TARGET/.cursor/ai-agent-toolkit" ;;
    codex)
      [ "$SCOPE" = "global" ] && echo "$HOME/.codex" || echo "$REPO_ROOT_TARGET/.codex" ;;
    generic)
      [ "$SCOPE" = "global" ] && echo "$HOME/.ai-agent-toolkit" || echo "$REPO_ROOT_TARGET/.ai" ;;
  esac
}

# REPO_ROOT_TARGET = the project the user is installing INTO. For --project this
# is the current working directory; for --global it is unused.
REPO_ROOT_TARGET="$(pwd)"

# --- Safe single-file copy (idempotent, backs up on overwrite) ---------------
# Returns: 0 installed, 1 unchanged(skip), 2 failed.
safe_copy() {
  local src="$1" dst="$2" label="$3"
  if [ ! -f "$src" ]; then
    log_warn "$label: source missing ($src) — skipped"
    SUM_SKIPPED+=("$label (source missing)")
    return 1
  fi
  if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
    log_skip "$label already up to date"
    SUM_SKIPPED+=("$label (unchanged)")
    return 1
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    log_ok "[dry-run] would install $label -> $dst"
    SUM_INSTALLED+=("$label (dry-run)")
    return 0
  fi
  # Back up an existing, differing file unless --force
  if [ -f "$dst" ] && [ "$FORCE" -eq 0 ]; then
    local rel="${dst#"$HOME"/}"; rel="${rel//\//__}"
    mkdir -p "$BACKUP_DIR" 2>/dev/null
    if cp "$dst" "$BACKUP_DIR/$rel.bak" 2>/dev/null; then
      log_skip "backed up existing $label"
    fi
  fi
  if mkdir -p "$(dirname "$dst")" 2>/dev/null && cp "$src" "$dst" 2>/dev/null; then
    log_ok "installed $label"
    SUM_INSTALLED+=("$label")
    return 0
  else
    log_err "$label: copy failed (permission?) — continuing"
    SUM_FAILED+=("$label (copy failed)")
    return 2
  fi
}

# --- Install skills (each skill is a FOLDER, copied recursively) -------------
install_skills() {
  local src_dir="$1" dst_dir="$2"
  log_step "Installing skills"
  if [ ! -d "$src_dir" ]; then
    log_skip "no bundled skills in this repo — skipped"
    SUM_SKIPPED+=("skills (none bundled)")
    return 0
  fi
  shopt -s nullglob
  local dirs=( "$src_dir"/*/ )
  shopt -u nullglob
  if [ "${#dirs[@]}" -eq 0 ]; then
    log_skip "skills directory is empty — skipped"
    SUM_SKIPPED+=("skills (empty)")
    return 0
  fi
  if [ "$DRY_RUN" -eq 0 ] && ! mkdir -p "$dst_dir" 2>/dev/null; then
    log_warn "cannot create $dst_dir — skipping skills"
    SUM_FAILED+=("skills (dest not writable)")
    return 0
  fi
  local d name
  for d in "${dirs[@]}"; do
    name="$(basename "$d")"
    if [ "$DRY_RUN" -eq 1 ]; then
      log_ok "[dry-run] would install skill $name"
      SUM_INSTALLED+=("skills/$name (dry-run)")
      continue
    fi
    if [ -d "$dst_dir/$name" ] && [ "$FORCE" -eq 0 ]; then
      mkdir -p "$BACKUP_DIR/skills" 2>/dev/null
      cp -r "$dst_dir/$name" "$BACKUP_DIR/skills/" 2>/dev/null && log_skip "backed up existing skill $name"
    fi
    if cp -r "${d%/}" "$dst_dir/" 2>/dev/null; then
      log_ok "installed skill $name"
      SUM_INSTALLED+=("skills/$name")
    else
      log_err "skill $name: copy failed — continuing"
      SUM_FAILED+=("skills/$name (copy failed)")
    fi
  done
  return 0
}

# --- Install one component type (agents/commands/templates: flat *.md) --------
# Args: <name> <src_dir> <dst_dir> <critical:0|1>
# Returns number of files installed via global LAST_INSTALLED.
LAST_INSTALLED=0
install_component() {
  local name="$1" src_dir="$2" dst_dir="$3" critical="$4"
  LAST_INSTALLED=0
  log_step "Installing $name"
  if [ ! -d "$src_dir" ]; then
    log_skip "no bundled $name in this repo — skipped"
    SUM_SKIPPED+=("$name (none bundled)")
    return 0
  fi
  shopt -s nullglob
  local files=( "$src_dir"/*.md )
  shopt -u nullglob
  if [ "${#files[@]}" -eq 0 ]; then
    log_skip "$name directory is empty — skipped"
    SUM_SKIPPED+=("$name (empty)")
    return 0
  fi
  # Verify we can create the destination (critical components only)
  if [ "$DRY_RUN" -eq 0 ] && ! mkdir -p "$dst_dir" 2>/dev/null; then
    if [ "$critical" -eq 1 ]; then
      log_err "cannot create $dst_dir — no permission. This is a CRITICAL failure."
      print_summary
      exit 1
    fi
    log_warn "cannot create $dst_dir — skipping $name"
    SUM_FAILED+=("$name (dest not writable)")
    return 0
  fi
  local f base
  for f in "${files[@]}"; do
    base="$(basename "$f")"
    if safe_copy "$f" "$dst_dir/$base" "$name/$base"; then
      LAST_INSTALLED=$((LAST_INSTALLED+1))
    fi
  done
  return 0
}

# =============================================================================
# Integrations (every one is NON-CRITICAL: warn + continue on failure)
# =============================================================================

integration_graphify() {
  log_step "Integration: Graphify"
  # 1. Already installed?
  if command -v graphify >/dev/null 2>&1; then
    local ver; ver="$(graphify --version 2>/dev/null || echo 'version unknown')"
    log_ok "Graphify already installed ($ver)"
    SUM_INSTALLED+=("graphify (present: $ver)")
    return 0
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    log_ok "[dry-run] would attempt to install Graphify (uv tool / pipx / pip)"
    SUM_INSTALLED+=("graphify (dry-run)")
    return 0
  fi
  # 2. Attempt best-available method. No LLM API key is required to install.
  local installed=0
  if command -v uv >/dev/null 2>&1; then
    log "  trying: uv tool install graphifyy"
    uv tool install --upgrade graphifyy >/dev/null 2>&1 && installed=1
  fi
  if [ "$installed" -eq 0 ] && command -v pipx >/dev/null 2>&1; then
    log "  trying: pipx install graphifyy"
    pipx install graphifyy >/dev/null 2>&1 && installed=1
  fi
  if [ "$installed" -eq 0 ] && command -v pip >/dev/null 2>&1; then
    log "  trying: pip install graphifyy"
    pip install graphifyy >/dev/null 2>&1 && installed=1
  fi
  if [ "$installed" -eq 1 ] && command -v graphify >/dev/null 2>&1; then
    log_ok "Graphify installed"
    SUM_INSTALLED+=("graphify")
  else
    log_warn "Could not install Graphify automatically — see manual steps below"
    SUM_MANUAL+=("Graphify: install with 'uv tool install graphifyy' OR 'pipx install graphifyy' OR 'pip install graphifyy'. Docs: docs/plugins/graphify.md")
  fi
  return 0
}

integration_obsidian() {
  log_step "Integration: Obsidian Wiki"
  local wiki="$REPO_ROOT_TARGET/wiki"
  [ "$SCOPE" = "global" ] && wiki="$HOME/ai-agent-toolkit-wiki"
  if [ "$DRY_RUN" -eq 1 ]; then
    log_ok "[dry-run] would scaffold wiki at $wiki"
    SUM_INSTALLED+=("obsidian-wiki (dry-run)")
    return 0
  fi
  # The toolkit ships a reference wiki/ scaffold; copy it if present, else build.
  local ok=0
  if [ -d "$REPO_ROOT/wiki" ] && [ "$REPO_ROOT/wiki" != "$wiki" ]; then
    if cp -rn "$REPO_ROOT/wiki/." "$wiki/" 2>/dev/null; then ok=1; fi
  elif [ -d "$REPO_ROOT/wiki" ]; then
    ok=1  # installing in-place into the repo's own wiki/
  fi
  if [ "$ok" -eq 0 ]; then
    # Build a minimal structure from scratch
    if mkdir -p "$wiki"/{architecture,decisions,runbooks,modules,agents,skills,business,glossary,troubleshooting,templates} 2>/dev/null; then
      ok=1
    fi
  fi
  if [ "$ok" -eq 1 ]; then
    log_ok "Wiki knowledge base ready at $wiki"
    SUM_INSTALLED+=("obsidian-wiki ($wiki)")
    if ! command -v obsidian >/dev/null 2>&1 && [ ! -d "/Applications/Obsidian.app" ]; then
      log_skip "Obsidian app not detected — folder created anyway"
      SUM_MANUAL+=("Obsidian (optional): install the app from https://obsidian.md and 'Open folder as vault' -> $wiki")
    fi
  else
    log_warn "Could not scaffold the wiki directory — continuing"
    SUM_FAILED+=("obsidian-wiki (scaffold failed)")
  fi
  return 0
}

integration_compound() {
  log_step "Integration: Compound Engineering"
  if [ "$TARGET" != "claude" ]; then
    log_skip "Compound Engineering is a Claude Code plugin — not auto-installable for '$TARGET'"
    SUM_MANUAL+=("Compound Engineering: a Claude Code plugin. See docs/plugins/compound-engineering.md")
    return 0
  fi
  # Detect if already installed (Claude Code manages plugins under ~/.claude/plugins)
  if [ -d "$HOME/.claude/plugins/cache/compound-engineering-plugin" ] || \
     grep -q "compound-engineering" "$HOME/.claude/plugins/installed_plugins.json" 2>/dev/null; then
    log_ok "Compound Engineering plugin already installed"
    SUM_INSTALLED+=("compound-engineering (present)")
    return 0
  fi
  # Cannot safely automate a Claude Code plugin install from a shell — guide it.
  log_skip "Plugin install is performed inside Claude Code, not from this shell"
  SUM_MANUAL+=("Compound Engineering: in Claude Code run -> /plugin marketplace add EveryInc/compound-engineering-plugin  then  /plugin install compound-engineering@compound-engineering-plugin. Docs: docs/plugins/compound-engineering.md")
  return 0
}

# --- Summary -----------------------------------------------------------------
print_summary() {
  echo
  printf '%s\n' "${C_BOLD}============================================================${C_RESET}"
  printf '%s\n' "${C_BOLD} Installation Summary${C_RESET}"
  printf '%s\n' "${C_BOLD}============================================================${C_RESET}"

  printf '\n%s\n' "${C_GRN}${C_BOLD}Installed successfully (${#SUM_INSTALLED[@]}):${C_RESET}"
  if [ "${#SUM_INSTALLED[@]}" -eq 0 ]; then echo "  (none)"; else
    for i in "${SUM_INSTALLED[@]}"; do echo "  ✓ $i"; done; fi

  printf '\n%s\n' "${C_YEL}${C_BOLD}Skipped (${#SUM_SKIPPED[@]}):${C_RESET}"
  if [ "${#SUM_SKIPPED[@]}" -eq 0 ]; then echo "  (none)"; else
    for i in "${SUM_SKIPPED[@]}"; do echo "  • $i"; done; fi

  printf '\n%s\n' "${C_RED}${C_BOLD}Failed with notes (${#SUM_FAILED[@]}):${C_RESET}"
  if [ "${#SUM_FAILED[@]}" -eq 0 ]; then echo "  (none)"; else
    for i in "${SUM_FAILED[@]}"; do echo "  ✗ $i"; done; fi

  printf '\n%s\n' "${C_BLU}${C_BOLD}Manual actions required (${#SUM_MANUAL[@]}):${C_RESET}"
  if [ "${#SUM_MANUAL[@]}" -eq 0 ]; then echo "  (none)"; else
    for i in "${SUM_MANUAL[@]}"; do echo "  → $i"; done; fi

  if [ "$FORCE" -eq 0 ] && [ -d "$BACKUP_DIR" ]; then
    printf '\n%s\n' "Backups of overwritten files: $BACKUP_DIR"
  fi
  echo
}

# =============================================================================
# Main
# =============================================================================
main() {
  parse_args "$@"
  setup_color

  if [ -z "$TARGET" ]; then
    log_err "No target specified."
    usage
    exit 2
  fi

  log_step "AI Agent Toolkit installer"
  log "  Target : $TARGET"
  log "  Scope  : $SCOPE"
  log "  Source : $REPO_ROOT"
  [ "$DRY_RUN" -eq 1 ] && log "  Mode   : DRY-RUN (no changes will be made)"
  echo

  local DEST; DEST="$(dest_root)"
  log "  Install root: $DEST"
  echo

  # Critical pre-check: can we create the destination root at all?
  if [ "$DRY_RUN" -eq 0 ] && ! mkdir -p "$DEST" 2>/dev/null; then
    log_err "Cannot create install root '$DEST' (no permission). CRITICAL — aborting."
    exit 1
  fi

  # --- Core components ---
  install_component "agents"    "$REPO_ROOT/agents"    "$DEST/agents"    1
  local core_installed=$LAST_INSTALLED
  local core_skipped=0
  # If nothing installed AND nothing was skipped-as-unchanged, that's critical.
  if [ "$core_installed" -eq 0 ]; then
    # Were they all already up to date? Then it's fine.
    if printf '%s\n' "${SUM_SKIPPED[@]:-}" | grep -q "agents/"; then
      core_skipped=1
    fi
    if [ "$core_skipped" -eq 0 ] && [ "$DRY_RUN" -eq 0 ]; then
      log_err "No core agent files could be installed. CRITICAL — aborting."
      print_summary
      exit 1
    fi
  fi

  install_skills "$REPO_ROOT/skills" "$DEST/skills"
  install_component "commands"  "$REPO_ROOT/commands"  "$DEST/commands"  0
  install_component "templates" "$REPO_ROOT/templates" "$DEST/templates" 0

  # Reference docs for the commands (non-critical). On Claude Code the runnable
  # slash commands live in $DEST/commands; these are human-readable references.
  # On Codex/Cursor/generic, paste a command body from here when no native slash
  # command exists.
  install_component "command-docs" "$REPO_ROOT/docs/commands" "$DEST/reference/commands" 0
  if [ "$TARGET" != "claude" ]; then
    SUM_MANUAL+=("Commands on $TARGET: no native slash commands — open a file under '$DEST/commands' and paste its body as a prompt. See docs/COMMANDS.md.")
  fi

  # --- Optional integrations (never fatal) ---
  [ "$WITH_GRAPHIFY" -eq 1 ] && integration_graphify
  [ "$WITH_OBSIDIAN"  -eq 1 ] && integration_obsidian
  [ "$WITH_COMPOUND"  -eq 1 ] && integration_compound

  print_summary
  log "${C_GRN}${C_BOLD}Done.${C_RESET} See docs/INSTALLATION.md for next steps."
}

main "$@"
