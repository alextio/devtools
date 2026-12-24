# alextio.user_devtools.bun

Install bun and bunx from bun's release files.

Downloads the pinned release file for the host's platform, checks its
sha256, unpacks it under `~/.local/opt/bun/<version>` and puts `bun` and
`bunx` in `~/.local/bin`, with bash completion for `bun`. Uses
`alextio.user_devtools.release_install`.

`bunx` isn't a separate release: it runs `bun x`.

Writes `~/.config/shell.d/bun.sh`, which sets `BUN_INSTALL` and puts its
`bin` folder at the end of PATH for global packages.

To upgrade, change `bun_version` and `bun_sha256`. Don't use `bun upgrade`:
the role wouldn't know about the new version.

## Requirements

- Linux or macOS, on x86_64 or aarch64 (arm64). On x86_64, a CPU with AVX2.
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `bun_version` | `"1.5.0"` | bun release to install. |
| `bun_sha256` | checksums of the pinned version | sha256 of the release file per `<system>_<architecture>`. |
| `bun_home` | `"{{ ansible_facts['env']['HOME'] }}/.bun"` | BUN_INSTALL, where global packages go. |
| `bun_privacy_env` | `{BUN_ENABLE_CRASH_REPORTING: "0", DO_NOT_TRACK: "1"}` | Environment bun and bunx always run with, to keep telemetry and crash reports off. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install bun and bunx
  hosts: workstations
  roles:
    - role: alextio.user_devtools.bun
```

## License

MIT
