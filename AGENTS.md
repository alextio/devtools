# Agent Instructions — alextio/devtools

Ansible collections, each published to Galaxy on its own:

- `alextio.user_devtools`: roles that install developer tools for one
  user, without sudo, from pinned and checksum-verified release files.
  Users and the shell setup the roles expect are in its
  [README.md](ansible_collections/alextio/user_devtools/README.md).
- `alextio.sudo_devtools`: roles that need root (`become: true`), for
  Debian, Ubuntu, and RHEL 9 and newer. Its
  [README.md](ansible_collections/alextio/sudo_devtools/README.md) says
  how its defaults differ.

The rules below are written for `user_devtools`. In `sudo_devtools`,
"no sudo" and the PATH rule don't apply, and neither does `release_install`
(packages come from apt or dnf). Every other rule does: check mode on a fresh
host, role-prefixed variables, argument specs, lint, no hardcoded
secrets. Also: inside a container, a `sudo_devtools` role doesn't apply
kernel settings (sysctls, modules), since they belong to the host. A
role that needs systemd running wraps its tasks in a block tagged
`systemd` whose first tasks stop the role, with a message naming
`--skip-tags systemd`, when `/run/systemd/system` is missing.

## Layout

- `ansible_collections/alextio/<collection>/`: one folder per
  collection, with its `galaxy.yml`, `meta/runtime.yml`, `README.md`,
  `CHANGELOG.md` and `roles/<role>/`. Only this folder goes in the
  collection's tarball; `build_ignore` drops the per-role tests.
- Each role's Molecule scenarios are in `roles/<role>/molecule/<scenario>/`.
  `molecule/` at the root holds the settings scenarios share
  (`base.yml`, `prepare.yml`, `requirements.yml`; `macos.yml` and
  `prepare-macos.yml` for the `macos` ones).
- `ansible.cfg`: makes the repo root a collections root, so full role
  names resolve to this checkout for ansible and ansible-lint.
- `examples/`: `requirements.yml` and the `localhost` playbooks the
  root README's "Install" runs. Add each new role to `full-example.yml`,
  and each new `user_devtools` role, commented out, to
  `basic-example.yml`.
- `scripts/`: `bump-release.sh` (checksums), `check-commit-msg.sh`,
  `molecule-matrix.sh` (which scenarios CI runs).
- `justfile`: `just lint`, `just molecule <collection> <role> [scenario]`,
  `just bump <role> [version] [prefix]`, `just build [collection]`,
  `just deps`.
- `release-please-config.json`, `.release-please-manifest.json`: one
  release package per collection folder (see "Releases").

## Generic defaults

A role's defaults hold only two opinions:

- **No sudo** where the tool allows it: install per user, under `$HOME`.
- **Telemetry off**, explicitly (see the rules below).

Every other preference (extra packages, plugins, extensions, personal
files, helper scripts) defaults to empty. Whoever uses the collection
sets it in their own inventory.

## Rules

- **Full names.** Refer to this collection's roles by full name
  (`alextio.user_devtools.release_install`) in `import_role`,
  `meta/main.yml` dependencies and scenarios.
- **Check mode works on a fresh host.** Every role passes `--check` on a
  host where nothing is installed yet. Tasks that need an earlier task's
  result (a download, a service) are skipped or guarded with
  `ansible_check_mode`; read-only probes set `check_mode: false` and
  `failed_when: false`.
- **PATH.** No role writes `.bashrc`, `.bash_profile` or `.zshrc`: the
  user's rc file follows the collection README's "Shell setup". Every role makes sure
  each command it installs is on PATH: a link or wrapper in
  `~/.local/bin` is enough. Anything else (a tool's own bin folder, a
  version manager) gets a `~/.config/shell.d/<role>.sh` from the role,
  like `go`, `nodejs`, `pnpm` and `bun`. Those files must be POSIX.
- **Telemetry off.** Every role turns off the telemetry and error
  reporting of what it installs, with `<role>_privacy_env` in its
  defaults: the tool's own opt-out variables, plus `DO_NOT_TRACK=1` where
  that helps. They go where the tool reads them on every run: a
  `~/.local/bin` wrapper (`release_install_environment`) or the service's
  environment. If a tool has nothing to turn off, the dict is empty and a
  comment says so. Molecule's verify checks it.
- **Downloads are pinned and checksummed.** Release files go through
  `release_install` with a sha256 per platform. Never fetch a checksum
  from the release server at install time.
- **Variables:** prefix every role variable with the role name
  (`pnpm_home`). Settings a user edits go in `defaults/main.yml`, values
  worked out from them in `vars/main.yml`, and each role documents its
  inputs in `meta/argument_specs.yml` (Galaxy shows it). No
  `galaxy_info` in `meta/main.yml`: `galaxy.yml` replaces it.
- **Lint:** `ansible-lint` on the production profile and
  `yamllint --strict` pass with no ignore file. Fix a finding; an inline
  `# noqa: <rule>` needs a comment saying why.
- **Never hardcode** an IP, token or password in a role.

## Add a tool role

For a tool published as release files (GitHub releases and the like).
Paths are in `ansible_collections/alextio/user_devtools/`.

1. `roles/<tool>/defaults/main.yml`: a `# renovate:` comment (where the
   releases come from; no bot reads it now), `<tool>_version`,
   `<tool>_sha256` with empty values for `linux_x86_64`, `linux_aarch64`,
   `darwin_x86_64`, `darwin_arm64` (the platforms it ships), and
   `<tool>_privacy_env`.
