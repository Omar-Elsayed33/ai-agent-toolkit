<#
.SYNOPSIS
  AI Agent Toolkit installer (Windows PowerShell / PowerShell 7+).

.DESCRIPTION
  Installs the toolkit's agents (and any bundled skills/commands/templates) into
  the target AI tool's configuration directory, and optionally wires up the
  Graphify, Obsidian Wiki, and Compound Engineering integrations. Mirrors
  install.sh.

.PARAMETER Target
  claude | codex | cursor | generic

.EXAMPLE
  .\install.ps1 claude -Project
  .\install.ps1 claude -Global -WithAllIntegrations
  .\install.ps1 cursor -Project -WithObsidianWiki
  .\install.ps1 codex  -Global

.NOTES
  Error policy:
    * CRITICAL    -> cannot create the target dir, or NO core agent file installs.
                     The script stops with exit code 1.
    * NON-CRITICAL -> a single agent/skill/doc file fails, or an optional
                     integration fails. Warn and CONTINUE.
  A summary (Installed / Skipped / Failed / Manual actions) is always printed.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet('claude', 'codex', 'cursor', 'generic', 'install')]
    [string]$Target,

    [Parameter(Position = 1)]
    [ValidateSet('claude', 'codex', 'cursor', 'generic')]
    [string]$Target2,

    [switch]$Project,
    [switch]$Global,
    [switch]$WithGraphify,
    [switch]$WithObsidianWiki,
    [switch]$WithCompoundEng,
    [switch]$WithAllIntegrations,
    [switch]$Force,
    [switch]$DryRun,
    [switch]$Help
)

$ErrorActionPreference = 'Continue'   # We handle errors ourselves and continue.

# Allow the optional 'install' verb: `.\install.ps1 install claude -Project`
if ($Target -eq 'install' -and $Target2) { $Target = $Target2 }

$RepoRoot     = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot  = (Get-Location).Path
$Scope        = if ($Global) { 'global' } else { 'project' }
$Ts           = Get-Date -Format 'yyyyMMdd-HHmmss'
# Backups live under the user's home, never in the repo or the install target.
$BackupDir    = Join-Path $HOME ".ai-agent-toolkit\backups\$Ts"

if ($WithAllIntegrations) { $WithGraphify = $true; $WithObsidianWiki = $true; $WithCompoundEng = $true }

# --- Summary accumulators ----------------------------------------------------
$Summary = @{ Installed = [System.Collections.ArrayList]@(); Skipped = [System.Collections.ArrayList]@();
              Failed = [System.Collections.ArrayList]@(); Manual = [System.Collections.ArrayList]@() }

function Write-Step($m) { Write-Host "==> $m" -ForegroundColor Blue }
function Write-Ok($m)   { Write-Host "  [OK]   $m" -ForegroundColor Green }
function Write-Skip($m) { Write-Host "  [skip] $m" -ForegroundColor Yellow }
function Write-Warn2($m){ Write-Host "  [WARN] $m" -ForegroundColor Yellow }
function Write-Err2($m) { Write-Host "  [ERR]  $m" -ForegroundColor Red }

function Show-Help {
    Get-Help $MyInvocation.MyCommand.Path -Detailed | Out-Host
}

if ($Help -or -not $Target -or $Target -eq 'install') {
    if (-not $Target -or $Target -eq 'install') { Write-Err2 'No target specified (claude|codex|cursor|generic).' }
    Show-Help
    exit ($(if ($Help) { 0 } else { 2 }))
}

# --- Destination root --------------------------------------------------------
function Get-DestRoot {
    switch ($Target) {
        'claude'  { if ($Scope -eq 'global') { Join-Path $HOME '.claude' }  else { Join-Path $ProjectRoot '.claude' } }
        'cursor'  { if ($Scope -eq 'global') { Join-Path $HOME '.cursor\ai-agent-toolkit' } else { Join-Path $ProjectRoot '.cursor\ai-agent-toolkit' } }
        'codex'   { if ($Scope -eq 'global') { Join-Path $HOME '.codex' }   else { Join-Path $ProjectRoot '.codex' } }
        'generic' { if ($Scope -eq 'global') { Join-Path $HOME '.ai-agent-toolkit' } else { Join-Path $ProjectRoot '.ai' } }
    }
}

