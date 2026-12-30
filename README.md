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

## What changes on the host?

The installer makes privileged changes to the Proxmox web UI, not to the storage or virtualization configuration.

| File or directory | Change |
| --- | --- |
| `/usr/share/pve-manager/index.html.tpl` | Adds one `<script>` tag to load the health indicator; existing Proxmox JavaScript bundles are not edited. |
| `/usr/share/pve-manager/js/zfs-health-alert.js` | Creates or updates the browser-side monitor. |
| `/usr/local/share/pve-health-ui/zfs-health-alert.js` | Stores the canonical copy for reapplying the UI patch. |
| `/usr/local/sbin/pve-health-ui-patch` | Installs the patch, verification and removal helper. |
| `/etc/apt/apt.conf.d/99-pve-health-ui` | Adds a `DPkg::Post-Invoke` hook to attempt to reapply the patch after package operations. |
| `/var/backups/pve-health-ui/` | Stores a copy of the UI template and any existing monitor JavaScript before installation. |

**Runtime impact:** Installation and removal can reload `pveproxy`, briefly affecting access to the web interface or API. No host reboot or guest shutdown is requested. The indicator runs in the browser and periodically queries the existing Proxmox API; multiple open UI sessions generate additional requests.

**What is not changed:** VM and container configurations, virtual disks, ZFS/RAID/LVM configuration, storage definitions, backup jobs, networking, authentication and permissions. Health checks only read API data. No packages, new services or external agents are installed.

**Removal:** Uninstall removes the added script reference, monitor files, helper and APT hook. It preserves unrelated template changes and retains the backups. It does not automatically restore an older full template. A failed installation is not automatically rolled back.

## Run without installing

After downloading the script, preview its commands, monitored conditions and polling intervals:

```bash
bash proxmox-health-ui-public.sh
# or
bash proxmox-health-ui-public.sh help
```

Both commands display help only. They require no root access, do not modify files, and do not install anything. They list the health checks but do not execute them. The `check` command verifies an existing installation, not the host's health. This version has no standalone CLI health scan; health monitoring takes place in the installed web UI.

## Installation

**Requirements:** a single-node Proxmox VE host, root access, Bash, Python 3 and a modern browser. Your Proxmox account must have sufficient API read permissions for the checks.

Download [`proxmox-health-ui-public.sh`](proxmox-health-ui-public.sh), copy it to the host and review it. Run from an SSH session as root:

```bash
bash proxmox-health-ui-public.sh install
```

The `install` command performs the following actions, in order:

1. Checks root access, required tools and the presence of the expected UI template; warns if the PVE version differs from the compatibility target.
2. Backs up the original template and any existing monitor JavaScript.
3. Writes the monitor and patch helper to the host.
4. Checks the template anchor, deploys the JavaScript and adds its script reference; reloads the active `pveproxy` service only if the UI files changed.
5. Verifies the script reference and that the deployed JavaScript matches the canonical copy.
6. Installs the APT hook to attempt to reapply the patch after package operations.

Run the same `install` command again to update an existing installation. The patch helper avoids duplicate script references.

Open Proxmox or refresh the existing page with **Ctrl+F5**. No node name or storage identifiers need to be configured. The installer does not run the health checks itself; the browser starts them when the modified UI loads.

## Commands

| Command | Action |
| --- | --- |
| `bash proxmox-health-ui-public.sh install` | Install or update |
| `bash proxmox-health-ui-public.sh check` | Read-only verification of the deployed script and UI reference; requires root and an installed monitor |
| `bash proxmox-health-ui-public.sh uninstall` | Remove the monitor and APT hook |
| `bash proxmox-health-ui-public.sh help` | Display usage and health checks |

## How it works

The installer adds a JavaScript file and a script reference to the Proxmox web UI template. Checks use authenticated, same-origin, read-only Proxmox API requests. No API tokens, external services or additional monitoring daemons are required.

The patch helper checks for the expected Proxmox script anchor before modifying the template. If the anchor is missing or ambiguous, the patch is rejected. The APT hook reports patch failures without intentionally blocking the package operation.

## Important limitations

- Checks run only while the authenticated web UI is open. This is not a continuous alerting or notification system.
- A dedicated inventory is not enabled by default. A disk or pool that disappears completely may not be detected directly; detected degraded pools and unavailable storages are still monitored.
- Disk wear and SMART coverage depend on available API data; detailed SMART formats other than ATA are not supported.
- Backup checks report recent task failures, not backup freshness, restore integrity or missed schedules.
- Multi-node clusters, kernel I/O/OOM events and Proxmox VE 9 are not currently supported or validated.
- This modifies Proxmox-managed UI files. Review compatibility before running it on a production host, and test again after upgrades.

## Contributing

Bug reports and compatibility results are welcome. Include the Proxmox version, a description and anonymized error output. Do not share hostnames, disk serials, IP addresses, credentials or other sensitive information.
