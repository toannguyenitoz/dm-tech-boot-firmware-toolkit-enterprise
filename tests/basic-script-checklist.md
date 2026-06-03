# Basic Script Test Checklist

Use this checklist before publishing a release.

## Manual Tests

- [ ] Batch launcher opens PowerShell toolkit
- [ ] Menu loads without overlapping text
- [ ] Invalid menu option handled properly
- [ ] After pressing Enter to return to menu, the next option executes on first input
- [ ] TPM Health Check handles Get-Tpm unavailable
- [ ] Secure Boot check handles Legacy BIOS error
- [ ] BitLocker check does not modify BitLocker
- [ ] Boot Configuration Review is read-only
- [ ] Storage Health Check runs or falls back gracefully
- [ ] Network Diagnostics avoids external internet test
- [ ] Event Log Collection exports CSV
- [ ] HTML Report is generated
- [ ] Diagnostic ZIP package is generated
- [ ] Safety notes display correctly

## Security Review

- [ ] No external URLs
- [ ] No encoded PowerShell
- [ ] No credential collection
- [ ] No scheduled task creation
- [ ] No service installation
- [ ] No Defender/firewall disabling
- [ ] No registry modification
