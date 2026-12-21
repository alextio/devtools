# alextio.sudo_devtools.chromium_deps

Install the shared libraries headless Chromium needs, and a base font,
so a browser that Playwright or Puppeteer downloads per user runs
without root. It does what `playwright install-deps chromium` does,
which needs root and so can't run in a per-user setup.

The role doesn't install a browser: Playwright downloads the exact build
it was tested with into `~/.cache/ms-playwright` (`npx playwright install
chromium`), as each user.

Package names differ by distribution and release: Debian 13 and Ubuntu
24.04 or newer use the `t64` names (`libasound2t64`), Debian 12 and
Ubuntu 22.04 the old ones (`libasound2`), and RHEL its own (`alsa-lib`).
On RHEL 9 and 10 every package is in BaseOS or AppStream, so no extra
repository is needed. The role picks the names from the host's facts.

## Requirements

- Debian, Ubuntu, or RHEL 9 or newer (and its rebuilds, such as Rocky
  Linux and AlmaLinux).
- Root: run the play with `become: true`.
- Facts (`gather_facts`, on by default).

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `chromium_deps_extra` | `[]` | More packages to install, by the host's names, such as fonts for other scripts or emoji (see below). |

Fonts for other scripts and emoji, by distribution:

| Distribution | CJK | Emoji |
|--------------|-----|-------|
| Debian, Ubuntu | `fonts-noto-cjk` | `fonts-noto-color-emoji` |
| RHEL 9 | `google-noto-sans-cjk-ttc-fonts` | `google-noto-emoji-color-fonts` |
| RHEL 10 | `google-noto-sans-cjk-fonts` | `google-noto-color-emoji-fonts` |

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
