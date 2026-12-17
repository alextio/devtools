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

A growing set of the tools and libraries I use on my own development
machines, written as Ansible roles. With them, you can easily write, run
and version-control playbooks that install all the tools you need.

The roles are split into two collections, by whether they need sudo.
Each is published to
[Ansible Galaxy](https://galaxy.ansible.com/ui/namespaces/alextio/) on
its own. You can install one or both collections.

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

## Example playbook

Below is an example playbook with two plays. The first play uses
`sudo_devtools` and the second play uses `user_devtools`.

```yaml
- name: Install git and tmux, protect against running out of memory, and keep dev's services running (needs sudo)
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

- name: Install the GitHub CLI, kubectl and Claude Code into dev's home directory
  hosts: dev_servers
  remote_user: dev
  roles:
    - role: alextio.user_devtools.gh
    - role: alextio.user_devtools.kubectl
    - role: alextio.user_devtools.claude_code
```

You can take a look at the
[playbooks I've written](https://github.com/alextio/my-homelab/tree/main/02-ansible/playbooks).

### Put the tools on your PATH

The `user_devtools` roles put the commands that they install in
`~/.local/bin`, but they do not change the configuration of your shell.
So until you add that folder to your `PATH`, bash cannot find the new
commands, and `gh` gives `command not found`.

You do this one time on each machine. Log in to the machine as the user
who got the tools (`dev` in the example above). Then copy this command,
paste it into the terminal and press Enter:

```sh
grep -qs 'config/shell.d' ~/.bashrc || cat >> ~/.bashrc <<'EOF'

# Commands installed by alextio.user_devtools
[ -f /usr/share/bash-completion/bash_completion ] && . /usr/share/bash-completion/bash_completion
export PATH="$HOME/.local/bin:$PATH"
for f in ~/.config/shell.d/*.sh; do [ -r "$f" ] && . "$f"; done; unset f
EOF
source ~/.bashrc
```

The command adds three lines to the end of `~/.bashrc`, the file that
bash reads each time that it starts. The first line turns on tab
completion. The second line adds `~/.local/bin` to your `PATH`. The third
line loads the scripts that the `go`, `nodejs` and `pnpm` roles put in
`~/.config/shell.d/`. If the lines are already in the file, the command
adds nothing, so it is safe to run it again. Then `source ~/.bashrc`
loads the new lines into the terminal that is open now.

To make sure that it worked, run this command. It prints the location
of each tool:

```sh
command -v gh kubectl claude
```

If you use zsh, add the last two of the three lines to `~/.zshrc`
instead.

Roles that you run later put their commands in the same folders, so you
do not have to do this again.

## Collections

### User Devtools

[`alextio.user_devtools`](ansible_collections/alextio/user_devtools/)
holds only roles that need no sudo: each one installs into the user's
`$HOME`. For example:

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
Telemetry is off by default, unless the role's README says otherwise.

### Sudo Devtools

[`alextio.sudo_devtools`](ansible_collections/alextio/sudo_devtools/)
holds the roles that need sudo. They install few tools of their own:
they configure the system and install the libraries the per-user tools
depend on. For example:

- `chromium_deps`: the shared libraries headless Chromium needs, for
  the browsers Playwright downloads per user
- `memory_guard`: swap on zram and earlyoom, so a machine that runs out
  of memory kills a process instead of freezing
- `user_linger`: keeps users' systemd services running without a login

**[See every role →](ansible_collections/alextio/sudo_devtools/README.md#roles)**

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
