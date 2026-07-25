# configsys-proxmox

A [**configsys**](https://github.com/spacemeat/configsys) plugin that makes **Proxmox VE** a
first-class OS. It's also a worked example of two things: adding a *detectable* derivative distro
purely in data, and a **pure-data plugin** — no driver, so no trust step.

## What it does

Proxmox VE 8 is Debian 12 under the hood, so the `os:` block simply says `using: debian`. That
one line inherits the whole `debian` family — every component configsys already routes
`via: native` (btop, git, ripgrep, tmux, …) installs on a PVE host through apt, with zero
per-component work.

The interesting part is **detection**. Proxmox does not rebrand `/etc/os-release` (it reports
`ID=debian`), so it can't be told apart by ID alone. The block declares a marker instead:

```hu
proxmox: { using: debian  detect: { id: debian  marker: /etc/pve } }
```

`/etc/pve` exists on every Proxmox host, so when configsys detects `debian` and sees that marker,
it routes to `proxmox`. This is the data-driven form of the ostree marker configsys uses
internally for Fedora Atomic — available to any plugin. Override anytime with `--os proxmox` or
`CONFIGSYS_OS=proxmox`.

The plugin also `provides: qemu` (PVE already ships QEMU/KVM, so installing `qemu` is a no-op),
adds a lean `proxmox-admin` profile (admin CLI tooling — a hypervisor host is an appliance, not a
workstation), and one PVE-specific component, `proxmox-headers`.

## Install

Declare and sync it in `~/.config/configsys/configsys.hu`:

```hu
plugins: [ { source: "github:spacemeat/configsys-proxmox"  ref: v0.1.0 } ]
configs:  [ proxmox-admin ]
```

```console
$ configsys plugin sync
$ configsys inspect                        # on a PVE host, OS shows `proxmox`
$ configsys install profile:proxmox-admin
```

Or point at a local checkout with `configsys plugin add <path>`.

## Why it leaves the virtualization components alone

Proxmox drives QEMU + LXC directly through its own stack — it does **not** use libvirt. So
configsys's core `virt-manager` / `libvirt` components are not the PVE way; this plugin
deliberately doesn't touch them and only marks `qemu` as already-provided. A PVE host is a managed
appliance: keep configsys to admin tooling and dotfiles, not a desktop or dev stack.

## Testing

Proxmox has no container image (it's a bare-metal hypervisor), so `test/` approximates a PVE host
with `debian:12` + the PVE no-subscription apt repo and runs configsys's **name-existence sweep**
against it — verifying every native package this plugin's catalog resolves to actually exists on a
real Proxmox base:

```console
$ CONFIGSYS_REPO=../configsys test/run-name-sweep.sh
>> proxmox (apt): 127 packages in docker.io/library/debian:12
name sweep: OK — proxmox native names all exist.
```

Because this checks against genuine Debian (not Ubuntu, like the core sweep), it's a stricter
gate — it's how the core `perf` route was caught naming Ubuntu's `linux-tools-generic`, which
doesn't exist on Debian/Proxmox (there it's `linux-perf`).

- `test/pve-repo-setup.sh` — adds the PVE apt repo to the container before the check.
- `test/run-name-sweep.sh` — invokes the plugin-OS mode of the core `tools/namesweep.py`.

## Contents

- `plugin.hu` — the manifest (data-only; no `code:`, so no trust step).
- `routes.hu` — the `proxmox` os block + `detect:` marker, the `proxmox-admin` profile, and the
  `proxmox-headers` component.

## License

MIT — see [LICENSE](LICENSE).