2. `roles/<tool>/vars/main.yml`: `<tool>_target`
   (`<system>_<architecture>` from facts), the asset name per target, and
   `<tool>_url`.
3. `roles/<tool>/tasks/main.yml`: `import_role:
   alextio.user_devtools.release_install` with name, version, URL,
   sha256, `release_install_links`, `release_install_completion` and
   `release_install_environment: "{{ <tool>_privacy_env }}"`. Copy
   `roles/kind` (bare binary) or `roles/helm` (archive).
4. `just bump <tool>`: downloads each platform's file and fills in the
   checksums.
5. `meta/main.yml` (dependencies only), `meta/argument_specs.yml`, and
   `molecule/default/` (converge, and a verify that runs
   `bash -ic 'command -v <tool>'` and checks the telemetry switches).
6. `roles/<tool>/README.md`: what it installs, its variables and
   defaults, its dependencies and an example play. Galaxy rejects the
   whole collection if a role has none. Copy `roles/kind/README.md`.
7. Add the role to the table in the collection's README.md.

A tool from a package manager is a role that depends on the manager's
role in `meta/main.yml` (see `pre_commit` → `uv`, `pi` → `nodejs`).

## Testing

- `just lint`: yamllint and ansible-lint.
- `just molecule <collection> <role> [scenario]`: converge, idempotence
  and verify in a Debian 13 container with systemd, as user `tester`
  (uid 1000) with lingering and the README's shell setup
  (`molecule/prepare.yml`). `MOLECULE_DISTRO=rockylinux9` in front tests
  on Rocky Linux 9 instead; CI runs every scenario on both,
  except the `macos` ones.
  Needs Docker; run `just deps` first.
- **macOS**: a scenario named `macos` runs on the Mac itself, without
  Docker, with the settings in `molecule/macos.yml`; CI runs it on a
  GitHub Mac. Add one to a role that does something different on macOS.
  Its plays need `environment: "{{ macos_environment }}"`, which hides
  what GitHub's Macs have and a stock Mac doesn't.
- **What CI tests.** `scripts/molecule-matrix.sh` picks the scenarios:
  those of the roles a PR changes (any file but `*.md`), plus every role
  that names a changed role by full name (in `import_role`,
  `meta/main.yml` or its converge), transitively. A change to
  `molecule/`, `ansible.cfg`, `ci.yml` or the script runs every
  scenario, and so does running the `ci` workflow by hand. A role that
  depends on another must name it by full name, or CI won't retest it.
- **Don't rerun tests that passed.** Every push to a PR reruns all the
  scenarios its whole diff selects, even if the push only changes docs.
  If a job failed for a reason outside the code (no runner, a network
  error), rerun only the failed jobs: `gh run rerun <run-id> --failed`.
  Put docs edits the PR doesn't need in a separate PR. If a push would
  restart Molecule tests that already passed, other than to fix a
  failure, ask the user first.
- `just build [collection]`: the collection tarball, as CI builds it, in
  `.ansible/build/`. CI's `build` job builds every collection and runs
  `galaxy-importer` on each, the checks Galaxy runs on publish.

## Releases

- release-please treats each collection folder as its own package: its
  own version, changelog, release PR and tag (`user_devtools-v0.3.0`).
- A commit counts for a collection only if it changes files in that
  collection's folder. The scope in the title doesn't matter. Changes
  outside every collection folder (CI, `molecule/`, scripts) release
  nothing.
- Keep a PR to one collection. A PR that changes both releases both,
  with the same changelog line, unless its type doesn't release (`chore`,
  `refactor`, `docs`, `ci`, `test`).
- A new collection: add its path to both release-please files (version
  `0.0.0` in the manifest), with `galaxy.yml` and `README.md` as
  `extra-files`. Give its `galaxy.yml` the `# x-release-please-version`
  comment, and wrap the pinned `requirements.yml` in its README's
  example in `<!-- x-release-please-start-version -->` and
  `<!-- x-release-please-end -->`, so each release PR bumps the pin.

## Commits and pull requests

How to run a session, name branches, write commits and open issues and
PRs comes from [alextio/my-agent-rules](https://github.com/alextio/my-agent-rules),
which is installed on each machine. If those rules aren't loaded in your
session, say so before you start. Only what is specific to this repo is
here.

- **Commit types:** `feat`, `fix`, `refactor`, `style`, `docs`, `test`,
  `perf`, `ci`, `chore`. `scripts/check-commit-msg.sh` checks the summary
  on commit and on the PR title: squash merges use the title, and
  release-please reads it for the version and changelog.
- **Install the hooks** once: `pre-commit install`. gitleaks runs on
  commit and in CI.
- **Merging.** `main` takes changes only through a PR, squash-merged.
  Agents may merge, preferably by turning on auto-merge (squash), once
  `lint`, `gitleaks`, `build`, `molecule-ok` and `pr-title` pass.
  That includes release PRs from release-please
  (`chore(main): release <collection> …`, opened by the alextio-runners
  App), but only through auto-merge: merging one publishes to Galaxy,
  and a published version can't be replaced.
- **Which repo:** an issue that only changes this repo is opened here.
  The homelab tracks only work that also changes it, such as bumping
  the collection pin or a change across both repos; only those PRs say
  `Closes alextio/my-homelab#N`.
