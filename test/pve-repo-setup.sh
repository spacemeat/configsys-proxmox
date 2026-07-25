# Enable the Proxmox VE no-subscription apt repo on a plain debian:12 (bookworm) container, so the
# name-existence sweep can verify PVE-specific packages (there's no Proxmox container image — it's
# a bare-metal hypervisor — so we approximate a PVE host with Debian + the PVE repo).
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null 2>&1
apt-get install -y -qq curl ca-certificates >/dev/null 2>&1
curl -fsSL https://enterprise.proxmox.com/debian/proxmox-release-bookworm.gpg \
     -o /etc/apt/trusted.gpg.d/proxmox-release-bookworm.gpg 2>/dev/null || true
echo "deb [arch=amd64] http://download.proxmox.com/debian/pve bookworm pve-no-subscription" \
     > /etc/apt/sources.list.d/pve.list
apt-get update -qq >/dev/null 2>&1
