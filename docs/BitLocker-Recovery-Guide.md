# BitLocker Recovery Guide

## What Triggers BitLocker Recovery

BitLocker may request a recovery key after:

- BIOS update
- TPM reset
- Secure Boot change
- Boot mode change
- Motherboard replacement
- BCD modification
- Disk cloning

## Support Checklist

1. Do not clear TPM.
2. Do not disable Secure Boot without understanding impact.
3. Ask where the recovery key is stored.
4. Check Microsoft account, Entra ID, Intune, or AD DS depending on environment.
5. Record recent firmware or hardware changes.
6. Escalate if recovery key cannot be located.

## Toolkit Behaviour

This toolkit displays BitLocker status only. It does not suspend, disable, enable, decrypt, or modify BitLocker.
