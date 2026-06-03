# Sample Diagnostic Summary

## Scenario

Windows 11 upgrade blocked.

## Findings

- Device is running Windows 10 Pro 64-bit.
- RAM is above 4GB.
- TPM is present but not ready.
- Secure Boot status is unknown.
- BIOS version appears outdated.

## Recommendation

Check BIOS/UEFI settings for TPM, Intel PTT or AMD fTPM. Confirm BitLocker recovery key before changing firmware security settings.
