# Admin Rights and Execution Policy

## Why Administrator Rights Matter

Some Windows support checks require elevated privileges because they read firmware, encryption, event log, or boot configuration data.

Recommended actions to run as Administrator:

- Reboot into BIOS/UEFI
- Secure Boot health check
- Boot Configuration Data review
- BitLocker status check
- Event log collection
- Diagnostic package export

## Execution Policy

If PowerShell blocks the script, run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

This only affects the current PowerShell session.

## Security Note

Do not permanently lower execution policy unless required by an approved organisation policy.
