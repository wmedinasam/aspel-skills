# Instala las skills de este repo en el directorio de skills de un agente (Windows).
# Uso: .\install.ps1 <claude|codex|opencode|agents|all|RUTA>
# Omite las skills marcadas como borrador (archivo .draft en su carpeta).
param([Parameter(Mandatory = $true)][string]$Target)
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $MyInvocation.MyCommand.Path

function Get-TargetDir([string]$t) {
  switch ($t) {
    'claude'   { if ($env:CLAUDE_HOME) { Join-Path $env:CLAUDE_HOME 'skills' } else { Join-Path $HOME '.claude\skills' } }
    'codex'    { if ($env:CODEX_HOME) { Join-Path $env:CODEX_HOME 'skills' } else { Join-Path $HOME '.codex\skills' } }
    'opencode' { Join-Path $HOME '.config\opencode\skills' }
    'agents'   { Join-Path $HOME '.agents\skills' }
    default    { $t }
  }
}

function Install-To([string]$Dest) {
  New-Item -ItemType Directory -Force -Path $Dest | Out-Null
  Get-ChildItem -Path $Repo -Directory | ForEach-Object {
    if (-not (Test-Path (Join-Path $_.FullName 'SKILL.md'))) { return }
    if (Test-Path (Join-Path $_.FullName '.draft')) { Write-Host "  omitida (borrador): $($_.Name)"; return }
    $out = Join-Path $Dest $_.Name
    if (Test-Path $out) { Remove-Item -Recurse -Force $out }
    Copy-Item -Recurse -Path $_.FullName -Destination $out
    Write-Host "  instalada: $($_.Name) -> $out"
  }
}

$targets = if ($Target -eq 'all') { 'claude', 'codex', 'opencode', 'agents' } else { $Target }
foreach ($t in $targets) {
  Write-Host "[$t]"
  Install-To (Get-TargetDir $t)
}