# --- Safe single-file copy (idempotent, backs up on overwrite) ---------------
# Returns 'installed' | 'unchanged' | 'failed'
function Copy-Safe($Src, $Dst, $Label) {
    if (-not (Test-Path -LiteralPath $Src)) {
        Write-Warn2 "$Label`: source missing - skipped"
        [void]$Summary.Skipped.Add("$Label (source missing)"); return 'unchanged'
    }
    if ((Test-Path -LiteralPath $Dst) -and
        ((Get-FileHash -LiteralPath $Src).Hash -eq (Get-FileHash -LiteralPath $Dst).Hash)) {
        Write-Skip "$Label already up to date"
        [void]$Summary.Skipped.Add("$Label (unchanged)"); return 'unchanged'
    }
    if ($DryRun) {
        Write-Ok "[dry-run] would install $Label -> $Dst"
        [void]$Summary.Installed.Add("$Label (dry-run)"); return 'installed'
    }
    try {
        if ((Test-Path -LiteralPath $Dst) -and -not $Force) {
            $rel = ($Dst -replace '[:\\/]', '__')
            New-Item -ItemType Directory -Force -Path $BackupDir -ErrorAction SilentlyContinue | Out-Null
            Copy-Item -LiteralPath $Dst -Destination (Join-Path $BackupDir "$rel.bak") -ErrorAction SilentlyContinue
        }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Dst) -ErrorAction Stop | Out-Null
        Copy-Item -LiteralPath $Src -Destination $Dst -Force -ErrorAction Stop
        Write-Ok "installed $Label"
        [void]$Summary.Installed.Add($Label); return 'installed'
    } catch {
        Write-Err2 "$Label`: copy failed ($($_.Exception.Message)) - continuing"
        [void]$Summary.Failed.Add("$Label (copy failed)"); return 'failed'
    }
}

# --- Install a component type ------------------------------------------------
# Returns the count of files installed.
function Install-Component($Name, $SrcDir, $DstDir, [bool]$Critical) {
    Write-Step "Installing $Name"
    if (-not (Test-Path -LiteralPath $SrcDir)) {
        Write-Skip "no bundled $Name in this repo - skipped"
        [void]$Summary.Skipped.Add("$Name (none bundled)"); return 0
    }
    $files = @(Get-ChildItem -LiteralPath $SrcDir -Filter *.md -File -ErrorAction SilentlyContinue)
    if ($files.Count -eq 0) {
        Write-Skip "$Name directory is empty - skipped"
        [void]$Summary.Skipped.Add("$Name (empty)"); return 0
    }
    if (-not $DryRun) {
        try { New-Item -ItemType Directory -Force -Path $DstDir -ErrorAction Stop | Out-Null }
        catch {
            if ($Critical) {
                Write-Err2 "cannot create $DstDir - no permission. CRITICAL failure."
                Show-Summary; exit 1
            }
            Write-Warn2 "cannot create $DstDir - skipping $Name"
            [void]$Summary.Failed.Add("$Name (dest not writable)"); return 0
        }
    }
    $installed = 0
    foreach ($f in $files) {
        if ((Copy-Safe $f.FullName (Join-Path $DstDir $f.Name) "$Name/$($f.Name)") -eq 'installed') { $installed++ }
    }
    return $installed
}

# --- Install skills (each skill is a FOLDER, copied recursively) -------------
function Install-Skills($SrcDir, $DstDir) {
    Write-Step 'Installing skills'
    if (-not (Test-Path -LiteralPath $SrcDir)) {
        Write-Skip 'no bundled skills in this repo - skipped'
        [void]$Summary.Skipped.Add('skills (none bundled)'); return
    }
    $dirs = @(Get-ChildItem -LiteralPath $SrcDir -Directory -ErrorAction SilentlyContinue)
    if ($dirs.Count -eq 0) {
        Write-Skip 'skills directory is empty - skipped'
        [void]$Summary.Skipped.Add('skills (empty)'); return
    }
    if (-not $DryRun) {
        try { New-Item -ItemType Directory -Force -Path $DstDir -ErrorAction Stop | Out-Null }
        catch { Write-Warn2 "cannot create $DstDir - skipping skills"; [void]$Summary.Failed.Add('skills (dest not writable)'); return }
    }
    foreach ($d in $dirs) {
        if ($DryRun) { Write-Ok "[dry-run] would install skill $($d.Name)"; [void]$Summary.Installed.Add("skills/$($d.Name) (dry-run)"); continue }
        try {
            $target = Join-Path $DstDir $d.Name
            if ((Test-Path $target) -and -not $Force) {
                New-Item -ItemType Directory -Force -Path (Join-Path $BackupDir 'skills') | Out-Null
                Copy-Item -LiteralPath $target -Destination (Join-Path $BackupDir 'skills') -Recurse -Force -ErrorAction SilentlyContinue
            }
            Copy-Item -LiteralPath $d.FullName -Destination $DstDir -Recurse -Force -ErrorAction Stop
            Write-Ok "installed skill $($d.Name)"
            [void]$Summary.Installed.Add("skills/$($d.Name)")
        } catch {
            Write-Err2 "skill $($d.Name): copy failed - continuing"
            [void]$Summary.Failed.Add("skills/$($d.Name) (copy failed)")
        }
    }
}

