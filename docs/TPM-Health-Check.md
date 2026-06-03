# TPM Health Check

## What TPM Is

TPM stands for Trusted Platform Module. It supports security features such as:

- BitLocker
- Windows Hello
- Credential protection
- Windows 11 readiness

## Toolkit Method

The toolkit uses a layered approach:

1. `Get-Tpm`
2. CIM/WMI fallback:
   `root\CIMV2\Security\MicrosoftTpm`
3. TPM Management Console fallback:
   `tpm.msc`

## Common Issues

### TPM Not Found

Possible causes:

- TPM disabled in BIOS/UEFI
- Intel PTT disabled
- AMD fTPM disabled
- Security chip disabled
- Device is too old
- BIOS update required

### TPM Present but Not Ready

Possible causes:

- Pending reboot
- Firmware state issue
- Ownership state issue
- Enterprise policy restriction

## Critical Warning

Do not clear TPM unless BitLocker recovery keys are confirmed and the action is approved.
