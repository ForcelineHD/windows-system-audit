# Windows System Audit

**Public-safe PowerShell toolkit for Windows IT support, diagnostics, and reporting**

Windows System Audit is a read-only PowerShell toolkit for collecting a practical system overview that can help with IT support, endpoint diagnostics, inventory review, update posture, service review, and security baseline checks.

The project is designed as a public portfolio repository. It contains safe documentation and scripts only. It does not include real machine data, logs, private paths, credentials, tokens, private IP addresses, screenshots, or environment-specific configuration.

## What It Does

- Collects read-only Windows system inventory.
- Reviews operating system, hardware, disk, service, update, firewall, and endpoint security posture.
- Produces exportable local reports for support and documentation workflows.
- Keeps generated reports out of Git by default.
- Uses placeholders and public-safe examples only.

## Use Cases

- IT support triage and handoff notes.
- Baseline endpoint diagnostics.
- Lab VM documentation.
- Service and startup review.
- Update and reboot posture review.
- Security hygiene checks for local workstations.

## Project Status

Active public foundation. Initial documentation and a safe read-only audit script are included. Checks will be expanded incrementally after review and testing.

## Example Usage

Run from the repository root:

```powershell
.\scripts\Invoke-WindowsSystemAudit.ps1 -OutputPath .\audit-output
```

Optional JSON-only output:

```powershell
.\scripts\Invoke-WindowsSystemAudit.ps1 -OutputPath .\audit-output -Format Json
```

Generated reports are written to the selected local output folder and are ignored by Git.

## Planned Checks

| Area | Planned Coverage |
|---|---|
| System inventory | OS version, install age, uptime, CPU, memory, disk summary |
| Services | Running services, stopped automatic services, service health summary |
| Updates | Hotfix summary, last installed update, reboot indicators where available |
| Security posture | Defender status, firewall profiles, BitLocker availability, local policy signals |
| Networking | Adapter status and public-safe summaries without exporting private addresses by default |
| Reporting | JSON and Markdown reports for support notes and portfolio-safe examples |

## Repository Structure

```text
windows-system-audit/
|-- README.md
|-- LICENSE
|-- SECURITY.md
|-- .gitignore
|-- docs/
|   |-- usage.md
|   `-- checks.md
`-- scripts/
    `-- Invoke-WindowsSystemAudit.ps1
```

## Security & Privacy

This project is intended for local diagnostics. The repository must not contain:

- Secrets, tokens, passwords, API keys, or credentials.
- Real `.env` files or machine-specific configuration.
- Private IP addresses, hostnames, usernames, screenshots, logs, or generated reports.
- Runtime data, databases, or exported audit output.

The script is read-only. It does not modify services, edit the registry, change policy, collect credentials, or make network changes.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
