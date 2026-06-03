<#
.SYNOPSIS
    Standalone HTML report generator for DM Tech Toolkit.
#>

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$MainScript = Join-Path $ScriptRoot "DMTechToolkit.ps1"

Write-Host "For the full report workflow, run DMTechToolkit.ps1 and select option 15."
Write-Host "This standalone file exists for repository clarity and future modularisation."
Write-Host ""
Write-Host "Main toolkit path: $MainScript"
