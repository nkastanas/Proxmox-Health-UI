# Proxmox Health UI

A lightweight, critical-health indicator built into the Proxmox VE web interface. See storage and disk failures at a glance, without a separate monitoring server or browser extension.

> **Experimental · Unofficial:** Designed for Proxmox VE 8.4.21 on a single node. The public release candidate has passed simulated UI tests; live installation and Proxmox VE 9 compatibility are not yet verified.

## Health indicator

- 🟢 **HEALTH OK** — all enabled checks completed without critical findings.
- 🔴 **CRITICAL** — one or more critical conditions detected.
- ⚪ **HEALTH UNKNOWN** — monitoring is incomplete, unavailable or stale.

Click the indicator for details and check timestamps. If it disappears after login, verify the installation.

## What it monitors

| Check | Critical condition | Interval |
| --- | --- | --- |
| ZFS | Pool health is not `ONLINE` | 30 s |
| Root filesystem | Usage ≥ 95% | 30 s |
| LVM thin pools | Inactive pool or data/metadata usage ≥ 95% | 30 s |
| Storage | Enabled storage unavailable or usage ≥ 95% | 30 s |
| SMART | SMART failure, currently failing ATA attribute, pending or uncorrectable ATA sectors | 5 min |
| SSD endurance | Reported remaining endurance ≤ 5% | 5 min |
| Backups | Failed or aborted recent backup tasks, within 7 days | 5 min |

## Installation

**Requirements:** a single-node Proxmox VE host, root access, Bash, Python 3 and a modern browser. Your Proxmox account must have sufficient API read permissions for the checks.

Download [`proxmox-health-ui-public.sh`](proxmox-health-ui-public.sh), copy it to the host and review it. Run from an SSH session as root:

```bash
bash proxmox-health-ui-public.sh install
```

Open Proxmox or refresh the existing page with **Ctrl+F5**. No node name or storage identifiers need to be configured.

## Commands

| Command | Action |
| --- | --- |
| `bash proxmox-health-ui-public.sh install` | Install or update |
| `bash proxmox-health-ui-public.sh check` | Verify the installed script and UI reference |
| `bash proxmox-health-ui-public.sh uninstall` | Remove the monitor and APT hook |
| `bash proxmox-health-ui-public.sh help` | Display usage and health checks |

Running without arguments only displays help.

## How it works

The installer adds a JavaScript file and a script reference to the Proxmox web UI template. Checks use authenticated, same-origin, read-only Proxmox API requests. No API tokens, external services or additional monitoring daemons are required.

An APT hook attempts to reapply the modification after package updates. An unrecognized UI template is rejected rather than patched blindly. Installation and removal can reload `pveproxy`; installation backups are retained in `/var/backups/pve-health-ui/`.

## Important limitations

- Checks run only while the authenticated web UI is open. This is not a continuous alerting or notification system.
- A dedicated inventory is not enabled by default. A disk or pool that disappears completely may not be detected directly; detected degraded pools and unavailable storages are still monitored.
- Disk wear and SMART coverage depend on available API data; detailed SMART formats other than ATA are not supported.
- Backup checks report recent task failures, not backup freshness, restore integrity or missed schedules.
- Multi-node clusters, kernel I/O/OOM events and Proxmox VE 9 are not currently supported or validated.
- This modifies Proxmox-managed UI files. Review compatibility before running it on a production host, and test again after upgrades.

## Contributing

Bug reports and compatibility results are welcome. Include the Proxmox version, a description and anonymized error output. Do not share hostnames, disk serials, IP addresses, credentials or other sensitive information.
