<h1 align="center">devtools</h1>

<p align="center">
  Ansible collections for setting up development machines
</p>

<p align="center">
  <a href="https://github.com/alextio/devtools/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/alextio/devtools/ci.yml?branch=main&label=ci&logo=githubactions&logoColor=white"></a>
  <a href="https://galaxy.ansible.com/ui/repo/published/alextio/user_devtools/"><img alt="user_devtools on Ansible Galaxy" src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fgalaxy.ansible.com%2Fapi%2Fv3%2Fplugin%2Fansible%2Fcontent%2Fpublished%2Fcollections%2Findex%2Falextio%2Fuser_devtools%2F&query=%24.highest_version.version&label=user_devtools&logo=ansible&color=EE0000"></a>
  <a href="https://galaxy.ansible.com/ui/repo/published/alextio/sudo_devtools/"><img alt="sudo_devtools on Ansible Galaxy" src="https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fgalaxy.ansible.com%2Fapi%2Fv3%2Fplugin%2Fansible%2Fcontent%2Fpublished%2Fcollections%2Findex%2Falextio%2Fsudo_devtools%2F&query=%24.highest_version.version&label=sudo_devtools&logo=ansible&color=EE0000"></a>
  <img alt="ansible-core 2.17 or newer" src="https://img.shields.io/badge/ansible--core-%E2%89%A5%202.17-1A1918?logo=ansible">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>

<p align="center">
  <img alt="Debian" src="https://img.shields.io/badge/Debian-12%20%7C%2013-A81D33?logo=debian&logoColor=white">
  <img alt="Ubuntu" src="https://img.shields.io/badge/Ubuntu-22.04%20%7C%2024.04-E95420?logo=ubuntu&logoColor=white">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-user__devtools-000000?logo=apple&logoColor=white">
  <img alt="Conventional Commits" src="https://img.shields.io/badge/commits-conventional-FE5196?logo=conventionalcommits&logoColor=white">
  <img alt="release-please" src="https://img.shields.io/badge/releases-release--please-4285F4">
</p>

<p align="center">
  <strong>Developer tools, AI coding agents and machine setup, as Ansible roles.<br>
  Pinned, checksum-verified, telemetry off.</strong>
</p>

Two collections, each published to
[Ansible Galaxy](https://galaxy.ansible.com/ui/namespaces/alextio/) on its
own. One installs tools for a single user with no root at all; the other
does the machine-level setup that does need root. Use either alone, or
both together for a complete development host.

## Collections

| Collection | What it does | Root |
|------------|--------------|------|
| [**User Devtools**](ansible_collections/alextio/user_devtools/)<br>`alextio.user_devtools` | Installs developer and AI coding tools for one user, into `$HOME`, from pinned and checksum-verified release files: Claude Code, gh, kubectl, Helm, Go, Node.js, uv and more | Never |
| [**Sudo Devtools**](ansible_collections/alextio/sudo_devtools/)<br>`alextio.sudo_devtools` | Sets up the machine: system packages, Chromium's libraries, swap on zram and earlyoom, lingering user services, the QEMU guest agent | Always (`become: true`) |

Each collection's README lists its roles, defaults and supported
platforms.

## Install

```sh
ansible-galaxy collection install alextio.user_devtools
ansible-galaxy collection install alextio.sudo_devtools
```

Both need ansible-core 2.17 or newer. For a setup you'll run again, pin
each one to a release in `requirements.yml`. Each collection's README
has a complete example: the pinned `requirements.yml`, an inventory, the
playbook and the commands to run them
([User Devtools](ansible_collections/alextio/user_devtools/README.md#example),
[Sudo Devtools](ansible_collections/alextio/sudo_devtools/README.md#example)).

## Quick start

A whole development host is two plays: the machine as root, then the
tools as the user who gets them.

```yaml
- name: Machine setup
  hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.base_packages
      vars:
        base_packages_install: [git, tmux]
    - role: alextio.sudo_devtools.memory_guard
    - role: alextio.sudo_devtools.user_linger
      vars:
        user_linger_enabled: [dev]

- name: Developer tools
  hosts: dev_servers
  remote_user: dev
  roles:
    - role: alextio.user_devtools.gh
    - role: alextio.user_devtools.kubectl
    - role: alextio.user_devtools.claude_code
```

No root on the machine? Run only the second play. The `user_devtools`
roles link their commands into `~/.local/bin` and don't touch your rc
files, so add its
[shell setup](ansible_collections/alextio/user_devtools/README.md#shell-setup)
to your `~/.bashrc` once.

## Principles

Both collections follow the same rules, checked in CI:

- **Pinned and verified.** Every release file has a pinned version and a
  SHA-256 checksum per platform, kept in the role. Nothing fetches a
  checksum from the release server at install time.
- **Telemetry off.** Each role turns off the telemetry and error
  reporting of what it installs, and its test checks that.
- **Generic defaults.** Beyond those two, a role holds no opinions:
  extra packages, plugins and services default to empty or off.
- **Check mode works** on a fresh host, where nothing is installed yet.
- **Tested.** Every role has a Molecule scenario (converge, idempotence,
  verify) in a Debian 13 container with systemd. `ansible-lint` runs on
  the production profile and `yamllint --strict`, with no ignore file.

## Repository layout

```
ansible_collections/alextio/
  user_devtools/       galaxy.yml, README.md, CHANGELOG.md, roles/
  sudo_devtools/       galaxy.yml, README.md, CHANGELOG.md, roles/
molecule/              settings every scenario shares
scripts/               checksum bumps, commit checks, CI's scenario matrix
justfile               lint, molecule, bump, build
ansible.cfg            makes the repo root a collections root
```

Each role's tests are in `roles/<role>/molecule/`, next to the role.
Only the collection folder goes into its Galaxy tarball.

## Development

```sh
pre-commit install                   # hooks: commit message, lint, gitleaks
just deps                            # Molecule's collections
just lint                            # yamllint and ansible-lint
just molecule user_devtools gh       # one role's scenario, in Docker
just bump helm 3.22.1                # new version and its checksums
just build sudo_devtools             # the Galaxy tarball, as CI builds it
```

Changes go to `main` through squash-merged pull requests whose titles
follow [Conventional Commits](https://www.conventionalcommits.org/).
[release-please](https://github.com/googleapis/release-please) gives each
collection its own version, changelog and tag, and publishes it to Galaxy
when its release PR merges.

The full rules (adding a role, telemetry, PATH, tests, releases) are in
[AGENTS.md](AGENTS.md).

## License

MIT. See [LICENSE](LICENSE).
