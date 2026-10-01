<#
.SYNOPSIS
  Wrapper that dispatches a task to the CodeBuddy / WorkBuddy CLI in non-interactive mode.

.DESCRIPTION
  The CLI path is resolved in this order:
    1. -Cli parameter
    2. $env:CODEBUDDY_CLI
    3. a few common install locations
    4. whatever `codebuddy` resolves to on PATH
  Nothing here is hard-coded to one machine.

.EXAMPLE
  .\cb.ps1 -Task "Read cowork/tasks/T-001-demo.md and execute it."
.EXAMPLE
  .\cb.ps1 -Task "Summarise assets/ into a one-page outline." -Model glm-5.1 -Json
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$Task,
  [string]$Model,
  [string]$Cli,
  [string]$WorkDir = (Split-Path $PSScriptRoot -Parent),
  [switch]$Json,
  [switch]$ReadOnly,
  [int]$TimeoutSec = 1800
)

$ErrorActionPreference = 'Stop'

function Resolve-CodeBuddyCli {
  param([string]$Explicit)

  if ($Explicit) {
    if (-not (Test-Path -LiteralPath $Explicit)) { throw "CodeBuddy CLI not found: $Explicit" }
    return $Explicit
  }

  if ($env:CODEBUDDY_CLI) {
    if (-not (Test-Path -LiteralPath $env:CODEBUDDY_CLI)) { throw "CODEBUDDY_CLI points to a missing file: $env:CODEBUDDY_CLI" }
    return $env:CODEBUDDY_CLI
  }

  $candidates = @(
    "$env:LOCALAPPDATA\Programs\WorkBuddy\resources\app.asar.unpacked\cli\bin\codebuddy",
    "$env:LOCALAPPDATA\WorkBuddy\resources\app.asar.unpacked\cli\bin\codebuddy",
    "$env:ProgramFiles\WorkBuddy\resources\app.asar.unpacked\cli\bin\codebuddy",
    "E:\workbuddy\resources\app.asar.unpacked\cli\bin\codebuddy",
    "D:\workbuddy\resources\app.asar.unpacked\cli\bin\codebuddy"
  )
  foreach ($c in $candidates) {
    if ($c -and (Test-Path -LiteralPath $c)) { return $c }
  }

  $onPath = Get-Command codebuddy -ErrorAction SilentlyContinue
  if ($onPath) { return $onPath.Source }

  throw "CodeBuddy CLI not found. Pass -Cli <path> or set `$env:CODEBUDDY_CLI."
}

$cliPath = Resolve-CodeBuddyCli -Explicit $Cli

# plan mode is read-only; acceptEdits lets the CLI write files
$permMode = if ($ReadOnly) { 'plan' } else { 'acceptEdits' }

$cliArgs = @($cliPath, '-p', $Task, '--permission-mode', $permMode)
if ($Model)   { $cliArgs += @('--model', $Model) }
if ($Json)    { $cliArgs += @('--output-format', 'json') }
if ($WorkDir) { $cliArgs += @('--add-dir', $WorkDir) }

Write-Host "[cb] cli     : $cliPath" -ForegroundColor DarkGray
Write-Host "[cb] workdir : $WorkDir" -ForegroundColor DarkGray
Write-Host "[cb] mode    : $permMode" -ForegroundColor DarkGray
Write-Host "[cb] task    : $Task" -ForegroundColor DarkGray

& node @cliArgs
exit $LASTEXITCODE