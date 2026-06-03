# BIOS and UEFI Troubleshooting

## Key Concepts

Modern Windows devices usually use:

- UEFI firmware
- GPT disk partition style
- Windows Boot Manager
- Secure Boot
- TPM

Older devices may use:

- Legacy BIOS
- MBR partition style
- Compatibility Support Module

## Common Issue

A computer fails to boot after a BIOS setting change.

Possible cause:

- UEFI/Legacy boot mode mismatch
- Missing Windows Boot Manager
- Disk partition style mismatch
- Secure Boot state changed
- BitLocker recovery triggered

## Level 2 Checklist

1. Confirm recent changes.
2. Confirm disk is detected in BIOS.
3. Confirm Windows Boot Manager exists.
4. Check firmware mode.
5. Check disk partition style.
6. Check Secure Boot.
7. Check BitLocker recovery key availability.
8. Document everything before making changes.
