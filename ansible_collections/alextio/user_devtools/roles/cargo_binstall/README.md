# alextio.user_devtools.cargo_binstall

Install cargo-binstall from its release files.

Downloads the pinned release file for the host's platform, checks its
sha256, unpacks it under `~/.local/opt/cargo-binstall/<version>` and puts
`cargo-binstall` in `~/.local/bin`, so `cargo binstall` works wherever
cargo is installed. This replaces cargo-binstall's
`install-from-binstall-release.sh`, which installs whatever its `main`
branch points to, unpinned. Uses `alextio.user_devtools.release_install`.

cargo-binstall checks what it installs only when the crate publishes a
signing key; pass `--only-signed` to refuse the rest. Its telemetry is
off: the `~/.local/bin` wrapper sets `BINSTALL_DISABLE_TELEMETRY`.

## Requirements

- Linux or macOS, on x86_64 or aarch64 (arm64).
- No `become`: run the play as the user who gets the tool.
- cargo (for example from `rustup`) to use it as `cargo binstall`.

## Role variables

| Variable | Default | Description |
|----------|---------|-------------|
| `cargo_binstall_version` | `"1.30.0"` | Release to install. |
| `cargo_binstall_sha256` | checksums of the pinned version | sha256 of the release file per `<system>_<architecture>`. |
| `cargo_binstall_privacy_env` | `{BINSTALL_DISABLE_TELEMETRY: "true", DO_NOT_TRACK: "1"}` | Environment the commands always run with, to keep telemetry off. |

The full argument spec is in `meta/argument_specs.yml`.

## Dependencies

None.

## Example playbook

```yaml
- name: Install cargo-binstall
  hosts: workstations
  roles:
    - role: alextio.user_devtools.cargo_binstall
```

## License

MIT
