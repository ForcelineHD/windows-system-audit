# Checks

This document describes the initial public-safe check categories.

## System Inventory

- Operating system caption and build information
- System architecture
- Uptime summary
- Processor model summary
- Physical memory summary

## Disk Summary

- Local fixed-disk count
- Capacity and free-space summary
- Low-space warning flags

## Services

- Count of running services
- Count of stopped automatic services
- Service names and display names for stopped automatic services

## Updates

- Recent hotfix summary
- Most recent update install date when available
- Reboot indicator placeholders where a read-only check is available

## Security Posture

- Windows Defender status when available
- Firewall profile status when available
- BitLocker status when available

## Network Summary

The public script avoids exporting private addresses by default. It may report adapter status, adapter count, and whether adapters are up or down. Future versions may add opt-in address export with clear warnings.

## Reporting

Initial report outputs:

- JSON for structured review
- Markdown for support notes

Generated reports are local runtime output and should not be committed.
