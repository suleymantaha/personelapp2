# Standard Project Quality Gate (delegates to global quality-harness engine)
param(
    [switch]$Fast,
    [switch]$Full,
    [switch]$Json
)
$ErrorActionPreference = "Stop"
$engine = Join-Path $env:USERPROFILE ".gemini\config\skills\quality-harness\scripts\verify-project.js"
if (-not (Test-Path $engine)) {
    Write-Error "Global quality-harness engine not found: $engine"
    exit 2
}
$projectRoot = Split-Path -Parent $PSScriptRoot
$argsList = @($engine, $projectRoot)
if ($Fast) { $argsList += "--fast" }
if ($Full) { $argsList += "--full" }
if ($Json) { $argsList += "--json" }
& node @argsList
exit $LASTEXITCODE
