# alextio.sudo_devtools.chromium_deps

Install the shared libraries headless Chromium needs, and a base font,
so a browser that Playwright or Puppeteer downloads per user runs
without root. It does what `playwright install-deps chromium` does,
which needs root and so can't run in a per-user setup.

The role doesn't install a browser: Playwright downloads the exact build
it was tested with into `~/.cache/ms-playwright` (`npx playwright install
chromium`), as each user.

Package names differ by release: Debian 13 and Ubuntu 24.04 or newer
use the `t64` names (`libasound2t64`), Debian 12 and Ubuntu 22.04 the
old ones (`libasound2`). The role picks them from the host's facts.

## Requirements

- Debian or Ubuntu.
- Root: run the play with `become: true`.
- Facts (`gather_facts`, on by default).

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `chromium_deps_extra` | `[]` | More apt packages to install, such as fonts for other scripts (`fonts-noto-cjk`) or emoji (`fonts-noto-color-emoji`). |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- hosts: dev_servers
  become: true
  roles:
    - role: alextio.sudo_devtools.chromium_deps
      vars:
        chromium_deps_extra: [fonts-noto-color-emoji]
```

## License

MIT
