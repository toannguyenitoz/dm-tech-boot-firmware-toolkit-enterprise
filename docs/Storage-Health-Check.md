# Storage Health Check

## Purpose

Storage health checks are useful when users report:

- Slow boot
- Random freezes
- Blue screens
- Missing files
- Boot failures
- Disk noise
- Application crashes

## Toolkit Method

The toolkit attempts:

```powershell
Get-PhysicalDisk
Get-Volume
```

Fallback methods use CIM/WMI where available.

## Support Notes

If a disk reports unhealthy status:

1. Stop unnecessary writes.
2. Confirm backup status.
3. Escalate for replacement.
4. Avoid running destructive repair commands without approval.
