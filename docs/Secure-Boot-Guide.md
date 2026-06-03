# Secure Boot Guide

## What Secure Boot Does

Secure Boot helps protect the boot process by allowing only trusted bootloaders to run.

## Toolkit Method

The toolkit uses:

```powershell
Confirm-SecureBootUEFI
```

## Results

- `True`: Secure Boot is enabled
- `False`: Secure Boot is supported but disabled
- Error: Legacy BIOS, unsupported firmware, or access issue

## Support Warning

Before enabling Secure Boot, confirm:

- Device uses UEFI
- Disk uses GPT
- BitLocker recovery key is available
- Business policy allows the change
