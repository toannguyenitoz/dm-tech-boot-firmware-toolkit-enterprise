# Boot Configuration Review

## What BCD Is

BCD stands for Boot Configuration Data. It controls how Windows Boot Manager starts Windows.

## Read-Only Review

The toolkit uses:

```cmd
bcdedit
```

This displays boot entries but does not modify them.

## High-Risk Actions

Do not perform these without backup and approval:

- Rebuilding BCD
- Deleting boot entries
- Recreating EFI partitions
- Converting MBR/GPT
- Modifying boot paths

## Escalation Notes

Always document:

- Firmware mode
- Disk partition style
- BCD output
- BitLocker status
- Recent BIOS changes
