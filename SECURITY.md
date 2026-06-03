# Security Policy

## Security Design

DM Tech Boot & Firmware Toolkit Enterprise Edition is designed as a local Windows support utility.

The toolkit does not collect, transmit, upload, exfiltrate, or sell any data.

## What This Toolkit Does Not Do

This project does not:

- Access saved passwords
- Access browser profiles
- Access banking data
- Access credential vaults
- Upload reports to the internet
- Use remote command and control
- Download external payloads
- Install background services
- Create scheduled tasks
- Disable Windows Defender
- Disable firewall
- Modify BitLocker state
- Modify BCD entries automatically
- Clear TPM
- Change BIOS settings automatically
- Modify registry settings silently

## What This Toolkit Does

The toolkit may:

- Open Windows built-in management consoles
- Run local PowerShell diagnostic commands
- Read system configuration
- Read firmware and security status
- Generate local HTML reports
- Save local logs
- Export a local diagnostic ZIP package when selected by the user

## Data Handling

Generated reports may include:

- Device name
- Manufacturer and model
- BIOS version
- Operating system version
- Network adapter details
- IP configuration
- Disk model information
- Recent event log summaries

Review reports before sharing them externally.

## Administrator Rights

Some features require Administrator rights because Windows restricts access to firmware, boot, BitLocker, and event log information.

Administrator rights are used only for local diagnostics.

## How to Verify the Toolkit

Before running:

1. Open the scripts in Notepad, Visual Studio Code, or another editor.
2. Search for suspicious commands such as:
   - `Invoke-WebRequest`
   - `curl`
   - `wget`
   - `Start-BitsTransfer`
   - `schtasks`
   - `Set-MpPreference`
   - `net user`
   - `reg add`
   - `-EncodedCommand`
3. Confirm that there are no external upload URLs.
4. Confirm that commands are readable and not obfuscated.
5. Run in a test VM first if required.
6. Scan the ZIP with antivirus if downloaded from third-party sources.

## Reporting a Security Issue

Open a GitHub issue and include:

- Script name
- Concern description
- Steps to reproduce
- Expected behaviour
- Actual behaviour
