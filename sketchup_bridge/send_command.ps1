param(
  [Parameter(Mandatory = $true)]
  [string]$ScriptPath
)

$ErrorActionPreference = "Stop"

$commandsDir = Join-Path $PSScriptRoot "commands"
New-Item -ItemType Directory -Force $commandsDir | Out-Null

$source = Resolve-Path $ScriptPath
$baseName = Split-Path $source -Leaf
$stamp = Get-Date -Format "yyyyMMdd_HHmmss_fff"
$target = Join-Path $commandsDir "${stamp}_${baseName}"

Copy-Item $source $target -Force
Write-Host "Queued command:"
Write-Host $target

