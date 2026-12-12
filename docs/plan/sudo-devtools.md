# Add sudo_devtools to this repo

Issue: #20 (phase 1: #21)
Status: in progress

## Why

`user_devtools` holds roles that install tools for one user, without root.
Some machine setup needs root: memory protection, base packages, lingering,
the QEMU guest agent. Those roles don't fit the collection's "no sudo" rule,
and a nested `roles/sudo/` folder runs but isn't supported (`ansible-doc`
can't list or show such roles). So they get their own collection,
`alextio.sudo_devtools`. It lives in this repo so the two can share CI,
Molecule settings, scripts and the release setup.

## Layout after the move

```
ansible_collections/alextio/
  user_devtools/   galaxy.yml, meta/, roles/, README.md, CHANGELOG.md
  sudo_devtools/   galaxy.yml, meta/, roles/, README.md, CHANGELOG.md
ansible.cfg        collections_path = . (the repo root)
molecule/          base.yml, prepare.yml, requirements.yml  (shared)
scripts/           bump-release.sh, check-commit-msg.sh     (shared)
.github/           one CI and one release workflow for both
justfile           just molecule user_devtools gh; just build sudo_devtools
AGENTS.md, README.md (repo-level), docs/
```

The path `ansible_collections/alextio/<name>/` makes the repo root a
collections root. `ansible.cfg` sets `collections_path` to it, so ansible
and ansible-lint find both collections from a plain checkout, with no
symlinks and no special checkout path in CI.

## Phases (one PR each)

1. **Move user_devtools (`♻️ refactor`, no release).**
   - `git mv` the collection files under
     `ansible_collections/alextio/user_devtools/`. Shared files stay at
     the root.
   - Fix the paths in `molecule/base.yml`, the justfile, CI (the checkout
     path and the role matrix) and `build_ignore`.
   - Change the `repository`, `issues` and README URLs to
     `alextio/devtools`.
   - Switch release-please to manifest mode with two packages, keyed by
     path (see "Releases" below). Seed `user_devtools` with its last
     released version and set `last-release-sha` to a commit before the
     move, so release-please doesn't look for a `user_devtools-v…` tag
     that doesn't exist. Remove `last-release-sha` after the first
     component release.
   - Merge the pending release PR first. Commits from before the move
     touch the old paths, so release-please would drop an unreleased
     `feat` from them.
   - The publish job reads the released path from release-please's
     outputs and builds that collection only.
   - Give release-please a GitHub App token, so its release PRs start CI
     on their own. Today they need a close and reopen.
   - Check: `just lint`, `just build` and one Molecule scenario pass
     locally. In CI, every check passes and no release PR opens.
2. **Add sudo_devtools with `memory_guard` (`✨ feat(sudo_devtools)`).**
   - Add `galaxy.yml` (`version: 0.0.0`), `meta/runtime.yml`, README and
     the role with its argument specs and Molecule scenario.
   - Add a `sudo_devtools` entry to the CI matrix and release config
     (`initial-version: 0.1.0`).
   - After merge, release-please opens a PR for `sudo_devtools 0.1.0`
     only. Merging it creates the Galaxy collection
     `alextio.sudo_devtools`; the existing namespace API key covers it.
3. **More sudo roles (#30, one PR for the three):** `base_packages`,
   `user_linger`, `qemu_guest_agent`.
4. **Homelab (my-homelab issue):** add `alextio.sudo_devtools` to
   `requirements.yml`, and use `memory_guard` in the dev-server playbook
   with `become: true`.

## Releases

- **Two separate collections on Galaxy.** Each has its own version,
  changelog, tags (`user_devtools-v0.3.0`, `sudo_devtools-v0.1.0`) and
  release PR (`separate-pull-requests: true`). Existing tags `v0.1.1` and
  `v0.2.0` stay as they are.
- **A commit belongs to a collection only if it touches files under that
  collection's path.** release-please splits commits by the files they
  touch; the conventional-commit scope doesn't count. Files at the repo
  root (CI, Molecule, scripts, justfile) belong to neither collection,
  because there is no `"."` package, so changing them releases nothing.
- **Ways a collection gets a release it didn't need:**
  - A commit touches both collections, for example a lint fix across all
    roles. Both collections release, with the same changelog line. Keep
    PRs to one collection, or title cross-cutting ones `chore`/`refactor`
    so they don't count as releasable.
  - A squash-merged PR whose diff touches both collections counts as one
    commit for both.
  - A `Release-As:` footer applies to every package the commit touches.
- **The opposite risk: a real change that releases nothing.** A change to
  a shared root file that alters what ships doesn't count for either
  collection. Nothing shipped should live at the root: the tarballs are
  built from each collection folder only.

## Security

- Root: `sudo_devtools` roles run with `become: true`. They can change
  system packages, services and sysctls on every host they're applied to.
  Molecule runs them only in throwaway containers.
- A new secret: the release-please GitHub App's private key, stored as an
  Actions secret. It needs only contents and pull-requests write on this
  repo. The Galaxy key stays in the `galaxy` environment.
- No new network exposure: `memory_guard` opens no ports.

## Open questions

- A GitHub App token or a fine-grained PAT for release-please? An App
  token doesn't expire and isn't tied to a person (preferred).
- Rename the local folder `~/projects/user_devtools` to
  `~/projects/devtools` before phase 1?
