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
  <img alt="RHEL 9 and newer" src="https://img.shields.io/badge/RHEL-9%2B-EE0000?logo=redhat&logoColor=white">
  <img alt="macOS" src="https://img.shields.io/badge/macOS-user__devtools-000000?logo=apple&logoColor=white">
  <img alt="Conventional Commits" src="https://img.shields.io/badge/commits-conventional-FE5196?logo=conventionalcommits&logoColor=white">
  <img alt="release-please" src="https://img.shields.io/badge/releases-release--please-4285F4">
</p>

<p align="center">
  <strong>Developer tools, AI coding agents and machine setup, as Ansible roles.<br>
  Pinned, checksum-verified, telemetry off.</strong>
</p>

A growing set of the tools and libraries I use on my own development
machines, written as Ansible roles. With them, you can easily write, run
and version-control playbooks that install all the tools you need.

The roles are split into two collections, by whether they need sudo.
Each is published to
[Ansible Galaxy](https://galaxy.ansible.com/ui/namespaces/alextio/) on
its own. You can install one or both collections.

## Install

The recipes below need ansible-core. One way to get it is with
[uv](https://docs.astral.sh/uv/), which also downloads a Python for
Ansible if you don't have one (on macOS, `brew install uv` works too):

```sh
curl -LsSf https://astral.sh/uv/install.sh | sh
source "$HOME/.local/bin/env"   # or open a new shell
uv tool install ansible-core
```

Each recipe installs the collections, downloads one of the
[example playbooks](examples/) and runs it on the machine you're on.
The playbooks also add the installed commands to your `~/.bashrc` and
`~/.zshrc`.

### In a dev container (no systemd)

For a Debian or Ubuntu dev container whose user has `sudo` without a
password, as most do. `--skip-tags systemd` skips the roles that need
systemd running.

```sh
ansible-galaxy collection install alextio.user_devtools alextio.sudo_devtools
curl -fsSLO https://raw.githubusercontent.com/alextio/devtools/main/examples/full-example.yml
ansible-playbook full-example.yml --skip-tags systemd
bash -ic 'command -v gh kubectl claude'   # prints the path of each tool
```

### On a Linux server

For Debian or Ubuntu with systemd, as a user who can `sudo`. Ansible
asks for your sudo password once.

```sh
ansible-galaxy collection install alextio.user_devtools alextio.sudo_devtools
curl -fsSLO https://raw.githubusercontent.com/alextio/devtools/main/examples/full-example.yml
ansible-playbook full-example.yml --ask-become-pass
bash -ic 'command -v gh kubectl claude'   # prints the path of each tool
```

### On RHEL 9 and newer

For RHEL, Rocky Linux or AlmaLinux 9 and newer, with systemd, as a user
who can `sudo`. First install the packages the user roles expect, and
EPEL, where `memory_guard` gets earlyoom. On RHEL itself, `epel-release`
isn't in the default repositories: enable EPEL as
[its guide](https://docs.fedoraproject.org/en-US/epel/) says instead.

```sh
sudo dnf install bash-completion acl libatomic epel-release
ansible-galaxy collection install alextio.user_devtools alextio.sudo_devtools
curl -fsSLO https://raw.githubusercontent.com/alextio/devtools/main/examples/full-example.yml
ansible-playbook full-example.yml --ask-become-pass
bash -ic 'command -v gh kubectl claude'   # prints the path of each tool
```

### On macOS

`sudo_devtools` is for Linux only, so run the basic example.
It installs only `gh`, and lists every other role commented out.

```sh
ansible-galaxy collection install alextio.user_devtools
curl -fsSLO https://raw.githubusercontent.com/alextio/devtools/main/examples/basic-example.yml
ansible-playbook basic-example.yml
zsh -ic 'command -v gh'   # prints the path to gh
```

To add tools, uncomment their roles in `basic-example.yml` and run it
again.

### Next steps

- Add `--check --diff` to `ansible-playbook` to see what it would
  change without changing it.
- For a setup you'll keep, pin each collection to a release, as each
  collection's README shows
  ([User Devtools](ansible_collections/alextio/user_devtools/README.md#example),
  [Sudo Devtools](ansible_collections/alextio/sudo_devtools/README.md#example)).
- See the
  [playbooks I've written for my homelab](https://github.com/alextio/my-homelab/tree/main/02-ansible/playbooks).

## Collections

### User Devtools

[`alextio.user_devtools`](ansible_collections/alextio/user_devtools/)
holds only roles that need no sudo. They run on Debian, Ubuntu, RHEL 9
and newer, and macOS. Everything goes into the user's home directory:

- Release files unpack to `~/.local/opt/<tool>/<version>/`.
- Commands are linked into `~/.local/bin/`, and bash completions go in
  `~/.local/share/bash-completion/completions/`.
- Tools that need more than a link (`go`, `nodejs`, `pnpm`, `bun`,
  `temurin`, `android_sdk`) get a script in `~/.config/shell.d/`.
- Settings, such as the telemetry switches, go where the tool reads
  them: `~/.claude/settings.json` for Claude Code, for example.
- Services (`t3code`, `orca`) are systemd user units in
  `~/.config/systemd/user/`.

For example:

- `claude_code`: Claude Code
- `nodejs`: Node.js and npm, through nvm
- `uv`: uv, which the `python`, `pre_commit` and Ansible tool roles
  install through
- `gh`, `kubectl`, `helm`, `go`, `just` and more

**[See every role →](ansible_collections/alextio/user_devtools/README.md#roles)**

Each role pins its tool to the latest stable release at the time the
role was last updated. A role that downloads a release file checks it
against a SHA-256 checksum stored in the role. The exceptions follow the
tool's own release channel: `claude_code` and `t3code` run the vendor's
install script, and `nodejs` installs the current Node.js LTS.
`android_sdk` pins its command-line tools, but `sdkmanager` downloads the
SDK packages you list and checks them against Google's checksums.
Telemetry is off by default, unless the role's README says otherwise.

### Sudo Devtools

[`alextio.sudo_devtools`](ansible_collections/alextio/sudo_devtools/)
holds the roles that need sudo, for Debian, Ubuntu, and RHEL 9 and
newer. They install few tools of their own: they configure the system
and install the libraries the per-user tools depend on. For example:

- `chromium_deps`: the shared libraries headless Chromium needs, for
  the browsers Playwright downloads per user
- `memory_guard`: swap on zram and earlyoom, so a machine that runs out
  of memory kills a process instead of freezing
- `user_linger`: keeps users' systemd services running without a login

**[See every role →](ansible_collections/alextio/sudo_devtools/README.md#roles)**

## Principles

- **Pinned and verified.** Downloads have a pinned version and a
  checksum, apart from the exceptions under
  [User Devtools](#user-devtools).
- **Telemetry off.** Every role turns it off.
- **Generic defaults.** Extras such as packages and plugins default to
  none.
- **Check mode works**, even on a fresh host.
- **Tested.** Every role is linted and tested in CI.

## Repository layout

```
ansible_collections/alextio/
  user_devtools/       galaxy.yml, README.md, CHANGELOG.md, roles/
  sudo_devtools/       galaxy.yml, README.md, CHANGELOG.md, roles/
examples/              requirements.yml and example playbooks
molecule/              settings the scenarios share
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