# =============================================================================
# Integrations (all NON-CRITICAL: warn + continue)
# =============================================================================
function Integration-Graphify {
    Write-Step 'Integration: Graphify'
    $g = Get-Command graphify -ErrorAction SilentlyContinue
    if ($g) {
        $ver = (& graphify --version 2>$null); if (-not $ver) { $ver = 'version unknown' }
        Write-Ok "Graphify already installed ($ver)"
        [void]$Summary.Installed.Add("graphify (present: $ver)"); return
    }
    if ($DryRun) { Write-Ok '[dry-run] would attempt to install Graphify'; [void]$Summary.Installed.Add('graphify (dry-run)'); return }
    $done = $false
    if (Get-Command uv -ErrorAction SilentlyContinue) {
        Write-Host '  trying: uv tool install graphifyy'
        try { uv tool install --upgrade graphifyy *> $null; if ($?) { $done = $true } } catch {}
    }
    if (-not $done -and (Get-Command pipx -ErrorAction SilentlyContinue)) {
        Write-Host '  trying: pipx install graphifyy'
        try { pipx install graphifyy *> $null; if ($?) { $done = $true } } catch {}
    }
    if (-not $done -and (Get-Command pip -ErrorAction SilentlyContinue)) {
        Write-Host '  trying: pip install graphifyy'
        try { pip install graphifyy *> $null; if ($?) { $done = $true } } catch {}
    }
    if ($done -and (Get-Command graphify -ErrorAction SilentlyContinue)) {
        Write-Ok 'Graphify installed'; [void]$Summary.Installed.Add('graphify')
    } else {
        Write-Warn2 'Could not install Graphify automatically - see manual steps'
        [void]$Summary.Manual.Add("Graphify: install with 'uv tool install graphifyy' OR 'pipx install graphifyy' OR 'pip install graphifyy'. Docs: docs/plugins/graphify.md")
    }
}

function Integration-Obsidian {
    Write-Step 'Integration: Obsidian Wiki'
    $wiki = if ($Scope -eq 'global') { Join-Path $HOME 'ai-agent-toolkit-wiki' } else { Join-Path $ProjectRoot 'wiki' }
    if ($DryRun) { Write-Ok "[dry-run] would scaffold wiki at $wiki"; [void]$Summary.Installed.Add('obsidian-wiki (dry-run)'); return }
    $ok = $false
    try {
        $srcWiki = Join-Path $RepoRoot 'wiki'
        if ((Test-Path $srcWiki) -and ($srcWiki -ne $wiki)) {
            New-Item -ItemType Directory -Force -Path $wiki | Out-Null
            Copy-Item -Path (Join-Path $srcWiki '*') -Destination $wiki -Recurse -Force -ErrorAction SilentlyContinue
            $ok = $true
        } elseif (Test-Path $srcWiki) { $ok = $true }
        else {
            foreach ($d in 'architecture','decisions','runbooks','modules','agents','skills','business','glossary','troubleshooting','templates') {
                New-Item -ItemType Directory -Force -Path (Join-Path $wiki $d) | Out-Null
            }
            $ok = $true
        }
    } catch { $ok = $false }
    if ($ok) {
        Write-Ok "Wiki knowledge base ready at $wiki"
        [void]$Summary.Installed.Add("obsidian-wiki ($wiki)")
        if (-not (Get-Command obsidian -ErrorAction SilentlyContinue)) {
            Write-Skip 'Obsidian app not detected - folder created anyway'
            [void]$Summary.Manual.Add("Obsidian (optional): install from https://obsidian.md and 'Open folder as vault' -> $wiki")
        }
    } else {
        Write-Warn2 'Could not scaffold the wiki directory - continuing'
        [void]$Summary.Failed.Add('obsidian-wiki (scaffold failed)')
    }
}

