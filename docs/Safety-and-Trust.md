# Safety and Trust

## Why Admin Tools Need Care

Administrator scripts can be powerful. Users should inspect scripts before running them.

## What This Toolkit Avoids

- Encoded PowerShell commands
- Hidden downloads
- External upload URLs
- Credential access
- Browser data access
- Registry modification
- Disabling security tools
- Silent system changes

## How to Review

Search the source code for:

```text
Invoke-WebRequest
curl
wget
Start-BitsTransfer
-EncodedCommand
Set-MpPreference
schtasks
net user
reg add
```

The toolkit is designed so commands are readable and auditable.
