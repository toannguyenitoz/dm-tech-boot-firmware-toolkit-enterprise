# DM Tech Boot & Firmware Toolkit Enterprise Edition v2.2

A practical Windows IT Support Level 2+ toolkit for firmware, boot, TPM, Secure Boot, BitLocker, Windows 11 readiness, device management, storage health, event logs, network diagnostics, reporting, and escalation evidence collection.

This project is designed as a real-world support utility and a professional GitHub portfolio project for IT roles in Australia.

## Target Roles

This repository is suitable for demonstrating skills relevant to:

- IT Support Level 2
- Desktop Support Engineer
- EUC Support Engineer
- Service Desk Escalation Analyst
- Junior Systems Administrator
- MSP Support Technician
- Windows Support Engineer
- Field Support Technician

## Key Capabilities

| Area | Capability |
|---|---|
| Firmware | Reboot to BIOS/UEFI, BIOS information, vendor detection |
| Security Baseline | TPM health, Secure Boot health, BitLocker status |
| Windows 11 | Readiness assessment for RAM, architecture, TPM, Secure Boot and firmware |
| Boot | Boot Configuration Data review |
| Hardware | Device Manager, Disk Management, storage health |
| Network | Adapter, IP, DNS, gateway and local connectivity diagnostics |
| Event Logs | Collect recent System and Application errors/warnings |
| Reporting | HTML support report |
| Escalation | Export diagnostic ZIP package |
| Safety | No telemetry, no password collection, no hidden downloads |

## Toolkit Menu

```text
1.  Reboot into BIOS/UEFI
2.  Open Advanced Startup Options
3.  Open System Information
4.  TPM Health Check
5.  Secure Boot Health Check
6.  BIOS / Firmware Information
7.  Boot Configuration Review
8.  BitLocker Status
9.  Windows 11 Readiness Assessment
10. Storage Health Check
11. Open Device Manager
12. Open Disk Management
13. Network Diagnostics
14. Event Log Collection
15. Generate HTML Report
16. Export Diagnostic Package
17. Safety & Trust Information
18. Exit
```

## Why This Toolkit Exists

Many Windows support escalations are related to firmware, boot mode, encryption, hardware readiness, storage failure, driver state, or configuration drift.

Common real-world scenarios include:

- Windows cannot boot after SSD cloning
- Windows 11 upgrade is blocked
- BitLocker recovery appears after BIOS update
- Secure Boot is disabled after firmware reset
- TPM is unavailable, disabled, or not ready
- Device Manager shows unknown hardware
- Disk health needs quick triage
- A support technician needs evidence before escalation
- A user reports network connectivity issues
- A Level 2 technician needs a clean diagnostic package

## Repository Structure

```text
dm-tech-boot-firmware-toolkit-enterprise-v2.2/
├── README.md
├── LICENSE
├── SECURITY.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── SUPPORT.md
├── .gitignore
├── .github/
│   └── workflows/
│       └── powershell-validation.yml
├── scripts/
│   ├── Start-DMTechToolkit.bat
│   ├── DMTechToolkit.ps1
│   ├── Generate-System-Report.ps1
│   ├── Export-Diagnostic-Package.ps1
│   └── Invoke-PreflightCheck.ps1
├── docs/
│   ├── Admin-Rights-and-Execution-Policy.md
│   ├── BIOS-UEFI-Troubleshooting.md
│   ├── BitLocker-Recovery-Guide.md
│   ├── Boot-Configuration-Review.md
│   ├── Event-Log-Collection.md
│   ├── Network-Diagnostics.md
│   ├── Secure-Boot-Guide.md
│   ├── Storage-Health-Check.md
│   ├── TPM-Health-Check.md
│   ├── Windows-11-Readiness.md
│   └── Safety-and-Trust.md
├── examples/
│   ├── escalation-notes-template.md
│   ├── sample-diagnostic-summary.md
│   └── sample-helpdesk-ticket.md
├── reports/
│   └── sample-report.html
├── logs/
│   └── .gitkeep
├── screenshots/
│   └── .gitkeep
├── tests/
│   └── basic-script-checklist.md
└── assets/
    └── .gitkeep
```


## v2.2 Menu Input Fix

Version 2.2 replaces the old `Read-Host` pause behaviour with a more reliable `Console.ReadKey()` pause and a validated menu input function.

This fixes a real-world usability issue where, after pressing Enter to return to the menu, the next selected option could appear to be ignored and the technician had to type the same option again.

The toolkit now:

- Clears leftover console input after pause
- Accepts only valid numeric menu choices
- Ignores blank input safely
- Trims accidental spaces
- Prevents accidental double-entry behaviour
## How to Run

### Recommended Method

1. Download or clone the repository.
2. Open the `scripts` folder.
3. Right-click `Start-DMTechToolkit.bat`.
4. Select **Run as administrator**.

### PowerShell Method

Open PowerShell as Administrator:

```powershell
cd scripts
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\DMTechToolkit.ps1
```

The execution policy change above applies only to the current PowerShell session.

## Security and Privacy

This toolkit is intentionally transparent.

It does not:

- Collect passwords
- Read browser cookies
- Read saved credentials
- Upload files
- Contact external servers
- Install services
- Create scheduled tasks
- Disable Windows Defender
- Disable firewall
- Modify BitLocker configuration
- Modify BCD entries automatically
- Change registry settings silently

It does:

- Open built-in Windows consoles
- Run local diagnostic commands
- Generate local reports
- Write local logs
- Export a local diagnostic ZIP package when selected by the user

## Important Operational Notes

### Administrator Rights

Some checks work better with Administrator rights, especially:

- Reboot into BIOS/UEFI
- Secure Boot health check
- Boot Configuration review
- BitLocker status
- Event log collection
- Diagnostic package export

### TPM Health Check

The toolkit uses multiple methods:

1. `Get-Tpm`
2. CIM/WMI fallback through `root\CIMV2\Security\MicrosoftTpm`
3. TPM Management Console fallback

This makes the check more resilient across different Windows builds and enterprise environments.

### Secure Boot Check

`Confirm-SecureBootUEFI` works on UEFI systems. On Legacy BIOS systems, it may return an error. The toolkit handles this gracefully and explains possible causes.

### BitLocker Status

The toolkit displays BitLocker information only. It does not suspend, enable, disable, decrypt, or modify BitLocker.

### Boot Configuration

The toolkit displays BCD information only. It does not edit boot entries.

## Suggested GitHub Topics

```text
it-support
windows-support
desktop-support
level-2-support
windows-11
uefi
secure-boot
tpm
bitlocker
bios
powershell
system-administration
windows-troubleshooting
technical-support
australia-it
euc-support
msp
```

## Portfolio Value

This project demonstrates:

- PowerShell scripting
- Windows administration
- Troubleshooting workflow
- Security awareness
- Diagnostic automation
- Evidence collection
- Documentation quality
- Professional repository structure
- Practical IT Support Level 2 thinking

## Disclaimer

Use this toolkit only on devices you own or are authorised to support. Always review scripts before running them in production environments.
