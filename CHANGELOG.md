# Changelog

## 2.2.0 - Reliable Menu Input Fix

### Fixed
- Reworked menu input handling to prevent the next selected option from being ignored after returning to the menu.
- Replaced pause `Read-Host` with `Console.ReadKey()` for cleaner Enter handling.
- Added `Read-MenuChoice` validation to trim input, ignore blank entries, and accept only valid menu numbers.
- Removed smart queued-option behaviour from v2.1 because it did not address all console input timing issues.

### Changed
- Updated toolkit version from v2.1 to v2.2.
- Improved menu usability for fast technician workflows.


## 2.1.0 - Menu UX Fix

### Fixed
- Improved post-action pause behaviour.
- Users can now type the next menu option at the pause prompt.
- Prevents the common issue where the first typed number after an action is consumed by the pause prompt instead of the menu.

### Changed
- Updated toolkit version from v2.0 to v2.1.
- Improved menu return instructions for clearer IT support usability.


## 2.0.0 - Enterprise Edition

### Added
- Full enterprise-style PowerShell menu
- Improved TPM Health Check with Get-Tpm and CIM/WMI fallback
- Secure Boot Health Check
- BIOS / firmware information with vendor detection
- Boot Configuration Data review
- BitLocker status check
- Windows 11 readiness assessment
- Storage health check
- Network diagnostics
- Event log collection
- HTML support report
- Diagnostic ZIP package export
- Safety and trust section
- Dedicated documentation pages
- GitHub Actions validation workflow
- Preflight check script
- Helpdesk and escalation examples

### Security
- No telemetry
- No external network calls
- No credential collection
- No hidden encoded commands
- No automatic destructive changes
