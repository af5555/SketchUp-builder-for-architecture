param(
  [string]$SketchUpVersion
)

$ErrorActionPreference = "Stop"

$sourceRoot = Join-Path $PSScriptRoot "plugin"
$loader = Join-Path $sourceRoot "codex_su_bridge.rb"
$folder = Join-Path $sourceRoot "codex_su_bridge"

if (!(Test-Path $loader) -or !(Test-Path $folder)) {
  throw "Plugin files were not found under: $sourceRoot"
}

$sketchupRoot = Join-Path $env:APPDATA "SketchUp"
if (!(Test-Path $sketchupRoot)) {
  throw "SketchUp settings folder was not found: $sketchupRoot"
}

if ($SketchUpVersion) {
  $versionFolder = Join-Path $sketchupRoot $SketchUpVersion
  $candidates = @(Get-Item $versionFolder -ErrorAction Stop)
} else {
  $candidates = Get-ChildItem $sketchupRoot -Directory -Filter "SketchUp *" | Sort-Object Name -Descending
}

foreach ($candidate in $candidates) {
  $pluginsDir = Join-Path $candidate.FullName "SketchUp\Plugins"
  if (Test-Path $pluginsDir) {
    Copy-Item $loader $pluginsDir -Force
    Copy-Item $folder $pluginsDir -Recurse -Force
    Write-Host "Installed Codex SketchUp Bridge to:"
    Write-Host $pluginsDir
    Write-Host ""
    Write-Host "Restart SketchUp, then use Extensions > Codex SketchUp Bridge > Start Listening."
    exit 0
  }
}

throw "No SketchUp Plugins folder was found under: $sketchupRoot"

