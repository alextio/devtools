<h1 align="center">User Devtools</h1>

<p align="center">
  <code>alextio.user_devtools</code>, an Ansible collection
</p>

<p align="center">
  <a href="https://galaxy.ansible.com/ui/repo/published/alextio/user_devtools/"><img alt="Ansible Galaxy" src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fgalaxy.ansible.com%2Fapi%2Fv3%2Fplugin%2Fansible%2Fcontent%2Fpublished%2Fcollections%2Findex%2Falextio%2Fuser_devtools%2F&query=%24.highest_version.version&label=galaxy&logo=ansible&color=EE0000"></a>
  <a href="https://github.com/alextio/devtools/actions/workflows/ci.yml"><img alt="Molecule tested" src="https://img.shields.io/github/actions/workflow/status/alextio/devtools/ci.yml?branch=main&label=molecule&logo=githubactions&logoColor=white"></a>
  <img alt="No sudo" src="https://img.shields.io/badge/sudo-not%20required-brightgreen">
  <img alt="ansible-core 2.17 or newer" src="https://img.shields.io/badge/ansible--core-%E2%89%A5%202.17-1A1918?logo=ansible">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>

<p align="center">
  <img alt="Debian 13" src="https://img.shields.io/badge/Debian-13-A81D33?logo=debian&logoColor=white">
  <img alt="Ubuntu 24.04" src="https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white">
  <img alt="RHEL 9 and newer" src="https://img.shields.io/badge/RHEL-9%2B-EE0000?logo=redhat&logoColor=white">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-supported-000000?logo=apple&logoColor=white">
  <img alt="x86_64 and arm64" src="https://img.shields.io/badge/arch-x86__64%20%7C%20arm64-555555">
</p>

<p align="center">
  <strong>Developer and AI coding tools for your own user account.<br>
  No sudo, no root, no system packages.</strong>
</p>

Every role installs into `$HOME` and runs without `become`, so it works
on a machine where you don't have root: a shared server, a locked-down
laptop, a dev container. Each tool comes from a pinned release file whose
SHA-256 checksum the role checks before installing it. See below for the full list of roles.

Supported: Debian 13 (trixie), Ubuntu 24.04 (noble), RHEL 9 and newer
(and its rebuilds, such as Rocky Linux and AlmaLinux) and macOS, on x86_64
and aarch64 (arm64). Each role has been tested on Debian 13 and Rocky Linux 9.
CI also tests `release_install`, `temurin` and `android_sdk` on macOS.

Some roles may require the following system packages (using `sudo`):

| System Package | For | Debian, Ubuntu | RHEL |
|---------|-----|----------------|------|
| `bash-completion` | the completion files the roles install | `bash-completion` | `bash-completion` |
| `acl` | a play that switches users with `become_user` | `acl` | `acl` |
| libatomic | Node.js (`nodejs`, and `pi`, which uses it) | `libatomic1` (usually there) | `libatomic` |

## Install

