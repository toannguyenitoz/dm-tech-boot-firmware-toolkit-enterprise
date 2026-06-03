<#
.SYNOPSIS
    DM Tech Boot & Firmware Toolkit Enterprise Edition v2.2

.DESCRIPTION
    A menu-driven Windows IT Support Level 2+ toolkit for BIOS, UEFI, TPM,
    Secure Boot, BitLocker, Windows 11 readiness, boot configuration, storage,
    network diagnostics, event logs, reporting and escalation evidence collection.

.SECURITY
    This toolkit runs local diagnostic commands only.
    It does not upload data, collect passwords, install services or modify BitLocker/BCD.

.AUTHOR
    Tony Nguyen - Adelaide, South Australia
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Continue"

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptRoot
$LogDir = Join-Path $RepoRoot "logs"
$ReportDir = Join-Path $RepoRoot "reports"
$LogFile = Join-Path $LogDir "Toolkit.log"

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null

function Write-Log {
    param(
        [Parameter(Mandatory=$true)][string]$Message,
        [ValidateSet("INFO","WARN","ERROR","ACTION")][string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] [$Level] $Message"
    Add-Content -Path $LogFile -Value $line
}

function Test-IsAdmin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Clear-ConsoleInputBuffer {
    <#
    Clears any leftover keyboard input from the console buffer.
    This prevents the next menu prompt from accidentally consuming an old Enter key.
    #>
    try {
        if (-not [Console]::IsInputRedirected) {
            while ([Console]::KeyAvailable) {
                [void][Console]::ReadKey($true)
            }
        }
    } catch {
        # Ignore buffer clearing errors in non-standard hosts.
    }
}

function Pause-Toolkit {
    <#
    Uses Console.ReadKey instead of Read-Host.
    This avoids a common menu issue where the next selection appears to be ignored
    after returning from a completed command.
    #>
    Write-Host ""
    Write-Host "Press Enter to return to the menu..." -ForegroundColor DarkGray

    try {
        Clear-ConsoleInputBuffer
        do {
            $key = [Console]::ReadKey($true)
        } until ($key.Key -eq [ConsoleKey]::Enter)
        Clear-ConsoleInputBuffer
    } catch {
        # Fallback for hosts that do not support Console.ReadKey.
        [void](Read-Host "Press Enter to return to the menu")
    }
}

function Read-MenuChoice {
    param(
        [Parameter(Mandatory=$true)]
        [int]$Min,

        [Parameter(Mandatory=$true)]
        [int]$Max
    )

    while ($true) {
        $rawChoice = Read-Host "Select option"
        $choice = "$rawChoice".Trim()

        if ([string]::IsNullOrWhiteSpace($choice)) {
            Write-Host "No option entered. Please type a number from $Min to $Max." -ForegroundColor Yellow
            continue
        }

        if ($choice -notmatch '^\d+$') {
            Write-Host "Invalid input. Please type a number from $Min to $Max." -ForegroundColor Yellow
            continue
        }

        $number = [int]$choice
        if ($number -lt $Min -or $number -gt $Max) {
            Write-Host "Invalid option. Please type a number from $Min to $Max." -ForegroundColor Yellow
            continue
        }

        return $choice
    }
}

function Show-Header {
    Clear-Host
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "   DM Tech Boot & Firmware Toolkit Enterprise Edition v2.2" -ForegroundColor Cyan
    Write-Host "   Windows IT Support Level 2+" -ForegroundColor Cyan
    Write-Host "============================================================" -ForegroundColor Cyan

    if (Test-IsAdmin) {
        Write-Host "Privilege : Administrator" -ForegroundColor Green
    } else {
        Write-Host "Privilege : Standard user. Some checks may be limited." -ForegroundColor Yellow
    }

    Write-Host "Log file  : $LogFile" -ForegroundColor DarkGray
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Invoke-ToolkitAction {
    param(
        [Parameter(Mandatory=$true)][string]$ActionName,
        [Parameter(Mandatory=$true)][scriptblock]$Action
    )

    Write-Log -Level "ACTION" -Message $ActionName

    try {
        & $Action
    } catch {
        Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
        Write-Log -Level "ERROR" -Message "$ActionName failed: $($_.Exception.Message)"
    }
}

function Get-ComputerSummary {
    $computer = Get-CimInstance Win32_ComputerSystem
    $os = Get-CimInstance Win32_OperatingSystem
    $bios = Get-CimInstance Win32_BIOS
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Manufacturer = $computer.Manufacturer
        Model = $computer.Model
        RAM_GB = [math]::Round($computer.TotalPhysicalMemory / 1GB, 2)
        OS = $os.Caption
        OSVersion = $os.Version
        Architecture = $os.OSArchitecture
        CPU = $cpu.Name
        BIOSVersion = $bios.SMBIOSBIOSVersion
        BIOSReleaseDate = $bios.ReleaseDate
    }
}

function Reboot-IntoFirmware {
    Write-Host "This will restart the computer directly into BIOS/UEFI firmware settings." -ForegroundColor Yellow
    Write-Host "Save all work before continuing." -ForegroundColor Yellow
    Write-Host ""

    if (-not (Test-IsAdmin)) {
        Write-Host "Administrator rights are required for this action." -ForegroundColor Red
        Write-Log -Level "WARN" -Message "Firmware reboot blocked because session is not elevated."
        return
    }

    $confirm = Read-Host "Type REBOOT to continue"
    if ($confirm -eq "REBOOT") {
        Write-Log -Level "ACTION" -Message "User confirmed reboot into firmware."
        shutdown.exe /r /fw /t 0
    } else {
        Write-Host "Cancelled." -ForegroundColor Yellow
        Write-Log -Level "INFO" -Message "Firmware reboot cancelled by user."
    }
}

function Open-AdvancedStartup {
    Write-Host "Opening Windows Recovery settings..." -ForegroundColor Cyan
    Start-Process "ms-settings:recovery"
}

function Open-SystemInformation {
    Write-Host "Opening Microsoft System Information..." -ForegroundColor Cyan
    Start-Process "msinfo32.exe"
}

function Get-TPMHealthObject {
    $result = [ordered]@{
        Method = "Unknown"
        Present = "Unknown"
        Ready = "Unknown"
        Enabled = "Unknown"
        Activated = "Unknown"
        ManufacturerVersion = "Unknown"
        ManufacturerId = "Unknown"
        Status = "Unknown"
        Notes = ""
    }

    try {
        if (Get-Command Get-Tpm -ErrorAction SilentlyContinue) {
            $tpm = Get-Tpm
            $result.Method = "Get-Tpm"
            $result.Present = $tpm.TpmPresent
            $result.Ready = $tpm.TpmReady
            $result.Enabled = $tpm.TpmEnabled
            $result.Activated = $tpm.TpmActivated
            $result.ManufacturerVersion = $tpm.ManufacturerVersion
            $result.ManufacturerId = $tpm.ManufacturerId

            if ($tpm.TpmPresent -and $tpm.TpmReady -and $tpm.TpmEnabled) {
                $result.Status = "Healthy"
            } elseif ($tpm.TpmPresent) {
                $result.Status = "Present but not fully ready"
            } else {
                $result.Status = "Not detected"
            }

            return [PSCustomObject]$result
        }
    } catch {
        $result.Notes += "Get-Tpm failed: $($_.Exception.Message). "
    }

    try {
        $wmiTpm = Get-CimInstance -Namespace "root\CIMV2\Security\MicrosoftTpm" -ClassName "Win32_Tpm" -ErrorAction Stop
        $result.Method = "CIM/WMI Win32_Tpm"
        $result.Present = $true

        try { $result.Enabled = $wmiTpm.IsEnabled().IsEnabled } catch {}
        try { $result.Activated = $wmiTpm.IsActivated().IsActivated } catch {}
        try { $result.Ready = $wmiTpm.IsOwned().IsOwned } catch {}

        $result.ManufacturerVersion = $wmiTpm.ManufacturerVersion
        $result.ManufacturerId = $wmiTpm.ManufacturerId
        $result.Status = "Detected through CIM/WMI"
        return [PSCustomObject]$result
    } catch {
        $result.Notes += "CIM/WMI TPM query failed: $($_.Exception.Message). "
    }

    $result.Status = "Unknown or unavailable"
    return [PSCustomObject]$result
}

function Check-TPMStatus {
    Write-Host "TPM Health Check" -ForegroundColor Cyan
    Write-Host "This check uses Get-Tpm first, then CIM/WMI fallback if needed." -ForegroundColor DarkGray
    Write-Host ""

    $tpmResult = Get-TPMHealthObject
    $tpmResult | Format-List

    if ($tpmResult.Status -eq "Unknown or unavailable" -or $tpmResult.Present -eq $false) {
        Write-Host "Opening TPM Management Console for manual verification..." -ForegroundColor Yellow
        try {
            Start-Process "tpm.msc"
        } catch {
            Write-Host "Unable to open TPM Management Console." -ForegroundColor Red
        }
    }

    Write-Host ""
    Write-Host "Support interpretation:" -ForegroundColor Cyan
    Write-Host "- Present=True means TPM is detected."
    Write-Host "- Ready=True usually means Windows can use TPM."
    Write-Host "- If TPM is unavailable, check BIOS/UEFI settings for TPM, fTPM, PTT, or Security Chip."
    Write-Host "- Do not clear TPM unless BitLocker recovery keys are confirmed."
}

function Get-SecureBootHealthObject {
    $result = [ordered]@{
        SecureBoot = "Unknown"
        FirmwareMode = "Unknown"
        Status = "Unknown"
        Notes = ""
    }

    try {
        $firmware = (Get-ComputerInfo -Property BiosFirmwareType -ErrorAction Stop).BiosFirmwareType
        $result.FirmwareMode = $firmware
    } catch {
        $result.Notes += "Unable to determine firmware mode. "
    }

    try {
        $sb = Confirm-SecureBootUEFI -ErrorAction Stop
        $result.SecureBoot = $sb
        if ($sb) {
            $result.Status = "Enabled"
        } else {
            $result.Status = "Supported but disabled"
        }
    } catch {
        $result.Status = "Unknown or unsupported"
        $result.Notes += "Confirm-SecureBootUEFI failed: $($_.Exception.Message)"
    }

    [PSCustomObject]$result
}

function Check-SecureBoot {
    Write-Host "Secure Boot Health Check" -ForegroundColor Cyan
    Write-Host ""

    $secureBoot = Get-SecureBootHealthObject
    $secureBoot | Format-List

    Write-Host "Support interpretation:" -ForegroundColor Cyan
    Write-Host "- Secure Boot usually requires UEFI firmware mode."
    Write-Host "- Legacy BIOS systems may not support this check."
    Write-Host "- Before enabling Secure Boot, confirm BitLocker recovery key availability."
}

function Check-BIOSVersion {
    Write-Host "BIOS / Firmware Information" -ForegroundColor Cyan
    Write-Host ""

    $bios = Get-CimInstance -ClassName Win32_BIOS
    $computer = Get-CimInstance -ClassName Win32_ComputerSystem

    $vendor = $computer.Manufacturer
    $vendorHint = "Generic"

    if ($vendor -match "Dell") { $vendorHint = "Dell device detected. Dell Command Update may be useful in enterprise environments." }
    elseif ($vendor -match "HP|Hewlett") { $vendorHint = "HP device detected. HP Image Assistant may be useful in enterprise environments." }
    elseif ($vendor -match "Lenovo") { $vendorHint = "Lenovo device detected. Lenovo Commercial Vantage may be useful in enterprise environments." }

    [PSCustomObject]@{
        Manufacturer = $computer.Manufacturer
        Model = $computer.Model
        BIOSManufacturer = $bios.Manufacturer
        BIOSVersion = $bios.SMBIOSBIOSVersion
        ReleaseDate = $bios.ReleaseDate
        SerialNumber = $bios.SerialNumber
        VendorSupportHint = $vendorHint
    } | Format-List
}

function Check-BootConfiguration {
    Write-Host "Boot Configuration Review" -ForegroundColor Cyan
    Write-Host "This displays BCD information only. It does not modify boot entries." -ForegroundColor Yellow
    Write-Host ""

    try {
        bcdedit.exe
    } catch {
        Write-Host "Unable to read BCD configuration. Try running as Administrator." -ForegroundColor Red
    }
}

function Check-BitLockerStatus {
    Write-Host "BitLocker Status" -ForegroundColor Cyan
    Write-Host "Read-only check. This toolkit does not modify BitLocker." -ForegroundColor DarkGray
    Write-Host ""

    try {
        if (Get-Command Get-BitLockerVolume -ErrorAction SilentlyContinue) {
            Get-BitLockerVolume |
                Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage, LockStatus |
                Format-Table -AutoSize
        } else {
            Write-Host "Get-BitLockerVolume command is not available on this system." -ForegroundColor Yellow
            manage-bde.exe -status
        }
    } catch {
        Write-Host "BitLocker status check failed. Try running as Administrator." -ForegroundColor Yellow
        Write-Log -Level "WARN" -Message "BitLocker status check failed: $($_.Exception.Message)"
    }
}

function Check-Windows11Readiness {
    Write-Host "Windows 11 Readiness Assessment" -ForegroundColor Cyan
    Write-Host "This is a practical IT support triage check, not an official Microsoft verdict." -ForegroundColor DarkGray
    Write-Host ""

    $summary = Get-ComputerSummary
    $tpm = Get-TPMHealthObject
    $secureBoot = Get-SecureBootHealthObject

    $ramPass = [double]$summary.RAM_GB -ge 4
    $archPass = $summary.Architecture -like "*64*"
    $tpmPass = ($tpm.Present -eq $true -or $tpm.Present -eq "True") -and ($tpm.Ready -eq $true -or $tpm.Ready -eq "True" -or $tpm.Status -like "*Detected*")
    $secureBootPass = $secureBoot.SecureBoot -eq $true -or $secureBoot.SecureBoot -eq "True"

    $rows = @(
        [PSCustomObject]@{ Check="64-bit Architecture"; Result=if($archPass){"PASS"}else{"FAIL"}; Detail=$summary.Architecture },
        [PSCustomObject]@{ Check="RAM >= 4GB"; Result=if($ramPass){"PASS"}else{"FAIL"}; Detail="$($summary.RAM_GB) GB" },
        [PSCustomObject]@{ Check="TPM Present/Ready"; Result=if($tpmPass){"PASS/WARN"}else{"FAIL/UNKNOWN"}; Detail=$tpm.Status },
        [PSCustomObject]@{ Check="Secure Boot"; Result=if($secureBootPass){"PASS"}else{"WARN/UNKNOWN"}; Detail=$secureBoot.Status },
        [PSCustomObject]@{ Check="Firmware Mode"; Result="INFO"; Detail=$secureBoot.FirmwareMode },
        [PSCustomObject]@{ Check="CPU"; Result="INFO"; Detail=$summary.CPU }
    )

    $rows | Format-Table -AutoSize

    Write-Host ""
    Write-Host "Recommendation:" -ForegroundColor Cyan
    Write-Host "- If TPM or Secure Boot is unavailable, check BIOS/UEFI settings."
    Write-Host "- Confirm BitLocker recovery key before changing TPM or Secure Boot settings."
    Write-Host "- Use vendor tools for firmware updates in business environments."
}

function Check-StorageHealth {
    Write-Host "Storage Health Check" -ForegroundColor Cyan
    Write-Host ""

    try {
        Write-Host "Physical disk summary:" -ForegroundColor Cyan
        Get-PhysicalDisk |
            Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus, Size |
            Format-Table -AutoSize
    } catch {
        Write-Host "Get-PhysicalDisk unavailable or restricted. Using Win32_DiskDrive fallback." -ForegroundColor Yellow
        Get-CimInstance Win32_DiskDrive |
            Select-Object Model, InterfaceType, MediaType, Status, Size |
            Format-Table -AutoSize
    }

    Write-Host ""
    Write-Host "Logical volumes:" -ForegroundColor Cyan
    try {
        Get-Volume |
            Select-Object DriveLetter, FileSystemLabel, FileSystem, HealthStatus, SizeRemaining, Size |
            Format-Table -AutoSize
    } catch {
        Get-CimInstance Win32_LogicalDisk |
            Select-Object DeviceID, VolumeName, FileSystem, FreeSpace, Size |
            Format-Table -AutoSize
    }
}

function Open-DeviceManager {
    Write-Host "Opening Device Manager..." -ForegroundColor Cyan
    Start-Process "devmgmt.msc"
}

function Open-DiskManagement {
    Write-Host "Opening Disk Management..." -ForegroundColor Cyan
    Start-Process "diskmgmt.msc"
}

function Run-NetworkDiagnostics {
    Write-Host "Network Diagnostics" -ForegroundColor Cyan
    Write-Host ""

    Write-Host "IP configuration:" -ForegroundColor Cyan
    Get-NetIPConfiguration | Format-List

    Write-Host "DNS server addresses:" -ForegroundColor Cyan
    Get-DnsClientServerAddress -AddressFamily IPv4 | Format-Table -AutoSize

    Write-Host "Adapter status:" -ForegroundColor Cyan
    Get-NetAdapter | Select-Object Name, InterfaceDescription, Status, LinkSpeed, MacAddress | Format-Table -AutoSize

    Write-Host "Default gateway test:" -ForegroundColor Cyan
    try {
        $route = Get-NetRoute -DestinationPrefix "0.0.0.0/0" |
            Sort-Object RouteMetric |
            Select-Object -First 1

        if ($null -ne $route -and $null -ne $route.NextHop) {
            Write-Host "Default Gateway: $($route.NextHop)"
            Test-Connection -ComputerName $route.NextHop -Count 2 -ErrorAction SilentlyContinue
        } else {
            Write-Host "No default gateway found." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Gateway test failed: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

function Collect-EventLogs {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $eventDir = Join-Path $ReportDir "event-log-collection-$timestamp"
    New-Item -ItemType Directory -Force -Path $eventDir | Out-Null

    Write-Host "Collecting recent System and Application event logs..." -ForegroundColor Cyan
    Write-Host "Output folder: $eventDir" -ForegroundColor DarkGray

    $systemPath = Join-Path $eventDir "System-Errors-Warnings.csv"
    $appPath = Join-Path $eventDir "Application-Errors-Warnings.csv"

    try {
        Get-WinEvent -FilterHashtable @{LogName="System"; Level=1,2,3; StartTime=(Get-Date).AddDays(-7)} -MaxEvents 200 |
            Select-Object TimeCreated, ProviderName, Id, LevelDisplayName, Message |
            Export-Csv -Path $systemPath -NoTypeInformation -Encoding UTF8
        Write-Host "System log exported: $systemPath" -ForegroundColor Green
    } catch {
        Write-Host "System log export failed. Try running as Administrator." -ForegroundColor Yellow
    }

    try {
        Get-WinEvent -FilterHashtable @{LogName="Application"; Level=1,2,3; StartTime=(Get-Date).AddDays(-7)} -MaxEvents 200 |
            Select-Object TimeCreated, ProviderName, Id, LevelDisplayName, Message |
            Export-Csv -Path $appPath -NoTypeInformation -Encoding UTF8
        Write-Host "Application log exported: $appPath" -ForegroundColor Green
    } catch {
        Write-Host "Application log export failed. Try running as Administrator." -ForegroundColor Yellow
    }
}

function Convert-SectionToHtml {
    param(
        [Parameter(Mandatory=$true)][string]$Title,
        [Parameter(Mandatory=$true)][string]$Body
    )

    return @"
<div class="card">
<h2>$Title</h2>
$Body
</div>
"@
}

function Generate-SystemReport {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $reportPath = Join-Path $ReportDir "DMTech-Enterprise-SystemReport-$timestamp.html"

    Write-Host "Generating HTML report..." -ForegroundColor Cyan

    $summary = Get-ComputerSummary
    $tpm = Get-TPMHealthObject
    $secureBoot = Get-SecureBootHealthObject

    $bios = Get-CimInstance Win32_BIOS | Select-Object Manufacturer, SMBIOSBIOSVersion, ReleaseDate, SerialNumber
    $disks = Get-CimInstance Win32_DiskDrive | Select-Object Model, InterfaceType, MediaType, Status, Size
    $netAdapters = Get-NetAdapter -ErrorAction SilentlyContinue | Select-Object Name, InterfaceDescription, Status, LinkSpeed
    $ipConfig = Get-NetIPConfiguration -ErrorAction SilentlyContinue | Select-Object InterfaceAlias, IPv4Address, IPv4DefaultGateway, DNSServer

    $summaryHtml = $summary | ConvertTo-Html -Fragment
    $tpmHtml = $tpm | ConvertTo-Html -Fragment
    $secureBootHtml = $secureBoot | ConvertTo-Html -Fragment
    $biosHtml = $bios | ConvertTo-Html -Fragment
    $diskHtml = $disks | ConvertTo-Html -Fragment
    $netHtml = $netAdapters | ConvertTo-Html -Fragment
    $ipHtml = $ipConfig | ConvertTo-Html -Fragment

    $html = @"
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>DM Tech Enterprise System Report</title>
<style>
body { font-family: Arial, sans-serif; margin: 30px; background: #f8fafc; color: #111827; }
h1 { color: #0f4c81; }
h2 { color: #1d4ed8; border-bottom: 1px solid #d1d5db; padding-bottom: 6px; }
.card { background: #ffffff; border: 1px solid #e5e7eb; border-radius: 10px; padding: 18px; margin-bottom: 16px; box-shadow: 0 1px 3px rgba(0,0,0,0.05); }
table { border-collapse: collapse; width: 100%; background: white; margin-top: 8px; }
th, td { border: 1px solid #d1d5db; padding: 8px; text-align: left; vertical-align: top; }
th { background: #e5eefc; }
.warning { color: #b45309; font-weight: bold; }
.footer { color: #6b7280; font-size: 12px; margin-top: 30px; }
</style>
</head>
<body>
<h1>DM Tech Boot & Firmware Toolkit Enterprise Report</h1>
<p><strong>Generated:</strong> $(Get-Date)</p>
<p class="warning">Review this report before sharing externally. It may include device and network details.</p>

$(Convert-SectionToHtml -Title "Computer Summary" -Body $summaryHtml)
$(Convert-SectionToHtml -Title "TPM Health" -Body $tpmHtml)
$(Convert-SectionToHtml -Title "Secure Boot Health" -Body $secureBootHtml)
$(Convert-SectionToHtml -Title "BIOS / Firmware" -Body $biosHtml)
$(Convert-SectionToHtml -Title "Storage" -Body $diskHtml)
$(Convert-SectionToHtml -Title "Network Adapters" -Body $netHtml)
$(Convert-SectionToHtml -Title "IP Configuration" -Body $ipHtml)

<div class="card">
<h2>Security Statement</h2>
<p>This report was generated locally. The toolkit does not upload data or connect to external servers.</p>
</div>

<p class="footer">DM Tech Boot & Firmware Toolkit Enterprise Edition v2.2</p>
</body>
</html>
"@

    $html | Out-File -FilePath $reportPath -Encoding UTF8
    Write-Host "Report created:" -ForegroundColor Green
    Write-Host $reportPath
    Write-Log -Level "INFO" -Message "Generated HTML report: $reportPath"
}

function Export-DiagnosticPackage {
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $diagDir = Join-Path $ReportDir "diagnostic-package-$timestamp"
    $zipPath = Join-Path $ReportDir "DMTech-Enterprise-DiagnosticPackage-$timestamp.zip"

    New-Item -ItemType Directory -Force -Path $diagDir | Out-Null

    Write-Host "Exporting diagnostic package..." -ForegroundColor Cyan
    Write-Host "Review all files before sharing externally." -ForegroundColor Yellow

    try { systeminfo.exe | Out-File (Join-Path $diagDir "systeminfo.txt") -Encoding UTF8 } catch {}
    try { bcdedit.exe | Out-File (Join-Path $diagDir "bcdedit.txt") -Encoding UTF8 } catch {}
    try { Get-ComputerSummary | Format-List | Out-File (Join-Path $diagDir "computer-summary.txt") -Encoding UTF8 } catch {}
    try { Get-TPMHealthObject | Format-List | Out-File (Join-Path $diagDir "tpm-health.txt") -Encoding UTF8 } catch {}
    try { Get-SecureBootHealthObject | Format-List | Out-File (Join-Path $diagDir "secureboot-health.txt") -Encoding UTF8 } catch {}
    try { Get-CimInstance Win32_BIOS | Format-List | Out-File (Join-Path $diagDir "bios.txt") -Encoding UTF8 } catch {}
    try { Get-BitLockerVolume | Format-List | Out-File (Join-Path $diagDir "bitlocker.txt") -Encoding UTF8 } catch {}
    try { Get-PhysicalDisk | Format-Table -AutoSize | Out-File (Join-Path $diagDir "physical-disks.txt") -Encoding UTF8 } catch {}
    try { Get-Volume | Format-Table -AutoSize | Out-File (Join-Path $diagDir "volumes.txt") -Encoding UTF8 } catch {}
    try { Get-NetIPConfiguration | Format-List | Out-File (Join-Path $diagDir "network-ipconfig.txt") -Encoding UTF8 } catch {}
    try { Get-NetAdapter | Format-Table -AutoSize | Out-File (Join-Path $diagDir "network-adapters.txt") -Encoding UTF8 } catch {}
    try { ipconfig.exe /all | Out-File (Join-Path $diagDir "ipconfig-all.txt") -Encoding UTF8 } catch {}

    try {
        Get-WinEvent -FilterHashtable @{LogName="System"; Level=1,2,3; StartTime=(Get-Date).AddDays(-7)} -MaxEvents 100 |
            Select-Object TimeCreated, ProviderName, Id, LevelDisplayName, Message |
            Export-Csv -Path (Join-Path $diagDir "system-events.csv") -NoTypeInformation -Encoding UTF8
    } catch {}

    try {
        Get-WinEvent -FilterHashtable @{LogName="Application"; Level=1,2,3; StartTime=(Get-Date).AddDays(-7)} -MaxEvents 100 |
            Select-Object TimeCreated, ProviderName, Id, LevelDisplayName, Message |
            Export-Csv -Path (Join-Path $diagDir "application-events.csv") -NoTypeInformation -Encoding UTF8
    } catch {}

    try { Copy-Item -Path $LogFile -Destination (Join-Path $diagDir "Toolkit.log") -ErrorAction SilentlyContinue } catch {}

    Compress-Archive -Path (Join-Path $diagDir "*") -DestinationPath $zipPath -Force

    Write-Host "Diagnostic package created:" -ForegroundColor Green
    Write-Host $zipPath
    Write-Log -Level "INFO" -Message "Exported diagnostic package: $zipPath"
}

function Show-SafetyNotes {
    Write-Host "Safety & Trust Information" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "This toolkit:" -ForegroundColor Green
    Write-Host "- Runs local Windows diagnostic commands only"
    Write-Host "- Does not upload data"
    Write-Host "- Does not collect passwords"
    Write-Host "- Does not read browser cookies"
    Write-Host "- Does not install services"
    Write-Host "- Does not create scheduled tasks"
    Write-Host "- Does not disable Defender or firewall"
    Write-Host "- Does not modify BitLocker"
    Write-Host "- Does not modify BCD entries"
    Write-Host "- Does not clear TPM"
    Write-Host ""
    Write-Host "Before sharing reports:" -ForegroundColor Yellow
    Write-Host "- Review device serial number"
    Write-Host "- Review computer name"
    Write-Host "- Review IP configuration"
    Write-Host "- Review event log messages"
}

function Show-Menu {
    Show-Header
    Write-Host "1.  Reboot into BIOS/UEFI"
    Write-Host "2.  Open Advanced Startup Options"
    Write-Host "3.  Open System Information"
    Write-Host "4.  TPM Health Check"
    Write-Host "5.  Secure Boot Health Check"
    Write-Host "6.  BIOS / Firmware Information"
    Write-Host "7.  Boot Configuration Review"
    Write-Host "8.  BitLocker Status"
    Write-Host "9.  Windows 11 Readiness Assessment"
    Write-Host "10. Storage Health Check"
    Write-Host "11. Open Device Manager"
    Write-Host "12. Open Disk Management"
    Write-Host "13. Network Diagnostics"
    Write-Host "14. Event Log Collection"
    Write-Host "15. Generate HTML Report"
    Write-Host "16. Export Diagnostic Package"
    Write-Host "17. Safety & Trust Information"
    Write-Host "18. Exit"
    Write-Host ""
}

Write-Log -Level "INFO" -Message "Toolkit started."

do {
    Show-Menu
    $choice = Read-MenuChoice -Min 1 -Max 18

    switch ($choice) {
        "1"  { Invoke-ToolkitAction "Reboot into BIOS/UEFI" { Reboot-IntoFirmware }; Pause-Toolkit }
        "2"  { Invoke-ToolkitAction "Open Advanced Startup Options" { Open-AdvancedStartup }; Pause-Toolkit }
        "3"  { Invoke-ToolkitAction "Open System Information" { Open-SystemInformation }; Pause-Toolkit }
        "4"  { Invoke-ToolkitAction "TPM Health Check" { Check-TPMStatus }; Pause-Toolkit }
        "5"  { Invoke-ToolkitAction "Secure Boot Health Check" { Check-SecureBoot }; Pause-Toolkit }
        "6"  { Invoke-ToolkitAction "BIOS / Firmware Information" { Check-BIOSVersion }; Pause-Toolkit }
        "7"  { Invoke-ToolkitAction "Boot Configuration Review" { Check-BootConfiguration }; Pause-Toolkit }
        "8"  { Invoke-ToolkitAction "BitLocker Status" { Check-BitLockerStatus }; Pause-Toolkit }
        "9"  { Invoke-ToolkitAction "Windows 11 Readiness Assessment" { Check-Windows11Readiness }; Pause-Toolkit }
        "10" { Invoke-ToolkitAction "Storage Health Check" { Check-StorageHealth }; Pause-Toolkit }
        "11" { Invoke-ToolkitAction "Open Device Manager" { Open-DeviceManager }; Pause-Toolkit }
        "12" { Invoke-ToolkitAction "Open Disk Management" { Open-DiskManagement }; Pause-Toolkit }
        "13" { Invoke-ToolkitAction "Network Diagnostics" { Run-NetworkDiagnostics }; Pause-Toolkit }
        "14" { Invoke-ToolkitAction "Event Log Collection" { Collect-EventLogs }; Pause-Toolkit }
        "15" { Invoke-ToolkitAction "Generate HTML Report" { Generate-SystemReport }; Pause-Toolkit }
        "16" { Invoke-ToolkitAction "Export Diagnostic Package" { Export-DiagnosticPackage }; Pause-Toolkit }
        "17" { Invoke-ToolkitAction "Safety & Trust Information" { Show-SafetyNotes }; Pause-Toolkit }
        "18" { Write-Log -Level "INFO" -Message "Toolkit exited."; break }
    }
} while ($choice -ne "18")
