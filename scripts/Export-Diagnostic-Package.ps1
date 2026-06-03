<#
.SYNOPSIS
    Standalone diagnostic package exporter note.
#>

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$MainScript = Join-Path $ScriptRoot "DMTechToolkit.ps1"

Write-Host "For the full diagnostic export workflow, run DMTechToolkit.ps1 and select option 16."
Write-Host "This standalone file exists for repository clarity and future modularisation."
Write-Host ""
Write-Host "Main toolkit path: $MainScript"
