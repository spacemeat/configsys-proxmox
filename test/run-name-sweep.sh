#!/usr/bin/env bash
# Name-existence sweep for the Proxmox OS (see the configsys core docs/name-sweep-test.md). Proxmox
# is a bare-metal hypervisor with no container image, so we approximate a PVE host with debian:12 +
# the PVE no-subscription apt repo (test/pve-repo-setup.sh) and check every native package this
# plugin's catalog resolves to actually exists there. This is a STRICTER debian check than the core
# sweep (which runs on Ubuntu): it caught the core `perf` route naming Ubuntu's linux-tools-generic,
# which doesn't exist on Debian/Proxmox (linux-perf).
#
# Needs podman and a configsys checkout. Point CONFIGSYS_REPO at it, or place this repo beside it
# (../configsys).
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
plugin_root="$(dirname "$here")"
repo="${CONFIGSYS_REPO:-$plugin_root/../configsys}"
py="$repo/.venv/bin/python"; [ -x "$py" ] || py=python3

exec "$py" "$repo/tools/namesweep.py" --sweep \
    --plugin "$plugin_root/routes.hu" \
    --context proxmox --manager apt \
    --image docker.io/library/debian:12 \
    --setup "$here/pve-repo-setup.sh"