function Integration-Compound {
    Write-Step 'Integration: Compound Engineering'
    if ($Target -ne 'claude') {
        Write-Skip "Compound Engineering is a Claude Code plugin - not auto-installable for '$Target'"
        [void]$Summary.Manual.Add('Compound Engineering: a Claude Code plugin. See docs/plugins/compound-engineering.md'); return
    }
    $cache = Join-Path $HOME '.claude\plugins\cache\compound-engineering-plugin'
    $installedJson = Join-Path $HOME '.claude\plugins\installed_plugins.json'
    if ((Test-Path $cache) -or ((Test-Path $installedJson) -and (Select-String -Path $installedJson -Pattern 'compound-engineering' -Quiet))) {
        Write-Ok 'Compound Engineering plugin already installed'
        [void]$Summary.Installed.Add('compound-engineering (present)'); return
    }
    Write-Skip 'Plugin install is performed inside Claude Code, not from this shell'
    [void]$Summary.Manual.Add('Compound Engineering: in Claude Code run -> /plugin marketplace add EveryInc/compound-engineering-plugin  then  /plugin install compound-engineering@compound-engineering-plugin. Docs: docs/plugins/compound-engineering.md')
}

# --- Summary -----------------------------------------------------------------
function Show-Summary {
    Write-Host ''
    Write-Host '============================================================' -ForegroundColor White
    Write-Host ' Installation Summary' -ForegroundColor White
    Write-Host '============================================================' -ForegroundColor White

    Write-Host "`nInstalled successfully ($($Summary.Installed.Count)):" -ForegroundColor Green
    if ($Summary.Installed.Count -eq 0) { Write-Host '  (none)' } else { $Summary.Installed | ForEach-Object { Write-Host "  [OK] $_" } }

    Write-Host "`nSkipped ($($Summary.Skipped.Count)):" -ForegroundColor Yellow
    if ($Summary.Skipped.Count -eq 0) { Write-Host '  (none)' } else { $Summary.Skipped | ForEach-Object { Write-Host "  - $_" } }

    Write-Host "`nFailed with notes ($($Summary.Failed.Count)):" -ForegroundColor Red
    if ($Summary.Failed.Count -eq 0) { Write-Host '  (none)' } else { $Summary.Failed | ForEach-Object { Write-Host "  x $_" } }

    Write-Host "`nManual actions required ($($Summary.Manual.Count)):" -ForegroundColor Cyan
    if ($Summary.Manual.Count -eq 0) { Write-Host '  (none)' } else { $Summary.Manual | ForEach-Object { Write-Host "  -> $_" } }

    if (-not $Force -and (Test-Path $BackupDir)) { Write-Host "`nBackups of overwritten files: $BackupDir" }
    Write-Host ''
}

# =============================================================================
# Main
# =============================================================================
Write-Step 'AI Agent Toolkit installer'
Write-Host "  Target : $Target"
Write-Host "  Scope  : $Scope"
Write-Host "  Source : $RepoRoot"
if ($DryRun) { Write-Host '  Mode   : DRY-RUN (no changes will be made)' }
Write-Host ''

$Dest = Get-DestRoot
Write-Host "  Install root: $Dest`n"

if (-not $DryRun) {
    try { New-Item -ItemType Directory -Force -Path $Dest -ErrorAction Stop | Out-Null }
    catch { Write-Err2 "Cannot create install root '$Dest' (no permission). CRITICAL - aborting."; exit 1 }
}

# --- Core component ---
$coreInstalled = Install-Component 'agents' (Join-Path $RepoRoot 'agents') (Join-Path $Dest 'agents') $true
if ($coreInstalled -eq 0 -and -not $DryRun) {
    $coreUnchanged = ($Summary.Skipped | Where-Object { $_ -like 'agents/*' }).Count -gt 0
    if (-not $coreUnchanged) {
        Write-Err2 'No core agent files could be installed. CRITICAL - aborting.'
        Show-Summary; exit 1
    }
}

[void](Install-Component 'skills'    (Join-Path $RepoRoot 'skills')    (Join-Path $Dest 'skills')    $false)
[void](Install-Component 'commands'  (Join-Path $RepoRoot 'commands')  (Join-Path $Dest 'commands')  $false)
[void](Install-Component 'templates' (Join-Path $RepoRoot 'templates') (Join-Path $Dest 'templates') $false)
[void](Install-Component 'command-docs' (Join-Path $RepoRoot 'docs\commands') (Join-Path $Dest 'reference\commands') $false)
if ($Target -ne 'claude') {
    [void]$Summary.Manual.Add("Commands on $Target`: no native slash commands - open a file under '$Dest\commands' and paste its body as a prompt. See docs/COMMANDS.md.")
}

# --- Optional integrations (never fatal) ---
if ($WithGraphify)     { Integration-Graphify }
if ($WithObsidianWiki) { Integration-Obsidian }
if ($WithCompoundEng)  { Integration-Compound }

Show-Summary
Write-Host 'Done. See docs/INSTALLATION.md for next steps.' -ForegroundColor Green
