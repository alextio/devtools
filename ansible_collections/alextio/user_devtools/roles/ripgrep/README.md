# alextio.user_devtools.ripgrep

Install ripgrep (`rg`) from its release files.

Downloads the pinned release file for the host's platform, checks its
sha256, unpacks it under `~/.local/opt/ripgrep/<version>` and puts `rg` in
`~/.local/bin` with bash completion. Uses
`alextio.user_devtools.release_install`.

## Requirements

- Linux or macOS, on x86_64 or aarch64 (arm64).
- No `become`: run the play as the user who gets the tool.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `ripgrep_version` | `"16.0.0"` | Release to install. |
| `ripgrep_sha256` | checksums of the pinned version | sha256 of the release file per `<system>_<architecture>`. |
| `ripgrep_privacy_env` | `{}` | Environment the commands always run with, to keep telemetry off. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install ripgrep
  hosts: workstations
  roles:
    - role: alextio.user_devtools.ripgrep
```

## License

MIT
