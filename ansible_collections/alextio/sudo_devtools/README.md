<h1 align="center">Sudo Devtools</h1>

<p align="center">
  <code>alextio.sudo_devtools</code>, an Ansible collection
</p>

<p align="center">
  <a href="https://galaxy.ansible.com/ui/repo/published/alextio/sudo_devtools/"><img alt="Ansible Galaxy" src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fgalaxy.ansible.com%2Fapi%2Fv3%2Fplugin%2Fansible%2Fcontent%2Fpublished%2Fcollections%2Findex%2Falextio%2Fsudo_devtools%2F&query=%24.highest_version.version&label=galaxy&logo=ansible&color=EE0000"></a>
  <a href="https://github.com/alextio/devtools/actions/workflows/ci.yml"><img alt="Molecule tested" src="https://img.shields.io/github/actions/workflow/status/alextio/devtools/ci.yml?branch=main&label=molecule&logo=githubactions&logoColor=white"></a>
  <img alt="Needs root" src="https://img.shields.io/badge/sudo-required-orange">
  <img alt="ansible-core 2.17 or newer" src="https://img.shields.io/badge/ansible--core-%E2%89%A5%202.17-1A1918?logo=ansible">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>

<p align="center">
  <img alt="Debian 12 and 13" src="https://img.shields.io/badge/Debian-12%20%7C%2013-A81D33?logo=debian&logoColor=white">
  <img alt="Ubuntu 22.04 and 24.04" src="https://img.shields.io/badge/Ubuntu-22.04%20%7C%2024.04-E95420?logo=ubuntu&logoColor=white">
  <img alt="RHEL 9 and newer" src="https://img.shields.io/badge/RHEL-9%2B-EE0000?logo=redhat&logoColor=white">
  <img alt="systemd" src="https://img.shields.io/badge/init-systemd-30D475">
  <img alt="Package managers: apt and dnf" src="https://img.shields.io/badge/packages-apt%20%7C%20dnf-555555">
</p>

<p align="center">
  <strong>The machine-level setup a development host needs.<br>
  System packages, memory protection, lingering services, VM integration.</strong>
</p>

Some of what makes a good development machine can only be done as root:
installing system packages, keeping the host from freezing when memory
runs out, letting user services run without a login, talking to the
hypervisor. This collection holds those roles. Every one of them runs
with `become: true`.

