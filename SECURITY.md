# Security Policy

Windows System Audit is a public-safe PowerShell toolkit for read-only Windows diagnostics.

## Supported Status

This repository is in active development. Public-safety expectations apply to all documentation, scripts, examples, and future checks.

## Repository Safety Rules

Do not commit:

- Secrets, tokens, passwords, API keys, or credentials.
- Real `.env` files or private configuration.
- Private IP addresses, local hostnames, usernames, screenshots, logs, or exported reports.
- Runtime output, databases, generated files, or machine-specific audit data.

Generated reports should remain local and untracked.

## Script Safety

Scripts in this repository should be read-only by default. They must not:

- Modify services.
- Edit the registry.
- Change firewall or security policy.
- Collect credentials.
- Send data to external systems.
- Include private environment defaults.

## Reporting Issues

If you find a public-safety issue, open a GitHub issue with a high-level description only. Do not include secrets, logs, screenshots, exported reports, or private infrastructure details.
