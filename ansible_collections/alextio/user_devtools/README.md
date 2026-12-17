<h1 align="center">Sudoless Devtools</h1>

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
SHA-256 checksum the role checks before installing it.

That includes AI coding agents: [Claude Code](roles/claude_code), the
[Pi coding agent](roles/pi), [T3 Code](roles/t3code) and
[Orca](roles/orca), next to the usual CLI tools for Kubernetes,
infrastructure and everyday development.

Supported: Debian 13 (trixie), Ubuntu 24.04 (noble) and macOS, on x86_64
and aarch64 (arm64).

## Install

From [Ansible Galaxy](https://galaxy.ansible.com/ui/repo/published/alextio/user_devtools/):

```sh
ansible-galaxy collection install alextio.user_devtools
```

Or pin it in `requirements.yml`:

```yaml
collections:
  - name: alextio.user_devtools
    version: 0.1.1
```

Requires ansible-core 2.17 or newer.

## Use

Installing the collection copies every role, but a play runs only the
roles it names. Pick the ones you want:

```yaml
- name: Developer tools
  hosts: workstations
  roles:
    - role: alextio.user_devtools.gh
    - role: alextio.user_devtools.just
    - role: alextio.user_devtools.kubectl
    - role: alextio.user_devtools.helm
    - role: alextio.user_devtools.pre_commit
```

Run the play as the user who should get the tools, not as root: no role
needs `become`. Each role's variables are documented in its
`meta/argument_specs.yml` (Galaxy shows them on the role's page).

## Shell setup

Roles link commands into `~/.local/bin`. Roles that need more than a link
(`go`, `nodejs`, `pnpm`) write a file to `~/.config/shell.d/<role>.sh`.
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

### Languages and runtimes

| Role | Installs | How |
|------|----------|-----|
| `go` | Go | release file |
| `nodejs` | nvm, Node.js and optional global npm packages | nvm |
| `pnpm` | pnpm | release file |
| `python` | A uv-managed Python as `python3` | uv |
| `uv` | uv | release file |

### Development tools

| Role | Installs | How |
|------|----------|-----|
| `gh` | The GitHub CLI, and optional extensions | release file |
| `just` | just | release file |
| `mise` | mise (its task runner completes task arguments) | release file |
| `shellcheck` | ShellCheck | release file |
| `pre_commit` | pre-commit | uv tool |
| `ansible_core` | ansible-core | uv tool |
| `ansible_lint` | ansible-lint | uv tool |
| `molecule` | Molecule | uv tool |

### Building block

| Role | Installs | How |
|------|----------|-----|
| `release_install` | Any pinned, checksum-verified release file; the release roles above use it | — |

A role that needs another one pulls it in through `meta/main.yml` (the uv
tools need `uv`, `pi` needs `nodejs`), so you can list a role on its own.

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
defaults to empty. Services (`orca_service`, `t3code_service`) are off by
default and listen only on `127.0.0.1` when on.

## License

MIT. See [LICENSE](LICENSE).
