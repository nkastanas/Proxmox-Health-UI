#!/usr/bin/env bash
# Proxmox Health UI - public release candidate; PVE 8.4.21 target.
# No private configuration, extra daemon or API credentials.
# Do not put secrets or private identifiers in publicly served JavaScript.
set -euo pipefail

usage() {
    printf '%s\n' \
        "Proxmox Health UI v2" \
        "Usage: bash $0 <install|check|uninstall>" \
        "  install    Install or update the monitor" \
        "  check      Verify installation (read-only)" \
        "  uninstall  Remove the monitor" \
        "  help       Show this help (no changes)" \
        "No arguments: show help only. Nothing is installed automatically." \
        "" \
        "Health checks:" \
        "  Every 30 seconds:" \
        "    ZFS          Non-ONLINE or missing expected pool" \
        "    Root FS      Usage >= 95%" \
        "    LVM Thin     Data / metadata >= 95%, inactive or missing configured pool" \
        "    Storage      Unavailable enabled storage or usage >= 95%" \
        "  Every 5 minutes:" \
        "    Disks        Missing configured non-ZFS disks (optional baseline)" \
        "    SMART        Failure, pending / uncorrectable ATA sectors" \
        "    SSD          Remaining endurance <= 5%" \
        "    Backup       Recent failed or aborted backup tasks (7 days)" \
        "" \
        "Status: HEALTH OK | CRITICAL | HEALTH UNKNOWN" \
        "Checks run while the authenticated Proxmox UI is open." \
        "Single-node installations only; node discovered automatically." \
        "Missing-asset checks require an optional local inventory baseline."
}

# Require one explicit action before any privileged operation or file change.
if [[ $# -eq 0 ]]; then usage; exit 0; fi
if [[ $# -ne 1 ]]; then usage >&2; exit 2; fi
case "$1" in
    help|-h|--help) usage; exit 0 ;;
    install|--install|check|--check|uninstall|--uninstall) ;;
    *) usage >&2; exit 2 ;;
esac

[[ ${EUID} -eq 0 ]] || { echo "Run as root on the Proxmox host."; exit 1; }
TPL=/usr/share/pve-manager/index.html.tpl
WEB=/usr/share/pve-manager/js/zfs-health-alert.js
BASE=/usr/local/share/pve-health-ui
