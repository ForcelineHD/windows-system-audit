# Usage

This project provides a read-only Windows audit script for support and diagnostics workflows.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Local execution permission for PowerShell scripts
- Standard user permissions for most checks
- Administrator permissions may reveal more complete service, update, or security details

## Basic Command

From the repository root:

```powershell
.\scripts\Invoke-WindowsSystemAudit.ps1 -OutputPath .\audit-output
```

The script creates the output folder if it does not exist.

## Output Formats

Use `-Format` to choose the report format:

```powershell
.\scripts\Invoke-WindowsSystemAudit.ps1 -OutputPath .\audit-output -Format Json
.\scripts\Invoke-WindowsSystemAudit.ps1 -OutputPath .\audit-output -Format Markdown
.\scripts\Invoke-WindowsSystemAudit.ps1 -OutputPath .\audit-output -Format All
```

## Privacy Guidance

Reports may contain local system details from the machine where the script is run. Review generated output before sharing it. Do not commit generated reports, screenshots, logs, private hostnames, usernames, private addresses, or machine-specific notes.

## Read-Only Behavior

The script is intended to collect information only. It does not modify services, edit the registry, change policy, install packages, collect credentials, or send data to a remote endpoint.