From [Ansible Galaxy](https://galaxy.ansible.com/ui/repo/published/alextio/user_devtools/):

```sh
ansible-galaxy collection install alextio.user_devtools
```

Requires ansible-core 2.17 or newer. For a setup you'll run again, pin
the version instead, as in the example below.

## Example

A small project that pins the collection, names the machines and picks
the roles:

```
devbox/
├── requirements.yml   the collection, pinned to one release
├── inventory.yml      the machines, and the user who gets the tools
└── site.yml           the roles, and their variables
```

`requirements.yml`:

<!-- x-release-please-start-version -->
```yaml
---
collections:
  - name: alextio.user_devtools
    version: 0.9.0
```
<!-- x-release-please-end -->

Pin an exact version. A release can bump a tool, change a default or add
a role, and with an exact pin you take those changes when you choose to,
after reading the
[changelog](https://github.com/alextio/devtools/blob/main/ansible_collections/alextio/user_devtools/CHANGELOG.md).
Without `version:`, you get whichever release is newest the first time
you install, and keep it until you pass `--upgrade`.

`inventory.yml`:

```yaml
---
workstations:
  hosts:
    devbox:
      ansible_host: devbox.example.com
  vars:
    ansible_user: dev
```

`ansible_user` is the account that gets the tools. To set up the machine
you run Ansible on, list `localhost` with `ansible_connection: local`
instead.

`site.yml`:

```yaml
---
- name: Developer tools
  hosts: workstations
  roles:
    - role: alextio.user_devtools.gh
      vars:
        gh_extensions: [dlvhdr/gh-dash]
    - role: alextio.user_devtools.nodejs
      vars:
        nodejs_npm_packages: [typescript]
    - role: alextio.user_devtools.kubectl
    - role: alextio.user_devtools.helm
    - role: alextio.user_devtools.claude_code
```

Installing the collection copies every role, but a play runs only the
roles it names. No role needs `become`: Ansible connects as
`ansible_user`, and everything goes into that user's `$HOME`. Each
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

Each release pins the tools too: `kubectl_version` and `kubectl_sha256`
in `roles/kubectl/defaults/main.yml`, for example. To run a different
version of one tool, set both: the version, and a sha256 for every
platform you run it on.

## Shell setup

Roles link commands into `~/.local/bin`. Roles that need more than a link
(`go`, `nodejs`, `pnpm`, `bun`, `temurin`, `android_sdk`) write a file to
`~/.config/shell.d/<role>.sh`.
The collection doesn't touch your rc files, so put these lines in your
`~/.bashrc` (or the equivalent for your shell):

```sh
[ -f /usr/share/bash-completion/bash_completion ] && . /usr/share/bash-completion/bash_completion
export PATH="$HOME/.local/bin:$PATH"
for f in ~/.config/shell.d/*.sh; do [ -r "$f" ] && . "$f"; done; unset f
```

The first line loads bash completion, for the completion files the roles
install. The tests in [`molecule/prepare.yml`](https://github.com/alextio/devtools/blob/main/molecule/prepare.yml) use exactly these lines.

## Roles

### AI coding tools

| Role | Installs | How |
|------|----------|-----|
| `claude_code` | Claude Code | vendor install script |
| `pi` | The Pi coding agent | npm, under `nodejs` |
| `antigravity_cli` | Google's Antigravity CLI (`agy`) | release file |
| `t3code` | The T3 Code CLI, optionally its server as a user service (Linux), and its provider settings | vendor install script |
| `orca` | The Orca server, optionally as a user service (Linux) | release file |

### Kubernetes and infrastructure

| Role | Installs | How |
|------|----------|-----|
| `argocd_cli` | The Argo CD CLI | release file |
| `bws` | The Bitwarden Secrets Manager CLI | release file |
| `helm` | Helm | release file |
| `k9s` | k9s | release file |
| `kind` | kind | release file |
| `kubectl` | kubectl | release file |
| `tofu` | OpenTofu | release file |
| `tailscale` | Tailscale, optionally its daemon as a user service (Linux) | release file |

### Languages and runtimes

| Role | Installs | How |
|------|----------|-----|
| `go` | Go | release file |
| `nodejs` | nvm, Node.js and optional global npm packages | nvm |
| `pnpm` | pnpm | release file |
| `bun` | bun and `bunx` | release file |
| `temurin` | The Eclipse Temurin JDK (Java 17) | release file |
| `python` | A uv-managed Python as `python3` | uv |
| `uv` | uv | release file |

### Development tools

| Role | Installs | How |
|------|----------|-----|
| `gh` | The GitHub CLI, and optional extensions | release file |
| `cargo_binstall` | cargo-binstall | release file |
| `just` | just | release file |
| `mise` | mise (its task runner completes task arguments) | release file |
| `ripgrep` | ripgrep (`rg`) | release file |
| `shellcheck` | ShellCheck | release file |
| `pre_commit` | pre-commit | uv tool |
| `ansible_core` | ansible-core | uv tool |
| `ansible_lint` | ansible-lint | uv tool |
| `molecule` | Molecule | uv tool |
| `android_sdk` | The Android SDK's `sdkmanager` and `avdmanager`, and optional SDK packages (not on Linux arm64) | release file, then `sdkmanager` |

### Building block

| Role | Installs | How |
|------|----------|-----|
| `release_install` | Any pinned, checksum-verified release file; the release roles above use it | — |

A role that needs another one pulls it in through `meta/main.yml` (the uv
tools need `uv`, `pi` needs `nodejs`, `android_sdk` needs `temurin`), so you
can list a role on its own.

## Defaults

Every default is as generic as possible. The collection holds two
opinions:

- **No sudo**, where the tool allows it: tools install per user,
  under `$HOME`.
- **Telemetry off**: each role sets the tool's opt-out switches in
  `<role>_privacy_env` (or a setting such as `go_telemetry`), and its test
  checks them. For a tool that sends none, the variable is `{}`. Set it to
  `{}` to leave a tool's telemetry on. For `claude_code`, note that
  `DISABLE_TELEMETRY` also turns off feature flags, so Remote Control can
  become unavailable.

Anything else that is a preference (extra packages, plugins, extensions)
defaults to empty. Services (`orca_service`, `t3code_service`,
`tailscale_service`) are off by default. When on, Orca and T3 Code listen
only on `127.0.0.1`, and Tailscale waits for a login unless you give it an
auth key.

## License

MIT. See [LICENSE](LICENSE).