It is the companion of
[`alextio.user_devtools`](https://galaxy.ansible.com/ui/repo/published/alextio/user_devtools/),
which installs the developer tools themselves into each user's `$HOME`,
without root. Run this collection once per machine, then that one per
user.

Supported: Debian 12 (bookworm) and 13 (trixie), Ubuntu 22.04 (jammy) and
24.04 (noble), with apt, and RHEL 9 and newer (and its rebuilds, such as
Rocky Linux and AlmaLinux), with dnf; all with systemd. On RHEL,
`memory_guard` installs earlyoom from EPEL, which you enable yourself:
the roles add no repositories (see its
[README](roles/memory_guard/README.md#requirements)).

## Install

From [Ansible Galaxy](https://galaxy.ansible.com/ui/repo/published/alextio/sudo_devtools/):

```sh
ansible-galaxy collection install alextio.sudo_devtools
```

Requires ansible-core 2.17 or newer. For a setup you'll run again, pin
the version instead, as in the example below.

## Example

A small project that pins the collection, names the machines and picks
the roles:

```
devbox/
├── requirements.yml   the collection, pinned to one release
├── inventory.yml      the machines, and an account that can sudo
└── site.yml           the roles, and their variables
```

`requirements.yml`:

<!-- x-release-please-start-version -->
```yaml
---
collections:
  - name: alextio.sudo_devtools
    version: 0.3.1
```
<!-- x-release-please-end -->

Pin an exact version. A release can change a default or add a role, and
with an exact pin you take those changes when you choose to, after
reading the
[changelog](https://github.com/alextio/devtools/blob/main/ansible_collections/alextio/sudo_devtools/CHANGELOG.md).
Without `version:`, you get whichever release is newest the first time
you install, and keep it until you pass `--upgrade`.

`inventory.yml`:

```yaml
---
dev_servers:
  hosts:
    devbox:
      ansible_host: devbox.example.com
  vars:
    ansible_user: admin
```

`ansible_user` is an account that can `sudo`. If sudo asks it for a
password, run the play with `--ask-become-pass`.

`site.yml`:

```yaml
---
- name: Machine setup
  hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.base_packages
      vars:
        base_packages_install: [git, tmux]
    - role: alextio.sudo_devtools.memory_guard
      vars:
        memory_guard_earlyoom_prefer: "^(chrome|node)$"
    - role: alextio.sudo_devtools.user_linger
      vars:
        user_linger_enabled: [dev]
    - role: alextio.sudo_devtools.qemu_guest_agent
```

Installing the collection copies every role, but a play runs only the
roles it names. Every role needs root, hence `become: true`. Each
role's variables are in its README and its `meta/argument_specs.yml`
(Galaxy shows them on the role's page).

Then install the pinned collection and run the play:

```sh
ansible-galaxy collection install -r requirements.yml
ansible-playbook -i inventory.yml site.yml --check --diff   # preview
ansible-playbook -i inventory.yml site.yml
```

To upgrade, change `version:` and run the same three commands: the
install replaces the release you had with the one you pinned.

## With user_devtools

The two collections split one job: this one prepares the machine as
root, `alextio.user_devtools` installs tools per user without it. A full
setup is two plays, root first:

```yaml
- name: Machine setup
  hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.memory_guard
    - role: alextio.sudo_devtools.chromium_deps
    - role: alextio.sudo_devtools.user_linger
      vars:
        user_linger_enabled: [dev]

- name: Developer tools
  hosts: dev_servers
  remote_user: dev
  roles:
    - role: alextio.user_devtools.nodejs
    - role: alextio.user_devtools.t3code
      vars:
        t3code_service: true
```

Some roles here exist for roles there:

| This role | Makes possible |
|-----------|----------------|
| `user_linger` | The user services of `t3code` and `orca` (`t3code_service`, `orca_service`) keep running on a server nobody logs in to |
| `chromium_deps` | A headless Chromium that Playwright or Puppeteer downloads per user, for example under `nodejs` |

On a machine where you don't have root, skip the first play: every
`user_devtools` role still works.

## Roles

### Packages

| Role | What it does |
|------|--------------|
| [`base_packages`](roles/base_packages) | Installs and removes packages with apt or dnf: the system packages a machine needs before the per-user tools go on it |
| [`chromium_deps`](roles/chromium_deps) | Installs the libraries and base font headless Chromium needs, what `playwright install-deps chromium` does, picking package names for the release |

### Memory

| Role | What it does |
|------|--------------|
| [`memory_guard`](roles/memory_guard) | Swap on zram and earlyoom, so a host without swap kills the biggest process instead of freezing |

### Services and VMs

| Role | What it does |
|------|--------------|
| [`user_linger`](roles/user_linger) | Lets users' systemd user services run without a login (`loginctl enable-linger`) |
| [`qemu_guest_agent`](roles/qemu_guest_agent) | Installs the QEMU guest agent and starts it in a VM that has the agent's port, so Proxmox or libvirt can read its IPs, freeze it for backups and shut it down cleanly |

No role depends on another, so list only the ones you want.

## Defaults

Every default is as generic as possible:

- **Debian, Ubuntu and RHEL**, with apt or dnf and systemd. A role that
  needs to tell them apart (`chromium_deps`, `memory_guard`) reads the
  host's facts.
- **No repositories added.** Packages come from the ones the host has
  enabled. Where one is missing (EPEL for earlyoom on RHEL), the role
  stops and says which.
- **Preferences default to empty** or to the distribution's own default:
  `base_packages` installs nothing until you list packages,
  `user_linger` changes no user until you name one.
- **Protection is on** where the role exists for it: `memory_guard`
  turns on both zram (half the RAM, at most 8 GiB, zstd) and earlyoom
  (at 10% free memory and swap). Each can be turned off on its own.
- **Inside a container, nothing that belongs to the host.** A role that
  changes the kernel (sysctls, modules) writes its files but doesn't
  apply them, so a container (Molecule, LXC) can't change the machine
  running it.
- **Roles that need systemd say so.** `memory_guard`, `user_linger` and
  `qemu_guest_agent` tag every task `systemd` and stop first where
  systemd isn't running. In a container, run the play with
  `--skip-tags systemd`.
- **Check mode works on a fresh host**: every role passes `--check`
  before anything is installed.

## Tests

Every role has a Molecule scenario that runs converge, idempotence and
verify in a container with systemd, on Debian 13 and on Rocky Linux 9.
CI runs the scenarios of every role a pull request changes, and
`galaxy-importer` on the built collection. See the repo's
[AGENTS.md](https://github.com/alextio/devtools/blob/main/AGENTS.md) for
how to run them.

## License

MIT. See [LICENSE](LICENSE).
