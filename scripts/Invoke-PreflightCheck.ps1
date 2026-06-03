<#
.SYNOPSIS
    Basic preflight check before running the toolkit.
#>

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$MainScript = Join-Path $ScriptRoot "DMTechToolkit.ps1"

Write-Host "DM Tech Toolkit Preflight Check" -ForegroundColor Cyan
Write-Host "PowerShell Version: $($PSVersionTable.PSVersion)"
Write-Host "Script Path: $MainScript"

if (Test-Path $MainScript) {
    Write-Host "Main script found: PASS" -ForegroundColor Green
} else {
    Write-Host "Main script found: FAIL" -ForegroundColor Red
}

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if ($isAdmin) {
    Write-Host "Administrator session: YES" -ForegroundColor Green
} else {
    Write-Host "Administrator session: NO - some checks may be limited" -ForegroundColor Yellow
}

$tokens = $null
$errors = $null
[System.Management.Automation.Language.Parser]::ParseFile($MainScript, [ref]$tokens, [ref]$errors) | Out-Null

if ($errors.Count -eq 0) {
    Write-Host "PowerShell syntax check: PASS" -ForegroundColor Green
} else {
    Write-Host "PowerShell syntax check: FAIL" -ForegroundColor Red
    $errors | Format-List
}
